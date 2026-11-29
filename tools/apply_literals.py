#!/usr/bin/env python3
"""
apply_literals.py - второй шаг сборки.

apply_dict.py меняет только значения полей (Name = "...", Description = "..." и т.д.).
Переведённые строки, которые лежат в коде вне полей (интерфейс ui/*.js, сообщения,
таблицы config/, hooks/), остаются английскими. Этот скрипт подставляет перевод
в такие места, но только в безопасных случаях.

Режимы:
  1) Подстановка (по умолчанию), вызывается из build_mod.py:
       py tools\\apply_literals.py --root build
  2) Поиск ещё не переведённых строк в интерфейсе и коде (для локализаторов):
       py tools\\apply_literals.py --root D:\\battle-valkyries --extract dict\\chunks\\chunk_10.json

Что НЕ меняется (попадает в отчёт «пропущено»):
  - строка в сравнении (== != case), ключ таблицы, индекс [ "..." ];
  - строка в логе (logInfo, console.log, print и т.п.);
  - строки из dict\\keep_english.json и dict\\literals_skip.json;
  - одиночные слова (могут быть идентификаторами), если нет --include-short;
  - файлы test_panel и pack_api_validation (служебные);
  - перевод, у которого не совпали числа, %d/%s, теги или кавычки.
Отчёт: ru_literals_report.txt рядом с папкой build (в zip мода он не попадает).
"""
import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
SCAN_DIRS = ["scripts", "battle-valkyries", "ui"]
SCAN_EXT = {".nut", ".js", ".html", ".htm", ".json"}
SKIP_FILES = {"ru_dict.json"}
DEFAULT_EXCLUDE = ["*test_panel*", "*pack_api_validation*"]
NUM_RE = re.compile(r"\d+(?:\.\d+)?")
PH_RE = re.compile(r"%[sdif%]")
TAGS = ["[p]", "[/p]", "[", "]", "{", "}", "\\n"]
CYR = re.compile(r"[А-Яа-яЁё]")
LOG_RE = re.compile(r"(logInfo|logError|logWarning|logDebug|\.log\s*\(|console\.(log|error|warn|info|debug)|\bprint\s*\(|printLn)")
CMP_BEFORE = re.compile(r"(===|!==|==|!=)\s*$|\bcase\s*$")
CMP_AFTER = re.compile(r"\s*(===|!==|==|!=)")
LOOKUP_BEFORE = re.compile(r"\.(get|set|has|add|remove|getAsInt|increment|getSkillByID|hasSkill|getID)\s*\(\s*$")
TAG_TEXT = re.compile(r">([^<>]{3,}?)<")


def iter_strings(text, js):
    """Даёт (начало, конец, кавычка) строковых литералов вне комментариев."""
    i, n, prev = 0, len(text), ""
    while i < n:
        c = text[i]
        nx = text[i + 1] if i + 1 < n else ""
        if c == "/" and nx == "/":
            j = text.find("\n", i)
            i = n if j < 0 else j
        elif c == "/" and nx == "*":
            j = text.find("*/", i + 2)
            i = n if j < 0 else j + 2
        elif c == "#" and not js:
            j = text.find("\n", i)
            i = n if j < 0 else j
        elif c == "@" and not js and nx == '"':
            j = i + 2
            while j < n:
                if text[j] == '"':
                    if j + 1 < n and text[j + 1] == '"':
                        j += 2
                        continue
                    break
                j += 1
            i = j + 1
            prev = '"'
        elif c == "`" and js:
            j = i + 1
            while j < n and text[j] != "`":
                j += 2 if text[j] == "\\" else 1
            i = j + 1
            prev = "`"
        elif c in "\"'":
            j = i + 1
            while j < n and text[j] != c and text[j] != "\n":
                j += 2 if text[j] == "\\" else 1
            if j < n and text[j] == c:
                if c == '"' or js:
                    yield i, j, c
                i = j + 1
                prev = c
            else:
                i += 1
        elif c == "/" and js and (prev == "" or prev in "(,=:[!&|?{};"):
            j, incls = i + 1, False
            while j < n and text[j] != "\n":
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == "[":
                    incls = True
                elif text[j] == "]":
                    incls = False
                elif text[j] == "/" and not incls:
                    break
                j += 1
            i = j + 1
            prev = "/"
        else:
            if not c.isspace():
                prev = c
            i += 1


def context_skip(text, s, e):
    """Причина, по которой литерал трогать нельзя, или None."""
    ls = text.rfind("\n", 0, s) + 1
    le = text.find("\n", e)
    le = len(text) if le < 0 else le
    before, after, line = text[ls:s], text[e + 1:le], text[ls:le]
    if LOG_RE.search(line):
        return "лог"
    if CMP_BEFORE.search(before) or CMP_AFTER.match(after):
        return "сравнение"
    if re.match(r"\s*(<-|:)", after) and re.search(r"(^|[{,\[])\s*$", before):
        return "ключ таблицы"
    if before.rstrip().endswith("[") and after.lstrip().startswith("]"):
        return "индекс"
    if LOOKUP_BEFORE.search(before):
        return "поиск по ключу"
    return None


def valid_translation(en, ru, quote):
    if Counter(NUM_RE.findall(en)) != Counter(NUM_RE.findall(ru)):
        return "числа"
    if Counter(PH_RE.findall(en)) != Counter(PH_RE.findall(ru)):
        return "%-метки"
    for t in TAGS:
        if en.count(t) != ru.count(t):
            return "теги"
    if quote in ru.replace("\\" + quote, "") or "\\" in ru.replace("\\n", ""):
        return "кавычки"
    return None


def load_entries(paths):
    entries, all_keys = {}, set()
    for p in paths:
        data = json.loads(Path(p).read_text(encoding="utf-8"))
        for en, ru in data.get("entries", {}).items():
            all_keys.add(en)
            if ru and ru != en and en not in entries:
                entries[en] = ru
    return entries, all_keys


def looks_translatable(s):
    """Для --extract: похоже ли на текст для игрока."""
    t = s.strip()
    if len(t) < 4 or CYR.search(t):
        return False
    t = re.sub(r"\[color=", "[color", t)           # фрагмент "[color=" перед подстановкой цвета - это текст подсказки
    if "\\" in t.replace("\\n", "") or re.search(r"[{}=<>]|://|\.(png|jpg|gif|css|js|nut|json|mp3|ogg|wav)\b|^[./#$@]", t):
        return False
    if re.fullmatch(r"[\w.\-:%]+", t) and " " not in t:      # идентификаторы, пути, события
        return False
    words = re.findall(r"[A-Za-z][A-Za-z']*", t)
    if len(words) < 2:
        return t.endswith((":", ".", "!", "?")) and len(words) == 1 and words[0][0].isupper()
    return sum(len(w) for w in words) >= 0.5 * len(t.replace(" ", ""))


def files_to_scan(root, excludes):
    for sub in SCAN_DIRS:
        base = root / sub
        if not base.exists():
            continue
        for p in sorted(base.rglob("*")):
            if not p.is_file() or p.suffix.lower() not in SCAN_EXT or p.name in SKIP_FILES:
                continue
            rel = p.relative_to(root).as_posix()
            if any(x.strip("*") in rel for x in excludes):
                continue
            yield p, rel


def main():
    ap = argparse.ArgumentParser(description="Подстановка переводов в строки вне полей / поиск непереведённых")
    ap.add_argument("--root", required=True, help="Папка с файлами мода (build или исходники)")
    ap.add_argument("--dict", action="append", help="Словарь (можно несколько). По умолчанию все из dict\\")
    ap.add_argument("--exclude", action="append", default=[], help="Часть пути файла, который не трогать")
    ap.add_argument("--include-short", action="store_true", help="Менять и одиночные слова (рискованно)")
    ap.add_argument("--extract", metavar="OUT.json", help="Не менять, а собрать непереведённые строки в новый кусок")
    ap.add_argument("--report", help="Куда писать отчёт")
    ap.add_argument("--scan-dirs", help="Папки через запятую или auto (все папки в --root). "
                                        "По умолчанию scripts,battle-valkyries,ui (для Battle Valkyries)")
    ap.add_argument("--skip-file", action="append",
                    help="Свой keep_english.json (можно несколько) вместо dict/keep_english.json и literals_skip.json")
    args = ap.parse_args()

    root = Path(args.root)
    global SCAN_DIRS
    if args.scan_dirs == "auto":
        SCAN_DIRS = [d.name for d in sorted(root.iterdir()) if d.is_dir()]
    elif args.scan_dirs:
        SCAN_DIRS = [d.strip() for d in args.scan_dirs.split(",") if d.strip()]
    dicts = args.dict or (sorted((HERE / "dict").glob("ru_dict_batch*.json"))
                          + sorted((HERE / "dict" / "chunks").glob("chunk_*.json")))
    entries, all_keys = load_entries(dicts)
    skip = set()
    skip_files = [Path(x) for x in args.skip_file] if args.skip_file else \
        [HERE / "dict" / n for n in ("keep_english.json", "literals_skip.json")]
    for p in skip_files:
        if p.exists():
            d = json.loads(p.read_text(encoding="utf-8"))
            skip |= set(d.get("entries", d if isinstance(d, list) else {}))
    for s in skip:
        entries.pop(s, None)
    excludes = DEFAULT_EXCLUDE + args.exclude
    report_path = Path(args.report) if args.report else root.resolve().parent / "ru_literals_report.txt"

    replaced = defaultdict(list)
    skipped = defaultdict(list)
    short_skipped, bad, found = [], [], set()
    extracted = {}
    extract_ctx = {}

    for path, rel in files_to_scan(root, excludes):
        try:
            with open(path, encoding="utf-8", newline="") as f:
                text = f.read()
        except UnicodeDecodeError:
            continue
        js = path.suffix.lower() != ".nut"
        out, last, changed = [], 0, False
        for s, e, q in iter_strings(text, js):
            inner = text[s + 1:e]
            line_no = text.count("\n", 0, s) + 1
            pieces = [(inner, 0, len(inner))]
            if "<" in inner and ">" in inner:
                pieces = [(m.group(1), m.start(1), m.end(1)) for m in TAG_TEXT.finditer(inner)]
            new_inner, pos = [], 0
            for piece, a, b in pieces:
                core = piece.strip()
                new_piece = None
                if not core or CYR.search(core):
                    continue
                reason = context_skip(text, s, e)
                if args.extract:
                    if core not in all_keys and core not in skip and looks_translatable(core) and not reason:
                        extracted.setdefault(core, "")
                        extract_ctx.setdefault(core, rel)
                    continue
                if core in entries:
                    found.add(core)
                    if reason:
                        skipped[reason].append(f"{rel}:{line_no}  {core[:80]}")
                    elif " " not in core and "[" not in core and not args.include_short and not core.endswith((":", ".", "!", "?")):
                        short_skipped.append(f"{rel}:{line_no}  {core}")
                    else:
                        ru = entries[core]
                        why = valid_translation(core, ru, q)
                        if why:
                            bad.append(f"{rel}:{line_no}  {why}: {core[:70]}")
                        else:
                            new_piece = piece.replace(core, ru, 1)
                            replaced[rel].append(f"{line_no}  {core[:60]} -> {ru[:60]}")
                if new_piece is not None:
                    new_inner.append((a, b, new_piece))
            if new_inner:
                res, p = inner, 0
                chunks = []
                for a, b, np_ in new_inner:
                    chunks.append(res[p:a]); chunks.append(np_); p = b
                chunks.append(res[p:])
                out.append(text[last:s + 1]); out.append("".join(chunks)); last = e
                changed = True
        if changed and not args.extract:
            out.append(text[last:])
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write("".join(out))

    if args.extract:
        data = {
            "chunk": Path(args.extract).stem.replace("chunk_", ""),
            "_comment": "Строки из интерфейса и кода (вне полей). Заполни ru. Инструкция: docs/chunks.md и docs/untranslated.md",
            "apply_to_keys": [],
            "entries": dict(sorted(extracted.items())),
            "ctx": {k: [v] for k, v in sorted(extract_ctx.items())},
        }
        Path(args.extract).write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"Найдено непереведённых строк: {len(extracted)}. Файл: {args.extract}")
        return

    total = sum(len(v) for v in replaced.values())
    lines = ["=== ИТОГ ===",
             f"Заменено строк вне полей: {total} в файлах: {len(replaced)}",
             f"Пропущено из-за контекста: {sum(len(v) for v in skipped.values())}",
             f"Пропущено одиночных слов: {len(short_skipped)}",
             f"Не прошли проверку перевода: {len(bad)}", ""]
    if bad:
        lines += ["=== ОШИБКИ ПЕРЕВОДА (не заменено) ==="] + bad + [""]
    for reason, items in skipped.items():
        lines += [f"=== ПРОПУЩЕНО: {reason} ({len(items)}) ==="] + items + [""]
    if short_skipped:
        lines += [f"=== ПРОПУЩЕНЫ ОДИНОЧНЫЕ СЛОВА ({len(short_skipped)}) ==="] + short_skipped + [""]
    lines += ["=== ЗАМЕНЕНО ==="]
    for rel, items in sorted(replaced.items()):
        lines.append(f"-- {rel} ({len(items)})")
        lines += ["   " + x for x in items]
    lines += ["", f"=== ПЕРЕВЕДЕНО, НО НЕ НАЙДЕНО КАК ЦЕЛАЯ СТРОКА В КОДЕ ({len(set(entries) - found)}) ===",
              "(часть таких строк уже подставлена полями, часть собирается кодом из кусков)"]
    report_path.write_text("\n".join(lines), encoding="utf-8")
    print(f"Строк вне полей заменено: {total}, пропущено по контексту: {sum(len(v) for v in skipped.values())}, "
          f"одиночных слов пропущено: {len(short_skipped)}, ошибок перевода: {len(bad)}")
    print(f"Отчёт: {report_path}")


if __name__ == "__main__":
    main()
