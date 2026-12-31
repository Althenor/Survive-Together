# Forge

<!-- GENERATED from manifests/forge.json. Only the "Change to" column is yours to edit. -->

Made with gathered materials, key C.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

### Log Suit

`gear.log_suit` (Armour)

You take 20% less damage.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Armour `armor_per_level` | 25 | 50 | 75 |  | Damage taken is multiplied by 100 / (100 + armour) |
| Price, level 1 `costs.1` | 4 log, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 8 log, 6 rocks |  |  |  |  |
| Price, level 3 `costs.3` | 10 log, 14 rocks |  |  |  |  |

### Stone Helmet

`gear.stone_helmet` (Armour)

+25 maximum health.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Maximum health `max_health_per_level` | 25 | 50 | 75 |  |  |
| Price, level 1 `costs.1` | 4 rocks, 2 twigs |  |  |  |  |
| Price, level 2 `costs.2` | 8 rocks, 4 twigs |  |  |  |  |
| Price, level 3 `costs.3` | 14 rocks, 4 flint |  |  |  |  |

### Honed Edge

`gear.honed_edge` (Weapon upgrade)

All your weapons deal 10% more damage.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Damage, all weapons `might_per_level` | 10% | 20% | 30% |  |  |
| Price, level 1 `costs.1` | 2 rocks, 2 flint |  |  |  |  |
| Price, level 2 `costs.2` | 5 rocks, 5 flint |  |  |  |  |
| Price, level 3 `costs.3` | 10 rocks, 8 flint |  |  |  |  |

### Quickdraw Rig

`gear.quickdraw_rig` (Weapon upgrade)

All your weapons attack 10% faster.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Attack speed, all weapons `attack_speed_per_level` | 10% | 20% | 30% |  |  |
| Price, level 1 `costs.1` | 4 twigs, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 8 twigs, 8 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 12 twigs, 12 cutgrass |  |  |  |  |

### Healing Salve

`gear.healing_salve` (Supply)

Restores 40 health right away.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health restored `heal` | 40 |  | At once |
| Price, level 1 `costs.1` | 3 cutgrass |  |  |

### Axe

`gear.axe` (Tool)

Chops trees for logs. Also a weak weapon: 14 damage every 1.30s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 1 flint, 1 twigs |  |  |

### Pickaxe

`gear.pickaxe` (Tool)

Mines boulders for rocks and flint. Also a weak weapon: 12 damage every 1.45s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 2 flint, 2 twigs |  |  |
