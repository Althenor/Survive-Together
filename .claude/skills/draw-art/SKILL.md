---
name: draw-art
description: Draw or redraw a weapon, helmet, armour, icon, effect, wall or tower for Survive Together in the Don't Starve style, pack it for the game and preview it in a character's hands. Use it whenever the owner asks for a custom visual, new look, icon, sprite or skin, sends a reference picture ("more like this"), or says something in the game looks wrong, too clean, too flat or out of style.
---

# Draw art

Our art is drawn by Python scripts, so every drawing can be changed and repeated. Scripts are in `Tools/art/`, walls and towers in `Tools/draw_fort.py`. Sizes, angles and the entries of `art.json` are explained in the sandbox's `art/README.md`.

## The style

Real proportions, drawn the Don't Starve way:

- Flat tones, usually three: light, middle, dark. Light comes from the upper left. No gradients, no glow.
- Uneven black ink outlines, 5 to 7 wide at the silhouette and thinner inside.
- A few scratches with `hatch`, chips and dents. Nothing perfectly straight or symmetrical.
- One accent, often gold, and red for the unique pieces. Use the colours in `pen.py`, so that the weapons match.
- Too clean is the usual mistake. Too much detail is the second: the icon is 64 pixels.

A picture the owner sends is a direction, not a template: take the idea and the parts they like, and draw our own. Never add Klei's art, another mod's or the reference itself to the repo, which is public.

## Steps

1. Write a function in the fitting file, such as `weapons.py`. It returns a `Pen` with a box and a seed. The hand or joint is at 0,0 and y points down. Look at `morning_star` or `sledge` for a complete example.
2. Add it to `DRAWINGS` in `draw.py`. Draw it to a temporary folder first: `python Tools/art/draw.py <name> --out <folder>`. Put it next to two or three of our other weapons on a dull green background, large and at icon size, and **look at the picture**. Improve it until it belongs there.
3. Without `--out` it goes into the sandbox's `art/` folder. Add the entry in `art.json`; `hand` is the point that `draw.py` prints. For a long shaft use `icon_cut`, so the head stays readable.
4. `python Tools/make_art.py` packs it into the game files.
5. `python Tools/art/try_on.py <name> --out <temporary folder>/worn.png` shows it on a character from three sides, standing and attacking (`--shoot` for guns and bows, `--on wolfgang` for another character). Check the size, the grip, and that the blade points at the enemy and not at the character.
6. Wire it in: the icon list at the top of `modmain.lua`, `icon` in the manifest, `scripts/weapon_pose.lua`, `scripts/attack_fx.lua` (also its `ANIM_FILES`).
7. Add the source to the table in `art/README.md`, then `python Tools/build_defs.py` so the review pages show it.
8. `python Tools/art/draw.py --check` proves that the scripts still draw exactly what is in the repo.

The bot can tell that the game shows the right drawing, but not that it looks good. Ask the owner for a screenshot from the front, the side and behind.
