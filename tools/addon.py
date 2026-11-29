#!/usr/bin/env python3
"""
addon.py - локализация дополнительных модов (Aurapower, Chaos Mind, Remilia Scarlet и др.).

Каждый мод живёт отдельно:  mods/<мод>/src/            исходные скрипты мода (.nut, .js)
                            mods/<мод>/dict/chunks/    куски перевода chunk_XX.json
                            mods/<мод>/dict/keep_english.json   строки, которые НЕ переводятся

Команды (из корня репозитория):
  py tools\\addon.py clean                      убрать из mods/*/src всё, кроме скриптов (картинки, звуки)
  py tools\\addon.py extract --mod aurapower    собрать непереведённые строки в новые куски
  py tools\\addon.py status  --mod aurapower    сколько строк переведено
  py tools\\addon.py check   --mod aurapower    проверить переводы (теги, числа, %метки%, кавычки)
  py tools\\addon.py build   --mod aurapower    применить переводы, проверить, собрать zip
  py tools\\addon.py build   --mod aurapower --game "D:\\...\\Battle Brothers"   и положить zip в data

Результат build: build\\<мод>\\zzz_ru_<мод>.zip - в нём ТОЛЬКО изменённые файлы. Он кладётся в data
рядом с оригинальным модом и перекрывает его файлы (имя начинается с zzz_, чтобы грузиться последним).
Если нужен один общий архив: --original "<путь к zip оригинального мода>" соберёт полную копию с переводом.
"""
import argparse
import json
import re
import shutil
import subprocess
import sys
import zipfile
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
MODS = HERE / "mods"
TOOLS = HERE / "tools"
TEXT_EXT = {".nut", ".js", ".html", ".htm", ".json"}
SKIP_FILES = {"ru_dict.json"}
CYR = re.compile(r"[А-Яа-яЁё]")

# Поля, значения которых apply_dict.py заменяет целиком (в том числе одиночные слова: Name = "Resolute").
FIELD_KEYS = [
    "Analysis", "BackgroundDescription", "BackgroundName", "Brief", "Caption", "ChallengeOption",
    "ChallengeText", "Description", "EffectLabel", "Ending", "EnemyText", "KilledString", "Label",
    "LocationDescription", "LocationName", "Message", "Name", "RevealOption", "RevealText", "RewardText",
    "Special", "Summary", "TabName", "Text", "Title", "TraitDescription", "TraitName", "TraitTooltip",
    "VictoryText",
    # поля, которых нет в Battle Valkyries, но есть в новых модах
    "Desc", "Intro", "KingName", "FallenKingName", "SuccessorName", "Origin", "RawDescription",
    "PartyName", "LeaderName", "CorpseName", "Tooltip", "KilledBy", "HunterName", "HunterLodgeName",
    "RosenbergName", "OriginTitle", "OriginDescription", "ShortDescription", "ActionText",
]
EXCLUDE = ["test_panel", "pack_api_validation", "debug_grant", "debug_spawn"]


# ------------------------------------------------------------------ общие помощники
def mod_dir(name):
    d = MODS / name
    if not (d / "src").is_dir():
        sys.exit(f"Нет папки {d / 'src'}. Доступные моды: " +
                 ", ".join(p.name for p in MODS.iterdir() if (p / "src").is_dir()))
    return d


def text_files(root):
    for p in sorted(root.rglob("*")):
        if p.is_file() and p.suffix.lower() in TEXT_EXT and p.name not in SKIP_FILES:
            rel = p.relative_to(root).as_posix()
            if not any(x in rel for x in EXCLUDE):
                yield p, rel


def read(p):
    with open(p, encoding="utf-8", errors="replace", newline="") as f:
        return f.read()


def dict_files(mod):
    d = mod / "dict"
    return sorted(d.glob("ru_dict*.json")) + sorted((d / "chunks").glob("chunk_*.json"))


def keep_file(mod):
    p = mod / "dict" / "keep_english.json"
    if not p.exists():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps({"_comment": "Строки, которые код сравнивает по-английски. Не переводить.",
                                 "entries": {}}, ensure_ascii=False, indent=1), encoding="utf-8")
    return p


def load_known(mod):
    """Все английские ключи, уже лежащие в кусках мода (переведённые и пустые)."""
    known = set()
    for f in dict_files(mod):
        known |= set(json.loads(f.read_text(encoding="utf-8")).get("entries", {}))
    return known


def run(cmd):
    import os
    env = dict(os.environ, PYTHONUTF8="1", PYTHONIOENCODING="utf-8")
    r = subprocess.run([sys.executable, "-X", "utf8"] + [str(c) for c in cmd], capture_output=True, text=True, encoding="utf-8", errors="replace", env=env)
    r.stdout = r.stdout or ""
    r.stderr = r.stderr or ""
    return r


# ------------------------------------------------------------------ clean
def cmd_clean(a):
    total = freed = 0
    for m in sorted(MODS.iterdir()):
        src = m / "src"
        if not src.is_dir() or (a.mod and m.name != a.mod):
            continue
        for p in list(src.rglob("*")):
            if p.is_file() and p.suffix.lower() not in TEXT_EXT:
                freed += p.stat().st_size
                total += 1
                p.unlink()
        for d in sorted((x for x in src.rglob("*") if x.is_dir()), key=lambda x: len(x.parts), reverse=True):
            if not any(d.iterdir()):
                d.rmdir()
    print(f"Удалено файлов (картинки, звуки и т.п.): {total}, освобождено {freed / 1048576:.1f} МБ")
    print("Дальше: git add -A mods && git commit -m \"Keep only scripts in mods/*/src\" && git push")


# ------------------------------------------------------------------ extract
def ok_field_value(v):
    if CYR.search(v) or len(v.strip()) < 2:
        return False
    if not re.search(r"[A-Za-z]", v):
        return False
    if re.fullmatch(r"[a-z0-9_\-.]+", v):           # идентификатор
        return False
    bare = re.sub(r"\[img\].*?\[/img\]", "", v)                   # картинка события: путь к файлу не текст
    bare = re.sub(r"\[[^\]]*\]", "", bare)                        # теги [p], [/p], [color=..]
    bare = bare.replace("\\n", "").replace("\\'", "").replace('\\"', "")   # \n и экранированные кавычки - это текст
    if re.search(r"\.(png|jpg|gif|css|js|nut|json|wav|ogg|brush)\b|[/\\]", bare):
        return False
    return True


def cmd_extract(a):
    mod = mod_dir(a.mod)
    src = mod / "src"
    known = load_known(mod)
    chunks_dir = mod / "dict" / "chunks"
    chunks_dir.mkdir(parents=True, exist_ok=True)
    keep = keep_file(mod)

    field_re = re.compile(r'(\b(?:' + "|".join(FIELD_KEYS) + r')\s*=\s*")((?:[^"\\\n]|\\.)*)(")')
    found, ctx = {}, {}
    for p, rel in text_files(src):
        for m in field_re.finditer(read(p)):
            v = m.group(2)
            if v in known or not ok_field_value(v):
                continue
            found.setdefault(v, "")
            key = re.match(r"\w+", m.group(1)).group(0)
            ctx.setdefault(v, [])
            if len(ctx[v]) < 3 and f"{key} @ {rel}" not in ctx[v]:
                ctx[v].append(f"{key} @ {rel}")

    # строки вне полей (подсказки text = "...", интерфейс .js, сообщения)
    empty = HERE / "build" / "_empty_dict.json"
    empty.parent.mkdir(exist_ok=True)
    empty.write_text(json.dumps({"entries": {k: "" for k in known}}), encoding="utf-8")
    tmp = HERE / "build" / f"_lit_{a.mod}.json"
    r = run([TOOLS / "apply_literals.py", "--root", src, "--scan-dirs", "auto", "--dict", empty,
             "--skip-file", keep, "--extract", tmp, "--report", HERE / "build" / "_lit_report.txt"])
    if r.returncode != 0:
        sys.exit("apply_literals --extract упал:\n" + r.stdout + r.stderr)
    lit = json.loads(tmp.read_text(encoding="utf-8"))
    for en, ru in lit["entries"].items():
        if en in known:
            continue
        found.setdefault(en, "")
        for c in lit["ctx"].get(en, []):
            ctx.setdefault(en, [])
            if len(ctx[en]) < 3 and f"текст @ {c}" not in ctx[en]:
                ctx[en].append(f"текст @ {c}")
    for f in (empty, tmp):
        f.unlink(missing_ok=True)

    if not found:
        print("Новых строк нет: всё уже лежит в кусках.")
        return
    order = sorted(found, key=lambda s: (ctx[s][0].split("@ ")[-1], s))
    start = len(list(chunks_dir.glob("chunk_*.json"))) + 1
    for i in range(0, len(order), a.size):
        part = order[i:i + a.size]
        num = f"{start + i // a.size:02d}"
        data = {
            "chunk": num,
            "_comment": "Заполни ru для каждого английского ключа. Пустая строка = не переведено. "
                        "Инструкция: docs/ADDON_TRANSLATION.md",
            "apply_to_keys": FIELD_KEYS,
            "entries": {en: "" for en in part},
            "ctx": {en: ctx[en] for en in part},
        }
        (chunks_dir / f"chunk_{num}.json").write_text(json.dumps(data, ensure_ascii=False, indent=1),
                                                      encoding="utf-8")
        print(f"chunk_{num}.json: {len(part)} строк")
    print(f"Всего новых строк: {len(found)}")


# ------------------------------------------------------------------ status
def cmd_status(a):
    mod = mod_dir(a.mod)
    tot = done = 0
    for f in dict_files(mod):
        e = json.loads(f.read_text(encoding="utf-8")).get("entries", {})
        d = sum(1 for v in e.values() if v)
        print(f"{f.name}: {d}/{len(e)}")
        tot += len(e)
        done += d
    print(f"ИТОГО {a.mod}: переведено {done} из {tot}")


# ------------------------------------------------------------------ check
TOKEN_RES = [
    ("метки %...%", re.compile(r"%[A-Za-z_]+%")),
    ("картинка [img]", re.compile(r"\[img\].*?\[/img\]")),
    ("теги [color=..], [p..], [/..]", re.compile(r"\[/?[A-Za-z]+(?:=[^\]]*)?\]")),
    ("числа", re.compile(r"\d+(?:\.\d+)?")),
    ("%s/%d", re.compile(r"%[sdif]")),
]


def check_pair(en, ru):
    """Список проблем перевода одной строки (пустой список = всё хорошо)."""
    bad = []
    for name, rx in TOKEN_RES:
        if Counter(rx.findall(en)) != Counter(rx.findall(ru)):
            bad.append(name)
    for t in ("{", "}", "[", "]", "|", "\\n"):
        if en.count(t) != ru.count(t):
            bad.append(f"количество {t!r}")
    if '"' in ru or "\\" in ru.replace("\\n", ""):
        bad.append('нельзя " и \\ (используй «ёлочки»)')
    return bad


def cmd_check(a):
    mod = mod_dir(a.mod)
    n = errors = 0
    seen = {}
    for f in dict_files(mod):
        for en, ru in json.loads(f.read_text(encoding="utf-8")).get("entries", {}).items():
            if not ru:
                continue
            n += 1
            if en in seen and seen[en] != ru:
                print(f"{f.name}: конфликт, у строки два разных перевода: {en[:60]}")
                errors += 1
            seen[en] = ru
            for why in check_pair(en, ru):
                print(f"{f.name}: {why}: {en[:80]}")
                errors += 1
    print(f"Проверено переводов: {n}, проблем: {errors}")
    return errors


# ------------------------------------------------------------------ build
def section(report, title):
    out, on = [], False
    for line in report.splitlines():
        if line.startswith("=== "):
            on = line.startswith("=== " + title)
        elif on:
            out.append(line)
    return out


def cmd_build(a):
    mod = mod_dir(a.mod)
    src = mod / "src"
    dicts = dict_files(mod)
    if not dicts:
        sys.exit("Нет кусков. Сначала: py tools\\addon.py extract --mod " + a.mod)
    keep = keep_file(mod)
    if cmd_check(a) and not a.force:
        sys.exit("Исправь строки выше и запусти build снова (или --force).")

    build = HERE / "build" / a.mod
    shutil.rmtree(build, ignore_errors=True)
    build.mkdir(parents=True)
    for p, rel in text_files(src):
        (build / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, build / rel)

    dargs = []
    for d in dicts:
        dargs += ["--dict", d]
    problems = 0

    # шаг 1: поля (Name, Description, Text ...)
    r = run([TOOLS / "apply_dict.py", "--root", build, "--scan-dirs", "auto"] + dargs)
    print(r.stdout.strip() or r.stderr.strip())
    if r.returncode != 0:
        sys.exit("apply_dict.py остановился (см. сообщение выше).")
    rep = (build / "ru_report.txt").read_text(encoding="utf-8")
    errs = section(rep, "ОШИБКИ")
    if errs:
        problems += len([e for e in errs if e.strip()])
        print("ОШИБКИ в полях (эти строки не переведены):")
        print("\n".join(errs))
    changed_dir = build / "ru_changed"
    if changed_dir.exists():
        for f in changed_dir.rglob("*"):
            if f.is_file():
                t = build / f.relative_to(changed_dir)
                t.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(f, t)
        shutil.rmtree(changed_dir)

    # шаг 2: строки вне полей
    rep_path = build / "ru_literals_report.txt"
    r = run([TOOLS / "apply_literals.py", "--root", build, "--scan-dirs", "auto", "--skip-file", keep,
             "--report", rep_path] + dargs)
    print(r.stdout.strip() or r.stderr.strip())
    if r.returncode != 0:
        sys.exit("apply_literals.py упал.")
    lrep = rep_path.read_text(encoding="utf-8")
    lerr = section(lrep, "ОШИБКИ ПЕРЕВОДА")
    if lerr:
        problems += len([e for e in lerr if e.strip()])
        print("ОШИБКИ в строках вне полей (не заменены):")
        print("\n".join(lerr))

    changed = []
    for p, rel in text_files(build):
        if rel in ("ru_report.txt", "ru_literals_report.txt"):
            continue
        if read(p) != read(src / rel):
            changed.append(rel)
    print(f"Изменено файлов: {len(changed)}")
    if problems and not a.force:
        sys.exit(f"Проблем: {problems}. Исправь эти строки в куске и запусти build снова "
                 f"(или добавь --force, чтобы собрать несмотря на них).")

    zname = f"zzz_ru_{a.mod}.zip"
    zpath = build / zname
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for rel in changed:
            z.write(build / rel, rel)
    print(f"Собран {zpath} ({len(changed)} файлов)")

    out = zpath
    if a.original:
        orig = Path(a.original)
        full = build / (orig.stem + "_ru.zip")
        with zipfile.ZipFile(orig) as zi, zipfile.ZipFile(full, "w", zipfile.ZIP_DEFLATED) as zo:
            names = set(changed)
            for item in zi.infolist():
                if item.filename not in names:
                    zo.writestr(item, zi.read(item.filename))
            for rel in changed:
                zo.write(build / rel, rel)
        print(f"Полная копия: {full}. Её кладут ВМЕСТО оригинального архива мода.")
        out = full

    if a.game:
        data = Path(a.game) / "data"
        if not data.is_dir():
            sys.exit(f"Нет папки {data}")
        shutil.copy2(out, data / out.name)
        print(f"Скопировано в {data / out.name}")
        if a.original:
            print("Не забудь убрать из data оригинальный архив мода, иначе он загрузится вместе с копией.")


def main():
    ap = argparse.ArgumentParser(description="Локализация дополнительных модов")
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("clean"); c.add_argument("--mod"); c.set_defaults(f=cmd_clean)
    e = sub.add_parser("extract"); e.add_argument("--mod", required=True)
    e.add_argument("--size", type=int, default=120, help="строк в одном куске"); e.set_defaults(f=cmd_extract)
    s = sub.add_parser("status"); s.add_argument("--mod", required=True); s.set_defaults(f=cmd_status)
    k = sub.add_parser("check"); k.add_argument("--mod", required=True)
    k.set_defaults(f=lambda a: sys.exit(1 if cmd_check(a) else 0))
    b = sub.add_parser("build"); b.add_argument("--mod", required=True)
    b.add_argument("--game"); b.add_argument("--original"); b.add_argument("--force", action="store_true")
    b.set_defaults(f=cmd_build)
    a = ap.parse_args()
    a.f(a)


if __name__ == "__main__":
    main()
