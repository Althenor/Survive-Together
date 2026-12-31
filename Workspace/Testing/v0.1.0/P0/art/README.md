# Our own art

Each weapon is one PNG with a transparent background, drawn upright: blade up, cutting edge to the right.
Aim for about 330 to 350 pixels tall.

**Style:** realistic shapes, drawn the Don't Starve way: flat tones (light, middle, dark), uneven black ink outlines,
scratchy hatching, and nothing perfectly straight or symmetrical. No smooth gradients.

To change a drawing, replace the PNG and run `python tools/make_art.py` (needs Pillow). It writes the game files to
`survive_together/anim/` and `survive_together/images/`; never edit those by hand.

`art.json` holds, for each drawing:

| Entry | Meaning |
|---|---|
| `image` | The PNG |
| `hand` | The point the character holds, in pixels from the top left |
| `icon_cut` | Rows of shaft left out of the inventory icon, so the blade stays readable (optional) |
| `icon_squeeze` | Rows of blade made shorter in the icon: from, to, new height (optional) |

Use only drawings made for this mod, or ones whose licence allows it; note the source here.

| Drawing | Source |
|---|---|
| `knight_sword.png` | Drawn for this mod with a script; used by the Iron Broadsword |
| `halberd.png` | Drawn for this mod with a script. The idea comes from the Halberd in Don't Starve: Hamlet; no Klei art is used |
