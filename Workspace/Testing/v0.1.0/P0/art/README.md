# Our own art

Each weapon is one PNG with a transparent background, drawn upright: blade up, cutting edge to the right.
Armour and helmets need three: front, side (facing right) and back.
Guns and crossbows point up, with the trigger on the left.
Weapons are about 250 to 350 pixels tall, a helmet 240 by 256, body armour 128 by 140.
Buildings are one PNG per look, and several looks share one game file.

**Style:** realistic shapes, drawn the Don't Starve way: flat tones (light, middle, dark), uneven black ink outlines,
scratchy hatching, and nothing perfectly straight or symmetrical. No smooth gradients.

To change a drawing, replace the PNG and run `python Tools/make_art.py` (needs Pillow). It writes the game files to
`survive_together/anim/` and `survive_together/images/`; never edit those by hand.

`art.json` holds, for each drawing:

| Entry | Meaning |
|---|---|
| `image` | The PNG |
| `joint` | Armour only: the point where the body part is attached, in pixels from the top left |
| `views` | Armour only: which PNG is used for which of DST's frames, and how many degrees it leans |
| `icon` | Armour only: the PNG used as the inventory icon |
| `hand` | The point the character holds, in pixels from the top left |
| `more` | Weapons only: extra pictures for single DST frames. The bow uses one for frame 16, where the string is pulled |
| `frames`, `no_icon` | Hands only: how many of DST's frames the one drawing serves, and that no icon is made. `symbol` is `hand` |
| `icon_cut` | Rows of shaft left out of the inventory icon, so the blade stays readable (optional) |
| `scale` | Buildings only: game units per pixel, compared with DST's own art |
| `anims` | Buildings only: each look's name, its PNG, and its `foot`: the point that stands on the ground, in pixels from the top left |
| `views` | Walls and towers only: how many pictures the PNG holds side by side, one for each direction the camera looks from |
| `icon_squeeze` | Rows of blade made shorter in the icon: from, to, new height (optional) |

The review pages show these drawings. `preview/` holds one direction of each wall and tower for that (written by `make_art.py`), and
`pictures.json` links the wiki's pictures of items that use DST's own art (written by `Tools/find_pictures.py`).

"Drawn with a script" in the table means `Tools/art/draw.py`, which can draw every one of them again.

Use only drawings made for this mod, or ones whose licence allows it; note the source here.

| Drawing | Source |
|---|---|
| `bascinet_*.png`, `knight_plate_*.png` | Drawn for this mod with a script; Wurt's open helmet and breastplate |
| `houndskull_*.png` | Drawn for this mod with a script; the same helmet with a closed visor. Sold in the Forge, once per team |
| `knight_sword.png` | Drawn for this mod with a script; used by the Iron Broadsword |
| `halberd.png` | Drawn for this mod with a script. The idea comes from the Halberd in Don't Starve: Hamlet; no Klei art is used |
| `bow.png`, `bow_drawn.png`, `arrow.png`, `black_powder_gun.png` | Drawn for this mod with a script; used by the Hunter's Longbow and the Flintlock Repeater |
| `crossbow.png`, `factory_arbalest.png`, `sledgehammer.png`, `morning_star.png`, `hook_gun.png`, `black_powder_revolver.png`, `fire_brigade_whistle.png`, `cleaning_oil.png`, `studded_collar.png`, `aura_*.png` | Drawn for this mod with a script; the weapons of the same name, the Forge items (only an icon) and the paladin's auras |
| `werewolf_claws.png` | Drawn for this mod with a script; the werewolf's hand. DST shows the same drawing for both hands, so it replaces the symbol `hand` |
| `claw_marks.png` | Drawn for this mod with a script; the werewolf's attack |
| `kiss_heart.png`, `kiss_star.png`, `wall_spikes.png` | Drawn for this mod with a script: the effect of kissing a frog, and the Pop-Up Spikes |
| `wall_hay_*.png`, `wall_wood_*.png`, `wall_stone_*.png`, `tower_*.png` | Drawn for this mod from simple 3D shapes by `Tools/draw_fort.py`: walls, gates, the four towers, the Ballista also in hay and wood, and their ruins. Change the shapes there, not the PNGs |
| `keep_*.png`, `treasury*.png`, `storage*.png`, `stall.png`, `smoker.png`, `*_icon.png` of the towers and the stall | Drawn for this mod from simple 3D shapes by `Tools/draw_fort.py`: the Keep in five materials and the cobbles around it, the treasure box with its hut and its stone and gilded treasury, the storage box with its barn and its stone and gilded warehouse, all with their ruins, the sales stall and the smoking hearth |
| `torch.png` | Drawn for this mod from simple 3D shapes by `Tools/draw_fort.py`: the Torch Stand |
| `poison_*.png`, `queen_spike.png` | Drawn for this mod by `Tools/art/queen.py`: the Spider Queen's poison puddle, the bubbles over whoever is poisoned, and her spikes |
| `tendril_*.png` | Drawn for this mod from simple 3D shapes by `Tools/draw_fort.py`: three tendrils that grow, hold and wither frame by frame, and the crack under them |
| `other_side.png`, `permit.png`, `iron.png` | Drawn for this mod with a script: the cards The Other Side and Retroactive Permit, and the material Iron. The creature on the first one is our own, after an idea from the owner |
| `torch_icon.png`, `magnifying_glass.png`, `maxwell_dice.png`, `bee_jar.png`, `pickles.png`, `worn_shoes.png`, `hearth.png`, `flame_wall.png`, `torch_bomb.png` | Drawn for this mod with a script; icons of the Torch Stand, Comically Large Magnifying Glass, Loaded Maxwell Dice, Angry Bee in a Mason Jar, Brine-Pickled Cucumbers, Coward's Running Shoes, Cosy Hearth, Unlicensed Firewall and Gunpowder-Filled Torches |
| `mod_icon.png` | Drawn for this mod with a script (`Tools/art/mod_icon.py`): the mod's picture in DST's list of mods. It shows our own stone Keep |
