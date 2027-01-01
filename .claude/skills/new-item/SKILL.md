---
name: new-item
description: Add a weapon, skill card, powerup, fortress upgrade, tower, Forge item, piece of armour, material, monster or character to Survive Together, with every step that is easy to forget - manifest, rarity, damage type, card text, picture, tests, bot step. Use it whenever the owner asks for something new in the game ("add a crossbow", "a skill that...", "new monster", "let's have an aura that..."), and also when an existing item gets a new ability or a new look.
---

# New item

An item touches many files. A missing one does not always fail a test: it shows up as an empty icon or a card that never comes. Work in the newest sandbox, `Workspace/Testing/vX.Y.Z/P#/`.

## 1. Settle it

- Check that DST has what you need (art, animation, sound, prefab) in the installed game's own scripts. Do not guess; what stays unclear is marked `UNKNOWN`.
- `Workspace/Backlog/` is frozen: an idea from there needs the owner's yes.
- If the owner described it, build it. If you invented it, or it changes the balance a lot, show it as a list first (see `balance-change`).

## 2. Numbers: `manifests/*.json`

| Kind | File |
|---|---|
| Weapon | `weapons.json` |
| Skill or fortress upgrade card | `powerups.json` |
| Character trait, special form | `characters.json` |
| Forge item | `forge.json`; armour also in `equipment.json` |
| Tower, wall, gate | `fortress.json` |
| Monster | `enemies.json` |
| Material | `materials.json` |

Also for everything new:

- `rarity.json`: common, rare or unique.
- `damage_types.json`: its type if it deals damage, and what it resists.
- `effects.json`: whether it sets things on fire, and how a monster withstands effects.
- `fields.json`: a label, text and limits for every setting that did not exist before.

Then `python Tools/build_defs.py`. It writes the Lua and the review pages, and names what is missing.

## 3. Code: `survive_together/`

- **Weapon:** how it is held in `scripts/weapon_pose.lua`, how the attack looks in `scripts/attack_fx.lua`. A new attack pattern goes into `scripts/components/auto_attacker.lua`.
- **Skill that does something on a hit:** `scripts/components/proc_engine.lua`. Keep to its limits on how deep effects can trigger each other.
- **Card text:** `scripts/draft_card_text.lua`. Write the real numbers from the manifest into the text, never typed by hand, and say what the next copy changes.
- **Icon greyed out** when it does nothing at the moment: `WhyInactive` in the same file.
- **Drawing of our own:** the skill `draw-art`, then the icon's name in the list at the top of `modmain.lua`.
- The simulation runs on the server. Anything a player sees needs a netvar or an RPC.

## 4. Pictures on the review pages

Our own art appears by itself. For DST's art run `python Tools/find_pictures.py "<game folder>"`, which links the wiki's picture. Klei's art is never copied into the repo, because the repo is public.

## 5. Tests

- A test in `tests/` for each rule, including the edges: no copies, highest level, no enemy near, dead player.
- A step in `Tools/bot/bot.lua` that uses it in the real engine, and its name in `PARTS` in `Tools/playtest_bot.py`. Stand-ins in the tests cannot tell whether DST really does what you expect; the bot can.
- A bug you cannot fix now gets a `known_bug` test.

## 6. Finish

Update the counts in `README.md` if they changed, add the owner's wish to `Workspace/conflict-tracker.md`, and put what only a human can judge (looks, sound, fun) under the playtest in `Workspace/todo-tracker.md`. Then `check-and-publish`.
