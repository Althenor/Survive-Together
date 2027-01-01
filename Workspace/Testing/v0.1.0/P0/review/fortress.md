# Fortress

<!-- GENERATED from manifests/fortress.json. Only the "Change to" column is yours to edit. -->

Every part of the fortress: materials, health, and what it does. The layout is in scripts/defs/pads.lua.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## Every element at a glance

Worked out from the settings further down; change the numbers there.

| Element | Look | In a new fortress | Health at level 1, 2, 3 | Materials, level 1 | Level 2 | Level 3 |
|---|---|---|---|---|---|---|
| Wall | <img src="../art/preview/wall_hay_full.png" alt="wall_hay_full" height="64"> <img src="../art/preview/wall_wood_full.png" alt="wall_wood_full" height="64"> <img src="../art/preview/wall_stone_full.png" alt="wall_stone_full" height="64"> | 8, level 1 | 450 / 900 / 1350 | Hay wall: 4 cutgrass | Wooden wall: 4 log | Stone wall: 8 rocks, 2 gold |
| Gate | <img src="../art/preview/wall_hay_gate.png" alt="wall_hay_gate" height="64"> <img src="../art/preview/wall_wood_gate.png" alt="wall_wood_gate" height="64"> <img src="../art/preview/wall_stone_gate.png" alt="wall_stone_gate" height="64"> | 4, level 1 | 450 / 900 / 1350 | Hay gate: 6 cutgrass | Wooden gate: 6 log | Stone gate: 10 rocks, 3 gold |
| Ballista Spire | <img src="../art/preview/tower_ballista.png" alt="tower_ballista" height="64"> | 1, level 1 | 300 / 600 / 900 | 4 log, 4 rocks | 6 log, 8 rocks, 3 gold | 14 rocks, 6 gold |
| Bombard Cannon | <img src="../art/preview/tower_bombard.png" alt="tower_bombard" height="64"> | 1, level 1 | 300 / 600 / 900 | 4 log, 4 rocks | 6 log, 8 rocks, 3 gold | 14 rocks, 6 gold |
| Arcane Moon Pylon | <img src="../art/preview/tower_pylon.png" alt="tower_pylon" height="64"> | 1, level 1 | 300 / 600 / 900 | 4 log, 4 rocks | 6 log, 8 rocks, 3 gold | 14 rocks, 6 gold |
| Blade-Whirl Bastion | <img src="../art/preview/tower_sawkeep.png" alt="tower_sawkeep" height="64"> | 1, level 1 | 300 / 600 / 900 | 4 log, 4 rocks | 6 log, 8 rocks, 3 gold | 14 rocks, 6 gold |
| Treasure chest | <img src="https://dontstarve.wiki.gg/images/Chest.png?3ea46e" alt="treasurechest" height="64"> | 4, not built yet | 300 / 600 / 900 | 3 gold | 5 gold | 8 gold |
| Treasure box | <img src="../art/preview/treasury.png" alt="treasury" height="64"> | 1, level 1 | 800 / 1200 / 1600 | Already built | 6 log, 4 rocks | 12 rocks, 8 gold |
| Fortress Keep | <img src="../art/preview/keep.png" alt="keep" height="64"> | 1, level 1 | 1500 / 2250 / 3000 | Already built | 10 gold | 18 gold |
| Storage box | <img src="https://dontstarve.wiki.gg/images/Scaled_Chest.png?426283" alt="dragonflychest" height="64"> | 1 | Cannot be damaged | Already built |  |  |
| Cosy hearth | <img src="../art/smoker.png" alt="smoker" height="64"> | With its card | Cannot be damaged | Free |  |  |
| Sales stall | <img src="../art/preview/stall.png" alt="stall" height="64"> | With its card | Cannot be damaged | Free |  |  |

| Element | Active effect | Passive effect |
|---|---|---|
| Wall | None | Enemies and players cannot pass until it breaks. From level 2, an enemy that bites it takes 15 damage. |
| Gate | None | Opens for players who come within 3 units. Enemies cannot pass until it breaks. From level 2, an enemy that bites it takes 15 damage. |
| Ballista Spire | Hits the nearest enemy within 18 units: 55 damage every 1.6s at level 1. | Enemies and players cannot pass until it breaks. |
| Bombard Cannon | Hits the nearest enemy within 13 units and everything within 3.2 units of it: 42 damage every 2.0s at level 1. | Enemies and players cannot pass until it breaks. |
| Arcane Moon Pylon | Hits the nearest enemy within 12 units: 28 damage every 1.4s at level 1. | Enemies and players cannot pass until it breaks. |
| Blade-Whirl Bastion | Hits the nearest enemy within 6 units and everything within 5.5 units of it: 30 damage every 0.9s at level 1. | Enemies and players cannot pass until it breaks. |
| Treasure chest | None | Pays 2, 4, 7 gold at dawn (level 1, 2, 3) if it survived the night. Besiegers who come within 6 units turn aside to rob it. |
| Treasure box | None | Holds the team's gold. If monsters break it, all of it is lost. It is rebuilt at dawn, empty. Besiegers who come within 10 units turn aside for it. |
| Fortress Keep | Shoots arrows at the nearest enemy, over the walls. See [Tower damage](#tower-damage). | Lights the fort, and dead players return here. By day, enemies leave players within 17 units of it alone. When it is destroyed, everyone deals 25% less damage, moves 15% slower and gets hungry 50% faster until dawn. At dawn its health is restored with the team's gold: 10 gold for all of it after the first night, and 5 more every night. |
| Storage box | Empties the backpack of any player who comes within 4 units. | Holds the team's materials without a limit. Building and the Forge take from here what your backpack does not have. |
| Cosy hearth | Food cooked on it is smoked: it heals like cooked food, and keeps 10 times as long. | Comes with the card of that name, which also heals everyone inside the walls. |
| Sales stall | Sells materials for gold: see [Sales stall](market.md). | Comes with the card of that name. Two more copies of the card add more goods. |

### Tower damage

| Tower | Level 1 | Level 2 | Level 3 |
|---|---|---|---|
| Ballista Spire | 55 every 1.60s (34 per second) | 74 every 1.28s (58 per second) | 94 every 1.07s (88 per second) |
| Bombard Cannon | 42 every 2.00s (21 per second) | 57 every 1.60s (35 per second) | 71 every 1.33s (54 per second) |
| Arcane Moon Pylon | 28 every 1.40s (20 per second) | 38 every 1.12s (34 per second) | 48 every 0.93s (51 per second) |
| Blade-Whirl Bastion | 30 every 0.90s (33 per second) | 40 every 0.72s (56 per second) | 51 every 0.60s (85 per second) |
| Fortress Keep | 30 every 1.20s (25 per second) | 40 every 0.96s (42 per second) | 51 every 0.80s (64 per second) |

### Rules for every element

- Nothing can be built or upgraded at night.
- A destroyed element comes back at dawn for free, at the level it had.
- Damaged walls, gates and towers get back 100% of their lost health at dawn. This is free for now; later it will cost half of what building them from scratch costs.
- A damaged treasure chest keeps its damage until it is upgraded, or destroyed and rebuilt.
- The Keep's health is restored at dawn for gold: 10 gold for all of it after the first night, and 5 more every night. Less damage costs less. If the gold runs out, only part of it is restored, but a destroyed Keep always comes back with 25% of its health.
- Level-up cards bring [fortress upgrades](powerups.md) for the whole team, such as more health, walls that kick and towers that slow.
- For example, each Illegal Gate Spikes adds 30 damage to enemies that bite a gate or wall, at any level, and each Unionized Wrench makes towers fire 15% faster.

# Settings

### All structures

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Tower damage per level `tower_damage_per_level` | 35% |  | Added for each level after the first |
| Tower attack speed per level `tower_speed_per_level` | 25% |  | Added for each level after the first |
| Damage to attackers `thorns` | 15 |  | Per bite on a gate or wall, without any powerup |
| From level `thorns_from_level` | 2 |  | Gates and walls below this level do not hurt attackers |
| Safe distance by day `safe_radius` | 17 units |  | Enemies ignore players this close to the Fortress until night |
| Chest robbing range `chest_rob_range` | 6 units |  | Besiegers this close to a treasure chest go for it first |
| Gate opens at `gate_opens_at` | 3 units |  | How close a player must be |
| Repaired at dawn `dawn_repair` | 100% |  | Share of the lost health that damaged walls, gates and towers get back, for free for now |
| Treasure box: besiegers come from `treasury_rob_range` | 10 units |  | Besiegers this close turn aside for it |
| Restoring the Keep `restore_gold` | 10 |  | Gold for all of its health at the first dawn. Less damage costs less |
| More every night `restore_gold_per_wave` | 5 |  | Gold |
| Without any gold `restore_least` | 25% |  | A destroyed Keep comes back with at least this much health |

## Structures

### Wall

`structures.WALL`

<img src="../art/preview/wall_stone_full.png" alt="wall_stone_full" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 450 |  |  |
| Health per further level `hp_per_level` | 450 |  |  |
| Price, level 1 `costs.1` | 4 cutgrass |  |  |
| Price, level 2 `costs.2` | 4 log |  |  |
| Price, level 3 `costs.3` | 8 rocks, 2 gold |  |  |

### Gate

`structures.GATE`

<img src="../art/preview/wall_stone_gate.png" alt="wall_stone_gate" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 450 |  |  |
| Health per further level `hp_per_level` | 450 |  |  |
| Price, level 1 `costs.1` | 6 cutgrass |  |  |
| Price, level 2 `costs.2` | 6 log |  |  |
| Price, level 3 `costs.3` | 10 rocks, 3 gold |  |  |

### Tower

`structures.TOWER`

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 300 |  |  |
| Health per further level `hp_per_level` | 300 |  |  |
| Price, level 1 `costs.1` | 4 log, 4 rocks |  |  |
| Price, level 2 `costs.2` | 6 log, 8 rocks, 3 gold |  |  |
| Price, level 3 `costs.3` | 14 rocks, 6 gold |  |  |

### Treasure chest

`structures.ECONOMY`

<img src="https://dontstarve.wiki.gg/images/Chest.png?3ea46e" alt="treasurechest" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 300 |  |  |
| Health per further level `hp_per_level` | 300 |  |  |
| Gold each dawn, level 1 `gold_per_dawn.1` | 2 |  | Only if it survived the night |
| Gold each dawn, level 2 `gold_per_dawn.2` | 4 |  | Only if it survived the night |
| Gold each dawn, level 3 `gold_per_dawn.3` | 7 |  | Only if it survived the night |
| Price, level 1 `costs.1` | 3 gold |  |  |
| Price, level 2 `costs.2` | 5 gold |  |  |
| Price, level 3 `costs.3` | 8 gold |  |  |

### Treasure box

`structures.TREASURY`

<img src="../art/preview/treasury.png" alt="treasury" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 800 |  |  |
| Health per further level `hp_per_level` | 400 |  |  |
| Price, level 1 `costs.1` | free |  |  |
| Price, level 2 `costs.2` | 6 log, 4 rocks |  |  |
| Price, level 3 `costs.3` | 12 rocks, 8 gold |  |  |

### Fortress Keep

`structures.CITADEL`

<img src="../art/preview/keep.png" alt="keep" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 1500 |  |  |
| Health per further level `hp_per_level` | 750 |  |  |
| Price, level 1 `costs.1` | free |  |  |
| Price, level 2 `costs.2` | 10 gold |  |  |
| Price, level 3 `costs.3` | 18 gold |  |  |

## Towers

### Ballista Spire

`towers.ballista`

<img src="../art/preview/tower_ballista.png" alt="tower_ballista" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 55 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.6s |  | Before attack speed bonuses |
| Range `range` | 18 units |  | One ground tile is 4 units |

### Bombard Cannon

`towers.bombard`

<img src="../art/preview/tower_bombard.png" alt="tower_bombard" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 42 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 2s |  | Before attack speed bonuses |
| Range `range` | 13 units |  | One ground tile is 4 units |
| Blast radius `aoe` | 3.2 units |  | Around the target |

### Arcane Moon Pylon

`towers.pylon`

<img src="../art/preview/tower_pylon.png" alt="tower_pylon" height="110">

See [the list](#every-element-at-a-glance) for its effects.

**Not working as designed:** It was designed to jump to 3 enemies, but hits only one. Until that is built it is the weakest tower.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 28 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.4s |  | Before attack speed bonuses |
| Range `range` | 12 units |  | One ground tile is 4 units |

### Blade-Whirl Bastion

`towers.sawkeep`

<img src="../art/preview/tower_sawkeep.png" alt="tower_sawkeep" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 30 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 0.9s |  | Before attack speed bonuses |
| Range `range` | 6 units |  | One ground tile is 4 units |
| Blast radius `aoe` | 5.5 units |  | Around the target |

### Fortress Keep

`towers.keep`

<img src="../art/preview/keep.png" alt="keep" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 30 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.2s |  | Before attack speed bonuses |
| Range `range` | 16 units |  | One ground tile is 4 units |

### Storage box

`other.storage_box`

<img src="https://dontstarve.wiki.gg/images/Scaled_Chest.png?426283" alt="dragonflychest" height="110">

See [the list](#every-element-at-a-glance) for its effects.

It has no settings of its own.

### Cosy hearth

`other.cosy_hearth`

<img src="../art/smoker.png" alt="smoker" height="110">

See [the list](#every-element-at-a-glance) for its effects.

It has no settings of its own.

### Sales stall

`other.sales_stall`

<img src="../art/preview/stall.png" alt="stall" height="110">

See [the list](#every-element-at-a-glance) for its effects.

It has no settings of its own.
