#!/usr/bin/env python3
"""
translate_catalog.py - переводит поля Name и Description в каталоге навыков
Battle Valkyries (tenka_goken_skill_catalog.nut и похожие *_skill_catalog.nut).

Меняются ТОЛЬКО значения Name = "..." и Description = "...".
Все ID, Icon, RuntimeScript, Spec и числа проверяются, при расхождении файл не пишется.

Использование:
  python translate_catalog.py
  python translate_catalog.py tenka_goken_skill_catalog.nut -o tenka_goken_skill_catalog.ru.nut
  python translate_catalog.py --dict ru_dict.json
  python translate_catalog.py --keep-missing     # непереведённые фразы оставить на английском
"""
import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path

NAME_RE = re.compile(r'(Name = ")([^"]*)(")')
DESC_RE = re.compile(r'(Description = ")([^"]*)(")')
NUM_RE = re.compile(r'\d+(?:\.\d+)?')
# Граница предложения: точка, затем пробел. "1.60x" не режется, т.к. после точки нет пробела.
SENT_SPLIT = re.compile(r'(?<=\.)\s+')


def load_dict(path):
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    patterns = [(re.compile(p["pattern"]), p["replace"]) for p in data.get("patterns", [])]
    return data.get("names", {}), data.get("sentences", {}), patterns


def translate_sentence(sent, sentences, patterns):
    if sent in sentences:
        return sentences[sent]
    for rx, rep in patterns:
        m = rx.fullmatch(sent)
        if m:
            return m.expand(rep)
    return None


def translate_description(text, sentences, patterns, missing):
    out = []
    for sent in SENT_SPLIT.split(text.strip()):
        tr = translate_sentence(sent, sentences, patterns)
        if tr is None:
            missing.append(sent)
            tr = sent
        out.append(tr)
    return " ".join(out)


def strip_texts(text):
    """Убирает значения Name/Description: остаток должен совпасть у исходника и результата."""
    text = NAME_RE.sub(r'\1\3', text)
    return DESC_RE.sub(r'\1\3', text)


def main():
    ap = argparse.ArgumentParser(description="Перевод Name/Description в каталоге навыков.")
    ap.add_argument("input", nargs="?", default="tenka_goken_skill_catalog.nut")
    ap.add_argument("-o", "--output", default=None,
                    help="Файл результата (по умолчанию <имя>.ru.nut рядом с исходником)")
    ap.add_argument("--dict", default="ru_dict.json", help="Файл словаря")
    ap.add_argument("--keep-missing", action="store_true",
                    help="Не прерываться, если фраза не найдена в словаре (оставить английский)")
    args = ap.parse_args()

    src_path = Path(args.input)
    out_path = Path(args.output) if args.output else src_path.with_suffix("").with_suffix(".ru.nut")

    # newline="" сохраняет исходные переводы строк как есть
    with open(src_path, encoding="utf-8", newline="") as f:
        src = f.read()
    names, sentences, patterns = load_dict(args.dict)

    missing_names, missing_sents, hard_errors = [], [], []
    stats = {"names": 0, "descriptions": 0}

    def repl_name(m):
        en = m.group(2)
        ru = names.get(en)
        if ru is None:
            missing_names.append(en)
            return m.group(0)
        stats["names"] += 1
        return m.group(1) + ru + m.group(3)

    def repl_desc(m):
        stats["descriptions"] += 1
        ru = translate_description(m.group(2), sentences, patterns, missing_sents)
        return m.group(1) + ru + m.group(3)

    out = NAME_RE.sub(repl_name, src)
    out = DESC_RE.sub(repl_desc, out)

    # ---- Проверки ----
    if src.count("::BattleValkyries") != out.count("::BattleValkyries"):
        hard_errors.append("Изменилось число записей каталога")

    if strip_texts(src) != strip_texts(out):
        hard_errors.append("Изменилось что-то кроме значений Name/Description (ID, Icon, Spec и т.д.)")

    src_pairs = list(zip(NAME_RE.findall(src), DESC_RE.findall(src)))
    out_pairs = list(zip(NAME_RE.findall(out), DESC_RE.findall(out)))
    if len(NAME_RE.findall(src)) != len(NAME_RE.findall(out)):
        hard_errors.append("Не совпадает число полей Name")
    for i, (s_name, o_name) in enumerate(zip(NAME_RE.findall(src), NAME_RE.findall(out)), 1):
        if Counter(NUM_RE.findall(s_name[1])) != Counter(NUM_RE.findall(o_name[1])):
            hard_errors.append(f"Имя #{i}: расходятся числа")
        if '"' in o_name[1]:
            hard_errors.append(f"Имя #{i}: в переводе есть кавычка \", сломает синтаксис")
    for i, (s_desc, o_desc) in enumerate(zip(DESC_RE.findall(src), DESC_RE.findall(out)), 1):
        if Counter(NUM_RE.findall(s_desc[1])) != Counter(NUM_RE.findall(o_desc[1])):
            hard_errors.append(f"Описание #{i}: расходятся числа (AP, усталость, множители, проценты)")
        if '"' in o_desc[1]:
            hard_errors.append(f"Описание #{i}: в переводе есть кавычка \", сломает синтаксис")

    unique_missing_names = sorted(set(missing_names))
    unique_missing_sents = sorted(set(missing_sents))
    if unique_missing_names and not args.keep_missing:
        hard_errors.append("Нет перевода для имён: " + "; ".join(unique_missing_names))
    if unique_missing_sents and not args.keep_missing:
        hard_errors.append("Нет перевода для фраз (добавь в ru_dict.json):\n  - "
                           + "\n  - ".join(unique_missing_sents))

    if hard_errors:
        print("ОШИБКИ, файл НЕ записан:")
        for e in hard_errors:
            print(" *", e)
        sys.exit(1)

    with open(out_path, "w", encoding="utf-8", newline="") as f:
        f.write(out)

    print(f"Готово: {out_path}")
    print(f"  Записей: {len(src_pairs)}")
    print(f"  Имён переведено: {stats['names']}")
    print(f"  Описаний переведено: {stats['descriptions']}")
    if args.keep_missing and (unique_missing_names or unique_missing_sents):
        print("  ВНИМАНИЕ: оставлено на английском:")
        for x in unique_missing_names + unique_missing_sents:
            print("   -", x)


if __name__ == "__main__":
    main()
