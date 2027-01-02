# Fortress

<!-- GENERATED from manifests/fortress.json. Only the "Change to" column is yours to edit. -->

Every part of the fortress: materials, health, and what it does. The layout is in scripts/defs/pads.lua.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## Every element at a glance

Worked out from the settings further down; change the numbers there.

| Element | Look | In a new fortress | Health at each level | Price, level 1 | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|---|---|
| Wall | <img src="../art/preview/wall_hay_full.png" alt="wall_hay_full" height="64"> <img src="../art/preview/wall_wood_full.png" alt="wall_wood_full" height="64"> <img src="../art/preview/wall_stone_full.png" alt="wall_stone_full" height="64"> | 8, level 1 | 250 / 600 / 1100 | Hay wall: 4 cutgrass | Wooden wall: 4 log | Stone wall: 8 rocks, 2 gold |  |
| Gate | <img src="../art/preview/wall_hay_gate.png" alt="wall_hay_gate" height="64"> <img src="../art/preview/wall_wood_gate.png" alt="wall_wood_gate" height="64"> <img src="../art/preview/wall_stone_gate.png" alt="wall_stone_gate" height="64"> | 4, level 1 | 250 / 600 / 1100 | Hay gate: 6 cutgrass | Wooden gate: 6 log | Stone gate: 10 rocks, 3 gold |  |
| Ballista Spire | <img src="../art/preview/tower_ballista_hay.png" alt="tower_ballista_hay" height="64"> <img src="../art/preview/tower_ballista_wood.png" alt="tower_ballista_wood" height="64"> <img src="../art/preview/tower_ballista.png" alt="tower_ballista" height="64"> | 4, level 1 | 200 / 450 / 900 | Not possible | Not possible | From a stone Ballista Spire: 6 log, 2 goldnugget |  |
| Bombard Cannon | <img src="../art/preview/tower_bombard.png" alt="tower_bombard" height="64"> | 0, level 1 | 200 / 450 / 900 | Not possible | Not possible | From a stone Ballista Spire: 4 goldnugget, 2 marble |  |
| Arcane Moon Pylon | <img src="../art/preview/tower_pylon.png" alt="tower_pylon" height="64"> | 0, level 1 | 200 / 450 / 900 | Not possible | Not possible | From a stone Ballista Spire: 4 goldnugget, 2 moonrocknugget |  |
| Blade-Whirl Bastion | <img src="../art/preview/tower_sawkeep.png" alt="tower_sawkeep" height="64"> | 0, level 1 | 200 / 450 / 900 | Not possible | Not possible | From a stone Ballista Spire: 4 goldnugget, 1 gears |  |
| Treasure box | <img src="../art/preview/treasury.png" alt="treasury" height="64"> <img src="../art/preview/treasury_hut.png" alt="treasury_hut" height="64"> <img src="../art/preview/treasury_stone.png" alt="treasury_stone" height="64"> <img src="../art/preview/treasury_gold.png" alt="treasury_gold" height="64"> | 1, level 1 | 400 / 800 / 1600 / 2600 | Treasure Box: Already built | Treasure Hut: 16 log, 5 gold | Stone Treasury: 30 rocks, 12 gold, 3 goldnugget | Gilded Treasury: 25 gold, 8 goldnugget, 4 marble |
| Storage box | <img src="../art/preview/storage.png" alt="storage" height="64"> <img src="../art/preview/storage_barn.png" alt="storage_barn" height="64"> <img src="../art/preview/storage_stone.png" alt="storage_stone" height="64"> <img src="../art/preview/storage_gold.png" alt="storage_gold" height="64"> | 1, level 1 | 400 / 800 / 1600 / 2600 | Storage Box: Already built | Storage Barn: 16 log, 5 gold | Stone Warehouse: 30 rocks, 12 gold, 3 goldnugget | Gilded Warehouse: 25 gold, 8 goldnugget, 4 marble |
| Fortress Keep | <img src="../art/preview/keep_hay.png" alt="keep_hay" height="64"> <img src="../art/preview/keep_mixed.png" alt="keep_mixed" height="64"> <img src="../art/preview/keep_wood.png" alt="keep_wood" height="64"> <img src="../art/preview/keep_stone.png" alt="keep_stone" height="64"> <img src="../art/preview/keep_gold.png" alt="keep_gold" height="64"> | 1, level 1 | 500 / 1000 / 1500 / 2250 / 3000 | Hay Keep: Already built | Hay and Wood Keep: 20 log, 10 gold | Wooden Keep: 40 log, 20 gold | Stone Keep: 50 rocks, 30 gold, 6 goldnugget |
| Cosy hearth | <img src="../art/smoker.png" alt="smoker" height="64"> | Only its plan, once somebody picks the card | Cannot be damaged | 50 gold |  |  |  |
| Sales stall | <img src="../art/preview/stall.png" alt="stall" height="64"> | Only its plan, once somebody picks the card | Cannot be damaged | 50 gold |  |  |  |

| Element | Active effect | Passive effect |
|---|---|---|
| Wall | None | Enemies and players cannot pass until it breaks. From level 2, an enemy that bites it takes 10 damage. One that dies of it bites once more, 3 times as hard. |
| Gate | None | Opens for players who come within 3 units. Enemies cannot pass until it breaks. From level 2, an enemy that bites it takes 10 damage. One that dies of it bites once more, 3 times as hard. |
| Ballista Spire | Hits the nearest enemy within 18 units: 55 damage every 1.6s at level 1. It shoots within 270 degrees, never back into the fortress. | Enemies and players cannot pass until it breaks. |
| Bombard Cannon | Hits the nearest enemy within 13 units and everything within 3.2 units of it: 42 damage every 2.0s at level 1. | Enemies and players cannot pass until it breaks. |
| Arcane Moon Pylon | Hits the nearest enemy within 12 units and jumps on from enemy to enemy, 3 in all: 28 damage to each every 1.4s at level 1. | Enemies and players cannot pass until it breaks. |
| Blade-Whirl Bastion | Hits the nearest enemy within 6 units and everything within 5.5 units of it: 30 damage every 0.9s at level 1. | Enemies and players cannot pass until it breaks. |
| Treasure box | None | Holds the team's gold. If monsters break it, all of it is lost. It always comes back for free at dawn, but empty. Besiegers who come within 10 units turn aside for it. |
| Storage box | Empties the backpack of any player who comes within 4 units. | Holds the team's materials without a limit. Building and the Forge take from here what your backpack does not have. If monsters break it, all of it is lost. It comes back empty; until then, backpacks are not emptied. Besiegers who come within 10 units turn aside for it. |
| Fortress Keep | Shoots arrows at the nearest enemy, over the walls. See [Tower damage](#tower-damage). Up to 4 players can climb it: each makes its arrows 15% stronger and lets them fly 5% further, and their own bows, guns and staffs deal 25% more damage and reach 30% further. Meanwhile every monster goes for the treasure box. | Enemies and players cannot walk through it. Lights the fort, and dead players return here. By day, enemies leave players within 17 units of it alone. When it is destroyed, everyone deals 25% less damage, moves 15% slower and gets hungry 50% faster until dawn. At dawn its health is restored with the team's gold: 10 gold for all of it after the first night, and 5 more every night. Without enough gold it is patched up for free, but only once; when it falls again after that, the game is over. |
| Cosy hearth | Food cooked on it is smoked: it heals like cooked food, and keeps 10 times as long. | Heals everyone inside the walls. Its card brings the plan; stand at it by day and press U to build it. |
| Sales stall | Sells materials for gold: see [Sales stall](market.md). | Its card brings the plan; stand at it by day and press U to build it. Built up at the stall itself for gold, to level 6. Each level adds more goods. |

### The Keep, level by level

| Level | Look | Name | Health | Price | Its arrows |
|---|---|---|---|---|---|
| 1 | <img src="../art/preview/keep_hay.png" alt="keep_hay" height="64"> | Hay Keep | 500 | Already built | 30 every 1.20s (25 per second) |
| 2 | <img src="../art/preview/keep_mixed.png" alt="keep_mixed" height="64"> | Hay and Wood Keep | 1000 | 20 log, 10 gold | 40 every 0.96s (42 per second) |
| 3 | <img src="../art/preview/keep_wood.png" alt="keep_wood" height="64"> | Wooden Keep | 1500 | 40 log, 20 gold | 51 every 0.80s (64 per second) |
| 4 | <img src="../art/preview/keep_stone.png" alt="keep_stone" height="64"> | Stone Keep | 2250 | 50 rocks, 30 gold, 6 goldnugget | 61 every 0.69s (90 per second) |
| 5 | <img src="../art/preview/keep_gold.png" alt="keep_gold" height="64"> | Gilded Keep | 3000 | 50 gold, 12 goldnugget, 8 marble, 1 unique material of any kind | 72 every 0.60s (120 per second) |

### Tower damage

| Tower | Level 1 | Level 2 | Level 3 |
|---|---|---|---|
| Ballista Spire | 55 every 1.60s (34 per second) | 74 every 1.28s (58 per second) | 94 every 1.07s (88 per second) |
| Bombard Cannon | 42 every 2.00s (21 per second) | 57 every 1.60s (35 per second) | 71 every 1.33s (54 per second) |
| Arcane Moon Pylon | 28 every 1.40s (20 per second) | 38 every 1.12s (34 per second) | 48 every 0.93s (51 per second) |
| Blade-Whirl Bastion | 30 every 0.90s (33 per second) | 40 every 0.72s (56 per second) | 51 every 0.60s (85 per second) |

### Upgrading the towers

All four towers start as a hay Ballista Spire, which becomes wooden and then stone. Stand at a tower by day and press U. Only a stone one (level 3) can be rebuilt as another type, which then is level 3 too, and back. The plans for the other types come from level-up cards and gift boxes, and count for the whole team and every tower; the materials are paid for each tower.

| What | Needs the card | Materials for one tower |
|---|---|---|
| Wooden Ballista Spire | None | 12 log, 2 goldnugget |
| Stone Ballista Spire | None | 20 rocks, 4 goldnugget, 2 marble |
| Ballista Spire | None | 6 log, 2 goldnugget |
| Bombard Cannon | Bombard Cannon Plans | 4 goldnugget, 2 marble |
| Arcane Moon Pylon | Arcane Moon Pylon Plans | 4 goldnugget, 2 moonrocknugget |
| Blade-Whirl Bastion | Blade-Whirl Bastion Plans | 4 goldnugget, 1 gears |

### Rebuilding for gold

Gold for one destroyed element. From the dawn after night 11 on; before that, dawn is free. By hand, the materials of the last upgrade do as well.

| Element | In the fortress | Level 1 | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|
| Wall | 8 | 2 | 3 | 5 |  |
| Gate | 4 | 2 | 4 | 6 |  |
| Tower | 4 | 4 | 7 | 12 |  |
| Treasure box | 1 | Free at dawn | Free at dawn | Free at dawn | Free at dawn |
| Storage box | 1 | Free at dawn | 6 | 12 | 18 |
| **All of them together** | 18 | **40** | **74** | **124** |  |

### Rules for every element

- Nothing can be built or upgraded at night. Only what is destroyed can be rebuilt then.
- **A destroyed wall, gate or tower** can be rebuilt at any time, day or night: stand at it and press U. It costs the materials of its last upgrade or, if you do not have them, gold (see below). It comes back at the level it had, with full health.
- **At dawn, destroyed elements come back for free up to night 10,** at the level they had. After that, dawn pays for each of them with the team's gold: first the Keep, then the storage box, gates, walls and towers, as long as the gold lasts. What is left stays in ruins until somebody rebuilds it, or a later dawn can pay. The treasure box always comes back for free, because its gold is already lost. From then on, the storage box can be rebuilt by hand too.
- Damaged walls, gates and towers get back 100% of their lost health at dawn. This is free for now; later it will cost half of what building them from scratch costs.
- The Keep's health is restored at dawn for gold: 10 gold for all of it after the first night, and 5 more every night. Less damage costs less. If the gold runs out, only part of it is restored, and a fallen Keep comes back with at least 25% of its health for free, but only once in a game. When it falls again after that, the game is over.
- Level-up cards bring [fortress upgrades](powerups.md) for the whole team, such as more health, walls that kick and towers that slow.
- For example, each Illegal Gate Spikes adds 30 damage to enemies that bite a gate or wall, at any level, and each Unionized Wrench makes towers fire 15% faster.

# Settings

### All structures

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Tower damage per level `tower_damage_per_level` | 35% |  | Added for each level after the first, for the Keep too |
| Tower attack speed per level `tower_speed_per_level` | 25% |  | Added for each level after the first, for the Keep too |
| Damage to attackers `thorns` | 10 |  | Per bite on a gate or wall, without any powerup |
| From level `thorns_from_level` | 2 |  | Gates and walls below this level do not hurt attackers |
| Dying bite `dying_bite` | x3 |  | An enemy that dies of this damage does its last bite once more, this many times as hard, to the same piece. Not for Pop-Up Spikes |
| Safe distance by day `safe_radius` | 17 units |  | Enemies ignore players this close to the Fortress until night |
| Gate opens at `gate_opens_at` | 3 units |  | How close a player must be |
| Repaired at dawn `dawn_repair` | 100% |  | Share of the lost health that damaged walls, gates and towers get back, for free for now |
| Free rebuilding, until night `free_dawns` | 10 |  | The dawn after this night is the last one that brings destroyed pieces back for free |
| Treasure box: besiegers come from `treasury_rob_range` | 10 units |  | Besiegers this close turn aside for it |
| Restoring the Keep `restore_gold` | 10 |  | Gold for all of its health at the first dawn. Less damage costs less |
| More every night `restore_gold_per_wave` | 5 |  | Gold |
| Free repair, once `restore_least` | 25% |  | Without enough gold, a fallen Keep comes back with this much health. That works once; when it falls again, the game is over |

### On top of the Keep

`rules.lookout`

Click the Keep to climb it, and walk to climb down. No claws or teeth reach you up there, but the Butcher Mole's stones and the Spider Queen's webs do. And while anyone is up, every monster goes for the treasure box at once, by day too. Blades and hammers do not reach the ground from there.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Room for `lookout_seats` | 4 |  | Players at the same time |
| Bows, guns and magic: damage `lookout_damage` | 25% |  | More, for a player on the Keep |
| Bows, guns and magic: range `lookout_range` | 30% |  | Further, for a player on the Keep |
| The Keep's arrows: damage `keep_damage_each` | 15% |  | More, for each player on it |
| The Keep's arrows: range `keep_range_each` | 5% |  | Further, for each player on it |

### Suspicious Marble

`rules.suspicious_marble`

DST's heavy pieces of marble (a knight's head, a bishop's head and a rook's nose) that lie somewhere in the world. Carry one in front of the walls and put it down: monsters run from it and attack nothing near it, and go around it to other parts of the wall. Inside the walls, or while somebody carries it, it does nothing. Players who stand near it are not attacked either; at night the monsters then go for the Keep. The Butcher Mole is not afraid of it.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Keeps monsters away `fear_radius` | 7 units |  | As far as this. One side of the fortress is 24 long |

## Structures

### Wall

`structures.WALL`

<img src="../art/preview/wall_stone_full.png" alt="wall_stone_full" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health, level 1 `hp.1` | 250 |  | At each level |
| Health, level 2 `hp.2` | 600 |  | At each level |
| Health, level 3 `hp.3` | 1100 |  | At each level |
| Price, level 1 `costs.1` | 4 cutgrass |  |  |
| Price, level 2 `costs.2` | 4 log |  |  |
| Price, level 3 `costs.3` | 8 rocks, 2 gold |  |  |
| Rebuilding for gold, level 1 `rebuild_gold.1` | 2 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 2 `rebuild_gold.2` | 3 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 3 `rebuild_gold.3` | 5 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |

### Gate

`structures.GATE`

<img src="../art/preview/wall_stone_gate.png" alt="wall_stone_gate" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health, level 1 `hp.1` | 250 |  | At each level |
| Health, level 2 `hp.2` | 600 |  | At each level |
| Health, level 3 `hp.3` | 1100 |  | At each level |
| Price, level 1 `costs.1` | 6 cutgrass |  |  |
| Price, level 2 `costs.2` | 6 log |  |  |
| Price, level 3 `costs.3` | 10 rocks, 3 gold |  |  |
| Rebuilding for gold, level 1 `rebuild_gold.1` | 2 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 2 `rebuild_gold.2` | 4 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 3 `rebuild_gold.3` | 6 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |

### Tower

`structures.TOWER`

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health, level 1 `hp.1` | 200 |  | At each level |
| Health, level 2 `hp.2` | 450 |  | At each level |
| Health, level 3 `hp.3` | 900 |  | At each level |
| Price, level 1 `costs.1` | 4 log, 8 cutgrass |  |  |
| Price, level 2 `costs.2` | 12 log, 2 goldnugget |  |  |
| Price, level 3 `costs.3` | 20 rocks, 4 goldnugget, 2 marble |  |  |
| Rebuilding for gold, level 1 `rebuild_gold.1` | 4 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 2 `rebuild_gold.2` | 7 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 3 `rebuild_gold.3` | 12 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |

### Treasure box

`structures.TREASURY`

<img src="../art/preview/treasury.png" alt="treasury" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health, level 1 `hp.1` | 400 |  | At each level |
| Health, level 2 `hp.2` | 800 |  | At each level |
| Health, level 3 `hp.3` | 1600 |  | At each level |
| Health, level 4 `hp.4` | 2600 |  | At each level |
| Price, level 1 `costs.1` | free |  |  |
| Price, level 2 `costs.2` | 16 log, 5 gold |  |  |
| Price, level 3 `costs.3` | 30 rocks, 12 gold, 3 goldnugget |  |  |
| Price, level 4 `costs.4` | 25 gold, 8 goldnugget, 4 marble |  |  |
| Rebuilding for gold, level 1 `rebuild_gold.1` | 0 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 2 `rebuild_gold.2` | 0 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 3 `rebuild_gold.3` | 0 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 4 `rebuild_gold.4` | 0 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |

### Storage box

`structures.STORAGE`

<img src="../art/preview/storage.png" alt="storage" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health, level 1 `hp.1` | 400 |  | At each level |
| Health, level 2 `hp.2` | 800 |  | At each level |
| Health, level 3 `hp.3` | 1600 |  | At each level |
| Health, level 4 `hp.4` | 2600 |  | At each level |
| Price, level 1 `costs.1` | free |  |  |
| Price, level 2 `costs.2` | 16 log, 5 gold |  |  |
| Price, level 3 `costs.3` | 30 rocks, 12 gold, 3 goldnugget |  |  |
| Price, level 4 `costs.4` | 25 gold, 8 goldnugget, 4 marble |  |  |
| Rebuilding for gold, level 1 `rebuild_gold.1` | 0 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 2 `rebuild_gold.2` | 6 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 3 `rebuild_gold.3` | 12 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |
| Rebuilding for gold, level 4 `rebuild_gold.4` | 18 |  | At dawn once that is no longer free, or by hand instead of the materials. 0 is always free at dawn |

### Fortress Keep

`structures.CITADEL`

<img src="../art/preview/keep_stone.png" alt="keep_stone" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health, level 1 `hp.1` | 500 |  | At each level |
| Health, level 2 `hp.2` | 1000 |  | At each level |
| Health, level 3 `hp.3` | 1500 |  | At each level |
| Health, level 4 `hp.4` | 2250 |  | At each level |
| Health, level 5 `hp.5` | 3000 |  | At each level |
| Price, level 1 `costs.1` | free |  |  |
| Price, level 2 `costs.2` | 20 log, 10 gold |  |  |
| Price, level 3 `costs.3` | 40 log, 20 gold |  |  |
| Price, level 4 `costs.4` | 50 rocks, 30 gold, 6 goldnugget |  |  |
| Price, level 5 `costs.5` | 50 gold, 12 goldnugget, 8 marble, 1 unique material of any kind |  |  |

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
| Shooting angle `fire_arc` | 270 |  | Degrees it can shoot in, centred on the outside corner. The tower itself does not move. 360 would be all around |
| Rebuilding a tower as this type `plan_cost` | 6 log, 2 goldnugget |  | Only a stone Ballista Spire can be rebuilt |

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
| Rebuilding a tower as this type `plan_cost` | 4 goldnugget, 2 marble |  | Only a stone Ballista Spire can be rebuilt |

### Arcane Moon Pylon

`towers.pylon`

<img src="../art/preview/tower_pylon.png" alt="tower_pylon" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 28 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.4s |  | Before attack speed bonuses |
| Range `range` | 12 units |  | One ground tile is 4 units |
| Enemies hit `jump_hits` | 3 |  | By one shot, the first one included |
| Reach of a jump `jump_range` | 6 units |  | From the last enemy it hit |
| Rebuilding a tower as this type `plan_cost` | 4 goldnugget, 2 moonrocknugget |  | Only a stone Ballista Spire can be rebuilt |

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
| Rebuilding a tower as this type `plan_cost` | 4 goldnugget, 1 gears |  | Only a stone Ballista Spire can be rebuilt |

### Fortress Keep

`towers.keep`

<img src="../art/preview/keep_stone.png" alt="keep_stone" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 30 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.2s |  | Before attack speed bonuses |
| Range `range` | 16 units |  | One ground tile is 4 units |

### Cosy hearth

`other.cosy_hearth`

<img src="../art/smoker.png" alt="smoker" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Building it `build_cost` | 50 gold |  | Once somebody has picked its card |

### Sales stall

`other.sales_stall`

<img src="../art/preview/stall.png" alt="stall" height="110">

See [the list](#every-element-at-a-glance) for its effects.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Building it `build_cost` | 50 gold |  | Once somebody has picked its card |
