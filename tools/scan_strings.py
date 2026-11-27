#!/usr/bin/env python3
"""
scan_strings.py - собирает английские строки из всего мода Battle Valkyries.

Запуск из папки мода (D:\\battle-valkyries):
  py scan_strings.py

Результат:
  strings_report.txt   - сводка по папкам и все найденные строки (его пришли мне)
  strings_report.json  - то же в машиночитаемом виде

Что сканируется: .nut, .js, .html, .htm, .json.
Пропускаются: art-staging, gfx, sounds, brushes, строки на русском,
пути к файлам, идентификаторы вида snake_case.
"""
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(".")
SKIP_DIRS = {"art-staging", "gfx", "sounds", "brushes", "__pycache__"}
SCAN_EXT = {".nut", ".js", ".html", ".htm", ".json"}
SKIP_FILES = {"scan_strings.py", "translate_catalog.py", "strings_report.json", "strings_report.txt"}

STR_NUT = re.compile(r'"((?:[^"\\]|\\.)*)"')
STR_JS = re.compile(r'"((?:[^"\\]|\\.)*)"|\'((?:[^\'\\]|\\.)*)\'|`((?:[^`\\]|\\.)*)`')
KEY_BEFORE = re.compile(r'(\w+)\s*[=:]\s*$')
CYRILLIC = re.compile(r'[А-Яа-яЁё]')


def looks_english_text(s):
    if not (3 <= len(s) <= 400):
        return False
    if CYRILLIC.search(s):
        return False
    if re.search(r'[/\\]|::|<-|=>|\.(png|jpg|nut|js|css|webm|mp4|wav|brush)\b', s):
        return False
    if re.fullmatch(r'[a-z0-9_\-]+', s):        # идентификатор
        return False
    if re.fullmatch(r'[#0-9.%+\-\s]+', s):      # только числа и знаки
        return False
    if re.search(r'[A-Za-z]{2,} [A-Za-z]{2,}', s):   # два и больше слов
        return True
    if re.fullmatch(r'[A-Z][a-z]{2,}', s):          # одно слово с заглавной
        return True
    return False


def folder_of(rel_path):
    parts = rel_path.parts
    return "/".join(parts[:2]) if len(parts) > 2 else (parts[0] if parts else ".")


def main():
    records = []
    files_scanned = 0
    cyr_skipped = 0
    files_with_text = set()
    folder_files = Counter()
    folder_strings = Counter()

    for path in sorted(ROOT.rglob("*")):
        if not path.is_file():
            continue
        rel = path.relative_to(ROOT)
        if any(part in SKIP_DIRS for part in rel.parts):
            continue
        if path.suffix.lower() not in SCAN_EXT or path.name in SKIP_FILES:
            continue
        files_scanned += 1
        folder_files[folder_of(rel)] += 1

        try:
            text = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue

        js_like = path.suffix.lower() in {".js", ".html", ".htm"}
        rx = STR_JS if js_like else STR_NUT

        for ln, line in enumerate(text.splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith("//") or stripped.startswith("#"):
                continue
            for m in rx.finditer(line):
                s = next((g for g in m.groups() if g is not None), "")
                if CYRILLIC.search(s):
                    cyr_skipped += 1
                    continue
                if not looks_english_text(s):
                    continue
                km = KEY_BEFORE.search(line[:m.start()])
                key = km.group(1) if km else ""
                records.append({"file": rel.as_posix(), "line": ln, "key": key, "text": s})
                files_with_text.add(rel.as_posix())
                folder_strings[folder_of(rel)] += 1

    unique = Counter(r["text"] for r in records)

    report = []
    report.append("=== СВОДКА ===")
    report.append(f"Просмотрено файлов: {files_scanned}")
    report.append(f"Файлов с английским текстом: {len(files_with_text)}")
    report.append(f"Найдено строк: {len(records)} (уникальных: {len(unique)})")
    report.append(f"Пропущено строк на русском: {cyr_skipped}")
    report.append("")
    report.append("=== ПО ПАПКАМ ===")
    for folder in sorted(set(folder_files) | set(folder_strings)):
        report.append(f"{folder}: файлов {folder_files[folder]}, строк {folder_strings[folder]}")
    report.append("")
    report.append("=== ЧАЩЕ ВСЕГО ВСТРЕЧАЮТСЯ (топ 40) ===")
    for text, n in unique.most_common(40):
        report.append(f"{n:5d}  {text}")
    report.append("")
    report.append("=== СТРОКИ ПО ФАЙЛАМ ===")
    by_file = defaultdict(list)
    for r in records:
        by_file[r["file"]].append(r)
    for f in sorted(by_file):
        report.append(f)
        for r in by_file[f]:
            tag = f"{r['key']}: " if r["key"] else ""
            report.append(f"  [{r['line']}] {tag}\"{r['text']}\"")
        report.append("")

    (ROOT / "strings_report.txt").write_text("\n".join(report), encoding="utf-8")
    (ROOT / "strings_report.json").write_text(
        json.dumps(records, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"Просмотрено файлов: {files_scanned}")
    print(f"Файлов с английским текстом: {len(files_with_text)}")
    print(f"Найдено строк: {len(records)} (уникальных: {len(unique)})")
    print(f"Готово: {ROOT / 'strings_report.txt'}")
    print("Пришли мне strings_report.txt")


if __name__ == "__main__":
    main()
