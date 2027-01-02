"""Draw the fortress walls and towers from simple 3D shapes, once for every direction the camera can look from.

  python Tools/draw_fort.py             write art/wall_*.png and art/tower_*.png, all views side by side
  python Tools/draw_fort.py ballista    only the drawings whose name contains this

Then run Tools/make_art.py. Needs Pillow and numpy.
Shapes: x runs along the wall, y up, z across it; 1 unit is one unit of the game. A tower's weapon points at (1, 1).
View number n: the x axis points n * 45 degrees clockwise from the right-hand side of the screen.
"""
import math, random, sys
from multiprocessing import Pool
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = sorted((Path(__file__).resolve().parent.parent / "Workspace/Testing").glob("v*/P*"))[-1] / "art"
PX, SS = 75, 3                     # pixels per unit in the PNG, and how much larger it is drawn first
PITCH = math.radians(41)           # how steeply DST's camera looks down at its usual distance
CAM = (math.sin(PITCH), math.cos(PITCH))
LIGHT = np.array([-.55, .75, .37]) # right, up, towards the camera: light from the upper left
INK = (18, 14, 13)

# Each colour: lit, middle, dark
HAY = ((222, 202, 138), (190, 166, 100), (140, 114, 66))
STRAW = ((206, 184, 118), (172, 148, 86), (124, 100, 58))
WOOD = ((148, 116, 88), (110, 82, 62), (70, 52, 43))
PALE = ((206, 184, 150), (180, 154, 120), (132, 108, 82))
PLANK = ((166, 132, 98), (126, 96, 70), (82, 60, 48))
STONE = ((166, 164, 156), (126, 125, 121), (82, 81, 84))
SLAB = ((182, 180, 171), (142, 140, 135), (94, 92, 94))
IRON = ((150, 152, 158), (98, 98, 106), (58, 57, 64))
STEEL = ((214, 215, 212), (164, 165, 166), (112, 112, 117))
GOLD = ((240, 200, 104), (208, 152, 54), (144, 98, 38))
RED = ((178, 50, 44), (150, 38, 36), (98, 24, 28))
BLUE = ((190, 228, 246), (98, 156, 212), (52, 88, 146))
SLATE = ((126, 138, 152), (92, 103, 118), (60, 68, 82))
LEATHER = ((126, 80, 56), (102, 64, 44), (68, 42, 32))
BLACK = ((34, 28, 30),) * 3
DARKWOOD = ((104, 74, 56), (76, 53, 42), (50, 35, 30))
SOOT = ((84, 80, 84), (58, 54, 60), (38, 35, 41))
EMBER = ((150, 62, 32), (122, 46, 28), (92, 34, 26))


class Scene:
    def __init__(s, view, box, seed):
        s.a, s.r = math.radians(view * 45), random.Random(seed)
        s.x0, s.y0, x1, y1 = (v * PX * SS for v in box)
        s.w, s.h = int(x1 - s.x0), int(y1 - s.y0)
        s.rgb = np.zeros((s.h, s.w, 4), np.uint8)
        s.z = np.full((s.h, s.w), -1e9, np.float32)
        s.ink = []
        s.place = None # moves everything drawn while it is set: see opened()

    def turn(s, p):
        """To right, up, towards the viewer along the ground."""
        p = np.asarray(p, float)
        c, n = math.cos(s.a), math.sin(s.a)
        return np.stack([p[..., 0] * c + p[..., 2] * n, p[..., 1], p[..., 0] * n - p[..., 2] * c], -1)

    def screen(s, q):
        k = PX * SS
        return np.stack([q[..., 0] * k - s.x0, (q[..., 2] * CAM[0] - q[..., 1] * CAM[1]) * k - s.y0], -1)

    def depth(s, q):
        return q[..., 2] * CAM[1] + q[..., 1] * CAM[0]

    def face(s, pts, colour, both=False):
        """Returns the tone it got, or None when it faces away."""
        if s.place: pts = [s.place(p) for p in pts]
        q = s.turn(pts)
        n = sum((np.cross(q[i], q[(i + 1) % len(q)]) for i in range(len(q))), np.zeros(3))
        size = np.linalg.norm(n)
        if size < 1e-9: return None
        n /= size
        facing = n[1] * CAM[0] + n[2] * CAM[1]
        if facing < 0 and both: n, facing = -n, -facing
        if facing <= 1e-3: return None
        lit = float(n @ LIGHT)
        tone = 0 if lit > .66 else 1 if lit > .08 else 2
        p = s.screen(q)
        x0, y0 = np.maximum(np.floor(p.min(0)).astype(int) - 1, 0)
        x1, y1 = np.minimum(np.ceil(p.max(0)).astype(int) + 2, (s.w, s.h))
        if x1 <= x0 or y1 <= y0: return tone
        mask = Image.new("1", (x1 - x0, y1 - y0))
        ImageDraw.Draw(mask).polygon([(x - x0, y - y0) for x, y in p], fill=1)
        mask = np.array(mask)
        # depth = a*x + b*y + c on the screen
        A = np.c_[p, np.ones(len(p))]
        a, b, c = np.linalg.lstsq(A, s.depth(q), rcond=None)[0]
        yy, xx = np.mgrid[y0:y1, x0:x1]
        d = a * xx + b * yy + c
        part = mask & (d > s.z[y0:y1, x0:x1])
        s.z[y0:y1, x0:x1][part] = d[part]
        s.rgb[y0:y1, x0:x1][part] = (*colour[tone], 255)
        return tone

    def line(s, pts, w0, w1=None, colour=INK, lift=.05):
        if s.place: pts = [s.place(p) for p in pts]
        s.ink.append((np.asarray(pts, float), w0, w0 if w1 is None else w1, colour, lift))

    def finish(s, name):
        im = Image.fromarray(s.rgb)
        d = ImageDraw.Draw(im)
        for pts, w0, w1, colour, lift in s.ink:
            q = s.turn(pts)
            p, z = s.screen(q), s.depth(q)
            total, done, k = max(1e-6, sum(np.linalg.norm(p[1:] - p[:-1], axis=1))), 0, s.r.random() * 6
            for i in range(len(p) - 1):
                length = np.linalg.norm(p[i + 1] - p[i])
                steps = max(2, int(length / 2))
                for j in range(steps + 1):
                    f = j / steps
                    x, y = p[i] + (p[i + 1] - p[i]) * f
                    zz = z[i] + (z[i + 1] - z[i]) * f + lift
                    t = (done + length * f) / total
                    ix, iy = int(x), int(y)
                    if 0 <= ix < s.w and 0 <= iy < s.h and s.z[iy, ix] > zz: continue
                    r = (w0 + (w1 - w0) * t) * (.7 + .3 * math.sin(math.pi * t)) * SS / 2
                    x, y = x + SS * .5 * math.sin(t * 9 + k), y + SS * .5 * math.cos(t * 7 + k)
                    d.ellipse([x - r, y - r, x + r, y + r], fill=(*colour, 255))
                done += length
        return im.resize((s.w // SS, s.h // SS), Image.LANCZOS)

    # ------------------------------------------------ shapes
    def mesh(s, v, faces, colour, ink=4.6, rough=.02, colours={}, seam=None):
        """seam: thinner ink on edges further out than this along the wall, where the next piece joins."""
        v = np.asarray(v, float)
        v = v + np.array([[s.r.uniform(-rough, rough) for _ in range(3)] for _ in v])
        middle, normals, tones, edges = v.mean(0), [], [], {}
        for i, f in enumerate(faces):
            n = np.cross(v[f[1]] - v[f[0]], v[f[2]] - v[f[0]])
            f = list(f)
            if n @ (v[f].mean(0) - middle) < 0: f, n = f[::-1], -n
            # turn() swaps handedness, so the order of the corners is reversed for the screen
            tones.append(s.face(v[f[::-1]], colours.get(i, colour)))
            normals.append(n / (np.linalg.norm(n) or 1))
            for a, b in zip(f, f[1:] + f[:1]): edges.setdefault((min(a, b), max(a, b)), []).append(i)
        for (a, b), of in edges.items():
            seen = [tones[i] is not None for i in of]
            if not any(seen): continue
            sharp = len(of) < 2 or normals[of[0]] @ normals[of[1]] < .8
            if ink and (sharp or not all(seen)):
                joint = seam and min(abs(v[a][0]), abs(v[b][0])) > seam and v[a][0] * v[b][0] > 0
                s.line([v[a], v[b]], ink * s.r.uniform(.8, 1.15) * (.5 if joint else 1))
        return v

    def prism(s, base, top, colour, **k):
        """Between two outlines with the same number of corners."""
        n = len(base)
        return s.mesh(list(base) + list(top), [list(range(n)), list(range(n, 2 * n))]
                      + [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)], colour, **k)

    def box(s, c, size, colour, turn=0, tilt=0, **k):
        """c: middle of the bottom. turn: around y. tilt: lifts the +x end."""
        ca, sa, ct, st = math.cos(turn), math.sin(turn), math.cos(tilt), math.sin(tilt)
        def at(x, y, z):
            x, y = x * ct - y * st, x * st + y * ct
            return c[0] + x * ca + z * sa, c[1] + y, c[2] - x * sa + z * ca
        w, h, d = size[0] / 2, size[1], size[2] / 2
        ring = [(-w, -d), (w, -d), (w, d), (-w, d)]
        s.prism([at(x, 0, z) for x, z in ring], [at(x, h, z) for x, z in ring], colour, **k)
        return at

    def beam(s, a, b, wide, colour, **k):
        """A square bar from a to b."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        u = (b - a) / np.linalg.norm(b - a)
        side = np.cross(u, (0, 1, 0) if abs(u[1]) < .95 else (1, 0, 0))
        side = side / np.linalg.norm(side) * wide / 2
        up = np.cross(side, u)
        ring = [side + up, side - up, -side - up, -side + up]
        s.prism([a + r for r in ring], [b + r for r in ring], colour, **k)

    def round(s, a, b, ra, rb, colour, n=12, **k):
        """A cylinder or cone from a to b."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        u = (b - a) / np.linalg.norm(b - a)
        side = np.cross(u, (0, 1, 0) if abs(u[1]) < .95 else (1, 0, 0))
        side /= np.linalg.norm(side)
        up = np.cross(side, u)
        ring = [side * math.cos(t) + up * math.sin(t) for t in (2 * math.pi * (i + .5) / n for i in range(n))]
        k.setdefault("rough", .006)
        s.prism([a + r * ra for r in ring], [b + r * rb for r in ring], colour, **k)

    def plate(s, outline, thick, colour, ink=3.8, back=None):
        """A flat piece with any outline. thick: offset to its other side."""
        p, t = np.asarray(outline, float), np.asarray(thick, float)
        for q in (p, p + t): s.face(q, back or colour, both=True)
        for a, b in zip(range(len(p)), list(range(1, len(p))) + [0]):
            s.face([p[a], p[b], p[b] + t, p[a] + t], colour, both=True)
        for q in (p, p + t): s.line([*q, q[0]], ink)

    def tufts(s, half_x, half_z, n=10):
        """Grass where the piece meets the ground on the side you see."""
        for _ in range(n):
            x, z = s.r.uniform(-half_x, half_x), s.r.choice((-1, 1)) * (half_z + .03)
            if s.r.random() < half_z / (half_x + half_z): x, z = s.r.choice((-1, 1)) * (half_x + .03), s.r.uniform(-half_z, half_z)
            o = s.r.uniform(-.08, .08)
            s.line([(x, 0, z), (x + o, s.r.uniform(.12, .28), z + o)], 3, .6)

    def flag(s, x, y, z, size=1.0):
        s.round((x, y, z), (x, y + 1.0 * size, z), .04, .04, WOOD, 6, ink=2.6)
        c, n = math.cos(s.a), math.sin(s.a) # always spread towards the right of the screen
        at = lambda u, v: (x + u * c * size, y + v * size, z + u * n * size)
        p = [at(.03, .97), at(.36, .90), at(.68, .95), at(.52, .76), at(.66, .58), at(.34, .60), at(.03, .55)]
        s.face(p, ((158, 40, 38),) * 3, both=True)
        s.face([at(.05, .68), at(.36, .70), at(.57, .68), at(.62, .60), at(.34, .61), at(.04, .57)], ((104, 26, 30),) * 3, both=True)
        s.line([*p, p[0]], 3)


def opened(s, door):
    """A door of two leaves: one swung to each side, so that it looks the same from both."""
    angle = math.radians(78)
    for half_turn in (1, -1):
        def place(p):
            u, z = (p[0] + .95) / 2, p[2]
            return half_turn * (-.95 + u * math.cos(angle) - z * math.sin(angle)), p[1], half_turn * (u * math.sin(angle) + z * math.cos(angle))
        s.place = place
        door(s, "gate")
    s.place = None


# ---------------------------------------------------- walls: one piece is 1.2 long
def bale(s, x, y, z, w, h, d, turn=0, tilt=0, colour=HAY):
    at = s.box((x, y, z), (w, h, d), colour, turn, tilt, ink=4.4, rough=.035)
    for side in (-1, 1):
        for _ in range(int(w * 11)): # straws along the long sides
            u, v = s.r.uniform(-w * .46, w * .3), s.r.uniform(.1, .9) * h
            s.line([at(u, v, side * d / 2), at(u + s.r.uniform(.1, .26), v + s.r.uniform(-.04, .04), side * d / 2)], 1.6, .5)
        for _ in range(int(d * 9)):
            u, v = s.r.uniform(-d * .45, d * .3), s.r.uniform(.12, .88) * h
            s.line([at(side * w / 2, v, u), at(side * w / 2, v + s.r.uniform(-.06, .06), u + .14)], 1.6, .5)
    for _ in range(int(w * 9)):
        u, v = s.r.uniform(-w * .45, w * .25), s.r.uniform(-.44, .44) * d
        s.line([at(u, h, v), at(u + s.r.uniform(.1, .24), h, v + s.r.uniform(-.05, .05))], 1.5, .5)
    for u in (-w * .26, w * .26): # two ropes around it
        loop = [(0, -d / 2), (h, -d / 2), (h, d / 2), (0, d / 2)]
        for lift, width, colour_ in ((.05, 5.2, INK), (.06, 2.8, LEATHER[1])):
            s.line([at(u, a, b) for a, b in loop], width, width, colour_, lift)
    for _ in range(9): # loose straw over the edges
        u, v = s.r.uniform(-w / 2, w / 2), s.r.choice((-1, 1)) * d / 2
        s.line([at(u, h, v), at(u + s.r.uniform(-.1, .1), h + s.r.uniform(.05, .13), v * 1.06)], 2.2, .5)


def stake(s, x, z, h, r, lean=(0, 0), cut=False, colour=WOOD):
    top = (x + lean[0], h, z + lean[1])
    body = h if cut else h - r * 2.2
    f = body / h
    mid = (x + lean[0] * f, body, z + lean[1] * f)
    s.round((x, 0, z), mid, r, r * .95, colour, 10, colours={1: PALE})
    if not cut: s.round(mid, top, r * .95, .02, PALE, 10, ink=4)
    for _ in range(5): # bark
        t, y = s.r.uniform(0, 2 * math.pi), s.r.uniform(.1, .6) * body
        px, pz = math.cos(t) * r * 1.01, math.sin(t) * r * 1.01
        g, k = y / h, min(.95 * body, y + s.r.uniform(.2, .55)) / h
        s.line([(x + lean[0] * g + px, y, z + lean[1] * g + pz), (x + lean[0] * k + px, k * h, z + lean[1] * k + pz)], 1.8, .6, lift=.02)


def courses(s, x, y, z, w, h, d, rows, per=2, colour=STONE, **k):
    """A block of masonry with joints on all four sides."""
    at = s.box((x, y, z), (w, h, d), colour, ink=4.8, rough=.015, **k)
    step = h / rows
    for side in (-1, 1):
        for length, put in ((w, lambda u, v: at(u, v, side * d / 2)), (d, lambda u, v: at(side * w / 2, v, u))):
            for i in range(rows):
                if i: s.line([put(-length / 2, i * step), put(0, i * step + s.r.uniform(-.03, .03)), put(length / 2, i * step)], 3)
                n = max(1, round(length * per / 1.2))
                for j in range(n + 1):
                    u = -length / 2 + length * (j + (.5 if i % 2 else .02)) / n + s.r.uniform(-.03, .03)
                    if abs(u) < length / 2 - .08: s.line([put(u, i * step), put(u + s.r.uniform(-.02, .02), (i + 1) * step)], 2.8)
                if s.r.random() < .6:
                    u, v = s.r.uniform(-.4, .3) * length, (i + s.r.uniform(.3, .7)) * step
                    s.line([put(u, v), put(u + .09, v + .03)], 1.8, .6)
    return at


def rubble(s, spots, colour=STONE):
    for x, y, z, w, h, d in spots:
        s.box((x, y, z), (w, h, d), colour, s.r.uniform(-.6, .6), s.r.uniform(-.25, .25), rough=.04, ink=4.4)


def wall_hay(s, kind):
    if kind == "open": return opened(s, wall_hay)
    if kind == "broken":
        bale(s, -.15, 0, .1, .9, .42, .6, .35, .12, STRAW); bale(s, .35, 0, -.3, .6, .32, .5, -.7, -.15, STRAW)
        for _ in range(16):
            x, z = s.r.uniform(-.7, .7), s.r.uniform(-.5, .5)
            s.line([(x, .03, z), (x + s.r.uniform(-.3, .3), .05, z + s.r.uniform(-.2, .2))], 2, .6)
    elif kind == "gate":
        for x in (-.84, 0, .84): s.round((x, 0, 0), (x, 2.1, 0), .09, .08, WOOD, 8, ink=3.8)
        for i in range(6):
            s.box((0, .16 + i * .31, 0), (1.9, .27, .3), HAY if i % 2 else STRAW, rough=.03, ink=3.6)
            for side in (-.16, .16):
                for _ in range(9):
                    x = s.r.uniform(-.9, .7)
                    s.line([(x, .22 + i * .31 + s.r.uniform(0, .14), side), (x + .17, .25 + i * .31 + s.r.uniform(0, .1), side)], 1.6, .5)
    elif kind == "post":
        for i in range(4): bale(s, 0, i * .62, 0, 1.0 - i * .03, .62, .96 - i * .03, s.r.uniform(-.05, .05))
        s.flag(0, 2.46, 0)
    elif kind == "hurt":
        bale(s, 0, 0, 0, 1.2, .66, .9); bale(s, -.14, .64, .05, .9, .6, .8, .14, .05, STRAW)
        s.line([(.5, .66, .2), (.6, .9, .25)], 2.4, .6); s.line([(.45, .66, -.2), (.3, .95, -.25)], 2.4, .6)
    else:
        bale(s, 0, 0, 0, 1.2, .68, .92); bale(s, s.r.uniform(-.02, .02), .67, 0, 1.2, .66, .84, .02, 0, STRAW)
        bale(s, 0, 1.32, 0, 1.18, .6, .74, -.03)
    if kind != "gate": s.tufts(.6, .46, 9)


def wall_wood(s, kind):
    if kind == "open": return opened(s, wall_wood)
    def rails(y, half=.6, off=.3, tilt=0):
        for z in (-off, off): s.box((0, y, z), (half * 2, .2, .14), PLANK, 0, tilt, ink=3.8)
    if kind == "broken":
        for x, h in ((-.4, .5), (0, .85), (.4, .38)): stake(s, x, 0, h, .2, (.04, 0), True)
        s.beam((-.6, .1, .45), (.5, .25, .3), .2, PLANK); s.beam((-.1, .1, -.5), (.65, .12, -.3), .18, PLANK)
    elif kind == "gate":
        for i in range(5): s.box((-.76 + i * .38, .05, 0), (.37, 2.15 - abs(i - 2) * .07, .2), PLANK if i % 2 else WOOD, ink=4)
        for y in (.45, 1.5):
            s.box((0, y, 0), (1.92, .2, .28), IRON, ink=3.6)
            for side in (-.15, .15):
                for i in range(5): s.line([(-.76 + i * .38, y + .1, side)] * 2, 5, 5)
    elif kind == "post":
        for x, z in ((-.25, -.25), (.25, -.25), (-.25, .25), (.25, .25)): stake(s, x, z, 2.85, .25)
        for y in (.75, 2.0): s.box((0, y, 0), (1.12, .2, 1.12), PLANK, ink=4)
        s.flag(0, 2.5, 0)
    elif kind == "hurt":
        for x, h, cut, lean in ((-.4, 2.45, False, (-.12, .1)), (0, 1.5, True, (.03, 0)), (.4, 1.1, True, (.08, -.05))): stake(s, x, 0, h, .2, lean, cut)
        rails(.62, tilt=.06)
    else:
        for x, h in ((-.4, 2.5), (0, 2.66), (.4, 2.54)): stake(s, x, 0, h, .205)
        rails(.62); rails(1.62)
        for y in (.72, 1.72):
            for z in (-.38, .38): # lashings
                for w, c in ((7, INK), (4, LEATHER[0])):
                    s.line([(-.47, y - .14, z), (-.33, y + .14, z)], w, w, c, .08 if c == INK else .1)
                    s.line([(-.33, y - .14, z), (-.47, y + .14, z)], w, w, c, .08 if c == INK else .1)
    if kind != "gate": s.tufts(.6, .3, 9)


def wall_stone(s, kind):
    if kind == "open": return opened(s, wall_stone)
    if kind == "broken":
        rubble(s, ((-.4, 0, .2, .5, .4, .5), (.2, 0, .3, .55, .36, .45), (.5, 0, -.2, .4, .34, .4), (-.1, 0, -.3, .5, .42, .45), (0, .36, 0, .45, .32, .4)))
    elif kind == "gate":
        for i in range(5): s.box((-.76 + i * .38, .05, 0), (.37, 2.25 - abs(i - 2) * .1, .24), WOOD if i % 2 else PLANK, ink=4)
        for y in (.35, 1.05, 1.75):
            s.box((0, y, 0), (1.92, .18, .34), IRON, ink=3.6)
            for side in (-.18, .18):
                for i in range(5): s.line([(-.76 + i * .38, y + .09, side)] * 2, 6, 6); s.line([(-.76 + i * .38, y + .1, side)] * 2, 2.6, 2.6, IRON[0], .08)
        for side in (-.2, .2):
            ring = [(.3 + .13 * math.cos(t), .88 + .13 * math.sin(t), side) for t in (i * math.pi / 8 for i in range(17))]
            s.line(ring, 6, 6, lift=.1); s.line(ring, 3, 3, GOLD[1], .12)
    elif kind == "post":
        courses(s, 0, 0, 0, 1.06, 2.5, 1.1, 6)
        s.box((0, 2.48, 0), (1.24, .18, 1.28), SLAB)
        for x in (-.42, .42):
            for z in (-.44, .44): s.box((x, 2.66, z), (.34, .36, .34), STONE)
        s.flag(0, 2.66, 0)
    elif kind == "hurt":
        courses(s, 0, 0, 0, 1.2, 1.3, .98, 3, seam=.55)
        rubble(s, ((-.34, 1.28, .1, .46, .36, .6), (.42, 0, .72, .34, .26, .3), (-.3, 0, -.74, .3, .22, .3)))
        for z in (-.5, .5): s.line([(.3, 1.3, z), (.16, .95, z), (.34, .66, z), (.18, .3, z)], 5, 1.6)
    else:
        courses(s, 0, 0, 0, 1.2, 1.95, .98, 5, seam=.55)
        s.box((0, 1.93, 0), (1.2, .16, 1.16), SLAB, seam=.55)
        for z in (-.42, .42): s.box((0, 2.08, z), (.62, .42, .28), STONE, rough=.025)
    if kind != "gate": s.tufts(.6, .5, 9)


# ---------------------------------------------------- towers
D = math.sqrt(.5) # the weapon points along (D, D)
out = lambda f, y, side=0: (f * D - side * D, y, f * D + side * D) # f forwards, side to the left


def shadow(s, half):
    """On the ground to the right of the tower, away from the light."""
    c, n = math.cos(s.a), math.sin(s.a)
    at = lambda u, v: (u * c + v * n, 0, u * n - v * c)
    p = s.screen(s.turn([at(half * math.cos(t) * 1.2 + half * .3, half * math.sin(t) * 1.1) for t in (i * math.pi / 12 for i in range(24))]))
    lay = Image.new("RGBA", (s.w, s.h)); ImageDraw.Draw(lay).polygon([tuple(q) for q in p], fill=(*INK, 90))
    s.rgb[:] = np.array(lay)


def base(s, half=1.25, rows=2, h=.8):
    courses(s, 0, 0, 0, half * 2, h, half * 2, rows, 2)
    s.box((0, h - .02, 0), (half * 2 + .12, .14, half * 2 + .12), SLAB)
    s.tufts(half, half, 20)


def crossbow(s):
    """The weapon on every Ballista Spire: points along (D, D)."""
    s.round((0, 3.27, 0), (0, 3.95, 0), .2, .15, IRON, 8)
    s.beam(out(-1.0, 3.9), out(1.15, 4.25), .24, PLANK)
    arms = [(.55, -1.35), (.84, -.95), (1.0, -.45), (1.04, 0), (1.0, .45), (.84, .95), (.55, 1.35)]
    for a, b in zip(arms, arms[1:]): s.beam(out(a[0], 4.2, a[1]), out(b[0], 4.2, b[1]), .19, WOOD, ink=4)
    for side in (-1, 1): s.line([out(.55, 4.24, side * 1.35), out(-.55, 4.14, 0)], 3.4, 3.4)
    s.round(out(-.55, 4.14), out(1.5, 4.5), .06, .06, PALE, 6, ink=3)
    s.round(out(1.45, 4.49), out(1.95, 4.58), .17, .01, STEEL, 4, ink=3.8)


def ballista_hay(s):
    """Level 1: a stack of bales between four poles."""
    shadow(s, 1.35)
    block_hay(s, 1.12, 0, 1.75, 1.12); block_hay(s, .98, 1.73, 3.1, .98)
    for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1)): s.beam((x * 1.2, 0, z * 1.2), (x * 1.02, 3.35, z * 1.02), .17, WOOD, ink=3.8)
    s.box((0, 3.08, 0), (2.3, .2, 2.3), PLANK)
    for i in range(1, 6): s.line([(-1.15 + i * .383, 3.28, -1.15), (-1.15 + i * .383, 3.28, 1.15)], 2.2, 1.6)
    for side in (-1, 1): # a parapet of small bales
        for u in (-.72, 0, .72):
            bale(s, u, 3.27, side * 1.0, .68, .36, .3, 0, s.r.uniform(-.03, .03), STRAW)
            if u == 0: bale(s, side * 1.0, 3.27, u, .68, .36, .3, math.pi / 2, 0, STRAW)
    crossbow(s); s.tufts(1.2, 1.2, 26)


def ballista_wood(s):
    """Level 2: planks on a fence of stakes."""
    shadow(s, 1.35)
    for i in range(6):
        u = -1.1 + i * .44
        for side in (-1, 1):
            stake(s, u, side * 1.1, .95 + s.r.uniform(-.06, .1), .2)
            if 0 < i < 5: stake(s, side * 1.1, u, .95 + s.r.uniform(-.06, .1), .2)
    block_wood(s, .9, 0, 3.1, .9)
    s.box((0, 3.08, 0), (2.3, .2, 2.3), PLANK)
    for i in range(1, 6): s.line([(-1.15 + i * .383, 3.28, -1.15), (-1.15 + i * .383, 3.28, 1.15)], 2.2, 1.6)
    for side in (-1, 1):
        for i in range(5):
            u, h = -.92 + i * .46, .44 + s.r.uniform(-.05, .05)
            s.box((u, 3.27, side * 1.08), (.4, h, .13), WOOD if i % 2 else PLANK, ink=3.6); s.box((side * 1.08, 3.27, u), (.13, h, .4), PLANK if i % 2 else WOOD, ink=3.6)
    crossbow(s); s.tufts(1.3, 1.3, 18)


def ruins_hay(s):
    shadow(s, 1.2)
    for x, y, z, t in ((-.5, 0, -.5, .1), (.5, 0, -.6, -.3), (-.6, 0, .5, .6), (.6, 0, .6, -.5), (-.45, .5, -.5, .3), (.15, .5, .1, -.4)): bale(s, x, y, z, .95, .5, .62, t, s.r.uniform(-.12, .12), STRAW)
    for _ in range(40):
        x, z = s.r.uniform(-1.4, 1.4), s.r.uniform(-1.4, 1.4); s.line([(x, .04, z), (x + s.r.uniform(-.3, .3), .06, z + s.r.uniform(-.25, .25))], 2, .6)
    s.beam((1.3, .05, .1), (-.4, 1.7, -.2), .17, WOOD); s.beam((-1.3, .1, .6), (.3, .25, 1.3), .17, WOOD)


def ruins_wood(s):
    shadow(s, 1.2)
    for x, z, h in ((-1, -1, .9), (-.5, -1, .5), (0, -1, .7), (1, -1, .35), (-1, -.4, .6), (-1, .3, .8), (1, .5, .5), (.3, 1, .4), (1, 1, .95)): stake(s, x, z, h, .2, (.04, 0), True)
    for _ in range(9):
        x, z, t, n = s.r.uniform(-.7, .7), s.r.uniform(-.7, .7), s.r.uniform(0, 6.3), s.r.uniform(.5, .85)
        s.beam((x - n * math.cos(t), .1, z - n * math.sin(t)), (x + n * math.cos(t), s.r.uniform(.2, 1.1), z + n * math.sin(t)), .18, s.r.choice((WOOD, PLANK, DARKWOOD)))
    s.beam((1.3, .05, .1), (-.4, 1.7, -.2), .2, WOOD); s.tufts(1.2, 1.2, 14)


def ballista(s):
    """Level 3: a stone tower."""
    shadow(s, 1.35); base(s)
    block_stone(s, .95, .9, 3.1, .95)
    s.box((0, 3.06, 0), (2.36, .22, 2.36), SLAB)
    for i in range(1, 4): u = -1.15 + i * .575; s.line([(u, 3.28, -1.1), (u, 3.28, 1.1)], 2); s.line([(-1.1, 3.28, u), (1.1, 3.28, u)], 2)
    battlements(s, 1.17, 3.27, .36, 4, .42, STONE)
    for put in faces(.97): s.line([put(0, 1.5), put(0, 2.15)], 9, 9, INK, .12)
    crossbow(s)
    for x, z in ((1, 0), (0, 1)): # banners on the two outer sides
        p = [(x * 1.18 + z * u, y, z * 1.18 + x * u) for u, y in ((-.3, 3.2), (.3, 3.2), (.3, 2.45), (0, 2.25), (-.3, 2.45))]
        s.plate(p, (x * .03, 0, z * .03), RED, 3.4)
        s.line([(x * 1.22, 3.05, z * 1.22), (x * 1.22, 2.55, z * 1.22)], 5, 5, GOLD[1], .1)


def ring_wall(s, r0, r1, y0, y1, rows, colour=STONE, n=16):
    s.round((0, y0, 0), (0, y1, 0), r0, r1, colour, n, ink=5)
    for i in range(rows):
        y, yy = y0 + (y1 - y0) * i / rows, y0 + (y1 - y0) * (i + 1) / rows
        R = lambda v: (r0 + (r1 - r0) * (v - y0) / (y1 - y0)) * 1.0
        if i: s.line([(R(y) * math.cos(t), y, R(y) * math.sin(t)) for t in (k * math.pi / 16 for k in range(33))], 2.8)
        for k in range(12):
            t = 2 * math.pi * (k + (.5 if i % 2 else 0)) / 12 + s.r.uniform(-.04, .04)
            s.line([(R(y) * math.cos(t), y, R(y) * math.sin(t)), (R(yy) * math.cos(t), yy, R(yy) * math.sin(t))], 2.6)


def bombard(s):
    shadow(s, 1.4)
    ring_wall(s, 1.36, 1.14, 0, 3.0, 7); s.round((0, 2.98, 0), (0, 3.22, 0), 1.34, 1.38, SLAB, 16)
    for k in range(8):
        t = math.pi * (k + .5) / 4
        if k == 0: continue # an opening for the barrel
        s.box((1.2 * math.cos(t), 3.2, 1.2 * math.sin(t)), (.3, .46, .56), STONE, -t, rough=.025)
    door = [out(1.32, 0, -.36), out(1.32, .8, -.36), out(1.3, 1.1, 0), out(1.32, .8, .36), out(1.32, 0, .36)]
    s.plate(door, (.1 * D, 0, .1 * D), WOOD, 4.4)
    s.line([out(1.44, .05), out(1.42, 1.0)], 2.6)
    for side in (-.3, .3): s.beam(out(-.5, 3.25, side * 1.5), out(.35, 3.65, side * 1.5), .2, PLANK)
    a, b = np.array(out(-.75, 3.35)), np.array(out(1.5, 4.55))
    at = lambda f: a + (b - a) * f
    s.round(at(0), at(.34), .48, .46, IRON, 14, ink=5); s.round(at(.34), at(.92), .41, .34, IRON, 14, ink=5)
    s.round(at(.92), at(1), .46, .46, IRON, 14, ink=5); s.round(at(1), at(1.004), .32, .32, BLACK, 14, ink=3)
    for f in (.3, .62): s.round(at(f), at(f + .07), .5 if f < .5 else .42, .5 if f < .5 else .42, GOLD, 14, ink=3.8)
    for x, y, z in ((1.25, .2, -.95), (1.5, .2, -.6), (1.05, .2, -1.3), (1.3, .52, -.95)):
        s.round((x, y - .2, z), (x, y, z), .12, .21, IRON, 10, ink=3.6); s.round((x, y, z), (x, y + .18, z), .21, .08, IRON, 10, ink=3.6)
    s.tufts(1.25, 1.25, 16)


def pylon(s):
    shadow(s, 1.35)
    for half, y, h in ((1.32, 0, .42), (1.0, .4, .4), (.72, .78, .38)): courses(s, 0, y, 0, half * 2, h, half * 2, 1, 1.6)
    ring = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    s.prism([(x * .5, 1.14, z * .5) for x, z in ring], [(x * .3, 3.5, z * .3) for x, z in ring], STONE, ink=5)
    runes = ([(-.5, 0), (0, .8), (.5, 0), (0, -.5), (-.5, 0)], [(-.5, -.6), (-.5, .6), (.5, .6), (.5, 0), (0, 0)], [(0, -.7), (0, .7)], [(-.5, .5), (.5, -.5)])
    for x, z in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        for i, g in enumerate(runes):
            y = 1.62 + i * .44
            r = .5 - .2 * (y - 1.14) / 2.36
            def put(u, v): return (x * (r + .01) + z * u * .2, y + v * .17, z * (r + .01) + x * u * .2)
            for w, c, lift in ((7, INK, .06), (3.8, BLUE[0], .08)):
                s.line([put(u, v) for u, v in g], w, w, c, lift)
                if i == 3: s.line([put(.5, .5), put(-.5, -.5)], w, w, c, lift)
    for y, half in ((1.16, .6), (3.36, .42)): s.box((0, y, 0), (half * 2, .2, half * 2), GOLD, ink=4)
    # a crescent that faces outwards, with a crystal in it
    c = [(.86 * math.cos(t), 4.42 + .86 * math.sin(t)) for t in (math.radians(v) for v in range(-232, 53, 12))]
    i = [(.62 * math.cos(t), 4.62 + .66 * math.sin(t)) for t in (math.radians(v) for v in range(32, -213, -12))]
    half = np.array(out(.13, 0))
    s.plate([np.array(out(0, y, u)) - half for u, y in c + i], half * 2, GOLD, 4.2)
    mid = [(.27 * math.cos(t), 4.55, .27 * math.sin(t)) for t in (math.pi * k / 3 for k in range(6))]
    for tip in (5.4, 4.05):
        s.mesh(mid + [(0, tip, 0)], [[k, (k + 1) % 6, 6] for k in range(6)] + [list(range(6))], BLUE, ink=3.8, rough=.01)
    s.tufts(1.32, 1.32, 18)


def saw(s, c, r, u, v, n=14, thick=.07):
    """A toothed disc around c, in the plane of u and v."""
    c, u, v = (np.asarray(q, float) for q in (c, u, v))
    w = np.cross(u, v) * thick
    p = []
    for i in range(n):
        for f, k in ((0, 1), (.72, .8)):
            t = 2 * math.pi * (i + f) / n
            p.append(c + (u * math.cos(t) + v * math.sin(t)) * r * k - w / 2)
    s.plate(p, w, STEEL, 3.8)
    for side in (-1, 1):
        o = c + w * .55 * side
        for k, width in ((.62, 1.8), (.5, 1.5)): s.line([o + (u * math.cos(t) + v * math.sin(t)) * r * k for t in (math.radians(q) for q in range(110, 220, 12))], width, .6)
        s.round(o, o + w / thick * .07 * side, r * .24, r * .2, GOLD, 10, ink=3.4)


def sawkeep(s):
    shadow(s, 1.35); base(s, 1.2)
    half, y0, y1 = .92, .9, 3.15
    s.box((0, y0, 0), (half * 2, y1 - y0, half * 2), WOOD, ink=5)
    for side in (-1, 1):
        for i in range(1, 6):
            u = -half + i * half / 3
            for p in (lambda y: (u, y, side * half), lambda y: (side * half, y, u)): s.line([p(y0), p(y1)], 3, 2.4)
        for i in range(6):
            u = -half + (i + .5) * half / 3
            for p in (lambda y: (u, y, side * half), lambda y: (side * half, y, u)):
                y = s.r.uniform(1.2, 2.2); s.line([p(y), p(y + .5)], 1.7, .6)
    for y in (1.1, 2.72):
        s.box((0, y, 0), (half * 2 + .12, .2, half * 2 + .12), IRON, ink=4)
        for side in (-1, 1):
            for i in range(6):
                u = -half + (i + .5) * half / 3
                for p in ((u, y + .1, side * (half + .07)), (side * (half + .07), y + .1, u)): s.line([p] * 2, 5, 5, lift=.08); s.line([p] * 2, 2.2, 2.2, IRON[0], .1)
    s.box((0, y1, 0), (2.3, .22, 2.3), PLANK)
    s.round((0, 3.35, 0), (0, 3.95, 0), .2, .15, IRON, 10)
    saw(s, (0, 3.85, 0), 1.55, (1, 0, 0), (0, 0, 1), 20, .1)
    for x, z in ((1, 0), (0, 1)): # one blade on each outer side
        s.box((x * 1.04, 1.72, z * 1.04), (.3 if x else 1.0, .2, .3 if z else 1.0), BLACK, ink=3.6)
        saw(s, (x * 1.22, 1.9, z * 1.22), .62, (z, 0, x), (0, 1, 0), 12, .08)


def ruins(s):
    shadow(s, 1.2)
    courses(s, -.3, 0, -.3, 1.7, .5, 1.7, 1); rubble(s, ((-.6, .48, -.6, .7, .45, .7), (.1, .48, -.7, .55, .36, .5), (-.75, .48, .1, .5, .4, .55), (-.6, .9, -.55, .45, .32, .45),
        (.9, 0, .5, .6, .42, .5), (.3, 0, 1.0, .6, .4, .5), (1.1, 0, -.4, .5, .36, .5), (-.5, 0, 1.15, .45, .32, .4), (.85, 0, 1.1, .36, .26, .36)))
    s.beam((1.3, .05, .1), (-.4, 1.7, -.2), .2, WOOD); s.beam((-.1, .05, 1.35), (-.3, 1.5, -.3), .18, PLANK); s.beam((-1.3, .1, .6), (.3, .25, 1.3), .18, WOOD)
    s.tufts(1.2, 1.2, 14)


def torch(s):
    """A Torch Stand: three poles tied together, with a bowl of embers on top. The game adds the flames."""
    lay, half = Image.new("RGBA", (s.w, s.h)), .78
    p = s.screen(s.turn([(half * math.cos(t), 0, half * math.sin(t)) for t in (i * math.pi / 12 for i in range(24))]))
    ImageDraw.Draw(lay).polygon([tuple(q) for q in p], fill=(*INK, 70)); s.rgb[:] = np.array(lay)
    knot, cloth = 1.42, ((214, 196, 158), (180, 160, 122), (128, 110, 84))
    for i, t in enumerate((.35, .35 + 2 * math.pi / 3, .35 + 4 * math.pi / 3)):
        c, n, off = math.cos(t), math.sin(t), .07
        at = lambda y, r=0: (c * (.74 * (1 - y / knot)) - n * off, y, n * (.74 * (1 - y / knot)) + c * off) # they cross at the knot
        s.round(at(0), at(2.02), .115, .1, DARKWOOD, 12, ink=2.5)
        low = (.5, .62, .42)[i]
        s.round(at(low), at(low + .36), .165, .158, cloth, 12, ink=2.3)
        for k in range(1, 4): s.round(at(low + .09 * k - .012), at(low + .09 * k + .012), .17, .17, ((150, 130, 98),) * 3, 12, ink=0)
        s.line([at(low + .02), (at(low)[0] + c * .1, low - .2, at(low)[2] + n * .1)], 5, 2, (196, 178, 140), .2) # a loose end
        s.round(at(0), at(.08), .13, .13, IRON, 12, ink=2.2)
    for y in (1.3, 1.4, 1.5): s.round((0, y - .045, 0), (0, y + .045, 0), .225, .225, PALE, 14, ink=1.9)
    s.round((0, 1.74, 0), (0, 2.1, 0), .25, .44, SOOT, 16, ink=3.2)
    s.round((0, 2.08, 0), (0, 2.16, 0), .47, .47, IRON, 16, ink=2.6)
    s.round((0, 2.15, 0), (0, 2.17, 0), .38, .38, EMBER, 16, ink=2)
    for k in range(14): # holes that glow
        t = 2 * math.pi * (k + .5) / 14
        for y, r in ((1.86, .315), (1.98, .378)):
            q = (math.cos(t + y) * r * 1.03, y, math.sin(t + y) * r * 1.03); s.line([q, q], 6, 6, (236, 150, 52), .05)
    for _ in range(6): 
        t, r = s.r.uniform(0, 6.3), s.r.uniform(.05, .28); q = (r * math.cos(t), 2.19, r * math.sin(t)); s.line([q, q], 6, 6, (250, 214, 110), .04)
    s.tufts(.62, .62, 9)


VINE, VINE_DEAD = ((112, 78, 84), (74, 50, 60), (44, 29, 39)), ((104, 98, 96), (76, 71, 72), (50, 46, 49))
GLOW = (186, 44, 38)


def tendril(s, line, r0, colour):
    """One bent tube that gets thinner, along these points."""
    line, n, rings = [np.asarray(p, float) for p in line], 7, []
    for i, p in enumerate(line):
        u = line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]
        u /= np.linalg.norm(u) or 1
        side = np.cross(u, (0, 1, 0) if abs(u[1]) < .95 else (1, 0, 0)); side /= np.linalg.norm(side)
        up, r = np.cross(side, u), r0 * (1 - .82 * i / (len(line) - 1))
        rings += [p + r * (side * math.cos(t) + up * math.sin(t)) for t in (2 * math.pi * k / n for k in range(n))]
    for i in range(len(line) - 1): # short pieces: mesh() tells inside from outside by the middle of what it is given
        s.prism(rings[i * n:(i + 1) * n], rings[(i + 1) * n:(i + 2) * n], colour, ink=0, rough=0)
    c, d = math.cos(s.a), math.sin(s.a)
    for sign in (-1, 1): # the outline, on both sides as seen from the camera
        edge = []
        for i, p in enumerate(line):
            q = s.screen(s.turn(np.array([line[max(i - 1, 0)], line[min(i + 1, len(line) - 1)]])))
            v = q[1] - q[0]; v /= np.linalg.norm(v) or 1
            r = r0 * (1 - .82 * i / (len(line) - 1)) * sign
            right, high = -v[1] * r, v[0] * r
            edge.append(p + np.array([right * c, -high * CAM[1], right * d]))
        s.line(edge, 4.2, 1.6, lift=.25)
    for i in range(2, len(line) - 2, 2): # rings in the bark, and thorns
        p, r = line[i], r0 * (1 - .82 * i / (len(line) - 1))
        a = s.r.uniform(0, 6.3)
        out = np.array([math.cos(a), .5, math.sin(a)])
        s.round(p + out * r * .6, p + out * (r + .1), r * .42, .004, colour, 5, ink=1.5)


def other_side(s, kind, t, seed):
    """Tendrils that close around whoever stands in them. kind: grow, hold or die. t: 0 to 1 through it.
    crack: only the hole they come from, which lies under the one they hold."""
    rnd = random.Random(seed)
    if kind == "crack":
        ends = [(k * 2 * math.pi / 16, rnd.uniform(.66, 1.06)) for k in range(16)]
        lay = Image.new("RGBA", (s.w, s.h)); d = ImageDraw.Draw(lay)
        for k, colour in ((1.0, (*INK, 255)), (.84, (92, 22, 24, 255)), (.66, (16, 9, 12, 255))):
            d.polygon([tuple(q) for q in s.screen(s.turn([(r * k * math.cos(a), 0, r * k * math.sin(a)) for a, r in ends]))], fill=colour)
        s.rgb[:] = np.array(lay)
        for j in range(8): # cracks that run out of it
            a = rnd.uniform(0, 6.3); b = a + rnd.uniform(-.35, .35)
            s.line([(.75 * math.cos(a), 0, .75 * math.sin(a)), (math.cos(b), 0, math.sin(b)), (1.25 * math.cos(a), 0, 1.25 * math.sin(a))], 4, .6, lift=.02)
        return
    size = {"grow": min(1, .12 + t * 1.0), "hold": 1, "die": 1 - .45 * t}[kind]
    colour = VINE if kind != "die" else tuple(tuple(int(a + (b - a) * t) for a, b in zip(x, y)) for x, y in zip(VINE, VINE_DEAD))
    for k in range(6):
        a0, twist, high = k * math.pi / 3 + rnd.uniform(-.3, .3), rnd.choice((-1, 1)) * rnd.uniform(1.7, 2.7), rnd.uniform(1.15, 2.0)
        thick, late, swing = rnd.uniform(.1, .145), rnd.uniform(0, .3), rnd.uniform(0, 6.3)
        here = max(.06, min(1, (size - late * (1 - size)) )) if kind == "grow" else size
        pull = .13 * math.sin(2 * math.pi * t + swing) if kind == "hold" else 0
        line = []
        for i in range(13):
            u = i / 12 * here
            a = a0 + twist * u ** 1.25 + pull * u * 2.2
            r = .52 * (1 - u) ** .8 + .36 + .16 * math.sin(3 * u + swing) * u - pull * u
            y = high * math.sin(min(1, u * 1.08) * math.pi * .56) + (.16 * math.sin(u * 9 + swing) * u)
            if kind == "die": y *= 1 - .75 * t; r += .35 * t * u
            line.append((r * math.cos(a), max(.03, y), r * math.sin(a)))
        tendril(s, line, thick * (1 if kind != "die" else 1 - .3 * t), colour)
        if kind != "die": # the other side shines through the bark
            for i in range(2, 9, 3):
                p, q = np.array(line[i]), np.array(line[i + 1]); s.line([p + (p * .0), (p + q) / 2, q], 2.6, .8, GLOW, .16)


WALL_BOX, TOWER_BOX = (-1.3, -3.1, 1.3, .95), (-2.35, -5.2, 2.35, 1.75)
KEEP_HALF, KEEP_TOP = 2.25, 6.4 # the height of the roof players stand on is also in scripts/lookout.lua
def battlements(s, half, y, size=.3, n=4, h=.34, colour=SLAB):
    """Merlons along the edge of a square platform."""
    for side in (-1, 1):
        for i in range(n):
            u = -half + size / 2 + i * (2 * half - size) / (n - 1)
            s.box((u, y, side * (half - size / 2)), (size, h, size), colour, ink=3.4)
            if 0 < i < n - 1: s.box((side * (half - size / 2), y, u), (size, h, size), colour, ink=3.4)


def faces(half):
    """For each of the four sides of a square block: a function from (along, height) to a point on it."""
    return [f for side in (-1, 1) for f in ((lambda u, y, k=side: (u, y, k * half)), (lambda u, y, k=side: (k * half, y, u)))]


def block_hay(s, half, y0, y1, edge):
    """Bales stacked like bricks, each tied with two ropes."""
    s.box((0, y0, 0), (2 * half, y1 - y0, 2 * half), HAY, rough=.04)
    rows = round((y1 - y0) / .58); step = (y1 - y0) / rows
    for put in faces(half):
        for i in range(rows):
            y = y0 + i * step
            if i: s.line([put(-edge, y), put(0, y + s.r.uniform(-.04, .04)), put(edge, y)], 3.6)
            n = max(1, round(2 * edge / 1.15))
            for k in range(-1, n + 1):
                u, w = -edge + (k + (.5 if i % 2 else 0)) * 2 * edge / n, 2 * edge / n
                if -edge < u < edge: s.line([put(u, y), put(u + s.r.uniform(-.03, .03), y + step)], 3.4)
                for f in (.28, .72):
                    if -edge < u + w * f < edge:
                        for lift, width, c in ((.05, 4.6, INK), (.06, 2.5, LEATHER[1])): s.line([put(u + w * f, y + .03), put(u + w * f, y + step - .03)], width, width, c, lift)
            for _ in range(int(edge * 13)): # straws
                u, v = s.r.uniform(-edge, edge - .25), y + s.r.uniform(.08, .9) * step
                s.line([put(u, v), put(u + s.r.uniform(.1, .24), v + s.r.uniform(-.05, .05))], 1.6, .5)


def block_wood(s, half, y0, y1, edge):
    """Upright planks held by two beams."""
    s.box((0, y0, 0), (2 * half, y1 - y0, 2 * half), WOOD)
    n = round(2 * edge / .34)
    for put in faces(half):
        for i in range(1, n):
            u = -edge + i * 2 * edge / n; s.line([put(u, y0), put(u + s.r.uniform(-.015, .015), y1)], 2.6)
        for _ in range(n * 2): # grain
            u, v, h = s.r.uniform(-edge, edge), s.r.uniform(y0 + .1, y1 - .7), s.r.uniform(.25, .6)
            s.line([put(u, v), put(u + .02, v + h)], 1.6, .5)
    for y in (y0 + (y1 - y0) * .16, y0 + (y1 - y0) * .78):
        s.box((0, y, 0), (2 * half + .14, .24, 2 * half + .14), PLANK, ink=4)
        for put in faces(half + .08):
            for i in range(0, n, 2): s.line([put(-edge + (i + .5) * 2 * edge / n, y + .12)] * 2, 5, 5)


def block_stone(s, half, y0, y1, edge):
    s.box((0, y0, 0), (2 * half, y1 - y0, 2 * half), STONE)
    rows = round((y1 - y0) / .38); step = (y1 - y0) / rows
    for put in faces(half):
        for i in range(1, rows + 1):
            y = y0 + i * step
            if i < rows: s.line([put(-edge, y), put(edge, y)], 2.6)
            u = -edge + (.26 if i % 2 else 0)
            while u < edge: s.line([put(u, y - step), put(u, y)], 2.2); u += .52


def turret(s, x, z, r, h, kind):
    """A round corner tower with a pointed roof. Its top is at h + 1.6."""
    c = lambda y: (x, y, z)
    ring = lambda y, k, **q: s.line([(x + k * math.cos(t), y, z + k * math.sin(t)) for t in (i * math.pi / 12 for i in range(25))], **q)
    around = lambda y, k, t: (x + k * math.cos(t), y, z + k * math.sin(t))
    if kind == "hay":
        s.round(c(0), c(h), r * 1.06, r, STRAW, 16, rough=.02)
        for i in range(1, 9):
            y = i * h / 9
            for lift, width, col in ((.05, 5, INK), (.07, 2.8, LEATHER[1])): ring(y, r * 1.06 - .04 * y / h, w0=width, w1=width, colour=col, lift=lift)
        for _ in range(110):
            t, y = s.r.uniform(0, 6.3), s.r.uniform(.1, h - .3); s.line([around(y, r * 1.05, t), around(y + s.r.uniform(.12, .3), r * 1.04, t + .04)], 1.6, .5)
        s.round(c(h - .06), c(h + 1.35), r * 1.5, .05, HAY, 16, rough=.03)
        for i in range(44): # thatch
            t, f = s.r.uniform(0, 6.3), s.r.uniform(0, .6); k = lambda g: r * 1.5 * (1 - g) + .05 * g
            s.line([around(h - .06 + 1.41 * f, k(f) * 1.01, t), around(h - .06 + 1.41 * (f + .22), k(f + .22) * 1.01, t)], 2, .7)
        for i in range(26):
            t = i * .2417; s.line([around(h - .06, r * 1.5, t), around(h - .06 - s.r.uniform(.07, .17), r * 1.52, t + .02)], 2.2, .6)
        s.round(c(h + 1.15), c(h + 1.3), .17, .14, LEATHER, 10, ink=2.6)
    elif kind == "wood":
        s.round(c(0), c(h), r, r * .96, WOOD, 16)
        for i in range(16): t = math.pi * i / 8; s.line([around(.05, r * 1.005, t), around(h, r * .97, t)], 2.3)
        for y in (.5, h * .5, h - .45): s.round(c(y), c(y + .2), r * 1.07, r * 1.06, PLANK, 16, ink=3.4)
        s.round(c(h - .05), c(h + .12), r * 1.24, r * 1.24, PLANK, 16); s.round(c(h + .1), c(h + 1.4), r * 1.36, .04, DARKWOOD, 16)
        for i in range(1, 5): # shingles
            f = i / 5; k = r * 1.36 * (1 - f) + .04 * f; ring(h + .1 + 1.3 * f, k * 1.01, w0=2.6)
            for j in range(16 - i * 2): t = 2 * math.pi * (j + i * .5) / (16 - i * 2); s.line([around(h + .1 + 1.3 * f, k * 1.01, t), around(h + .1 + 1.3 * (f - .2), (k + r * .264) * 1.01, t)], 2)
        s.round(c(h + 1.35), c(h + 1.6), .06, .05, PALE, 8, ink=2.4)
    else:
        gold = kind == "gold"
        s.round(c(0), c(.34), .78, .73, SLAB, 16); s.round(c(.3), c(h), .64, .61, STONE, 16)
        for i in range(1, 12): ring(.3 + i * .39, .635, w0=2.4)
        if gold: s.round(c(h * .5), c(h * .5 + .2), .7, .7, GOLD, 16, ink=3.4)
        s.round(c(h - .04), c(h + .2), .78, .78, GOLD if gold else SLAB, 16); s.round(c(h + .18), c(h + 1.4), .84, .03, GOLD if gold else RED, 16)
        if gold: # tiles on the golden roof
            for i in range(1, 5): f = i / 5; ring(h + .18 + 1.22 * f, .84 * (1 - f) + .03, w0=2.4)
        s.round(c(h + 1.35), c(h + 1.57), .06, .06, GOLD, 8, ink=2.4)
        if gold: s.round(c(h + 1.5), c(h + 1.72), .13, .03, RED, 8, ink=2.4)


# What each level of the Keep is made of: the lower block, the turrets, the upper tower, merlons, ledges, and their colours
KEEPS = {
    "hay": (block_hay, "hay", block_hay, HAY, PLANK), "mixed": (block_hay, "wood", block_wood, PLANK, PLANK),
    "wood": (block_wood, "wood", block_wood, PLANK, PALE), "stone": (block_stone, "stone", block_stone, SLAB, SLAB), "gold": (block_stone, "gold", block_stone, SLAB, GOLD),
}


def keep(s, mat):
    """The Keep: a big square tower with four round turrets, and a broad tower on top whose roof has room for four players. Door to the south."""
    shadow(s, 3.1)
    lower, towers, upper, merlon, ledge = KEEPS[mat]
    half, top, roof, rich = KEEP_HALF, 4.1, KEEP_TOP, mat in ("stone", "gold")
    s.box((0, 0, 0), (2 * half + .4, .34, 2 * half + .4), SLAB if rich else PLANK if mat == "wood" else DARKWOOD)
    lower(s, half, .3, top, half - .62)
    s.box((0, top, 0), (2 * half + .36, .22, 2 * half + .36), ledge)
    battlements(s, half + .17, top + .22, .34, 7, .38, merlon)
    for x in (-1, 1):
        for z in (-1, 1):
            turret(s, x * half, z * half, .64, 4.7, towers)
            for y in (1.5, 3.2): # arrow slits
                k = .655 if rich else .69
                s.line([(x * (half + k), y, z * half), (x * (half + k), y + .6, z * half)], 9, 9, INK, .12); s.line([(x * half, y, z * (half + k)), (x * half, y + .6, z * (half + k))], 9, 9, INK, .12)
    b = 1.55 # half of the upper tower
    upper(s, b, top + .22, roof - .2, b)
    for put in faces(b + (.02 if rich else .1)):
        for u in (-.85, 0, .85): s.line([put(u, top + .8), put(u, top + 1.4)], 9, 9, INK, .12)
    s.box((0, roof - .2, 0), (2 * b + .4, .2, 2 * b + .4), ledge)
    for i in range(1, 5): # the floor the players stand on
        u = -b - .1 + i * .66; s.line([(u, roof, -b), (u, roof, b)], 1.8)
        if rich: s.line([(-b, roof, u), (b, roof, u)], 1.8)
    battlements(s, b + .19, roof, .32, 6, .34, merlon)
    if mat == "gold": # a gilded cap on every corner of both platforms
        for h, y in ((half + .02, top + .6), (b + .04, roof + .34)):
            for x in (-1, 1):
                for z in (-1, 1): s.round((x * h, y, z * h), (x * h, y + .3, z * h), .17, .03, GOLD, 8, ink=2.8)
    s.flag(0, roof, 0, 1.7)
    d = -half - (.02 if rich else .1)
    s.plate([(-.72, .34, d), (-.72, 1.7, d), (-.46, 2.14, d), (0, 2.32, d), (.46, 2.14, d), (.72, 1.7, d), (.72, .34, d)], (0, 0, -.08), DARKWOOD if mat == "wood" else WOOD, 4.4)
    for u in (-.45, -.15, .15, .45): s.line([(u, .36, d - .09), (u, 2.1 - abs(u) * .5, d - .09)], 2.4, 2.4, INK, .1)
    for y in (.75, 1.5): s.line([(-.68, y, d - .1), (.68, y, d - .1)], 8, 8, (GOLD if mat == "gold" else IRON if rich or mat == "wood" else LEATHER)[1], .12)
    s.round((.5, 1.1, d - .1), (.5, 1.1, d - .16), .08, .08, GOLD, 10, ink=2.4)
    step = SLAB if rich else PLANK
    s.box((0, 0, d - .5), (1.9, .18, .7), step, ink=3.6); s.box((0, .16, d - .36), (1.6, .16, .42), step, ink=3.4)
    if mat == "hay": return s.tufts(half + .2, half + .2, 26)
    for x, z in ((0, 1), (1, 0), (-1, 0)): # long banners on the other sides
        e, low = half + (.03 if rich else .12), 0 if rich else .75
        p = [(x * e + z * u, y, z * e + x * u) for u, y in ((-.52, 3.75), (.52, 3.75), (.52, 1.65 + low), (0, 1.2 + low), (-.52, 1.65 + low))]
        s.plate(p, (x * .05, 0, z * .05), RED, 3.8)
        m = lambda u, y: (x * (e + .07) + z * u, y, z * (e + .07) + x * u)
        s.line([m(0, 3.35), m(0, 1.95 + low)], 9, 9, GOLD[1], .12); s.line([m(-.32, 2.9 + low * .25), m(.32, 2.9 + low * .25)], 9, 9, GOLD[1], .12)
        if mat == "gold": s.line([m(-.45, 3.68), m(-.45, 1.72), m(0, 1.34), m(.45, 1.72), m(.45, 3.68)], 6, 6, GOLD[1], .12)


def keep_ruin(s, mat):
    shadow(s, 3.1)
    wall, slab, roof = {"hay": (HAY, DARKWOOD, STRAW), "wood": (WOOD, PLANK, DARKWOOD), "stone": (STONE, SLAB, RED)}[mat]
    s.box((0, 0, 0), (4.9, .34, 4.9), slab)
    for x, z, w, d, h in ((-1.95, 0, .6, 3.4, 1.5), (0, 1.95, 3.2, .6, .9), (1.95, .7, .6, 1.8, 2.1), (1.0, -1.95, 1.3, .6, .8), (-.3, -.2, 1.5, .5, 1.1)):
        s.box((x, .3, z), (w, h, d), wall, rough=.11); s.box((x, .3 + h * .8, z * .92), (w * .8, h * .5, d * .45), wall, rough=.12)
    for x, z, h in ((-1, -1, 1.4), (1, -1, .8), (1, 1, 2.9), (-1, 1, 2.0)):
        s.round((x * 2.25, 0, z * 2.25), (x * 2.25, h, z * 2.25), .73, .62, STRAW if mat == "hay" else wall, 14, rough=.06, colours={1: PALE} if mat == "wood" else {})
    if mat == "stone": rubble(s, [(s.r.uniform(-2.9, 2.9), 0, s.r.uniform(-2.9, 2.9), s.r.uniform(.35, .7), s.r.uniform(.22, .48), s.r.uniform(.35, .6)) for _ in range(38)])
    elif mat == "hay":
        for _ in range(9): bale(s, s.r.uniform(-2.6, 2.6), 0, s.r.uniform(-2.6, 2.6), s.r.uniform(.6, .95), .4, .55, s.r.uniform(-1.5, 1.5), s.r.uniform(-.15, .15), STRAW)
        for _ in range(60):
            x, z = s.r.uniform(-3, 3), s.r.uniform(-3, 3); s.line([(x, .04, z), (x + s.r.uniform(-.35, .35), .06, z + s.r.uniform(-.3, .3))], 2, .6)
    else:
        for _ in range(17):
            x, z, t, n = s.r.uniform(-2.3, 2.3), s.r.uniform(-2.3, 2.3), s.r.uniform(0, 6.3), s.r.uniform(.5, .95)
            s.beam((x - n * math.cos(t), .1, z - n * math.sin(t)), (x + n * math.cos(t), s.r.uniform(.15, .9), z + n * math.sin(t)), .2, s.r.choice((WOOD, PLANK, DARKWOOD)))
    s.beam((-1.4, .4, -.9), (1.3, 1.3, .8), .24, WOOD); s.beam((.3, .34, 1.5), (2.0, .8, -1.3), .2, DARKWOOD); s.beam((-1.6, .34, 1.2), (.2, .7, 1.5), .17, WOOD)
    s.round((-.5, .34, .5), (.5, .8, 1.1), .72, .06, roof, 14)


def coins(s, spots):
    for x, y, z in spots: s.round((x, y, z), (x + s.r.uniform(-.02, .02), y + .05, z), .1, .1, GOLD, 9, ink=2)


def treasury(s):
    """The treasure box: a big chest with iron bands on a stone step, and a few coins that did not fit."""
    shadow(s, .95)
    s.box((0, 0, 0), (1.9, .2, 1.5), SLAB)
    s.box((0, .2, 0), (1.5, .62, 1.0), WOOD)
    lid = [(-.5, .84), (-.44, 1.06), (-.24, 1.22), (0, 1.27), (.24, 1.22), (.44, 1.06), (.5, .84)]
    s.prism([(-.77, y, z * 1.04) for z, y in lid], [(.77, y, z * 1.04) for z, y in lid], PLANK)
    for side in (-1, 1):
        for y in (.41, .62): s.line([(-.75, y, side * .5), (.75, y, side * .5)], 2.3)
    for u in (-.52, .52): # bands all the way around
        s.prism([(u - .07, y * 1.0 + .03, z * 1.1) for z, y in lid], [(u + .07, y + .03, z * 1.1) for z, y in lid], IRON, ink=3)
        for side in (-1, 1): s.box((u, .2, side * .51), (.15, .64, .05), IRON, ink=3)
    for side in (-1, 1): s.box((side * .76, .2, 0), (.05, .62, .2), IRON, ink=3)
    for side in (-1, 1):
        s.box((0, .62, side * .54), (.3, .36, .1), GOLD, ink=3.4)
        s.line([(0, .84, side * .61), (0, .72, side * .61)], 6, 4, INK, .1)
    coins(s, [(s.r.uniform(-.85, .85), .2, sd * s.r.uniform(.58, .7)) for sd in (-1, 1) for _ in range(6)] + [(.5, .25, .62), (-.45, .25, -.63)])


def treasury_ruin(s):
    shadow(s, .9)
    s.box((0, 0, 0), (1.9, .2, 1.5), SLAB)
    s.box((-.2, .2, 0), (.9, .24, .9), DARKWOOD, .2, rough=.06)
    s.beam((-.8, .25, -.4), (.5, .6, .3), .15, WOOD); s.beam((.1, .22, .6), (.85, .35, -.5), .14, PLANK); s.beam((-.6, .24, .55), (.2, .3, .65), .12, WOOD)
    s.box((.55, .2, .1), (.5, .1, .7), PLANK, .7, .5); s.round((.3, .24, -.5), (.62, .26, -.55), .05, .05, IRON, 6)


def palisade(s, half, h, gap=0, left=1.0):
    """A square of short stakes, with an opening to the south. left: the share that still stands."""
    n = round(2 * half / .3)
    for i in range(n + 1):
        u = -half + i * 2 * half / n
        for x, z in ((u, -half), (u, half), (-half, u), (half, u)):
            if (abs(x) == half and z == u and abs(u) == half) or (z == -half and abs(x) < gap) or s.r.random() > left: continue # a corner only once
            stake(s, x, z, h * s.r.uniform(.92, 1.06) * (1 if left == 1 else s.r.uniform(.4, 1)), .125, cut=left < 1)
    if left == 1:
        for x in (-half, half): s.box((x, h * .55, 0), (.09, .12, 2 * half), PLANK, ink=2.8)
        s.box((0, h * .55, half), (2 * half, .12, .09), PLANK, ink=2.8)
        for x in (-1, 1): s.box((x * (half + gap) / 2, h * .55, -half), (half - gap, .12, .09), PLANK, ink=2.8)


def coin_sign(s, x, y, z):
    s.round((x, y, z), (x, y, z - .07), .2, .2, GOLD, 16, ink=3); s.line([(x, y + .09, z - .08), (x, y - .09, z - .08)], 5, 5, INK, .1)


def treasury_hut(s):
    """Level 2 of the treasure box: a small wooden hut inside a palisade. Door to the south."""
    shadow(s, 1.65)
    w, d, low, top = .92, .78, 1.3, 2.25
    s.box((0, 0, .12), (2 * w + .2, .14, 2 * d + .2), DARKWOOD)
    s.box((0, .12, .12), (2 * w, low - .12, 2 * d), WOOD)
    for side in (-1, 1): # planks, and a gable at both ends
        for i in range(1, 7): x = -w + i * 2 * w / 7; s.line([(x, .14, .12 + side * d), (x, low, .12 + side * d)], 2.4)
        for i in range(1, 6): z = .12 - d + i * 2 * d / 6; s.line([(side * w, .14, z), (side * w, low, z)], 2.4)
        for z in (-1, 1): s.box((side * w, .1, .12 + z * d), (.17, low - .05, .17), PLANK, ink=3.2)
    s.prism([(-w, low, .12 - d), (-w, top, .12), (-w, low, .12 + d)], [(w, low, .12 - d), (w, top, .12), (w, low, .12 + d)], PLANK)
    for z in (-1, 1): # the roof, as in gable()
        at = lambda x, f, up=0: (x, top + .1 + up - f * (top - low + .22), .12 + z * f * (d + .24))
        s.prism([at(-w - .22, 0), at(-w - .22, 1), at(w + .22, 1), at(w + .22, 0)], [at(-w - .22, 0, .1), at(-w - .22, 1, .1), at(w + .22, 1, .1), at(w + .22, 0, .1)], DARKWOOD)
        for i in range(1, 5):
            s.line([at(-w - .22, i / 5, .1), at(w + .22, i / 5, .1)], 2.6)
            for j in range(9): x = -w - .1 + (j + .5 * (i % 2)) * .25; s.line([at(x, i / 5, .1), at(x, (i + 1) / 5, .1)], 1.9)
    s.box((0, top + .1, .12), (2 * w + .5, .13, .16), PLANK, ink=3)
    f = .12 - d
    s.box((0, .12, f - .03), (.62, .95, .07), DARKWOOD, ink=3.6)
    for y in (.38, .82): s.box((0, y, f - .05), (.64, .09, .08), IRON, ink=2.6)
    s.box((.17, .55, f - .09), (.15, .17, .07), GOLD, ink=2.6)
    coin_sign(s, 0, 1.53, f - .01)
    s.box((1.08, 0, -.55), (.42, .34, .34), WOOD, .3, ink=3.2); s.box((1.08, .33, -.55), (.44, .1, .36), PLANK, .3, ink=3)
    coins(s, [(s.r.uniform(-.6, .6), .02, s.r.uniform(-1.2, -.85)) for _ in range(7)] + [(1.05, .43, -.55), (1.14, .43, -.5)])
    palisade(s, 1.45, .95, .55)
    s.tufts(1.55, 1.55, 14)


def gilding(s, w, d, top, pins):
    """Golden caps on the corner pillars of a building, and with pins small spires above them."""
    for x in (-1, 1):
        for z in (-1, 1):
            s.box((x * w, .2, z * d), (.42, .16, .42), GOLD, ink=3); s.box((x * w, top - .22, z * d), (.42, .16, .42), GOLD, ink=3)
            if pins: s.round((x * (w + .06), top, z * (d + .06)), (x * (w + .06), top + .2, z * (d + .06)), .13, .11, GOLD, 10, ink=2.6); s.round((x * (w + .06), top + .18, z * (d + .06)), (x * (w + .06), top + .5, z * (d + .06)), .1, .02, GOLD, 10, ink=2.6)


def treasury_stone(s, rich=False):
    """Level 3: a stone strongroom with an iron door, barred windows and a tiled roof. rich, level 4: gilded, like the last level of the Keep."""
    shadow(s, 1.65)
    half, low, top = 1.14, 1.95, 3.0
    s.box((0, 0, 0), (2.9, .22, 2.9), SLAB)
    block_stone(s, half, .2, low, half)
    for x in (-1, 1):
        for z in (-1, 1): s.box((x * half, .2, z * half), (.36, low - .1, .36), SLAB, ink=3.8)
    s.box((0, low, 0), (2 * half + .42, .17, 2 * half + .42), SLAB)
    e, y0 = half + .16, low + .16
    ring = lambda k, y: [(-k, y, -k), (k, y, -k), (k, y, k), (-k, y, k)]
    s.prism(ring(e, y0), ring(.1, top), GOLD if rich else RED)
    for i in range(1, 6): # tiles
        g, k = i / 6, lambda g: e + (.1 - e) * g
        s.line([(x, y0 + (top - y0) * g, z) for x, _, z in ring(k(g), 0) + ring(k(g), 0)[:1]], 2.4)
        for j in range(7 - i):
            u, b = ((j + .5) / (7 - i) * 2 - 1), (i - 1) / 6
            for x, z in ((0, -1), (0, 1), (-1, 0), (1, 0)):
                p = lambda h: ((x or u) * k(h), y0 + (top - y0) * h, (z or u) * k(h)); s.line([p(b), p(g)], 1.9)
    s.round((0, top - .06, 0), (0, top + .12, 0), .13, .1, GOLD, 10, ink=2.8); s.round((0, top + .1, 0), (0, top + .34, 0), .1, .02, RED if rich else GOLD, 10, ink=2.6)
    if rich: gilding(s, half + .1, half + .1, low + .14, half)
    d = -half
    s.plate([(-.4, .22, d - .02), (-.4, 1.2, d - .02), (-.22, 1.43, d - .02), (0, 1.5, d - .02), (.22, 1.43, d - .02), (.4, 1.2, d - .02), (.4, .22, d - .02)], (0, 0, -.08), IRON, 4.2)
    for y in (.5, .95): s.box((0, y, d - .09), (.78, .1, .05), GOLD if rich else STEEL, ink=2.4)
    for x in (-.3, .3):
        for y in (.35, .75, 1.18): s.line([(x, y, d - .11)] * 2, 5, 5, INK, .1)
    s.box((.12, .66, d - .11), (.2, .22, .07), GOLD, ink=2.8); s.line([(.12, .8, d - .2), (.12, .72, d - .2)], 5, 3, INK, .1)
    coin_sign(s, 0, 1.72, d - .01)
    for x, z in ((1, 0), (-1, 0), (0, 1)): # barred windows
        at = lambda u, y, o: (x * (half + o) + z * u, y, z * (half + o) + x * u)
        s.plate([at(-.3, .95, .01), at(.3, .95, .01), at(.3, 1.45, .01), at(-.3, 1.45, .01)], (x * .03, 0, z * .03), (INK,) * 3, 3.6)
        for u in (-.15, 0, .15): s.line([at(u, .95, .05), at(u, 1.45, .05)], 5, 5, (GOLD if rich else IRON)[0], .12)
    s.box((0, 0, d - .5), (1.1, .12, .5), SLAB, ink=3.4)
    coins(s, [(s.r.uniform(-.9, .9), .22, s.r.choice((-1, 1)) * s.r.uniform(1.25, 1.38)) for _ in range(9)])
    s.tufts(1.5, 1.5, 12)


def treasury_hut_ruin(s):
    shadow(s, 1.6)
    s.box((0, 0, .12), (2.0, .14, 1.75), DARKWOOD)
    for x, z, w, d, h in ((-.85, .1, .14, 1.3, .55), (.1, .88, 1.4, .14, .8), (.88, .5, .14, .6, .35)): s.box((x, .12, z), (w, h, d), WOOD, rough=.08)
    for a, b, k, c in (((-.9, .15, -.5), (.6, .7, .5), .16, PLANK), ((.9, .15, -.6), (-.3, .5, .6), .15, WOOD), ((-.5, .14, .9), (1.0, .3, .1), .14, DARKWOOD), ((-1.1, .1, .8), (-.1, .9, .3), .13, PLANK)): s.beam(a, b, k, c)
    palisade(s, 1.45, .8, .55, .55)
    s.beam((-1.5, .1, -1.0), (-.6, .14, -1.45), .18, WOOD); s.tufts(1.5, 1.5, 12)


def treasury_stone_ruin(s, rich=False):
    shadow(s, 1.6)
    s.box((0, 0, 0), (2.9, .22, 2.9), SLAB)
    for x, z, w, d, h in ((-1.0, .2, .4, 1.7, 1.0), (.2, 1.0, 2.0, .4, .7), (1.0, .2, .4, 1.0, .45), (-.8, -1.0, .8, .4, .5)): s.box((x, .2, z), (w, h, d), STONE, rough=.1)
    rubble(s, [(s.r.uniform(-1.3, 1.3), .2, s.r.uniform(-1.3, 1.3), s.r.uniform(.3, .5), s.r.uniform(.2, .36), s.r.uniform(.3, .45)) for _ in range(16)])
    s.box((.35, .2, -.55), (.8, .1, 1.1), IRON, .5, .3); s.round((-.3, .3, .3), (.3, .75, .1), .55, .06, GOLD if rich else RED, 4)


def gable(s, w, d, low, top, colour, over=.22):
    """A roof on walls of half width w and half depth d, with rows of shingles. The ridge runs along x."""
    for z in (-1, 1):
        at = lambda x, f, up=0: (x, top + .1 + up - f * (top - low + .22), z * f * (d + .24))
        s.prism([at(-w - over, 0), at(-w - over, 1), at(w + over, 1), at(w + over, 0)], [at(-w - over, 0, .1), at(-w - over, 1, .1), at(w + over, 1, .1), at(w + over, 0, .1)], colour)
        n = round((2 * w + 2 * over) / .25)
        for i in range(1, 5):
            s.line([at(-w - over, i / 5, .1), at(w + over, i / 5, .1)], 2.6)
            for j in range(n): x = -w - over + (j + .5 * (i % 2)) * .25; s.line([at(x, i / 5, .1), at(x, (i + 1) / 5, .1)], 1.9)
    s.box((0, top + .1, 0), (2 * w + 2 * over + .06, .13, .16), PLANK, ink=3)


def crate(s, x, y, z, size, turn=0, colour=PLANK):
    at = s.box((x, y, z), (size, size * .9, size), colour, turn, ink=3.6)
    h, e = size * .9, size / 2 - .05
    for side in (-1, 1): # a frame and a diagonal board on every side
        for put in (lambda u, v: at(u, v, side * size / 2), lambda u, v: at(side * size / 2, v, u)):
            s.line([put(-e, .06), put(e, .06), put(e, h - .06), put(-e, h - .06), put(-e, .06)], 2.4); s.line([put(-e, .06), put(e, h - .06)], 3)


def barrel(s, x, z, r=.24, h=.62, y=0):
    s.round((x, y, z), (x, y + h / 2, z), r * .86, r, WOOD, 12, ink=3); s.round((x, y + h / 2, z), (x, y + h, z), r, r * .86, WOOD, 12, ink=3, colours={1: PALE})
    for v in (.16, h - .2): s.round((x, y + v, z), (x, y + v + .06, z), r * 1.0, r * 1.0, IRON, 12, ink=2.2)


def logs(s, x, y, z, long, rows=2, r=.11):
    """A stack of logs that lie along x."""
    for i in range(rows):
        for j in range(rows - i + 1):
            c = (y + r + i * r * 1.75, z + (j - (rows - i) / 2) * r * 2.05); s.round((x - long / 2, *c), (x + long / 2, *c), r, r, WOOD, 9, ink=2.8, colours={0: PALE, 1: PALE})


def storage(s):
    """The storage box: crates, a barrel and a stack of logs on a pallet."""
    shadow(s, .95)
    s.box((0, 0, 0), (1.7, .14, 1.4), DARKWOOD)
    crate(s, -.38, .14, .2, .72, .06); crate(s, .42, .14, .26, .6, -.1, WOOD); crate(s, -.3, .79, .2, .5, .3, PALE)
    barrel(s, .5, -.36, y=.14); logs(s, -.34, .14, -.42, .8)
    s.tufts(.85, .72, 7)


def storage_ruin(s):
    shadow(s, .95)
    s.box((0, 0, 0), (1.7, .14, 1.4), DARKWOOD, rough=.05)
    for a, b, k, c in (((-.7, .18, .3), (.4, .5, .5), .14, PLANK), ((.7, .18, -.4), (-.2, .36, .4), .12, PALE), ((-.6, .17, -.5), (.3, .24, -.3), .13, WOOD)): s.beam(a, b, k, c)
    s.box((-.45, .14, -.1), (.5, .2, .45), PLANK, .4, rough=.06); s.round((.35, .24, .45), (.72, .26, .2), .2, .22, WOOD, 10, ink=3)
    s.tufts(.85, .72, 7)


def storage_barn(s):
    """Level 2: a wooden barn, open to the south, with everything stacked inside and a fence of rails."""
    shadow(s, 1.5)
    w, d, low, top = 1.2, .85, 1.3, 2.15
    s.box((0, 0, 0), (2 * w + .1, .12, 2 * d + .1), DARKWOOD)
    s.box((0, .1, d - .05), (2 * w, low - .1, .1), WOOD)
    for x in (-1, 1): s.box((x * (w - .05), .1, 0), (.1, low - .1, 2 * d), WOOD)
    for i in range(1, 9): x = -w + i * 2 * w / 9; s.line([(x, .12, d + .01), (x, low, d + .01)], 2.4)
    for i in range(1, 6):
        for x in (-1, 1): z = -d + i * 2 * d / 6; s.line([(x * (w + .005), .12, z), (x * (w + .005), low, z)], 2.4)
    for x in (-1, 0, 1):
        s.box((x * w, .08, -d), (.16, low, .16), PLANK, ink=3.2)
        if x: s.box((x * w, .08, d), (.16, low, .16), PLANK, ink=3.2)
    s.box((0, low - .12, -d), (2 * w, .15, .14), PLANK, ink=3.2)
    logs(s, -.62, .12, -.3, .95, 4, .12); crate(s, .35, .12, -.25, .5, .1, PALE); crate(s, .82, .12, -.1, .55, -.1)
    bale(s, .6, .12, .45, .9, .5, .5)
    for x in (-w, w): s.prism([(x - .04, low, -d), (x - .04, top, 0), (x - .04, low, d)], [(x + .04, low, -d), (x + .04, top, 0), (x + .04, low, d)], PLANK)
    gable(s, w, d, low, top, HAY)
    for x in (-1.5, 1.5): # a fence of rails at both ends
        for z in (-1.25, 0, 1.25): s.round((x, 0, z), (x, .62, z), .075, .07, WOOD, 8, ink=3, colours={1: PALE})
        for y in (.24, .46): s.box((x, y, 0), (.07, .1, 2.6), PLANK, ink=2.8)
    barrel(s, .95, -1.25); barrel(s, -1.0, -1.25, .2, .5)
    s.tufts(1.5, 1.35, 14)


def storage_barn_ruin(s):
    shadow(s, 1.5)
    s.box((0, 0, 0), (2.5, .12, 1.8), DARKWOOD)
    s.box((-.5, .1, .8), (1.3, .7, .1), WOOD, rough=.08); s.box((1.15, .1, .2), (.1, .5, .9), WOOD, rough=.08)
    for a, b, k, c in (((-1.1, .12, -.7), (.5, .6, .6), .15, PLANK), ((1.1, .12, -.8), (-.2, .4, .3), .14, WOOD), ((-.9, .1, .4), (.9, .3, -.2), .13, DARKWOOD)): s.beam(a, b, k, c)
    bale(s, .3, .12, .35, .8, .36, .5, .5, .1, STRAW); logs(s, -.5, .12, -.6, .8, 1)
    for x, z, h in ((-1.5, -1.25, .5), (-1.5, 1.25, .3), (1.5, 0, .6), (1.5, 1.25, .25)): s.round((x, 0, z), (x, h, z), .075, .07, WOOD, 8, ink=3, colours={1: PALE})
    s.tufts(1.5, 1.35, 14)


def storage_stone(s, rich=False):
    """Level 3: a stone warehouse with a tiled roof and big double doors. rich, level 4: gilded, like the last level of the Keep."""
    shadow(s, 1.65)
    w, d, low, top = 1.3, 1.0, 1.55, 2.6
    s.box((0, 0, 0), (2 * w + .36, .2, 2 * d + .5), SLAB)
    courses(s, 0, .2, 0, 2 * w, low - .2, 2 * d, 4, 2)
    for x in (-1, 1):
        for z in (-1, 1): s.box((x * w, .2, z * d), (.3, low - .2, .3), SLAB, ink=3.6)
    s.prism([(-w, low, -d), (-w, top, 0), (-w, low, d)], [(w, low, -d), (w, top, 0), (w, low, d)], STONE)
    gable(s, w, d, low, top, GOLD if rich else RED, .16)
    if rich:
        gilding(s, w, d, .2 + low - .2, None)
        for x in (-1, 1): s.round((x * (w + .1), top - .02, 0), (x * (w + .1), top + .16, 0), .13, .1, GOLD, 10, ink=2.8); s.round((x * (w + .1), top + .14, 0), (x * (w + .1), top + .4, 0), .1, .02, RED, 10, ink=2.6)
    f = -d
    s.box((0, .2, f - .02), (1.16, 1.08, .09), DARKWOOD, ink=3.8)
    for x in (-.29, .29):
        for u in (-.14, .0, .14): s.line([(x + u, .24, f - .075), (x + u, 1.24, f - .075)], 2)
        for y in (.42, .98): s.box((x, y, f - .05), (.5, .09, .08), GOLD if rich else IRON, ink=2.4)
    s.line([(0, .2, f - .08), (0, 1.28, f - .08)], 4.4, 4.4, INK, .1); s.box((0, 1.28, f - .03), (1.4, .16, .14), GOLD if rich else SLAB, ink=3.4)
    for x in (-1, 1): # crates and a barrel by the doors, loopholes in the gables
        s.line([(x * (w + .01), low + .25, 0), (x * (w + .01), low + .6, 0)], 9, 9, INK, .12); s.line([(x * (w + .01), .8, 0), (x * (w + .01), 1.2, 0)], 9, 9, INK, .12)
    crate(s, 1.0, .2, -1.18, .42, .15); barrel(s, -1.0, -1.18, .2, .5, .2)
    for x in (-.7, 0, .7): s.line([(x, .85, d + .01), (x, 1.2, d + .01)], 9, 9, INK, .12)
    s.tufts(1.5, 1.3, 12)


def storage_stone_ruin(s, rich=False):
    shadow(s, 1.65)
    s.box((0, 0, 0), (2.96, .2, 2.5), SLAB)
    for x, z, a, b, h in ((-1.2, .1, .35, 1.6, .9), (.3, .9, 2.0, .35, 1.2), (1.2, -.3, .35, .9, .5), (-.8, -.95, .7, .35, .4)): s.box((x, .2, z), (a, h, b), STONE, rough=.1)
    rubble(s, [(s.r.uniform(-1.3, 1.3), .2, s.r.uniform(-1.1, 1.1), s.r.uniform(.3, .5), s.r.uniform(.2, .36), s.r.uniform(.3, .45)) for _ in range(13)])
    s.box((.2, .22, -.2), (1.3, .1, .8), GOLD if rich else RED, .4, .25); s.beam((-.9, .2, -.6), (.6, .9, .6), .15, WOOD); crate(s, .9, .2, .3, .42, .5)


def keep_ring(s):
    """Two rings of worn cobbles around the Keep. A drawing of its own, under everybody's feet, seen exactly like the Keep."""
    for radius, n, deep in ((3.22, 26, .5), (2.6, 21, .54)):
        for i in range(n):
            gone, top, wob = s.r.random() < .14, s.r.choice((STONE, SLAB, STONE, ((156, 148, 136), (130, 124, 115), (90, 86, 82)))), [s.r.uniform(-.05, .05) for _ in range(6)]
            if gone: continue
            a, b = 2 * math.pi * (i + .06) / n, 2 * math.pi * (i + .94) / n
            outline = [(t, radius + k * deep / 2 + w) for (t, k), w in zip(((a, -1), ((a + b) / 2, -1), (b, -1), (b, 1), ((a + b) / 2, 1.1), (a, 1)), wob)]
            s.plate([(r * math.cos(t), 0, r * math.sin(t)) for t, r in outline], (0, .05, 0), top, 3.2)


def stall(s, turned=0):
    """The sales stall: a counter with goods under a striped awning. Sells to the south."""
    s.a += turned
    shadow(s, 1.35)
    for x in (-1.25, 1.25):
        s.beam((x, 0, -.55), (x, 2.0, -.55), .14, WOOD); s.beam((x, 0, .6), (x, 2.5, .6), .14, WOOD)
    s.box((0, 0, -.3), (2.5, .82, .62), PLANK)
    for side, z in ((-1, -.62), (1, .02)):
        for i in range(1, 8): s.line([(-1.25 + i * .3125, .03, z), (-1.25 + i * .3125, .8, z)], 2.4)
    s.box((0, .8, -.34), (2.75, .1, .84), PALE)
    s.box((0, 0, .62), (2.5, 1.35, .1), DARKWOOD)
    for i in range(7): # the awning: stripes, each with a round hem
        a, b = -1.47 + i * .42, -1.47 + (i + 1) * .42
        c = RED if i % 2 == 0 else ((226, 212, 180), (200, 184, 150), (150, 134, 106))
        s.prism([(a, 2.0, -.95), (b, 2.0, -.95), (b, 2.62, .75), (a, 2.62, .75)], [(a, 2.06, -.95), (b, 2.06, -.95), (b, 2.68, .75), (a, 2.68, .75)], c, ink=3.4)
        m = (a + b) / 2
        s.plate([(a, 2.04, -.97), (b, 2.04, -.97), (b, 1.84, -.97), (m, 1.72, -.97), (a, 1.84, -.97)], (0, 0, .03), c, 3)
        s.plate([(a, 2.64, .76), (b, 2.64, .76), (b, 2.44, .76), (m, 2.32, .76), (a, 2.44, .76)], (0, 0, .03), c, 3)
    for y, x in ((.98, -.95), (.98, -.7), (1.17, -.83)): s.round((x, y, -.66), (x, y, -.02), .11, .11, PALE, 9, ink=3)   # logs
    for x, z, r in ((-.3, -.45, .17), (-.02, -.3, .2), (-.2, -.15, .15)): s.round((x, .9, z), (x + .03, .9 + r * 1.5, z), r, r * .55, STONE, 6, rough=.03, ink=3.2)  # rocks
    for i in range(6): s.line([(.3 + i * .05, .92, -.4), (.24 + i * .08, 1.42, -.4 + .05 * (i % 3))], 4, 2, HAY[1], .1) # grass
    s.box((.85, .9, -.3), (.42, .3, .36), ((224, 224, 226), (192, 194, 200), (142, 146, 156)), .3, ink=3.2) # marble
    coins(s, [(.62, .9, -.6), (.66, .95, -.6), (.5, .9, -.62)])
    s.box((1.5, 0, -.75), (.5, .46, .5), WOOD, .3); s.box((-1.55, 0, -.7), (.44, .5, .44), PLANK, -.25)
    s.round((0, 1.62, .55), (0, 1.62, .49), .28, .28, GOLD, 16, ink=3.4); s.line([(-.08, 1.62, .46), (.08, 1.62, .46)], 5, 5, INK, .1)


def smoker(s):
    """The Cosy Hearth: a ring of stones with embers, and food hanging above it on a frame of three poles. The game adds the flame."""
    shadow(s, .95)
    ring_wall(s, 1.0, .9, 0, .5, 2, n=18)
    s.round((0, .48, 0), (0, .6, 0), 1.0, .98, SLAB, 18, ink=3.6); s.round((0, .59, 0), (0, .62, 0), .68, .68, SOOT, 16, ink=3); s.round((0, .61, 0), (0, .64, 0), .5, .46, EMBER, 12, ink=2)
    for k in range(9):
        t = k * .7; s.line([(.3 * math.cos(t), .65, .3 * math.sin(t)), (.42 * math.cos(t + .4), .65, .42 * math.sin(t + .4))], 5, 2, (236, 150, 52), .08)
    feet = [(1.1 * math.cos(t), 1.1 * math.sin(t)) for t in (.35, .35 + 2 * math.pi / 3, .35 + 4 * math.pi / 3)]
    for x, z in feet: s.beam((x, 0, z), (-x * .12, 2.75, -z * .12), .12, DARKWOOD, ink=3.4)
    s.round((0, 2.38, 0), (0, 2.56, 0), .2, .17, PALE, 10, ink=2.6)
    at = [(x * .42, z * .42) for x, z in feet]
    for (x, z), (u, w) in zip(at, at[1:] + at[:1]): s.beam((x, 1.72, z), (u, 1.72, w), .07, WOOD, ink=3)
    meat = ((178, 96, 74), (142, 68, 54), (98, 44, 38))
    for i, ((x, z), (u, w)) in enumerate(zip(at, at[1:] + at[:1])):
        for f in (.28, .7):
            a, b = x + (u - x) * f, z + (w - z) * f
            s.line([(a, 1.72, b), (a, 1.5, b)], 2.4)
            s.round((a, 1.52, b), (a, 1.3, b), .05, .12, meat if i != 1 else HAY, 8, ink=2.8); s.round((a, 1.3, b), (a, 1.12, b), .12, .04, meat if i != 1 else HAY, 8, ink=2.8)


JOBS = {}
for m, (mat, fn) in enumerate((("hay", wall_hay), ("wood", wall_wood), ("stone", wall_stone))):
    for k, kind in enumerate(("full", "hurt", "broken", "post", "gate", "open")):
        JOBS[f"wall_{mat}_{kind}"] = (fn, (kind,), WALL_BOX, 4, 10 * m + k + 1) # the same from both sides: 4 views are enough
for k, fn in enumerate((ballista, bombard, pylon, sawkeep, ruins)): JOBS["tower_" + fn.__name__] = (fn, (), TOWER_BOX, 8, 40 + k)
for k, fn in enumerate((ballista_hay, ballista_wood, ruins_hay, ruins_wood)): JOBS["tower_" + fn.__name__] = (fn, (), TOWER_BOX, 8, 70 + k)

JOBS["torch"] = (torch, (), (-1.05, -2.25, 1.05, .8), 8, 50)
KEEP_BOX, BOX_BOX, STALL_BOX = (-4.7, -8.2, 4.7, 3.6), (-1.55, -1.6, 1.55, 1.1), (-2.3, -3.3, 2.3, 1.6)
for m in KEEPS: JOBS["keep_" + m] = (keep, (m,), KEEP_BOX, 8, 60)
for m in ("hay", "wood", "stone"): JOBS["keep_ruin_" + m] = (keep_ruin, (m,), KEEP_BOX, 8, 61)
JOBS["keep_ring"] = (keep_ring, (), (-3.9, -2.7, 3.9, 2.9), 8, 59)
JOBS["treasury"], JOBS["treasury_ruin"] = (treasury, (), BOX_BOX, 8, 62), (treasury_ruin, (), BOX_BOX, 8, 63)
HUT_BOX = (-2.4, -3.2, 2.8, 1.6) # wider on the right, for the shadow
for k, fn in enumerate((treasury_hut, treasury_stone, treasury_hut_ruin, treasury_stone_ruin, storage_barn, storage_stone, storage_barn_ruin, storage_stone_ruin)): JOBS[fn.__name__] = (fn, (), HUT_BOX, 8, 80 + k)
for k, (name, fn) in enumerate({"treasury_gold": treasury_stone, "treasury_gold_ruin": treasury_stone_ruin, "storage_gold": storage_stone, "storage_gold_ruin": storage_stone_ruin}.items()): JOBS[name] = (fn, (True,), HUT_BOX, 8, 88 + k)
JOBS["storage"], JOBS["storage_ruin"] = (storage, (), BOX_BOX, 8, 88), (storage_ruin, (), BOX_BOX, 8, 89)
JOBS["stall"], JOBS["stall_icon"] = (stall, (), STALL_BOX, 8, 64), (stall, (math.radians(35),), (-2.1, -3.1, 2.1, 1.1), 1, 64)
for k, fn in enumerate((ballista, bombard, pylon, sawkeep, ballista_hay, ballista_wood)): JOBS[fn.__name__ + "_icon"] = (fn, (), TOWER_BOX, 1, 40 + k) # for the cards
FILMS = {"grow": 7, "hold": 8, "die": 6} # frames of each, for three different clumps
for v in range(3):
    for m, (kind, many) in enumerate(FILMS.items()): JOBS[f"tendril_{v}_{kind}"] = (other_side, (kind, v), (-1.45, -2.35, 1.45, 1.05), many, 200 + v)
    JOBS[f"tendril_{v}_crack"] = (other_side, ("crack", v), (-1.45, -2.35, 1.45, 1.05), 1, 200 + v)
SHRINK = {n: .75 for n in JOBS if n.startswith("keep")} # so that all eight sides fit on one sheet of 2048
JOBS["smoker"] = (smoker, (), (-1.6, -2.4, 1.6, 1.0), 1, 65)


def draw(job):
    name, view = job
    fn, args, box, _, seed = JOBS[name]
    if fn is other_side: # the frames of a film instead of views
        kind, v = args
        s, t = Scene(v, box, seed), .2 if kind == "icon" else view / JOBS[name][3] if kind == "hold" else view / max(1, JOBS[name][3] - 1)
        fn(s, kind, t, seed)
        return s.finish(name)
    s = Scene(view, box, seed)
    fn(s, *args)
    return s.finish(name)


if __name__ == "__main__":
    wanted = [n for n in JOBS if len(sys.argv) < 2 or sys.argv[1] in n]
    jobs = [(n, v) for n in wanted for v in range(JOBS[n][3])]
    with Pool(12) as pool: images = dict(zip(jobs, pool.map(draw, jobs)))
    for n in wanted:
        views = [images[n, v] for v in range(JOBS[n][3])]
        strip = Image.new("RGBA", (views[0].width * len(views), views[0].height))
        for i, im in enumerate(views): strip.paste(im, (i * im.width, 0))
        k = SHRINK.get(n, 1)
        if k < 1: strip = strip.resize((round(views[0].width * k) * len(views), round(views[0].height * k)), Image.LANCZOS)
        strip.save(OUT / f"{n}.png")
    print(f"drew {len(wanted)} pieces, {len(jobs)} views")
