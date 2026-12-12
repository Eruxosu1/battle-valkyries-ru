#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""Demon Night: prepare the demon portrait sprites for the mod.

Reads the portrait folders (wild demons in a subfolder, clan demons in the root), recognises each file by its name,
shrinks the pictures (the originals are ~100 MB), removes a plain white background if the picture has none
transparent, and writes
  <out>\bust_dn_<key>.png        one PNG per sprite (feed these to the brush packer you use for entity_*.brush)
  <out>\manifest.json            what was packed and what is missing
  <nut>                          mods\demon-night\src\bv-demon-night\config\demon_sprites.nut (the list the mod reads)

File names that are understood
  wild   (subfolder "дикие демоны"): the family is found from the name (гротеск, лепестк, они, пасть, глаз/аберрант)
  clan I        : "Демон №07 - ....png"
  clan II       : "Пробуждение - Демон №07 ....png"
  clan III      : "Эволюция - Демон №07 ....png"

Usage:  py tools\pack_demon_sprites.py --src "портреты\обычные демоны"
Options: --out DIR (default build\demon_sprites)  --max-size N (default 256)  --keep-bg  --nut PATH  --dry-run
Needs Pillow:  py -m pip install pillow
"""
import argparse, json, os, re, sys, warnings
warnings.filterwarnings("ignore", category=DeprecationWarning)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_NUT = os.path.join(ROOT, "mods", "demon-night", "src", "bv-demon-night", "config", "demon_sprites.nut")
FAMILIES = ["carnivore", "oni", "grotesque", "ocular", "florid"]


def wild_family(name):
    n = name.lower()
    if "аберрант" in n or "многоглаз" in n or "глаз" in n:
        return "ocular"
    if "лепест" in n or "цвет" in n or "лиан" in n:
        return "florid"
    if "гротеск" in n:
        return "grotesque"
    if re.search(r"\bони\b", n) or "рог" in n:
        return "oni"
    if "пасть" in n or "пасти" in n or "зверя" in n:
        return "carnivore"
    return None


def classify(path, in_wild_dir):
    """Returns (key, stage) or None. key: 'wild.<family>' or 'clan.<NN>.<I|II|III>'."""
    name = os.path.splitext(os.path.basename(path))[0]
    name = re.sub(r"\.png$", "", name, flags=re.I)  # files saved as ...png.png
    if in_wild_dir:
        fam = wild_family(name)
        return ("wild." + fam) if fam else None
    m = re.search(r"№\s*(\d{1,2})", name)
    if not m:
        return None
    clan = "%02d" % int(m.group(1))
    low = name.lower()
    # "Эволюция" and the typo "Эвалюция" both mean stage III
    stage = "III" if low.startswith(("эво", "эва")) else ("II" if low.startswith("пробужд") else "I")
    return "clan.%s.%s" % (clan, stage)


def sprite_name(key):
    p = key.split(".")
    if p[0] == "wild":
        return "bust_dn_wild_" + p[1]
    return "bust_dn_clan%s_%s" % (p[1], p[2].lower())


def remove_white_bg(img, thresh=28):
    """Makes the plain white background transparent (flood fill from the corners). Returns (img, changed_pixels)."""
    from PIL import Image, ImageDraw
    rgba = img.convert("RGBA")
    if rgba.getchannel("A").getextrema()[0] < 250:
        return rgba, 0  # already has transparency
    marker = (255, 0, 255)
    rgb = rgba.convert("RGB")
    w, h = rgb.size
    for pt in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]:
        px = rgb.getpixel(pt)
        if min(px) >= 225:
            ImageDraw.floodfill(rgb, pt, marker, thresh=thresh)
    data = rgb.getdata()
    alpha = rgba.getchannel("A")
    a = list(alpha.getdata())
    changed = 0
    for i, px in enumerate(data):
        if px == marker:
            a[i] = 0
            changed += 1
    alpha.putdata(a)
    rgba.putalpha(alpha)
    return rgba, changed


def trim(img):
    box = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    return img.crop(box) if box else img


def bust_mask(img):
    """Keep the head and shoulders; drop the bottom 18% outside an ellipse, so the bust ends in a rounded edge."""
    from PIL import Image, ImageDraw
    img = img.convert("RGBA")
    w, h = img.size
    mask = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(mask)
    top = int(h * 0.82)
    d.rectangle([0, 0, w, top], fill=255)
    d.ellipse([0, top - int(h * 0.18), w, h + int(h * 0.18)], fill=255)
    # Soft edge: blur the cut so it has no hard line (the sharp cut looked uneven next to the Valkyries busts).
    from PIL import ImageFilter
    mask = mask.filter(ImageFilter.GaussianBlur(max(2, w // 40)))
    out = img.copy()
    alpha = out.getchannel("A")
    out.putalpha(Image.composite(alpha, Image.new("L", (w, h), 0), mask))
    return out

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    ap.add_argument("--out", default=os.path.join(ROOT, "build", "demon_sprites"))
    ap.add_argument("--max-size", type=int, default=256)
    ap.add_argument("--keep-bg", action="store_true")
    ap.add_argument("--bust-mask", action="store_true", help="cut the bottom of each bust by an ellipse, like the Valkyries busts, so the sprite sinks into the tile evenly")
    ap.add_argument("--mirror", action="store_true", help="flip every picture left-right, so a demon drawn facing right faces left (towards the company)")
    ap.add_argument("--nut", default=DEFAULT_NUT)
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--write-nut", action="store_true", help="also write the sprite manifest (normally tools/build_demon_brush.py does it after the brush exists)")
    a = ap.parse_args()
    try:
        from PIL import Image
    except ImportError:
        sys.exit("Pillow is missing: py -m pip install pillow")

    found, skipped = {}, []
    for base, _dirs, files in os.walk(a.src):
        in_wild = "дикие" in os.path.basename(base).lower()
        for f in sorted(files):
            if not f.lower().endswith(".png"):
                continue
            full = os.path.join(base, f)
            k = classify(full, in_wild)
            if k is None:
                skipped.append(full)
                continue
            if k in found:
                print("WARNING: two files for %s: %s and %s (the second is used)" % (k, found[k], f))
            found[k] = full

    os.makedirs(a.out, exist_ok=True)
    manifest = {}
    total_in = total_out = 0
    for k in sorted(found):
        src = found[k]
        name = sprite_name(k)
        total_in += os.path.getsize(src)
        if a.dry_run:
            print("%-22s <- %s" % (k, os.path.basename(src)))
            manifest[k] = name
            continue
        img = Image.open(src)
        img.load()
        changed = 0
        big = a.max_size * 2   # shrink first: the background removal is slow on huge pictures
        if max(img.size) > big:
            f = big / float(max(img.size))
            img = img.convert("RGB" if img.mode != "RGBA" else "RGBA").resize((round(img.width * f), round(img.height * f)), Image.LANCZOS)
        if a.keep_bg:
            img = img.convert("RGBA")
        else:
            img, changed = remove_white_bg(img)
        img = trim(img)
        if a.bust_mask:
            img = bust_mask(img)
        if a.mirror:
            img = img.transpose(Image.FLIP_LEFT_RIGHT)
        if max(img.size) > a.max_size:
            s = a.max_size / float(max(img.size))
            img = img.resize((max(1, round(img.width * s)), max(1, round(img.height * s))), Image.LANCZOS)
        dest = os.path.join(a.out, name + ".png")
        img.save(dest, optimize=True)
        total_out += os.path.getsize(dest)
        manifest[k] = name
        print("%-22s %4dx%-4d bg_removed=%-7d -> %s" % (k, img.width, img.height, changed, name + ".png"))

    # what is missing
    missing = []
    for fam in FAMILIES:
        if "wild." + fam not in manifest:
            missing.append("wild." + fam)
    for n in range(1, 16):
        for st in ("I", "II", "III"):
            k = "clan.%02d.%s" % (n, st)
            if k not in manifest:
                missing.append(k)

    report = {"packed": manifest, "missing": missing, "skipped_files": skipped}
    if not a.dry_run:
        with open(os.path.join(a.out, "manifest.json"), "w", encoding="utf-8") as fh:
            json.dump(report, fh, ensure_ascii=False, indent=1)
    if not a.dry_run and a.write_nut:
        os.makedirs(os.path.dirname(a.nut), exist_ok=True)
        with open(a.nut, "w", encoding="utf-8") as fh:
            fh.write("// Demon Night sprite manifest. GENERATED by tools/pack_demon_sprites.py - do not edit by hand.\n")
            fh.write("// Lists the portrait sprites that were really packed into the mod. A demon uses a sprite only if it is listed\n")
            fh.write("// here; anything missing falls back (stage III -> II -> I, clan -> its family wild sprite, then the zombie art).\n")
            fh.write("::BVDemonNight.SpriteManifest <- {\n\tSprites = {\n")
            items = sorted(manifest.items())
            for i, (k, v) in enumerate(items):
                fh.write('\t\t"%s" : "%s"%s\n' % (k, v, "," if i < len(items) - 1 else ""))
            fh.write("\t}\n};\n")
    print("\npacked %d sprites; originals %.1f MB -> %.1f MB" % (len(manifest), total_in / 1e6, total_out / 1e6))
    print("missing (%d): %s" % (len(missing), ", ".join(missing) if missing else "none"))
    if skipped:
        print("not recognised (%d): %s" % (len(skipped), "; ".join(os.path.basename(s) for s in skipped)))


if __name__ == "__main__":
    main()
