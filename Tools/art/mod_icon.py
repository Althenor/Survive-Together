"""The mod's own picture, for DST's list of mods: our stone Keep under a full moon, and what comes out of the dark."""
from pathlib import Path
from PIL import Image
from pen import *

KEEP = sorted((Path(__file__).resolve().parents[2] / "Workspace/Testing").glob("v*/P*"))[-1] / "art/keep_stone.png"
NIGHT, NIGHTL, MOON, MOOND, BLACK, HILL = (34, 42, 58, 255), (50, 62, 82, 255), (238, 228, 190, 255), (212, 198, 154, 255), (14, 12, 14, 255), (62, 66, 50, 255)


def spider(s, x, y, r, eye=MOON):
    """A black shape with two eyes. y is its ground."""
    for side in (-1, 1):
        for k, (out, up) in enumerate(((2.3, 1.0), (2.1, 1.7), (1.5, 2.1))):
            s.stroke([(x + side * r * .5, y - r * .8), (x + side * r * out * .75, y - r * up), (x + side * r * out, y + 2)], 5, 2.5, BLACK)
    s.fill([(a, b) for a, b in ell(x, y - r * .8, r * 1.05, r * .95)], BLACK)
    for side in (-1, 1):
        s.fill(ell(x + side * r * .4, y - r * .95, r * .27, r * .33), eye)
        s.dot(x + side * r * .34, y - r * .9, r * .09, BLACK)


def draw():
    s = Pen((0, 0, 256, 256), 11, 4)
    s.fill([(0, 0), (256, 0), (256, 256), (0, 256)], NIGHT)
    for x, y, rx, ry in ((40, 62, 60, 10), (214, 96, 66, 11), (30, 140, 54, 9), (228, 30, 50, 7)):
        s.fill(ell(x, y, rx, ry), NIGHTL)
    s.fill(ell(128, 104, 99, 99), INK)
    s.fill(ell(128, 104, 95, 95), MOON)
    for x, y, r in ((62, 84, 13), (78, 140, 9), (196, 70, 11), (203, 128, 14), (50, 112, 6), (176, 32, 8)):
        s.fill(ell(x, y, r, r * .85), MOOND)
    s.hatch(150, 196, 40, -14, 6, 8, -3, 2)
    s.shape([(-9, 186), (30, 172), (80, 180), (128, 176), (180, 181), (226, 170), (265, 184), (265, 265), (-9, 265)], HILL, 4)
    keep = Image.open(KEEP).convert("RGBA")
    w = keep.width // 8
    keep = keep.crop((w, 0, 2 * w, keep.height))
    keep.putalpha(keep.getchannel("A").point(lambda a: a if a > 150 else 0))  # without its shadow
    keep = keep.crop(keep.getbbox())
    high = 206 * s.ss
    keep = keep.resize((round(keep.width * high / keep.height), high), Image.LANCZOS)
    s.im.alpha_composite(keep, ((256 * s.ss - keep.width) // 2, 20 * s.ss))
    s.d = ImageDraw.Draw(s.im)
    s.fill([(0, 206), (26, 198), (58, 206), (92, 219), (130, 226), (170, 219), (204, 205), (234, 198), (256, 204), (256, 256), (0, 256)], BLACK)
    for x in range(6, 256, 11):  # grass
        y = 206 + 20 * (1 - ((x - 128) / 128) ** 2)
        s.stroke([(x, y + 6), (x + s.r.uniform(-5, 5), y - s.r.uniform(5, 13))], 4, 1, BLACK)
    spider(s, 41, 216, 17), spider(s, 215, 214, 18)
    for x, y, r in ((92, 238, 5), (128, 243, 6), (166, 237, 5)):  # more of them, only eyes
        for side in (-1, 1): s.fill(ell(x + side * r * 1.2, y, r * .8, r), (196, 54, 44, 255))
    for a, b in (((0, 0), (256, 0)), ((256, 0), (256, 256)), ((256, 256), (0, 256)), ((0, 256), (0, 0))):
        s.stroke([a, b], 15, 11, INK, 1.6)
    return s
