"""Turn the PNG drawings in the sandbox's art/ folder into DST game files. Needs Pillow 12 or newer.

  python tools/make_art.py                   write anim/<name>.zip and images/<name>.tex + .xml
  python tools/make_art.py --preview a.png   also save a picture read back from the files just written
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


def build_bin(name, size, atlas, hand):
    (w, h), (aw, ah), (hx, hy) = size, atlas, hand
    x0, y0, x1, y1 = -hx, -hy, w - hx, h - hy
    u1, v0 = w / aw, 1 - h / ah
    a, b, c, d = (x0, y0, 0, 1), (x1, y0, u1, 1), (x0, y1, 0, v0), (x1, y1, u1, v0)
    verts = [(x, y, 0, u, v, 0) for x, y, u, v in (a, b, c, b, d, c)]
    return (b"BILD" + struct.pack("<III", 6, 1, 1) + packed(name) + struct.pack("<I", 1) + packed("atlas-0.tex")
            + struct.pack("<II", strhash(name), 1)
            + struct.pack("<IIffffII", 0, FRAMES, (x0 + x1) / 2, (y0 + y1) / 2, w, h, 0, len(verts))
            + struct.pack("<I", len(verts)) + b"".join(struct.pack("<6f", *v) for v in verts) + names(name))


def anim_bin(name, size):
    """One still picture called "idle": the weapon lying on the ground."""
    a = math.radians(70)
    c, s = math.cos(a), math.sin(a)
    reach = max(size) * 2.0
    return (b"ANIM" + struct.pack("<IIIII", 4, 1, 1, 0, 1) + packed("idle") + struct.pack("<BIfI", 255, strhash(name), 30, 1)
            + struct.pack("<ffffII", 0, 0, reach, reach, 0, 1)
            + struct.pack("<III7f", strhash(name), 0, strhash("layer"), c, s, -s, c, 0, -20, -5)
            + names(name, "idle", "layer"))


def icon(image, cut, squeeze):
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
    image = image.rotate(-45, expand=True, resample=Image.BICUBIC)
    image = image.crop(image.getbbox())
    image.thumbnail((62, 62), Image.LANCZOS)
    out = Image.new("RGBA", (64, 64))
    out.paste(image, ((64 - image.width) // 2, (64 - image.height) // 2))
    return out


def make(name, spec, mod):
    image = Image.open(BOX / "art" / spec["image"]).convert("RGBA")
    atlas = Image.new("RGBA", tuple(2 ** math.ceil(math.log2(n)) for n in image.size))
    atlas.paste(image, (0, 0))
    (mod / "anim").mkdir(exist_ok=True)
    (mod / "images").mkdir(exist_ok=True)
    with zipfile.ZipFile(mod / f"anim/{name}.zip", "w", zipfile.ZIP_DEFLATED) as z:
        for file, data in (("anim.bin", anim_bin(name, image.size)), ("atlas-0.tex", tex(atlas)),
                           ("build.bin", build_bin(name, image.size, atlas.size, spec["hand"]))):
            z.writestr(zipfile.ZipInfo(file, (2026, 1, 1, 0, 0, 0)), data, zipfile.ZIP_DEFLATED)
    (mod / f"images/{name}.tex").write_bytes(tex(icon(image, spec.get("icon_cut"), spec.get("icon_squeeze"))))
    (mod / f"images/{name}.xml").write_text(
        f'<Atlas><Texture filename="{name}.tex" /><Elements><Element name="{name}.tex" u1="0.0078125" u2="0.9921875" '
        f'v1="0.0078125" v2="0.9921875" /></Elements></Atlas>\n', encoding="ascii", newline="\n")
    print(f"wrote {name}: drawing {image.width}x{image.height}, held at {spec['hand']}")


def read_tex(data):
    levels = struct.unpack_from("<I", data, 4)[0] >> 13 & 31
    w, h, _, size = struct.unpack_from("<HHHI", data, 8)
    start = 8 + 10 * levels
    raw = Image.frombytes("RGBA", (w, h), data[start:start + size], "bcn", 3)
    return Image.frombytes("RGBa", raw.size, raw.tobytes()).convert("RGBA").transpose(Image.FLIP_TOP_BOTTOM)


def preview(art, mod, path):
    sheet = Image.new("RGBA", (420 * len(art), 530), (96, 120, 78, 255))
    for i, name in enumerate(art):
        with zipfile.ZipFile(mod / f"anim/{name}.zip") as z:
            sheet.alpha_composite(read_tex(z.read("atlas-0.tex")), (420 * i + 10, 10))
        small = read_tex((mod / f"images/{name}.tex").read_bytes())
        sheet.alpha_composite(small, (420 * i + 290, 20))
        sheet.alpha_composite(small.resize((128, 128)), (420 * i + 280, 110))
    sheet.save(path)


if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("--preview")
    args = args.parse_args()
    art, mod = json.loads((BOX / "art/art.json").read_text(encoding="utf-8")), BOX / "survive_together"
    for name, spec in art.items():
        make(name, spec, mod)
    if args.preview:
        preview(art, mod, args.preview)
