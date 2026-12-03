#!/usr/bin/env python3
r"""Pack mods/demon-night/src into an installable zip (mod_bv_demon_night_<version>.zip).
Usage:  py tools\pack_demon_night.py [--out <dir>] [--game "<path to Battle Brothers>"]
With --game the zip is copied into <game>\\data."""
import argparse, os, re, shutil, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "mods", "demon-night", "src")


def version():
    text = open(os.path.join(SRC, "scripts", "!mods_preload", "bv-demon-night.nut"), encoding="utf-8").read()
    m = re.search(r'Version\s*=\s*"([^"]+)"', text)
    return m.group(1) if m else "0.0.0"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(ROOT, "build"))
    ap.add_argument("--game", default=None)
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    name = "mod_bv_demon_night_%s.zip" % version()
    path = os.path.join(a.out, name)
    count = 0
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        for base, _dirs, files in os.walk(SRC):
            for f in files:
                if f == ".gitkeep":
                    continue
                full = os.path.join(base, f)
                z.write(full, os.path.relpath(full, SRC).replace(os.sep, "/"))
                count += 1
    print("packed %d files -> %s" % (count, path))
    if a.game:
        data = os.path.join(a.game, "data")
        if not os.path.isdir(data):
            sys.exit("no data folder: " + data)
        shutil.copy2(path, os.path.join(data, name))
        print("copied to", data)


if __name__ == "__main__":
    main()
