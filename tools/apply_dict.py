#!/usr/bin/env python3
"""
apply_dict.py - переводит значения полей мода по словарю (персонажи, навыки, черты и т.д.).

Запуск из папки мода (D:\\battle-valkyries):
  py apply_dict.py --dict ru_dict_batch1.json
  py apply_dict.py --dict ru_dict_batch1.json --dict ru_dict_batch2.json

Что делает:
  1. Находит поля вида Name = "...", TraitName = "..." и т.д. (список ключей берётся из словаря).
  2. Если значение есть в словаре, заменяет его.
  3. Проверяет, что числа, %s/%d и кавычки не изменились.
  4. Ищет эти же строки в коде вне полей (например, сравнения if (x == "...")).
     Такие места НЕ меняются, а попадают в отчёт как ВНИМАНИЕ.

Результат:
  ru_changed/    - только изменённые файлы в той же структуре папок
  ru_report.txt  - что заменено и что нужно проверить вручную
Оригиналы не трогаются. Скопировать ru_changed в мод можно после проверки отчёта.
"""
import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

SCAN_DIRS = ["scripts", "battle-valkyries", "ui"]
SCAN_EXT = {".nut", ".js", ".html", ".htm", ".json"}
SKIP_FILES = {"ru_dict.json"}
NUM_RE = re.compile(r"\d+(?:\.\d+)?")
PH_RE = re.compile(r"%[sdif%]")
TAGS = ["[p]", "[/p]", "[", "]", "{", "}", "\\n"]
CYRILLIC = re.compile(r"[А-Яа-яЁё]")


def main():
    global SCAN_DIRS
    ap = argparse.ArgumentParser()
    ap.add_argument("--dict", action="append", required=True, help="Файл словаря (можно несколько)")
    ap.add_argument("--root", default=".", help="Папка мода")
    ap.add_argument("--scan-dirs", help="Папки для обработки через запятую или auto (все папки в --root). "
                                        "По умолчанию scripts,battle-valkyries,ui (для Battle Valkyries)")
    args = ap.parse_args()

    root = Path(args.root)
    if args.scan_dirs == "auto":
        SCAN_DIRS = [d.name for d in sorted(root.iterdir()) if d.is_dir() and d.name != "ru_changed"]
    elif args.scan_dirs:
        SCAN_DIRS = [d.strip() for d in args.scan_dirs.split(",") if d.strip()]
    entries, keys = {}, set()
    for d in args.dict:
        data = json.loads(Path(d).read_text(encoding="utf-8"))
        if "entries" not in data:
            print(f"Файл '{d}' не подходит для apply_dict.py: нет ключа 'entries'.")
            print("Для него используй ru_dict_batch1.json и ru_dict_batch2.json.")
            print("catalog_skills.json нужен только для translate_catalog.py.")
            sys.exit(1)
        for en, ru in data["entries"].items():
            if not ru:          # пустая строка = ещё не переведено
                continue
            if en in entries and entries[en] != ru:
                print(f"Конфликт в словаре: '{en}' -> '{entries[en]}' и '{ru}'")
                sys.exit(1)
            entries[en] = ru
        keys.update(data.get("apply_to_keys", []))
    if not keys:
        print("В словаре не указаны поля (apply_to_keys)")
        sys.exit(1)

    field_re = re.compile(r'(\b(?:' + "|".join(map(re.escape, sorted(keys))) +
                          r')\s*=\s*")((?:[^"\\\n]|\\.)*)(")')

    changed_files = {}
    errors, warnings = [], []
    replaced = Counter()
    files_checked = 0

    for sub in SCAN_DIRS:
        base = root / sub
        if not base.exists():
            continue
        for path in sorted(base.rglob("*")):
            if not path.is_file() or path.suffix.lower() not in SCAN_EXT or path.name in SKIP_FILES:
                continue
            files_checked += 1
            rel = path.relative_to(root).as_posix()
            with open(path, encoding="utf-8", errors="replace", newline="") as f:
                text = f.read()

            matched_starts = set()   # позиции значений, уже переведённых как поля

            def repl(m):
                value = m.group(2)
                if value not in entries or CYRILLIC.search(value):
                    return m.group(0)
                new = entries[value]
                if Counter(NUM_RE.findall(value)) != Counter(NUM_RE.findall(new)):
                    errors.append(f"{rel}: расходятся числа в '{value}'")
                    return m.group(0)
                if Counter(PH_RE.findall(value)) != Counter(PH_RE.findall(new)):
                    errors.append(f"{rel}: расходятся %s/%d в '{value}'")
                    return m.group(0)
                for t in TAGS:
                    if value.count(t) != new.count(t):
                        errors.append(f"{rel}: расходятся теги {t} в '{value[:60]}...'")
                        return m.group(0)
                if '"' in new or "\\" in new.replace("\\n", ""):
                    errors.append(f"{rel}: недопустимый символ в переводе '{value}'")
                    return m.group(0)
                replaced[value] += 1
                matched_starts.add(m.start(2))
                return m.group(1) + new + m.group(3)

            new_text = field_re.sub(repl, text)

            # Поиск тех же строк вне полей (код, сравнения) - такие места НЕ меняем
            for en in entries:
                lit = '"' + en + '"'
                for mm in re.finditer(re.escape(lit), text):
                    if mm.start() + 1 in matched_starts:
                        continue  # это уже переведённое поле
                    line_no = text.count("\n", 0, mm.start()) + 1
                    warnings.append(f"{rel}:{line_no}  \"{en}\"  (вне поля - не тронуто)")

            if new_text != text:
                changed_files[rel] = new_text

    out_dir = root / "ru_changed"
    for rel, new_text in changed_files.items():
        p = out_dir / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        with open(p, "w", encoding="utf-8", newline="") as f:
            f.write(new_text)

    report = []
    report.append("=== ИТОГ ===")
    report.append(f"Проверено файлов: {files_checked}")
    report.append(f"Изменено файлов: {len(changed_files)}")
    report.append(f"Заменено полей: {sum(replaced.values())} (уникальных строк: {len(replaced)})")
    report.append(f"Ошибок: {len(errors)}")
    report.append(f"Предупреждений (строка есть и в коде): {len(warnings)}")
    report.append("")
    if errors:
        report.append("=== ОШИБКИ (эти поля НЕ переведены) ===")
        report += errors
        report.append("")
    if warnings:
        report.append("=== ПРОВЕРИТЬ ВРУЧНУЮ (строка используется вне поля) ===")
        report += warnings
        report.append("")
    report.append("=== НЕ НАЙДЕНЫ В МОДЕ (есть в словаре, не использованы) ===")
    unused = sorted(en for en in entries if en not in replaced)
    report += unused if unused else ["(нет)"]
    (root / "ru_report.txt").write_text("\n".join(report), encoding="utf-8")

    print(f"Проверено файлов: {files_checked}, изменено: {len(changed_files)}")
    print(f"Заменено полей: {sum(replaced.values())}, ошибок: {len(errors)}, предупреждений: {len(warnings)}")
    print("Отчёт: ru_report.txt; изменённые файлы: ru_changed/")


if __name__ == "__main__":
    main()
