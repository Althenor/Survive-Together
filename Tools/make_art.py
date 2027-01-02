"""Turn the PNG drawings in the sandbox's art/ folder into DST game files. Needs Pillow 12 or newer.

  python Tools/make_art.py                   write anim/<name>.zip, images/<name>.tex + .xml, and the mod's own picture
  python Tools/make_art.py --preview a.png   also save a picture read back from the files just written
"""
import argparse, io, json, math, struct, zipfile
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BOX = sorted((ROOT / "Workspace/Testing").glob("v*/P*"))[-1]
FRAMES = 10  # DST asks for hand frames 0 to 8, one per viewing angle; one drawing serves them all


def strhash(text):
    h = 0
    for c in text.lower():
        h = (ord(c) + (h << 6) + (h << 16) - h) & 0xFFFFFFFF
    return h


def packed(text):
    return struct.pack("<I", len(text)) + text.encode("ascii")


def names(*texts):
    return struct.pack("<I", len(texts)) + b"".join(struct.pack("<I", strhash(t)) + packed(t) for t in texts)


def tex(image):
    """KTEX: DXT5 with mipmaps, stored bottom row first and with alpha already multiplied in."""
    image = image.convert("RGBa").transpose(Image.FLIP_TOP_BOTTOM)
    w, h = image.size
    heads, blocks = b"", b""
    levels = int(math.log2(max(w, h))) + 1
    for i in range(levels):
        mw, mh = max(1, w >> i), max(1, h >> i)
        mip = image.resize((mw, mh), Image.BOX) if i else image
        bw, bh = (mw + 3) // 4, (mh + 3) // 4
        full = Image.new("RGBa", (bw * 4, bh * 4))
        full.paste(mip, (0, 0))
        # Same bytes, relabelled: the DDS writer only takes plain RGBA
        dds = io.BytesIO()
        Image.frombytes("RGBA", full.size, full.tobytes()).save(dds, "DDS", pixel_format="DXT5")
        data = dds.getvalue()[128:]
        assert len(data) == bw * bh * 16, "unexpected DXT5 size"
        heads += struct.pack("<HHHI", mw, mh, bw * 16, len(data))
        blocks += data
    header = 0 | 2 << 4 | 1 << 9 | levels << 13 | 3 << 18 | 0xFFF << 20
    return b"KTEX" + struct.pack("<I", header) + heads + blocks


def views(spec):
    """[(picture, joint, first frame, number of frames)]. Armour has one picture per side, some of them leaning a little."""
    if "hand" in spec:
        return [(Image.open(BOX / "art" / spec["image"]).convert("RGBA"), spec["hand"], 0, spec.get("frames", FRAMES))] + [
            (Image.open(BOX / "art" / v["image"]).convert("RGBA"), v["hand"], v["frame"], 1) for v in spec.get("more", [])]
    out = []
    for view in spec["views"]:
        image, (jx, jy) = Image.open(BOX / "art" / view["image"]).convert("RGBA"), spec["joint"]
        for frame, lean in view["frames"].items():
            reach = int(max(math.hypot(x - jx, y - jy) for x in (0, image.width) for y in (0, image.height))) + 2
            sheet = Image.new("RGBA", (reach * 2, reach * 2))
            sheet.paste(image, (reach - jx, reach - jy))
            sheet = sheet.rotate(lean, resample=Image.BICUBIC) if lean else sheet
            box = sheet.getbbox()
            out.append((sheet.crop(box), (reach - box[0], reach - box[1]), int(frame), 1))
    return sorted(out, key=lambda v: v[2])


def pack(pictures):
    """Put all pictures on one sheet, in rows. Returns the sheet and where each picture is."""
    width = 2 ** math.ceil(math.log2(max(p.width for p in pictures) + 4))
    while True:
        x = y = row = 0
        spots = []
        for p in pictures:
            if x + p.width + 4 > width:
                x, y, row = 0, y + row, 0
            spots.append((x + 2, y + 2))
            x, row = x + p.width + 4, max(row, p.height + 4)
        height = 2 ** math.ceil(math.log2(y + row))
        if height <= width * 2:
            break
        width *= 2
    sheet = Image.new("RGBA", (width, height))
    for p, spot in zip(pictures, spots):
        sheet.paste(p, spot)
    return sheet, spots


def build_bin(name, symbol, pictures, sheet, spots):
    frames, verts = b"", []
    for (image, (hx, hy), first, count), (sx, sy) in zip(pictures, spots):
        w, h = image.size
        x0, y0, x1, y1 = -hx, -hy, w - hx, h - hy
        u0, u1, v0, v1 = sx / sheet.width, (sx + w) / sheet.width, 1 - (sy + h) / sheet.height, 1 - sy / sheet.height
        a, b, c, d = (x0, y0, u0, v1), (x1, y0, u1, v1), (x0, y1, u0, v0), (x1, y1, u1, v0)
        frames += struct.pack("<IIffffII", first, count, (x0 + x1) / 2, (y0 + y1) / 2, w, h, len(verts), 6)
        verts += [(x, y, 0, u, v, 0) for x, y, u, v in (a, b, c, b, d, c)]
    return (b"BILD" + struct.pack("<III", 6, 1, len(pictures)) + packed(name) + struct.pack("<I", 1) + packed("atlas-0.tex")
            + struct.pack("<II", strhash(symbol), len(pictures)) + frames
            + struct.pack("<I", len(verts)) + b"".join(struct.pack("<6f", *v) for v in verts) + names(symbol))


def anim_bin(name, symbol, image, joint, flat):
    """One still picture called "idle": a weapon lies on its side on the ground, armour stands."""
    a = math.radians(70 if flat else 0)
    c, s = math.cos(a), math.sin(a)
    reach, lift = max(image.size) * 2.0, -20 if flat else joint[1] - image.height
    return (b"ANIM" + struct.pack("<IIIII", 4, 1, 1, 0, 1) + packed("idle") + struct.pack("<BIfI", 255, strhash(name), 30, 1)
            + struct.pack("<ffffII", 0, 0, reach, reach, 0, 1)
            + struct.pack("<III7f", strhash(symbol), 0, strhash("layer"), c, s, -s, c, 0, lift, -5)
            + names(*dict.fromkeys((name, symbol, "idle", "layer"))))


def building_bins(name, scale, parts, sheet, films={}):
    """Still pictures of things that stand on the ground, one animation each. parts: [(animation, image, foot, spot on the sheet)]
    films: { animation: (its pictures in order, frames a second) }, for things that move"""
    frames, verts, anims, boxes = b"", [], b"", {}
    moving = {p for pictures, _ in films.values() for p in pictures}
    for anim, image, (fx, fy), (sx, sy) in sorted(parts, key=lambda p: strhash(p[0])):  # DST looks symbols up by hash
        w, h = image.size
        x0, y0, x1, y1 = -fx * scale, -fy * scale, (w - fx) * scale, (h - fy) * scale
        u0, u1, v0, v1 = sx / sheet.width, (sx + w) / sheet.width, 1 - (sy + h) / sheet.height, 1 - sy / sheet.height
        a, b, c, d = (x0, y0, u0, v1), (x1, y0, u1, v1), (x0, y1, u0, v0), (x1, y1, u1, v0)
        box = struct.pack("<ffff", (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0)
        frames += struct.pack("<IIII", strhash(anim), 1, 0, 1) + box + struct.pack("<II", len(verts), 6)
        verts += [(x, y, 0, u, v, 0) for x, y, u, v in (a, b, c, b, d, c)]
        boxes[anim] = box
        if anim in moving: continue
        anims += (packed(anim) + struct.pack("<BIfI", 255, strhash(name), 30, 1) + box + struct.pack("<II", 0, 1)
                  + struct.pack("<III7f", strhash(anim), 0, strhash("layer"), 1, 0, 0, 1, 0, 0, -5))
    for anim, (pictures, rate) in films.items():
        anims += packed(anim) + struct.pack("<BIfI", 255, strhash(name), rate, len(pictures))
        for p in pictures:
            anims += boxes[p] + struct.pack("<II", 0, 1) + struct.pack("<III7f", strhash(p), 0, strhash("layer"), 1, 0, 0, 1, 0, 0, -5)
    symbols, count = [p[0] for p in parts], len(parts) - len(moving) + len(films)
    build = (b"BILD" + struct.pack("<III", 6, len(parts), len(parts)) + packed(name) + struct.pack("<I", 1) + packed("atlas-0.tex")
             + frames + struct.pack("<I", len(verts)) + b"".join(struct.pack("<6f", *v) for v in verts) + names(*symbols))
    return b"ANIM" + struct.pack("<IIIII", 4, len(parts), len(parts), 0, count) + anims + names(name, "layer", *symbols, *films), build


def write_anim(mod, name, anim, sheet, build):
    (mod / "anim").mkdir(exist_ok=True)
    with zipfile.ZipFile(mod / f"anim/{name}.zip", "w", zipfile.ZIP_DEFLATED) as z:
        for file, data in (("anim.bin", anim), ("atlas-0.tex", tex(sheet)), ("build.bin", build)):
            z.writestr(zipfile.ZipInfo(file, (2026, 1, 1, 0, 0, 0)), data, zipfile.ZIP_DEFLATED)


def make_building(name, spec, mod):
    parts, films = [], {}
    for anim, part in spec["anims"].items():
        strip, count = Image.open(BOX / "art" / part["image"]).convert("RGBA"), part.get("views", part.get("frames", 1))
        if "frames" in part: films[anim] = [f"{anim}_{i}" for i in range(count)], part["fps"]
        width = strip.width // count
        for view in range(count):
            image = strip.crop((view * width, 0, (view + 1) * width, strip.height))
            box = image.getbbox()
            parts.append((f"{anim}_{view}" if count > 1 else anim, image.crop(box), (part["foot"][0] - box[0], part["foot"][1] - box[1])))
    sheet, spots = pack([p[1] for p in parts])
    anim, build = building_bins(name, spec["scale"], [(*p, spot) for p, spot in zip(parts, spots)], sheet, films)
    write_anim(mod, name, anim, sheet, build)
    print(f"wrote {name}: {len(parts)} pictures on a {sheet.width}x{sheet.height} sheet")


def icon(image, cut=None, squeeze=None, turn=-45):
    if squeeze:
        y0, y1, height = squeeze
        middle = image.crop((0, y0, image.width, y1)).resize((image.width, height), Image.LANCZOS)
        whole = Image.new("RGBA", (image.width, image.height - (y1 - y0) + height))
        whole.paste(image.crop((0, 0, image.width, y0)), (0, 0))
        whole.paste(middle, (0, y0))
        whole.paste(image.crop((0, y1, image.width, image.height)), (0, y0 + height))
        image = whole
    if cut:
        top, bottom = image.crop((0, 0, image.width, cut[0])), image.crop((0, cut[1], image.width, image.height))
        image = Image.new("RGBA", (image.width, top.height + bottom.height))
        image.paste(top, (0, 0))
        image.paste(bottom, (0, top.height))
    image = image.rotate(turn, expand=True, resample=Image.BICUBIC)
    image = image.crop(image.getbbox())
    image.thumbnail((62, 62), Image.LANCZOS)
    out = Image.new("RGBA", (64, 64))
    out.paste(image, ((64 - image.width) // 2, (64 - image.height) // 2))
    return out


def write_icon(mod, name, small):
    (mod / "images").mkdir(exist_ok=True)
    (mod / f"images/{name}.tex").write_bytes(tex(small))
    (mod / f"images/{name}.xml").write_text(
        f'<Atlas><Texture filename="{name}.tex" /><Elements><Element name="{name}.tex" u1="0.0078125" u2="0.9921875" '
        f'v1="0.0078125" v2="0.9921875" /></Elements></Atlas>\n', encoding="ascii", newline="\n")


def make(name, spec, mod):
    if "anims" in spec:
        return make_building(name, spec, mod)
    if set(spec) == {"icon"}:  # only a picture on a card
        write_icon(mod, name, icon(Image.open(BOX / "art" / spec["icon"]).convert("RGBA"), turn=0))
        return print(f"wrote {name}: an icon")
    pictures, symbol, weapon = views(spec), spec.get("symbol", name), "hand" in spec
    sheet, spots = pack([p[0] for p in pictures])
    write_anim(mod, name, anim_bin(name, symbol, *pictures[0][:2], weapon), sheet, build_bin(name, symbol, pictures, sheet, spots))
    if "no_icon" in spec: return print(f"wrote {name}: no icon")
    small = icon(pictures[0][0], spec.get("icon_cut"), spec.get("icon_squeeze")) if weapon \
        else icon(Image.open(BOX / "art" / spec["icon"]).convert("RGBA"), turn=0)
    write_icon(mod, name, small)
    print(f"wrote {name}: {len(pictures)} picture{'s' if len(pictures) > 1 else ''} on a {sheet.width}x{sheet.height} sheet")


def write_mod_icon(mod):
    """modinfo.lua names this one; DST shows it in the list of mods."""
    image = Image.open(BOX / "art/mod_icon.png").convert("RGBA")
    (mod / "modicon.tex").write_bytes(tex(image))
    edge = 0.5 / image.width
    (mod / "modicon.xml").write_text(
        f'<Atlas><Texture filename="modicon.tex" /><Elements><Element name="modicon.tex" u1="{edge}" u2="{1 - edge}" '
        f'v1="{edge}" v2="{1 - edge}" /></Elements></Atlas>\n', encoding="ascii", newline="\n")
    print("wrote the mod's picture")


def read_tex(data):
    levels = struct.unpack_from("<I", data, 4)[0] >> 13 & 31
    w, h, _, size = struct.unpack_from("<HHHI", data, 8)
    start = 8 + 10 * levels
    raw = Image.frombytes("RGBA", (w, h), data[start:start + size], "bcn", 3)
    return Image.frombytes("RGBa", raw.size, raw.tobytes()).convert("RGBA").transpose(Image.FLIP_TOP_BOTTOM)


def one_view(spec):
    """Walls and towers are drawn from every direction, side by side. Saves one of them for the review pages."""
    for look in spec.get("anims", {}).values():
        if "views" in look:
            sheet = Image.open(BOX / "art" / look["image"]).convert("RGBA")
            w = sheet.width // look["views"]
            one = sheet.crop((w, 0, 2 * w, sheet.height))
            (BOX / "art/preview").mkdir(exist_ok=True)
            one.crop(one.getbbox()).save(BOX / "art/preview" / look["image"])


def preview(art, mod, path):
    rows = []
    for name in art:
        if not (mod / f"anim/{name}.zip").exists():
            rows.append((Image.new("RGBA", (64, 64)), read_tex((mod / f"images/{name}.tex").read_bytes())))
            continue
        with zipfile.ZipFile(mod / f"anim/{name}.zip") as z:
            small = mod / f"images/{name}.tex"
            rows.append((read_tex(z.read("atlas-0.tex")), read_tex(small.read_bytes()) if small.exists() else Image.new("RGBA", (64, 64))))
    out = Image.new("RGBA", (max(r[0].width for r in rows) + 160, sum(r[0].height + 10 for r in rows)), (96, 120, 78, 255))
    y = 0
    for sheet, small in rows:
        out.alpha_composite(sheet, (0, y))
        out.alpha_composite(small.resize((128, 128)), (out.width - 140, y + 10))
        y += sheet.height + 10
    out.save(path)


if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("--preview")
    args = args.parse_args()
    art, mod = json.loads((BOX / "art/art.json").read_text(encoding="utf-8")), BOX / "survive_together"
    for name, spec in art.items():
        make(name, spec, mod)
        one_view(spec)
    write_mod_icon(mod)
    if args.preview:
        preview(art, mod, args.preview)
