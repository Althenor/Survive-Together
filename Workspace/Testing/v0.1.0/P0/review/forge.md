# Forge

<!-- GENERATED from manifests/forge.json. Only the "Change to" column is yours to edit. -->

Made with gathered materials, key C. The materials come from the team's storage. Fruits and mushrooms never go there, so they come from the inventory of whoever makes the item, raw ones only.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## Side by side

Pictures marked (ours) were drawn for this mod. The others are DST's own art, shown from the [Don't Starve Wiki](https://dontstarve.wiki.gg/); art by Klei Entertainment.

| <img src="https://dontstarve.wiki.gg/images/Grass_Suit.png?ea9b5d" alt="armorgrass" height="64"> | <img src="https://dontstarve.wiki.gg/images/Cookie_Cutter_Cap.png?8ec02b" alt="cookiecutterhat" height="64"> | <img src="https://dontstarve.wiki.gg/images/Football_Helmet.png?34b12f" alt="footballhat" height="64"> | <img src="https://dontstarve.wiki.gg/images/Log_Suit.png?52bcd2" alt="armorwood" height="64"> | <img src="https://dontstarve.wiki.gg/images/Marble_Suit.png?6019ed" alt="armormarble" height="64"> | <img src="../art/houndskull_side.png" alt="st_houndskull" height="64"> |
|:-:|:-:|:-:|:-:|:-:|:-:|
| Armour Padding | Stone Helmet | Football Helmet | Log Suit | Marble Suit | Houndskull Helmet (ours) |
| <img src="https://dontstarve.wiki.gg/images/Spear.png?63081f" alt="spear" height="64"> | <img src="https://dontstarve.wiki.gg/images/Rope.png?41fbab" alt="rope" height="64"> | <img src="../art/cleaning_oil.png" alt="st_cleaning_oil" height="64"> | <img src="../art/studded_collar.png" alt="st_studded_collar" height="64"> | <img src="https://dontstarve.wiki.gg/images/Healing_Salve.png?e600cb" alt="healingsalve" height="64"> | <img src="https://dontstarve.wiki.gg/images/Red_Pouch.png?2677bb" alt="redpouch" height="64"> |
| Honed Edge | Quickdraw Rig | Weapon Cleaning Oil (ours) | Studded Collar (ours) | Healing Salve | Curiosity Trade-In |
| <img src="https://dontstarve.wiki.gg/images/Axe.png?e4d46a" alt="axe" height="64"> | <img src="https://dontstarve.wiki.gg/images/Pickaxe.png?322f3c" alt="pickaxe" height="64"> | <img src="../art/torch_icon.png" alt="st_torch_stand" height="64"> | <img src="https://dontstarve.wiki.gg/images/Campfire.png?fc5405" alt="campfire" height="64"> |  |  |
| Axe | Pickaxe | Torch Stand (ours) | Campfire |  |  |

### Armour Padding

`gear.armour_padding` (Common, Armour)

<img src="https://dontstarve.wiki.gg/images/Grass_Suit.png?ea9b5d" alt="armorgrass" height="64">

You take 20% less damage.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Armour `armor_per_level` | 25 | 50 | 75 |  | Damage taken is multiplied by 100 / (100 + armour) |
| Price, level 1 `costs.1` | 4 log, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 8 log, 6 rocks |  |  |  |  |
| Price, level 3 `costs.3` | 10 log, 14 rocks, 2 iron |  |  |  |  |

### Stone Helmet

`gear.stone_helmet` (Common, Armour)

<img src="https://dontstarve.wiki.gg/images/Cookie_Cutter_Cap.png?8ec02b" alt="cookiecutterhat" height="64">

+25 maximum health.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Maximum health `max_health_per_level` | 25 | 50 | 75 |  |  |
| Price, level 1 `costs.1` | 4 rocks, 2 twigs |  |  |  |  |
| Price, level 2 `costs.2` | 8 rocks, 4 twigs |  |  |  |  |
| Price, level 3 `costs.3` | 14 rocks, 4 flint |  |  |  |  |

### Football Helmet

`gear.football_helmet` (Common, Armour)

<img src="https://dontstarve.wiki.gg/images/Football_Helmet.png?34b12f" alt="footballhat" height="64">

Wear it on your head to take 12% less damage. It never breaks. Also 15% less from blunt.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 4 twigs, 6 cutgrass |  |  |

### Log Suit

`gear.log_suit` (Common, Armour)

<img src="https://dontstarve.wiki.gg/images/Log_Suit.png?52bcd2" alt="armorwood" height="64">

Wear it on your body to take 17% less damage. It never breaks. Also 15% less from piercing, 25% more from fire.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 8 log, 4 cutgrass |  |  |

### Marble Suit

`gear.marble_suit` (Rare, Armour)

<img src="https://dontstarve.wiki.gg/images/Marble_Suit.png?6019ed" alt="armormarble" height="64">

Wear it on your body to take 29% less damage. You walk 15% slower. It never breaks. Also 20% less from blade and piercing, 15% more from blunt.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 20 rocks, 4 flint, 1 marble, 2 iron |  |  |

### Houndskull Helmet

`gear.houndskull` (Unique, Armour)

<img src="../art/houndskull_side.png" alt="st_houndskull" height="110">

Wear it on your head to take 20% less damage. It never breaks. Also 15% less from blade and piercing. Only one for the whole team.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 10 rocks, 6 flint, 3 iron, 1 minotaurhorn |  |  |

### Honed Edge

`gear.honed_edge` (Common, Weapon upgrade)

<img src="https://dontstarve.wiki.gg/images/Spear.png?63081f" alt="spear" height="64">

All your weapons deal 10% more damage.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Damage, all weapons `might_per_level` | 10% | 20% | 30% |  |  |
| Price, level 1 `costs.1` | 2 rocks, 2 flint |  |  |  |  |
| Price, level 2 `costs.2` | 5 rocks, 5 flint |  |  |  |  |
| Price, level 3 `costs.3` | 10 rocks, 8 flint, 2 iron |  |  |  |  |

### Quickdraw Rig

`gear.quickdraw_rig` (Common, Weapon upgrade)

<img src="https://dontstarve.wiki.gg/images/Rope.png?41fbab" alt="rope" height="64">

All your weapons attack 10% faster.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Attack speed, all weapons `attack_speed_per_level` | 10% | 20% | 30% |  |  |
| Price, level 1 `costs.1` | 4 twigs, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 8 twigs, 8 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 12 twigs, 12 cutgrass, 2 silk |  |  |  |  |

### Weapon Cleaning Oil

`gear.cleaning_oil` (Common, Weapon upgrade)

<img src="../art/cleaning_oil.png" alt="st_cleaning_oil" height="110">

Takes 1% off the chance that a gun jams: most guns on 9% of shots instead of 10%.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Guns jam less `jam_less_per_level` | 1% | 2% | 3% |  | Taken off the chance to jam |
| Price, level 1 `costs.1` | 1 flint, 3 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 2 flint, 6 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 4 flint, 10 cutgrass |  |  |  |  |

### Studded Collar

`gear.studded_collar` (Common, Werewolf upgrade, only Wolfgang)

<img src="../art/studded_collar.png" alt="st_studded_collar" height="110">

As a werewolf you deal 75% more damage and rest 0.05s less.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Damage as a werewolf `claw_damage_per_level` | 75% | 150% | 225% |  | Claws and on-hit skills, against enemies. Teammates and the fortress do not take more |
| Shorter rest `claw_rest_less_per_level` | 0.05s | 0.1s | 0.15s |  | Between two rows of swipes, before attack speed |
| Price, level 1 `costs.1` | 2 flint, 4 cutgrass |  |  |  |  |
| Price, level 2 `costs.2` | 4 flint, 6 cutgrass |  |  |  |  |
| Price, level 3 `costs.3` | 8 flint, 8 cutgrass, 2 houndstooth |  |  |  |  |

### Healing Salve

`gear.healing_salve` (Common, Supply)

<img src="https://dontstarve.wiki.gg/images/Healing_Salve.png?e600cb" alt="healingsalve" height="64">

Restores 40 health right away.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health restored `heal` | 40 |  | At once |
| Price, level 1 `costs.1` | 3 cutgrass, 2 fruits or mushrooms |  |  |

### Curiosity Trade-In

`gear.curiosity_trade_in` (Rare, Supply)

<img src="https://dontstarve.wiki.gg/images/Red_Pouch.png?2677bb" alt="redpouch" height="64">

Everyone in the team picks a card, with the Butcher Mole's good chances. Once a day.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Times per day `per_day` | 1 |  | For the whole team |
| Price, level 1 `costs.1` | 1 unique material of any kind |  |  |

### Axe

`gear.axe` (Common, Tool)

<img src="https://dontstarve.wiki.gg/images/Axe.png?e4d46a" alt="axe" height="64">

Chops trees for logs. It goes in your free hand, and your weapon keeps fighting.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 1 flint, 1 twigs |  |  |

### Pickaxe

`gear.pickaxe` (Common, Tool)

<img src="https://dontstarve.wiki.gg/images/Pickaxe.png?322f3c" alt="pickaxe" height="64">

Mines boulders for rocks and flint. It goes in your free hand, and your weapon keeps fighting.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Price, level 1 `costs.1` | 2 flint, 2 twigs |  |  |

### Torch Stand

`gear.torch_stand` (Common, Utility)

<img src="../art/torch_icon.png" alt="st_torch_stand" height="110">

Place it anywhere. It lights the night, and towers deal 10% more damage to monsters in its light. Some monsters try to put it out.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Light `light_radius` | 6 units |  | How far it shines; one ground tile is 4 units |
| Weakness to towers `tower_weakness` | 10% |  | More damage that monsters inside the light take from towers. Several lights do not add up |
| Health `stand_health` | 120 |  | Once it is gone, so is the fire. It is not repaired |
| Price, level 1 `costs.1` | 3 log, 2 twigs, 2 cutgrass |  |  |

### Campfire

`gear.campfire` (Common, Utility)

<img src="https://dontstarve.wiki.gg/images/Campfire.png?fc5405" alt="campfire" height="64">

Place it anywhere and cook on it: cooked food heals twice as much. Burns whoever walks over it, you too. Some monsters try to put it out.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Light `light_radius` | 5 units |  | How far it shines; one ground tile is 4 units |
| Burns monsters for `walk_burn` | 4 |  | Fire damage per second to a monster that walks over it. How long it burns, and the damage to players: see [effects](effects.md) |
| Size of the fire `walk_burn_radius` | 0.8 units |  | Closer to its middle than this burns |
| Health `stand_health` | 80 |  | Once it is gone, so is the fire. It is not repaired |
| Price, level 1 `costs.1` | 2 log, 3 cutgrass |  |  |
