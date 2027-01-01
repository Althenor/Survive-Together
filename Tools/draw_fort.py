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


def ballista(s):
    shadow(s, 1.35); base(s)
    low, high, y0, y1 = 1.0, .74, .9, 3.1
    corner = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    for (x, z), (u, w) in zip(corner, corner[1:] + corner[:1]):
        s.beam((x * low, y0, z * low), (x * high, y1, z * high), .24, WOOD)
        s.beam((x * low, y0 + .15, z * low), (u * high, y1 - .2, w * high), .13, PLANK, ink=3.4)
        s.beam((u * low, y0 + .15, w * low), (x * high, y1 - .2, z * high), .13, PLANK, ink=3.4)
    s.box((0, 3.08, 0), (2.3, .2, 2.3), PLANK)
    for i in range(1, 6): s.line([(-1.15 + i * .383, 3.28, -1.15), (-1.15 + i * .383, 3.28, 1.15)], 2.2, 1.6)
    for side in (-1, 1): # a parapet of boards
        for i in range(5):
            u, h = -.92 + i * .46, .46 + s.r.uniform(-.05, .05)
            s.box((u, 3.27, side * 1.08), (.4, h, .13), WOOD if i % 2 else PLANK, ink=3.6); s.box((side * 1.08, 3.27, u), (.13, h, .4), PLANK if i % 2 else WOOD, ink=3.6)
    s.round((0, 3.27, 0), (0, 3.95, 0), .2, .15, IRON, 8)
    s.beam(out(-1.0, 3.9), out(1.15, 4.25), .24, PLANK)
    arms = [(.55, -1.35), (.84, -.95), (1.0, -.45), (1.04, 0), (1.0, .45), (.84, .95), (.55, 1.35)]
    for a, b in zip(arms, arms[1:]): s.beam(out(a[0], 4.2, a[1]), out(b[0], 4.2, b[1]), .19, WOOD, ink=4)
    for side in (-1, 1): s.line([out(.55, 4.24, side * 1.35), out(-.55, 4.14, 0)], 3.4, 3.4)
    s.round(out(-.55, 4.14), out(1.5, 4.5), .06, .06, PALE, 6, ink=3)
    s.round(out(1.45, 4.49), out(1.95, 4.58), .17, .01, STEEL, 4, ink=3.8)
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


WALL_BOX, TOWER_BOX = (-1.3, -3.1, 1.3, .95), (-2.35, -5.2, 2.35, 1.75)
def battlements(s, half, y, size=.3, n=4, h=.34):
    """Merlons along the edge of a square platform."""
    for side in (-1, 1):
        for i in range(n):
            u = -half + size / 2 + i * (2 * half - size) / (n - 1)
            s.box((u, y, side * (half - size / 2)), (size, h, size), SLAB, ink=3.4)
            if 0 < i < n - 1: s.box((side * (half - size / 2), y, u), (size, h, size), SLAB, ink=3.4)


def keep(s):
    """The Keep: a square tower with four round turrets, a smaller tower on top, and a door to the south."""
    shadow(s, 2.15)
    half, top = 1.5, 3.3
    s.box((0, 0, 0), (3.3, .3, 3.3), SLAB)
    s.box((0, .28, 0), (2 * half, top - .28, 2 * half), STONE)
    for side in (-1, 1): # joints between the stones, on all four faces
        for i in range(1, 8):
            y = .28 + i * (top - .28) / 8
            s.line([(-1.1, y, side * 1.5), (1.1, y, side * 1.5)], 2.6); s.line([(side * 1.5, y, -1.1), (side * 1.5, y, 1.1)], 2.6)
            for k in range(5):
                u = -1.0 + k * .5 + (.25 if i % 2 else 0); yy = y - (top - .28) / 8
                if u < 1.1:
                    s.line([(u, yy, side * 1.5), (u, y, side * 1.5)], 2.2); s.line([(side * 1.5, yy, u), (side * 1.5, y, u)], 2.2)
    s.box((0, top, 0), (3.3, .2, 3.3), SLAB)
    battlements(s, 1.62, top + .2, n=5)
    for x in (-1, 1): # the turrets, with pointed roofs
        for z in (-1, 1):
            c = lambda y: (x * 1.5, y, z * 1.5)
            s.round(c(0), c(.3), .56, .52, SLAB, 14); s.round(c(.28), c(3.75), .46, .44, STONE, 14)
            for i in range(1, 9):
                y = .28 + i * .385
                s.line([(x * 1.5 + .455 * math.cos(t), y, z * 1.5 + .455 * math.sin(t)) for t in (k * math.pi / 10 for k in range(21))], 2.4)
            s.round(c(3.72), c(3.92), .56, .56, SLAB, 14); s.round(c(3.9), c(4.95), .6, .03, RED, 14)
            s.round(c(4.9), c(5.1), .05, .05, GOLD, 8, ink=2.4)
            s.line([(x * 1.5 + x * .47, 2.2, z * 1.5), (x * 1.5 + x * .47, 2.75, z * 1.5)], 8, 8, INK, .1)
            s.line([(x * 1.5, 2.2, z * 1.5 + z * .47), (x * 1.5, 2.75, z * 1.5 + z * .47)], 8, 8, INK, .1)
    s.box((0, top + .2, 0), (1.75, 1.5, 1.75), STONE) # the upper tower: archers stand here
    for side in (-1, 1):
        for i in range(1, 4):
            y = top + .2 + i * .375
            s.line([(-.87, y, side * .875), (.87, y, side * .875)], 2.4); s.line([(side * .875, y, -.87), (side * .875, y, .87)], 2.4)
        for u in (-.38, .38): # arrow slits
            s.line([(u, top + .55, side * .89), (u, top + 1.15, side * .89)], 9, 9, INK, .1); s.line([(side * .89, top + .55, u), (side * .89, top + 1.15, u)], 9, 9, INK, .1)
    s.box((0, top + 1.7, 0), (2.05, .18, 2.05), SLAB); battlements(s, 1.02, top + 1.88, .28, 4, .3)
    s.flag(0, top + 1.88, 0, 1.25)
    s.plate([(-.5, .3, -1.52), (-.5, 1.3, -1.52), (-.32, 1.62, -1.52), (0, 1.76, -1.52), (.32, 1.62, -1.52), (.5, 1.3, -1.52), (.5, .3, -1.52)], (0, 0, -.07), WOOD, 4.4)
    for u in (-.25, 0, .25): s.line([(u, .32, -1.6), (u, 1.62, -1.6)], 2.4, 2.4, INK, .1)
    for y in (.6, 1.15): s.line([(-.47, y, -1.61), (.47, y, -1.61)], 7, 7, IRON[1], .12)
    s.box((0, .0, -1.85), (1.3, .16, .5), SLAB, ink=3.6)
    for x, z in ((0, 1), (1, 0), (-1, 0)): # long banners on the other sides
        p = [(x * 1.53 + z * u, y, z * 1.53 + x * u) for u, y in ((-.36, 2.95), (.36, 2.95), (.36, 1.35), (0, 1.05), (-.36, 1.35))]
        s.plate(p, (x * .04, 0, z * .04), RED, 3.6)
        m = lambda u, y: (x * 1.6 + z * u, y, z * 1.6 + x * u)
        s.line([m(0, 2.65), m(0, 1.6)], 7, 7, GOLD[1], .12); s.line([m(-.22, 2.3), m(.22, 2.3)], 7, 7, GOLD[1], .12)


def keep_ruin(s):
    shadow(s, 2.1)
    s.box((0, 0, 0), (3.3, .3, 3.3), SLAB)
    for x, z, w, d, h in ((-1.25, 0, .5, 2.4, 1.1), (0, 1.25, 2.2, .5, .7), (1.25, .5, .5, 1.3, 1.5), (.7, -1.25, .9, .5, .6)):
        s.box((x, .28, z), (w, h, d), STONE, rough=.09); s.box((x, .28 + h * .8, z * .9), (w * .8, h * .5, d * .45), STONE, rough=.1)
    for x, z, h in ((-1, -1, 1.0), (1, -1, .6), (1, 1, 2.1), (-1, 1, 1.5)):
        s.round((x * 1.5, 0, z * 1.5), (x * 1.5, h, z * 1.5), .52, .44, STONE, 12, rough=.05)
    rubble(s, [(s.r.uniform(-1.9, 1.9), 0, s.r.uniform(-1.9, 1.9), s.r.uniform(.3, .6), s.r.uniform(.2, .42), s.r.uniform(.3, .5)) for _ in range(24)])
    s.beam((-.9, .35, -.6), (.9, .9, .5), .2, WOOD); s.beam((.2, .3, 1.0), (1.3, .6, -.9), .16, DARKWOOD)
    s.round((-.3, .3, .3), (.35, .62, .75), .5, .05, RED, 12)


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

JOBS["torch"] = (torch, (), (-1.05, -2.25, 1.05, .8), 8, 50)
KEEP_BOX, BOX_BOX, STALL_BOX = (-3.4, -5.7, 3.4, 2.3), (-1.55, -1.6, 1.55, 1.1), (-2.3, -3.3, 2.3, 1.6)
JOBS["keep"], JOBS["keep_ruin"] = (keep, (), KEEP_BOX, 8, 60), (keep_ruin, (), KEEP_BOX, 8, 61)
JOBS["treasury"], JOBS["treasury_ruin"] = (treasury, (), BOX_BOX, 8, 62), (treasury_ruin, (), BOX_BOX, 8, 63)
JOBS["stall"], JOBS["stall_icon"] = (stall, (), STALL_BOX, 8, 64), (stall, (math.radians(35),), (-2.1, -3.1, 2.1, 1.1), 1, 64)
JOBS["smoker"] = (smoker, (), (-1.6, -2.4, 1.6, 1.0), 1, 65)


def draw(job):
    name, view = job
    fn, args, box, _, seed = JOBS[name]
    s = Scene(view, box, seed)
    fn(s, *args)
    return s.finish(name)


if __name__ == "__main__":
    wanted = [n for n in JOBS if len(sys.argv) < 2 or sys.argv[1] in n]
    jobs = [(n, v) for n in wanted for v in range(JOBS[n][3])]
    with Pool(6) as pool: images = dict(zip(jobs, pool.map(draw, jobs)))
    for n in wanted:
        views = [images[n, v] for v in range(JOBS[n][3])]
        strip = Image.new("RGBA", (views[0].width * len(views), views[0].height))
        for i, im in enumerate(views): strip.paste(im, (i * im.width, 0))
        strip.save(OUT / f"{n}.png")
    print(f"drew {len(wanted)} pieces, {len(jobs)} views")
