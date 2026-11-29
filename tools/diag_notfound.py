# tools\diag_notfound.py  (запуск: py tools\diag_notfound.py)
import glob, os, re, difflib
MOD = r"D:\battle-valkyries"
lines = open(r"build\ru_report.txt", encoding="utf-8").read().splitlines()
s = next(i for i, l in enumerate(lines) if l.startswith("=== НЕ НАЙДЕНЫ"))
nf = [l.strip() for l in lines[s+1:] if l.strip() and not l.startswith("===")]
pool = set()
for ext in ("*.nut", "*.js"):
    for p in glob.glob(os.path.join(MOD, "**", ext), recursive=True):
        try:
            t = open(p, encoding="utf-8", errors="ignore").read()
        except OSError:
            continue
        pool.update(m for m in re.findall(r'"((?:[^"\\\n]|\\.){6,})"', t))
with open("diag_notfound.txt", "w", encoding="utf-8") as out:
    for en in nf:
        best = difflib.get_close_matches(en, pool, n=1, cutoff=0.7)
        out.write(f"{en}\n   -> {best[0] if best else '(в моде не найдено)'}\n")
print("готово: diag_notfound.txt, строк:", len(nf))