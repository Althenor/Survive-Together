# Survive Together

A co-op mod for **Don't Starve Together** that turns survival into horde defence. By day you scout, gather gold and build up your keep. By night, waves march on your Fortress, and your weapons fire on their own while you focus on moving and choosing upgrades.

> **Status: early prototype (v0.1.0).** The core loop runs in the game and a run can be left and continued, but it still uses a normal survival map instead of its own arena. There is no Workshop release.

## The idea

- **Automatic combat:** pick your position and your build; swords, bows, guns and staves do the attacking.
- **A keep to defend:** build and upgrade gates, walls and towers on fixed plots. Whatever falls is rebuilt at dawn, or at once for a price. The Keep always costs gold, most other parts only after night 10. While the Fortress is down, everyone is weaker, slower and hungrier.
- **Level-up choices:** the team shares XP, and each player picks one of three cards per level: a weapon, a skill or a fortress upgrade. Or they right-click one to never see it again.
- **Silly, stackable powerups:** Beefalo Boot of Yeeting, Weaponized Wet Goop, Screaming Mandrake in a Pocket.
- **Solo or co-op:** designed for up to 6 players.

It draws on *Vampire Survivors*, *Deep Rock Galactic: Survivor*, *Thronefall* and *Megabonk*.

## What exists today

| In the code | Still to come |
|---|---|
| 14 weapons to switch between, 38 skills (19 of them for one character only) and 18 fortress upgrades, chosen from level-up cards. Each is common, rare or unique: common and rare ones stack, a unique one can be had once. Axe and pickaxe go in the free hand | |
| A fortress whose walls and gates hold enemies back until they break, with 4 corner towers and a Keep in the middle that shoots arrows and that players can climb. The Keep grows from hay to gold; towers start as hay Ballistas, and cards unlock the other types once they are stone. Hay and wood can burn, and rain slows the fire. All of it is drawn for this mod and shown solid from every camera direction. Walls that hide you turn see-through | |
| A backpack for 15 to 60 items, depending on the character, that slows you down by the weight of what you carry, emptied into the team's storage box in the fort. Opposite it stands the treasure box. If monsters break a box, the materials or the gold in it are gone; both can be built up, first in wood, then in stone and gold. A fallen Keep is rebuilt for gold; without gold that works only once, and then the game is over. The goal is to get through wave 100; while the mod is being tested, the team wins at the dawn after wave 20. Cards can add a sales stall and a hearth that smokes food | |
| A character screen with only the ready characters lit up, and a skill plan that puts a star on the cards you want, and a minimap that points to the fort | |
| Frogs you can kiss once a day to get health back | |
| A Forge for armour, weapon upgrades, tools, healing, torches and campfires. Towers hit harder in torchlight, and food cooked on a campfire heals more | |
| Five damage types: every attack has one or two, and characters, armour, monsters and walls resist some and are weak to others. Fire can set monsters and players alight | |
| Wilson, Willow, Wolfgang, Winona, who makes towers near her faster and can let tendrils grow that hold monsters and players, and Wurt, who is a paladin, each with a passive and a starting weapon that only they can have. Badly hurt, Wolfgang may turn into a werewolf whose claws also hurt friends | Passives for the other characters |
| 10 enemy types and two bosses, the Spider Queen in wave 10 and the Varg in wave 20, each with an ability of their own. There is no dawn until they are dead; every wave brings more of them, each very slightly stronger, with new kinds from wave 3. The Clockwork Rook breaks any wall with one charge. Some drop building materials, and clockworks leave iron for the Forge. The Butcher Mole tunnels up to players and brings down the walls and towers it digs under; killing it gives cards or a rare material. Now and then a monster drops a gift box with cards for everyone | Eight more bosses, attack patterns that change from night to night |
| Shared XP, gold and dawn rebuilds. A run is saved, monsters included, at every dawn and when the host leaves; who comes back has their build and picks cards for the levels they missed | Waves that grow with the team, and enough new monsters for 100 waves ([plan](Workspace/Testing/v0.1.0/P0/review/wave_plan.md)) |
| | Its own arena map |

Open work is listed in order in the [todo tracker](Workspace/todo-tracker.md), and known problems are in the [review tracker](Workspace/review-tracker.md).

## For developers

You need Python 3. The checks run without the game:

```sh
pip install -r Tools/requirements.txt
python Tools/build_defs.py   # balance numbers: manifests/*.json to Lua and review pages
python Tools/balance.py      # the best build of each character, compared (about a minute)
python Tools/check_lua.py    # Lua compiles, uses only names DST provides, entry files load
python Tools/run_tests.py    # gameplay logic tests
python Tools/playtest_bot.py # a simulated player on a private server (needs the game and the linked mod)
```

Tests marked `KNOWN-BUG` are expected to fail.

How a run works, from the waves to where gold comes from, is in the [game rules](Workspace/Testing/v0.1.0/P0/review/game-rules.md). Every skill, effect and multiplier is listed in the [balance review](Workspace/Testing/v0.1.0/P0/review/README.md), which also explains how to change one. [Character balance](Workspace/Testing/v0.1.0/P0/review/character-balance.md) compares the best builds.

To try the mod in your own copy of the game, link it into the `mods` folder. On Windows this needs Developer Mode or an administrator terminal. Without `--apply` the command only shows what it would do:

```sh
python Tools/deploy.py --dst "<path to Don't Starve Together>" --apply
```

| Folder | Contents |
|---|---|
| [`Workspace/Testing/`](Workspace/Testing/) | The mod's code and its tests |
| [`Workspace/Design/`](Workspace/Design/README.md) | Design documents |
| [`Workspace/Backlog/`](Workspace/Backlog/README.md) | Ideas on hold |
| [`Tools/`](Tools/README.md) | Check, test and deploy scripts |

Read [AGENTS.md](AGENTS.md) before changing code: it covers the working rules, the quality gates and common DST modding traps. [index.md](index.md) maps everything else.

## Licence

This is an unofficial fan project, not affiliated with or endorsed by Klei Entertainment. *Don't Starve Together* belongs to Klei, and you need your own copy to use the mod.

The mod's code and documents are released under the [MIT licence](LICENSE). That does not cover Klei's game, assets or tools.
