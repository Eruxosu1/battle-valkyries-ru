#!/usr/bin/env python3
"""
patch_build.py - один раз подключает apply_literals.py к сборке и разрешает \\n в переводах.

Запуск из папки репозитория:  py tools\\patch_build.py
Делает копии *.bak, повторный запуск безопасен.
"""
from pathlib import Path

HERE = Path(__file__).resolve().parent
done = []


def patch(path, old, new, marker, label):
    if not path.exists():
        print(f"[пропуск] нет файла {path.name}")
        return
    text = path.read_text(encoding="utf-8")
    if marker in text:
        print(f"[уже есть] {path.name}: {label}")
        return
    if old not in text:
        print(f"[НЕ НАЙДЕНО место] {path.name}: {label}. Пришли этот файл, подправлю вручную.")
        return
    path.with_suffix(path.suffix + ".bak").write_text(text, encoding="utf-8")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")
    print(f"[готово] {path.name}: {label}")


# 1. build_mod.py: после переноса ru_changed и до упаковки zip
patch(
    HERE / "build_mod.py",
    "    zpath = build / args.zip_name\n",
    "    # Шаг 2: переведённые строки вне полей (интерфейс, сообщения, таблицы)\n"
    "    lit = HERE / \"tools\" / \"apply_literals.py\"\n"
    "    if lit.exists():\n"
    "        subprocess.run([sys.executable, str(lit), \"--root\", str(build)], check=False)\n\n"
    "    zpath = build / args.zip_name\n",
    "apply_literals",
    "подключён шаг apply_literals",
)

# 2. apply_dict.py и check_chunk.py: разрешить \n (это перенос строки, теги уже сверяются)
for name in ("apply_dict.py", "check_chunk.py"):
    p = HERE / name
    if not p.exists():
        continue
    text = p.read_text(encoding="utf-8")
    old = "\"\\\\\" in new"
    if old in text and "new.replace(" not in text:
        patch(p, old, "\"\\\\\" in new.replace(\"\\\\n\", \"\")", "new.replace(", "разрешён \\n в переводе")
    elif name == "check_chunk.py":
        print("[проверь] check_chunk.py: если он ругается на обратный слэш в строках с \\n, пришли файл.")
