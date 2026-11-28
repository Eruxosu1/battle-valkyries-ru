#!/usr/bin/env python3
"""coverage.py - сколько строк куска переведено. Запуск из папки репозитория:
  py tools\\coverage.py
Строка считается готовой, если в любом chunk_*.json (включая части a-g) у неё непустой перевод.
Строка, оставленная английской (перевод равен ключу), тоже считается готовой, но считается отдельно."""
import json, glob, sys
from pathlib import Path
root = Path(__file__).resolve().parent.parent / "dict" / "chunks"
files = sorted(root.glob("chunk_*.json"))
keys, done, same = {}, set(), set()
for f in files:
    d = json.loads(f.read_text(encoding="utf-8"))
    for k, v in d["entries"].items():
        keys.setdefault(k, set()).add(f.name)
        if v:
            done.add(k)
            if v == k:
                same.add(k)
        # пустое значение не отменяет перевод из другого файла
empty = [k for k in keys if k not in done]
print(f"Файлов: {len(files)}, уникальных строк: {len(keys)}")
print(f"Переведено: {len(done)} (из них оставлено английским: {len(same)})")
print(f"Пусто: {len(empty)}")
if empty:
    from collections import Counter
    c = Counter(next(iter(sorted(keys[k]))) for k in empty)
    for name, n in sorted(c.items()):
        print(f"  {name}: {n} пустых")
    print("Первые 15 пустых:")
    for k in empty[:15]:
        print("  ", k[:90])
sys.exit(1 if empty else 0)
