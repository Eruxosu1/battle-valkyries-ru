#!/usr/bin/env python3
"""
check_chunk.py - проверяет заполненный кусок перевода перед сборкой.

Использование (из папки проекта):
  py tools\\check_chunk.py dict\\chunks\\chunk_05.json

Проверяет:
  - ключи и их порядок совпадают с пустым шаблоном из репозитория (если он есть рядом по имени);
  - пустые строки (не переведено);
  - числа, %-плейсхолдеры, теги [p] [/p] { } [ ] \\n [T4] совпадают с оригиналом;
  - в переводе нет двойных кавычек и обратного слэша (сломают синтаксис .nut);
  - китайские символы в переводе (допустимы только в именах и тегах спонсоров - выведется как предупреждение).
Пример: если переводчик изменил ключ, проверка покажет, какой именно.
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

NUM = re.compile(r"\d+(?:\.\d+)?")
TOK = re.compile(r"%[sdif%]|%[A-Za-z_]+%|\[/?p\]|[{}\[\]]|\\n|\[T\d(?:\.\d)?\]")
CJK = re.compile(r"[\u4e00-\u9fff]")


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    path = Path(sys.argv[1])
    data = json.loads(path.read_text(encoding="utf-8"))
    entries = data["entries"]
    errors, warns = [], []

    # Шаблон = версия файла из последнего коммита Git (пустой скелет с нужными ключами)
    try:
        import subprocess
        rel = path.resolve().relative_to(Path.cwd().resolve()).as_posix()
        raw = subprocess.run(["git", "show", f"HEAD:{rel}"], capture_output=True, text=True,
                             encoding="utf-8", check=True).stdout
        ref = json.loads(raw)["entries"]
        if list(ref) != list(entries):
            errors.append("набор или порядок ключей отличается от шаблона в Git (HEAD)")
        else:
            print("  ключи и порядок совпадают с шаблоном в Git")
    except Exception:
        warns.append("шаблон в Git не найден - проверку ключей пропущено (запускай из папки проекта)")

    empty = [k for k, v in entries.items() if not v]
    if empty:
        warns.append(f"пустых строк: {len(empty)} (не переведено, сборка их пропустит)")

    for k, v in entries.items():
        if not v:
            continue
        if Counter(TOK.findall(k)) != Counter(TOK.findall(v)):
            errors.append(f"теги/плейсхолдеры: {k[:50]!r} -> {v[:50]!r}")
        if Counter(NUM.findall(k)) != Counter(NUM.findall(v)):
            errors.append(f"числа: {k[:50]!r} -> {v[:50]!r}")
        if '"' in v or "\\" in v.replace("\\n", ""):
            errors.append(f"кавычка или обратный слэш: {v[:60]!r}")
        if CJK.search(v):
            warns.append(f"китайские символы: {v[:60]!r}")

    print(f"{path.name}: строк {len(entries)}, ошибок {len(errors)}, предупреждений {len(warns)}")
    for e in errors[:50]:
        print("  ОШИБКА:", e)
    for w in warns[:50]:
        print("  внимание:", w)
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
