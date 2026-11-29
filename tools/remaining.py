#!/usr/bin/env python3
"""remaining.py - собирает ещё не переведённые английские значения полей из мода.
Запуск из папки репозитория:
  py tools\\remaining.py --src D:\\battle-valkyries
Результат: dict\\chunks\\chunk_09.json (пустые ru, тот же формат, что у остальных кусков)
и remaining_report.txt (сводка). Берутся только значения полей из apply_to_keys,
то есть те, что сборка реально умеет заменить. Всё остальное (ui/*.js и т.п.) в отчёте отдельно."""
import argparse, json, re, sys
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
CYR = re.compile(r"[А-Яа-яЁё]")
EXT = {".nut", ".js", ".html", ".htm", ".json"}
SKIP_DIRS = {"art-staging", "gfx", "sounds", "brushes", "__pycache__", "build", "ru_changed"}

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    ap.add_argument("--out", default=str(HERE / "dict" / "chunks" / "chunk_09.json"))
    a = ap.parse_args()
    src = Path(a.src)

    known, keys = set(), set()
    for f in list((HERE / "dict").glob("ru_dict_batch*.json")) + list((HERE / "dict" / "chunks").glob("chunk_*.json")) + [HERE / "dict" / "keep_english.json"]:
        if f.name == "chunk_09.json":
            continue
        d = json.loads(f.read_text(encoding="utf-8"))
        known.update(d.get("entries", {}).keys())
        keys.update(d.get("apply_to_keys", []))
    if not keys:
        sys.exit("Не найден apply_to_keys в словарях")
    field_re = re.compile(r'\b(' + "|".join(map(re.escape, sorted(keys))) + r')\s*=\s*"((?:[^"\\\n]|\\.)*)"')

    found = defaultdict(set)
    for p in sorted(src.rglob("*")):
        if not p.is_file() or p.suffix.lower() not in EXT:
            continue
        if SKIP_DIRS & set(p.relative_to(src).parts):
            continue
        text = p.read_text(encoding="utf-8", errors="replace")
        for m in field_re.finditer(text):
            v = m.group(2)
            if not v.strip() or CYR.search(v) or v in known:
                continue
            if not re.search(r"[A-Za-z]", v):
                continue
            if re.fullmatch(r"[a-z0-9_\-./]+", v) or re.search(r"::|\.(png|jpg|nut|js|css|webm|mp4|wav|brush)\b", v):
                continue   # идентификатор или путь
            found[v].add(m.group(1))

    entries = {v: "" for v in sorted(found)}
    ctx = {v: sorted(found[v]) for v in sorted(found)}
    out = {"chunk": "09", "_comment": "Заполни значения (ru) для каждого английского ключа. Пустая строка = не переведено. Инструкция: docs/chunks.md",
           "apply_to_keys": sorted(keys), "entries": entries, "ctx": ctx}
    Path(a.out).write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    single = sum(1 for v in entries if " " not in v.strip())
    rep = f"Не переведено: {len(entries)} строк (из них одиночных слов: {single}).\nФайл: {a.out}\n"
    Path("remaining_report.txt").write_text(rep, encoding="utf-8")
    print(rep)

if __name__ == "__main__":
    main()
