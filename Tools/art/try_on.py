"""Show our weapons and armour on a character from the installed game, from the front, the side and behind.

  python Tools/art/try_on.py morning_star --out <picture.png>
  python Tools/art/try_on.py halberd bascinet knight_plate --out <picture.png>
  python Tools/art/try_on.py werewolf_claws --on wolfgang --out <picture.png>

Reads the files that Tools/make_art.py packed, so run that first. Top row: standing. Bottom row: attacking.
The picture contains Klei's art: look at it, but do not put it in the repo.
"""
import argparse, json, sys, zipfile
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import klei
from make_art import BOX, strhash

SWING, SHOOT, PUNCH = ("player_attacks", "atk", 3), ("player_actions_blowdart", "dart", 8), ("player_attacks", "punch", 4)
SIZE, SCALE = 480, .68


def figure(body, worn, file, anim, number, side):
    """worn: {the symbol DST swaps: (our build, the symbol in it)}"""
    out, closed = Image.new("RGBA", (SIZE, SIZE), (96, 120, 78, 255)), "headbase_hat" in worn
    hide = {"arm_normal"} if "swap_object" in worn else {"arm_carry"}
    hide |= {"hat", "hair_hat", "head_hat", "head_hat_nohelm", "head_hat_helm"} if not {"swap_hat", "headbase_hat"} & set(worn) else {"hair_nohat", "hair", "head"}
    hide |= {"hat", "hair_hat", "head_hat_nohelm"} if closed else {"head_hat_helm"}
    for symbol, name, layer, frame, (a, b, c, d, tx, ty), _ in sorted(klei.elements(klei.get(file), anim, side, number), key=lambda e: -e[5]):
        if layer in hide or closed and name in ("face", "swap_face", "beard", "cheeks") or name.startswith("swap_") and name not in worn:
            continue
        source, symbol = (worn[name][0], strhash(worn[name][1])) if name in worn else (body, symbol)
        det = a * d - b * c
        for x0, y0, x1, y1, im in klei.pieces(source, symbol, frame) if abs(det) > 1e-6 else ():
            ox, oy, k = SIZE / 2 + tx * SCALE, SIZE * .8 + ty * SCALE, det * SCALE
            sx, sy = im.width / (x1 - x0), im.height / (y1 - y0)
            back = (d / k * sx, -c / k * sx, ((c * oy - d * ox) / k - x0) * sx, -b / k * sy, a / k * sy, ((b * ox - a * oy) / k - y0) * sy)
            out.alpha_composite(im.transform((SIZE, SIZE), Image.AFFINE, back, Image.BICUBIC))
    return out


def main():
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("items", nargs="+"), args.add_argument("--out", type=Path, required=True), args.add_argument("--shoot", action="store_true", help="aim instead of swinging"), args.add_argument("--on", default="wilson", help="the character, such as wolfgang")
    a = args.parse_args()
    specs, worn = json.loads((BOX / "art/art.json").read_text(encoding="utf-8")), {}
    for item in a.items:
        name = "st_" + item.removeprefix("st_")
        made = klei.build(zipfile.ZipFile(BOX / f"survive_together/anim/{name}.zip"))
        if "hand" in specs[name] and "symbol" not in specs[name]:
            worn["swap_object"] = (made, name)
        else:
            symbol = specs[name]["symbol"]
            worn["headbase_hat" if name == "st_houndskull" else symbol] = (made, symbol)
    body, sheet = klei.build(klei.get(a.on)), Image.new("RGBA", (SIZE * 3, SIZE * 2))
    for y, pose in enumerate((("player_idles", "idle_loop", 0), SHOOT if a.shoot else PUNCH if "hand" in worn else SWING)):
        for x, side in enumerate((8, 5, 2)):
            sheet.paste(figure(body, worn, *pose, side), (x * SIZE, y * SIZE))
    sheet.save(a.out)


if __name__ == "__main__":
    main()
