"""Read animations and pictures from the installed game and from our own packed files. For previews only: the art is Klei's, never save it in the repo."""
import io, glob, struct, sys, zipfile
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from find_game import find_dst

INDEX = {}


def get(name):
    """The zip of one of the game's animations or builds."""
    data = find_dst() / "data"
    if (data / "anim" / f"{name}.zip").exists():
        return zipfile.ZipFile(data / "anim" / f"{name}.zip")
    if not INDEX:
        for bundle in map(zipfile.ZipFile, glob.glob(str(data / "databundles/*.zip"))):
            INDEX.update({n.split("anim/")[-1][:-4]: (bundle, n) for n in bundle.namelist() if "anim/" in n and n.endswith(".zip")})
    bundle, member = INDEX[name]
    return zipfile.ZipFile(io.BytesIO(bundle.read(member)))


class Reader:
    def __init__(self, data, at): self.data, self.at = data, at
    def take(self, form):
        out = struct.unpack_from("<" + form, self.data, self.at)
        self.at += struct.calcsize("<" + form)
        return out if len(out) > 1 else out[0]
    def text(self):
        n = self.take("I")
        self.at += n
        return self.data[self.at - n:self.at].decode()
    def names(self): return {h: t.lower() for h, t in ((self.take("I"), self.text()) for _ in range(self.take("I")))}


def texture(zipped, name):
    data = zipped.read(name)
    head, = struct.unpack_from("<I", data, 4)
    form, mips = head >> 4 & 31, head >> 13 & 31
    w, h, _, size = struct.unpack_from("<HHHI", data, 8)
    raw = data[8 + 10 * mips:8 + 10 * mips + size]
    im = Image.frombytes("RGBA", (w, h), raw) if form == 4 else Image.frombytes("RGBA", (w, h), raw, "bcn", {0: 1, 1: 2, 2: 3}[form])
    return im.transpose(Image.FLIP_TOP_BOTTOM)


def build(zipped):
    """{symbol hash: frames}, corners, pictures"""
    r, symbols = Reader(zipped.read("build.bin"), 8), {}
    count = r.take("I")
    r.take("I"); r.text()
    sheets = [r.text() for _ in range(r.take("I"))]
    for _ in range(count):
        symbol, frames = r.take("II")
        symbols[symbol] = [r.take("II4fII") for _ in range(frames)]
    return symbols, [r.take("6f") for _ in range(r.take("I"))], [texture(zipped, s) for s in sheets]


def pieces(made, symbol, frame):
    """The cut-out pictures of one symbol, and where they belong."""
    symbols, corners, sheets = made
    for first, lasts, *_, start, count in (q for q in symbols.get(symbol, []) if q[0] <= frame < q[0] + q[1]):
        for i in range(start, start + count, 6):
            xs, ys, _, us, vs, sheet = zip(*corners[i:i + 6])
            im = sheets[int(sheet[0])]
            if max(xs) - min(xs) >= .5 and max(ys) - min(ys) >= .5:
                yield min(xs), min(ys), max(xs), max(ys), im.crop((round(min(us) * im.width), round((1 - max(vs)) * im.height), round(max(us) * im.width), round((1 - min(vs)) * im.height)))
        return


def elements(zipped, name, side, number):
    """What one animation frame is made of: [(symbol hash, symbol, layer, frame, matrix, depth)]. side: 8 front, 5 to the right, 2 back (as the game stores it)."""
    data, found = zipped.read("anim.bin"), []
    r = Reader(data, 24)
    for _ in range(struct.unpack_from("<I", data, 20)[0]):
        anim, facing = r.text(), r.take("B")
        r.take("If")
        for f in range(r.take("I")):
            r.take("4f")
            skip = r.take("I")
            r.at += 4 * skip
            parts = [r.take("III7f") for _ in range(r.take("I"))]
            if (anim, facing, f) == (name, side, number): found = parts
    names = r.names()
    return [(p[0], names.get(p[0], ""), names.get(p[2], ""), p[1], p[3:9], p[9]) for p in found]
