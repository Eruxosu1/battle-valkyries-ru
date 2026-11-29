#!/usr/bin/env python3
"""patch_check.py - разрешает \\n в переводе в tools/check_chunk.py (остальные слэши и " по-прежнему ошибка)."""
from pathlib import Path
p = Path(__file__).resolve().parent / "check_chunk.py"
t = p.read_text(encoding="utf-8")
old = "if '\"' in v or \"\\\\\" in v:"
new = "if '\"' in v or \"\\\\\" in v.replace(\"\\\\n\", \"\"):"
if new in t:
    print("[уже есть] check_chunk.py")
elif old in t:
    p.with_suffix(".py.bak").write_text(t, encoding="utf-8")
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[готово] check_chunk.py: \\n разрешён")
else:
    print("[НЕ НАЙДЕНО] строка проверки слэша. Пришли строки 55-65 check_chunk.py.")
