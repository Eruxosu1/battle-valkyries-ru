#!/usr/bin/env python3
"""Pack the skill effect sprites into one brush (entity_dn_effects) with bbrusher.

Input: a folder with fx_<id>.png files (256x256 RGBA, transparent background), e.g. mods\\demon-night\\src\\effects.
Output: <mod src>\\brushes\\entity_dn_effects.brush and <mod src>\\gfx\\entity_dn_effects.png

Run from the repo root:
  py tools\\pack_effect_brush.py --src mods\\demon-night\\src\\effects --mod-src mods\\demon-night\\src
Options: --bbrusher PATH (default D:\\bbkit\\bbros\\bin\\bbrusher.exe)
NOT YET RUN in the game: the brush and the in-game effect are untested.
"""
import argparse, glob, os, shutil, subprocess, sys, tempfile
from PIL import Image

DEFAULT_EXE = r"D:\bbkit\bbros\bin\bbrusher.exe"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    ap.add_argument("--mod-src", required=True)
    ap.add_argument("--bbrusher", default=DEFAULT_EXE)
    ap.add_argument("--scale", type=float, default=1.0, help="resize every effect before packing (0.5 = half size, 128 px)")
    a = ap.parse_args()

    files = sorted(glob.glob(os.path.join(a.src, "fx_*.png")))
    if not files:
        sys.exit("no fx_*.png files in %s" % a.src)
    tmp = tempfile.mkdtemp(prefix="dn_effects_")
    sprites = []
    for p in files:
        name = os.path.basename(p)[:-4]
        im = Image.open(p).convert("RGBA")
        if im.width != im.height:
            sys.exit("%s is %s: effects must be square" % (p, im.size))
        w = h = max(1, round(im.width * a.scale))
        if (w, h) != im.size:
            im = im.resize((w, h), Image.LANCZOS)
        im.save(os.path.join(tmp, name + ".png"))
        sprites.append((name, w, h))
    lines = ['<brush name="gfx/entity_dn_effects.png" version="17">']
    for name, w, h in sprites:
        lines.append('  <sprite id="%s" offsetY="0" ic="FFFFFFFF" width="%d" height="%d" img="%s.png" />' % (name, w, h, name))
    lines.append("</brush>")
    with open(os.path.join(tmp, "metadata.xml"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    brush_dir = os.path.join(a.mod_src, "brushes")
    os.makedirs(brush_dir, exist_ok=True)
    brush = os.path.join(brush_dir, "entity_dn_effects.brush")
    cmd = [a.bbrusher, "pack", brush, tmp]
    print("> " + " ".join(cmd))
    code = subprocess.call(cmd)
    if code != 0 or not os.path.isfile(brush):
        sys.exit("bbrusher pack failed (exit %s)" % code)
    print("packed %d effects -> %s" % (len(sprites), brush))
    shutil.rmtree(tmp, ignore_errors=True)

if __name__ == "__main__":
    main()
