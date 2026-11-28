#!/usr/bin/env python3
"""
build_mod.py - собирает русскую версию мода и кладёт её в папку игры.

Исходники мода (D:\\battle-valkyries) не меняются: всё делается в папке build\\.

Использование (из папки репозитория):
  py tools\\build_mod.py --src D:\\battle-valkyries --game "D:\\game2\\2\\Battle Brothers (2017)\\Battle Brothers"
"""
import argparse
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

MOD_DIRS = ["scripts", "battle-valkyries", "ui", "gfx", "sounds", "brushes"]

HERE = Path(__file__).resolve().parent.parent
DICTS = sorted((HERE / "dict").glob("ru_dict_batch*.json"))
APPLY = HERE / "tools" / "apply_dict.py"


def main():
    ap = argparse.ArgumentParser(description="Сборка русской версии мода")
    ap.add_argument("--src", required=True, help="Папка мода, например D:\\battle-valkyries")
    ap.add_argument("--game", required=True, help="Папка Battle Brothers (с подпапкой data)")
    ap.add_argument("--zip-name", default="battle-valkyries-ru.zip")
    args = ap.parse_args()

    src, game = Path(args.src), Path(args.game)
    if not (src / "scripts").exists():
        sys.exit(f"В {src} нет папки scripts. Проверь --src.")
    if not (game / "data").exists():
        sys.exit(f"В {game} нет папки data. Проверь --game.")
    if not DICTS:
        sys.exit("Не найдены словари dict\\ru_dict_batch*.json")

    build = HERE / "build"
    shutil.rmtree(build, ignore_errors=True)
    build.mkdir()
    for d in MOD_DIRS:
        if (src / d).exists():
            shutil.copytree(src / d, build / d,
                            ignore=shutil.ignore_patterns("*.bak", "*.py", "__pycache__"))
    print("Скопировано папок мода:", [d for d in MOD_DIRS if (build / d).exists()])

    cmd = [sys.executable, str(APPLY), "--root", str(build)]
    for d in DICTS:
        cmd += ["--dict", str(d)]
    subprocess.run(cmd, check=False)

    report_path = build / "ru_report.txt"
    report = report_path.read_text(encoding="utf-8") if report_path.exists() else ""
    if "Ошибок: 0" not in report:
        sys.exit(f"Есть ошибки перевода. Игра НЕ обновлена. Смотри {report_path}")

    # Изменённые файлы из ru_changed/ переносим в build/ и убираем временную папку
    changed = build / "ru_changed"
    if changed.exists():
        for f in changed.rglob("*"):
            if f.is_file():
                target = build / f.relative_to(changed)
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(f, target)
        shutil.rmtree(changed)

    zpath = build / args.zip_name
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(build.rglob("*")):
            if f.is_file() and f != zpath and f.name != "ru_report.txt":
                z.write(f, f.relative_to(build).as_posix())

    dest = game / "data" / args.zip_name
    shutil.copy2(zpath, dest)
    print(f"Готово. Мод собран и скопирован: {dest}")
    print(f"Отчёт перевода: {report_path}")


if __name__ == "__main__":
    main()