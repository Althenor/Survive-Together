# Forge

<!-- GENERATED from manifests/forge.json. Only the "Change to" column is yours to edit. -->

Made with gathered materials, key C.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

### Armour Padding

`gear.armour_padding` (Common, Armour)

You take 20% less damage.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Armour `armor_per_level` | 25 | 50 | 75 |  | Damage taken is multiplied by 100 / (100 + armour) |
| Price, level 1 `costs.1` | 4 log, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 8 log, 6 rocks |  |  |  |  |
| Price, level 3 `costs.3` | 10 log, 14 rocks |  |  |  |  |

### Stone Helmet

`gear.stone_helmet` (Common, Armour)

+25 maximum health.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Maximum health `max_health_per_level` | 25 | 50 | 75 |  |  |
| Price, level 1 `costs.1` | 4 rocks, 2 twigs |  |  |  |  |
| Price, level 2 `costs.2` | 8 rocks, 4 twigs |  |  |  |  |
| Price, level 3 `costs.3` | 14 rocks, 4 flint |  |  |  |  |

### Football Helmet

`gear.football_helmet` (Common, Armour)

Wear it on your head to take 12% less damage. It never breaks.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 4 twigs, 6 cutgrass |  |  |

### Log Suit

`gear.log_suit` (Common, Armour)

Wear it on your body to take 17% less damage. It never breaks.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 8 log, 4 cutgrass |  |  |

### Marble Suit

`gear.marble_suit` (Rare, Armour)

Wear it on your body to take 29% less damage. You walk 15% slower. It never breaks.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 20 rocks, 4 flint, 1 marble |  |  |

### Houndskull Helmet

`gear.houndskull` (Unique, Armour)

Wear it on your head to take 20% less damage. It never breaks. Only one for the whole team.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 10 rocks, 6 flint, 1 minotaurhorn |  |  |

### Honed Edge

`gear.honed_edge` (Common, Weapon upgrade)

All your weapons deal 10% more damage.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Damage, all weapons `might_per_level` | 10% | 20% | 30% |  |  |
| Price, level 1 `costs.1` | 2 rocks, 2 flint |  |  |  |  |
| Price, level 2 `costs.2` | 5 rocks, 5 flint |  |  |  |  |
| Price, level 3 `costs.3` | 10 rocks, 8 flint |  |  |  |  |

### Quickdraw Rig

`gear.quickdraw_rig` (Common, Weapon upgrade)

All your weapons attack 10% faster.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Attack speed, all weapons `attack_speed_per_level` | 10% | 20% | 30% |  |  |
| Price, level 1 `costs.1` | 4 twigs, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 8 twigs, 8 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 12 twigs, 12 cutgrass |  |  |  |  |

### Weapon Cleaning Oil

`gear.cleaning_oil` (Common, Weapon upgrade)

Takes 1% off the chance that a gun jams: most guns on 9% of shots instead of 10%.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Guns jam less `jam_less_per_level` | 1% | 2% | 3% |  | Taken off the chance to jam |
| Price, level 1 `costs.1` | 1 flint, 3 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 2 flint, 6 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 4 flint, 10 cutgrass |  |  |  |  |

### Studded Collar

`gear.studded_collar` (Common, Werewolf upgrade, only Wolfgang)

As a werewolf you deal 75% more damage and rest 0.1s less.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Damage as a werewolf `claw_damage_per_level` | 75% | 150% | 225% |  | Claws and on-hit skills, against enemies. Teammates and the fortress do not take more |
| Shorter rest `claw_rest_less_per_level` | 0.1s | 0.2s | 0.3s |  | Between two rows of swipes, before attack speed |
| Price, level 1 `costs.1` | 2 flint, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 4 flint, 6 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 8 flint, 8 cutgrass |  |  |  |  |

### Healing Salve

`gear.healing_salve` (Common, Supply)

Restores 40 health right away.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health restored `heal` | 40 |  | At once |
| Price, level 1 `costs.1` | 3 cutgrass |  |  |

### Curiosity Trade-In

`gear.curiosity_trade_in` (Rare, Supply)

Everyone in the team picks a card, with the Butcher Mole's good chances. Once a day.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Times per day `per_day` | 1 |  | For the whole team |
| Price, level 1 `costs.1` | 1 unique material of any kind |  |  |

### Axe

`gear.axe` (Common, Tool)

Chops trees for logs. It goes in your free hand, and your weapon keeps fighting.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 1 flint, 1 twigs |  |  |

### Pickaxe

`gear.pickaxe` (Common, Tool)

Mines boulders for rocks and flint. It goes in your free hand, and your weapon keeps fighting.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 2 flint, 2 twigs |  |  |
