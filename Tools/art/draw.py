"""Draw our weapons, armour, icons and effects as PNGs. Walls and towers have their own script, Tools/draw_fort.py,
and concept art for the epic cards is in Tools/art/epics.py.

  python Tools/art/draw.py                      list the drawings
  python Tools/art/draw.py morning_star         write <sandbox>/art/morning_star.png (any part of a name works)
  python Tools/art/draw.py bow --out <folder>   write it somewhere else, to look at it first
  python Tools/art/draw.py --check              compare every drawing with the PNG in the sandbox

Then run Tools/make_art.py. Needs Pillow.
"""
import argparse, sys
from pathlib import Path
from PIL import Image, ImageChops

sys.path.insert(0, str(Path(__file__).parent))
import auras, bascinet, effects, forge_items, halberd, knight, mod_icon, other_side, pen, queen, sword, weapons, weapons2, wolf

BOX = sorted((Path(__file__).resolve().parents[2] / "Workspace/Testing").glob("v*/P*"))[-1]
SMALLER = 0.85  # long guns are drawn larger than they are held
DRAWINGS = {  # name: (function, scale)
    "knight_sword": (sword.draw, 1), "halberd": (halberd.draw, 1),
    "houndskull_front": (knight.helm_front, 1), "houndskull_side": (knight.helm_side, 1), "houndskull_back": (knight.helm_back, 1),
    "knight_plate_front": (knight.plate_front, 1), "knight_plate_side": (knight.plate_side, 1), "knight_plate_back": (knight.plate_back, 1),
    "bascinet_front": (bascinet.front, 1), "bascinet_side": (bascinet.side, 1), "bascinet_back": (bascinet.back, 1),
    "bow": (weapons.bow, 1), "bow_drawn": (lambda: weapons.bow(True), 1), "arrow": (weapons.shot, 1),
    "sledgehammer": (weapons.sledge, 1), "morning_star": (weapons.morning_star, 1),
    "crossbow": (weapons.crossbow, SMALLER), "factory_arbalest": (weapons.arbalest, SMALLER), "black_powder_gun": (weapons.gun, SMALLER), "hook_gun": (weapons.cannon, 0.9),
    "black_powder_revolver": (weapons2.revolver, SMALLER), "fire_brigade_whistle": (weapons2.whistle, 1), "claw_marks": (weapons2.claws, 1),
    "studded_collar": (forge_items.collar, 1), "cleaning_oil": (forge_items.oil, 1), "torch_icon": (forge_items.torch, 1), "torch_bomb": (forge_items.torch_bomb, 1),
    "magnifying_glass": (forge_items.magnifier, 1), "maxwell_dice": (forge_items.dice, 1), "bee_jar": (forge_items.bee_jar, 1), "pickles": (forge_items.pickles, 1),
    "worn_shoes": (forge_items.worn_shoes, 1), "hearth": (forge_items.hearth, 1), "flame_wall": (forge_items.flame_wall, 1), "ember": (forge_items.ember, 1),
    "werewolf_claws": (wolf.hand, 0.72), "iron": (forge_items.iron, 1), "permit": (forge_items.permit, 1), "other_side": (other_side.creature, 1),
    "mod_icon": (mod_icon.draw, 1), "aura_emblem": (auras.emblem, 1), "aura_mark": (auras.mark, 1), "aura_shield": (auras.shield, 1), "aura_heal": (auras.plus, 1), "aura_blessing": (auras.blessing, 1),
    "kiss_heart": (effects.heart_, 1), "kiss_star": (effects.star_, 1), "wall_spikes": (effects.spikes, 1),
    "poison_puddle": (queen.puddle, 1), "poison_bubbles": (queen.bubbles, 1), "queen_spike": (queen.spike, 1),
}


def picture(name):
    """The finished PNG, and where the hand or joint is in it."""
    make, scale = DRAWINGS[name]
    drawn, origin = make(), None
    if isinstance(drawn, pen.Pen):
        origin = [round(-drawn.x0 * scale), round(-drawn.y0 * scale)]
        drawn = drawn.im.resize((drawn.w, drawn.h), Image.LANCZOS)
    if scale != 1:
        drawn = drawn.resize((round(drawn.width * scale), round(drawn.height * scale)), Image.LANCZOS)
    return drawn, origin


def main():
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("name", nargs="?"), args.add_argument("--out", type=Path, default=BOX / "art"), args.add_argument("--check", action="store_true")
    a = args.parse_args()
    if not a.name and not a.check:
        return print("\n".join(DRAWINGS))
    names = [n for n in DRAWINGS if not a.name or a.name == n] or [n for n in DRAWINGS if a.name in n]
    different = 0
    for n in names:
        im, origin = picture(n)
        if a.check:
            old = Image.open(BOX / "art" / f"{n}.png").convert("RGBA")
            same = old.size == im.size and max(hi for _, hi in ImageChops.difference(old, im).getextrema()) <= 2
            different += not same
            print("same     " if same else "DIFFERENT", n, "" if same else f"{old.size} {im.size}")
        else:
            im.save(a.out / f"{n}.png", optimize=True)
            print(n, im.size, f"hand or joint at {origin}" if origin else "")
    if a.check:
        sys.exit(f"{different} of {len(names)} drawings differ" if different else 0)


if __name__ == "__main__":
    main()
