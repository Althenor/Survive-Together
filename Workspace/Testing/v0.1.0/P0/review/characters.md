# Characters

<!-- GENERATED from manifests/characters.json. Only the "Change to" column is yours to edit. -->

Everything that belongs to one character: traits, starting weapon and armour, their own skill cards and Forge items, and the numbers behind the traits. The other characters keep DST's abilities until these five are balanced (TODO-11).

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## Everything by character

The names lead to the numbers. "What it does" is the text on the card, for the first copy or level. Each character can also get everything that isn't tied to somebody: see [Powerups](powerups.md), [Weapons](weapons.md) and [Forge](forge.md).

|  | Character | Health | Hunger | A full stomach lasts | Backpack | Full of rocks |
|---|---|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/thumb/Wilson_Head.png/64px-Wilson_Head.png?e312e4" alt="head_wilson" height="48"> | Wilson | 150, 250 after 10 nights | 150 | 2 days | 20 items | 26.7% slower |
| <img src="https://dontstarve.wiki.gg/images/thumb/Willow_Head.png/64px-Willow_Head.png?9d8150" alt="head_willow" height="48"> | Willow | 150 | 150 | 2 days | 15 items | 20% slower |
| <img src="https://dontstarve.wiki.gg/images/thumb/Wolfgang_Head.png/64px-Wolfgang_Head.png?614698" alt="head_wolfgang" height="48"> | Wolfgang | 250 | 200 | 2.7 days | 60 items | 15% slower, and +60% damage |
| <img src="https://dontstarve.wiki.gg/images/thumb/Wurt_Head.png/64px-Wurt_Head.png?27e9f4" alt="head_wurt" height="48"> | Wurt | 200 | 200 | 2.7 days | 30 items | 40% slower |
| <img src="https://dontstarve.wiki.gg/images/thumb/WinonaHead.png/64px-WinonaHead.png?3ee829" alt="head_winona" height="48"> | Winona | 150 | 150 | 2 days | 20 items | 26.7% slower |

Hunger is DST's own; health and backpack can be changed further down. A rock weighs the same for everybody but Wolfgang, so a smaller backpack also slows you down less. Everybody uses up 75 hunger a day, 1.5 times as much while the Fortress is destroyed. Lighter materials slow you down less: see [Materials](materials.md).

### Wilson

<img src="https://dontstarve.wiki.gg/images/thumb/Wilson_Head.png/64px-Wilson_Head.png?e312e4" alt="head_wilson" height="64">

Health 150, 250 after 10 nights. Hunger 150. Backpack 20 items.

On the selection screen: **The Gentleman Gunslinger**. Shoots from a distance with the Flintlock Repeater. Weak at first, so he needs a team around him. His guns jam less with every team level. Grows a tougher beard every night he survives.

**Only Wilson:**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="48"> | [Beard of Preparation](#beard-of-preparation) | Epic | Every night you survive grows your beard: +10 health and 2% less damage taken, up to 10 times. Dying resets it. Your guns jam 0.5% less per team level. | Trait, from the start |
| <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="48"> | [Flintlock Repeater](weapons.md#flintlock-repeater) | Unique | Shots that go through up to 2 enemies in a line. 26 damage every 1.50s. 10% of shots jam it for 2s. Up to 50% weaker at close range. | Starting weapon |
| <img src="https://dontstarve.wiki.gg/images/Razor.png?daafd5" alt="razor" height="48"> | [Beard Insurance](powerups.md#beard-insurance) | Unique | A deadly hit costs you your beard, not your life: you survive with 30% health. The beard grows back night by night. | Level-up card, once |

**For anyone, but they need the same kind of weapon as the Flintlock Repeater (Gun):**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Gold_Rounds.png?439eba" alt="slingshotammo_gold" height="48"> | [Buy One Bullet, Get Two Free](powerups.md#buy-one-bullet-get-two-free) | Rare | Your guns fire 3 shots at once. Each extra one deals 20% of the damage and adds 1% to the chance of a jam. They fire 20% slower, the revolver 50%. Bosses take 20% less from your guns. | Level-up card, up to 4 copies |
| <img src="../art/cleaning_oil.png" alt="st_cleaning_oil" height="48"> | [Weapon Cleaning Oil](forge.md#weapon-cleaning-oil) | Common | Takes 1% off the chance that a gun jams: most guns on 9% of shots instead of 10%. | Forge: 1 flint, 3 cutgrass, then 2 flint, 6 cutgrass, then 4 flint, 10 cutgrass |

### Willow

<img src="https://dontstarve.wiki.gg/images/thumb/Willow_Head.png/64px-Willow_Head.png?9d8150" alt="head_willow" height="64">

Health 150. Hunger 150. Backpack 15 items.

On the selection screen: **The Volunteer Arsonist**. Throws fire with the Fire Brigade Whistle, which can burn her too. Sets enemies ablaze, and burning ones may explode. Her explosions also hurt teammates and the Fortress. Fire hardly hurts her, but her backpack is small.

**Only Willow:**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="48"> | [Firestarter](#firestarter) | Epic | Your fire has a 35% chance to set enemies ablaze. Each second, a burning one has a 10% chance to explode for 50% of the hit's damage, which hurts teammates and the fort too. Fire hurts you 90% less. | Trait, from the start |
| <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> | [Fire Brigade Whistle](weapons.md#fire-brigade-whistle) | Unique | A fireball that hits everything near its target. 27 damage every 1.10s. | Starting weapon |
| <img src="https://dontstarve.wiki.gg/images/Watering_Can.png?b8551d" alt="wateringcan" height="48"> | [Friendly Fire Department](powerups.md#friendly-fire-department) | Unique | Your explosions and walls of fire no longer hurt teammates or the fort. | Level-up card, once |

**For anyone, but they need the same kind of weapon as the Fire Brigade Whistle (Magic):**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="../art/ember.png" alt="st_ember" height="48"> | [Echoing Fire Alarm](powerups.md#echoing-fire-alarm) | Rare | Your staffs throw 2 fireballs at once. Each extra one deals 40% of the damage. | Level-up card, up to 5 copies |
| <img src="../art/flame_wall.png" alt="st_flame_wall" height="48"> | [Unlicensed Firewall](powerups.md#unlicensed-firewall) | Rare | Magic attacks have a 5% chance to raise a wall of fire: 25 damage a second, critical hits too. Teammates and the fort burn just as much! | Level-up card, up to 4 copies |
| <img src="../art/permit.png" alt="st_permit" height="48"> | [Retroactive Permit](powerups.md#retroactive-permit) | Common | Your walls of fire are 2 units longer, burn 2 seconds longer and deal 25% more damage. To everyone. | Level-up card, up to 3 copies, after Unlicensed Firewall |

### Wolfgang

<img src="https://dontstarve.wiki.gg/images/thumb/Wolfgang_Head.png/64px-Wolfgang_Head.png?614698" alt="head_wolfgang" height="64">

Health 250. Hunger 200. Backpack 60 items.

On the selection screen: **The Hairy Strongman**. Swings the Sledgehammer, which also mines stone. Kills and a heavy backpack make him hit harder, but slow him down. Carries more than anybody else. Badly hurt at night, he may turn into a werewolf. Keep your distance.

**Only Wolfgang:**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Dumbbell.png?2d6d41" alt="dumbbell" height="48"> | [Berserk](#berserk) | Epic | Kills and a heavy backpack (60 items) give up to +60% damage, but only +30% at 50% hunger or less, and make you up to 15% slower. Kills fade after 6 seconds. Badly hurt: werewolf form. You take 20% less from blunt. | Trait, from the start |
| <img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="48"> | [Werewolf](#werewolf) | Epic | At night, each hit below 25% health: 25% chance to be a werewolf for 30s. 60% faster, 3 swipes all around, 1s rest. Every 10 kills give 10 health and 10 food. Drops your backpack, hurts teammates and the fort. | Trait, from the start |
| <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="48"> | [Sledgehammer](weapons.md#sledgehammer) | Unique | Smashes the ground and hits everything near the target. 54 damage every 2.00s. It also mines rocks, 100% faster with a pickaxe. | Starting weapon |
| <img src="https://dontstarve.wiki.gg/images/Moon_Shard.png?50cae4" alt="moonglass" height="48"> | [Full Moon Subscription](powerups.md#full-moon-subscription) | Unique | You can turn into a werewolf below 40% health instead of 25%. Each kill as one adds 0.5s, up to 15s. | Level-up card, once |
| <img src="https://dontstarve.wiki.gg/images/Spicy_Chili.png?ec866b" alt="hotchili" height="48"> | [Anger Mismanagement](powerups.md#anger-mismanagement) | Rare | Each hit while you are badly hurt has a 50% chance to turn you into a werewolf, instead of 25%. | Level-up card, up to 3 copies |
| <img src="https://dontstarve.wiki.gg/images/Back_Scratcher.png?163f0c" alt="trinket_20" height="48"> | [Overdue Manicure](powerups.md#overdue-manicure) | Common | As a werewolf you deal 100% more damage to enemies, on-hit skills too. | Level-up card, any number of copies |
| <img src="https://dontstarve.wiki.gg/images/Meat.png?ff3bf2" alt="meat" height="48"> | [Who's a Good Boy?](powerups.md#whos-a-good-boy) | Rare | Every kill as a werewolf gives +4% damage until you change back, up to +100%, and heals you for 1. | Level-up card, up to 4 copies |
| <img src="https://dontstarve.wiki.gg/images/Walrus_Tusk.png?c4f71d" alt="walrus_tusk" height="48"> | [Paws for Applause](powerups.md#paws-for-applause) | Rare | Your werewolf swipes 4 times in a row instead of 3, each one 30% stronger than the last. | Level-up card, up to 3 copies |
| <img src="https://dontstarve.wiki.gg/images/Cat_Tail.png?cdaf67" alt="coontail" height="48"> | [Off the Leash](powerups.md#off-the-leash) | Common | Your werewolf rests 0.85s between rows of swipes instead of 1s. | Level-up card, up to 4 copies |
| <img src="https://dontstarve.wiki.gg/images/Ageless_Watch.png?bfdc67" alt="pocketwatch_heal" height="48"> | [Moonlight Savings Time](powerups.md#moonlight-savings-time) | Rare | You stay a werewolf for 40 seconds instead of 30. | Level-up card, up to 3 copies |
| <img src="../art/studded_collar.png" alt="st_studded_collar" height="48"> | [Studded Collar](forge.md#studded-collar) | Common | As a werewolf you deal 75% more damage and rest 0.05s less. | Forge: 2 flint, 4 cutgrass, then 4 flint, 6 cutgrass, then 8 flint, 8 cutgrass, 2 houndstooth |

**For anyone, but they need the same kind of weapon as the Sledgehammer (Sword):**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Unbalanced_Top.png?850df2" alt="trinket_19" height="48"> | [Unnecessary Spin](powerups.md#unnecessary-spin) | Rare | Every 5th attack with a sword-type weapon also hits everything around you for 60% of its damage. | Level-up card, up to 4 copies |

### Wurt

<img src="https://dontstarve.wiki.gg/images/thumb/Wurt_Head.png/64px-Wurt_Head.png?27e9f4" alt="head_wurt" height="64">

Health 200. Hunger 200. Backpack 30 items.

On the selection screen: **The Merm Paladin**. Fights up close with the Halberd, which also chops trees. Starts in a knight's plate and helm. Kills heal the whole team nearby. Auras only work in full armour, with the Halberd in hand.

**Only Wurt:**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="48"> | [Paladin's Oath](#paladins-oath) | Epic | Every 10 kills heal you and teammates nearby for 10. Your chest plate and helm stop 25% of the damage you take. You take 20% less from arcane, 20% more from fire. | Trait, from the start |
| <img src="../art/halberd.png" alt="st_halberd" height="48"> | [Halberd](weapons.md#halberd) | Unique | Slashes every enemy in front of you. 40 damage every 1.60s. It also chops trees, 100% faster with an axe. | Starting weapon |
| <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="48"> | [Knight's Plate](equipment.md) | Unique | 17% less damage taken, worn alone. | Worn from the start |
| <img src="../art/bascinet_front.png" alt="st_bascinet" height="48"> | [Bascinet](equipment.md) | Unique | 12% less damage taken, worn alone. | Worn from the start |
| <img src="https://dontstarve.wiki.gg/images/Yellow_Gem.png?933935" alt="yellowgem" height="48"> | [Holy Smackdown](powerups.md#holy-smackdown) | Rare | When your oath heals, golden light deals 50 damage to enemies close to you. | Level-up card, any number of copies |
| <img src="https://dontstarve.wiki.gg/images/Magiluminescence.png?c5999c" alt="yellowamulet" height="48"> | [Aura of Personal Space](powerups.md#aura-of-personal-space) | Rare | In the paladin set (helm, plate, Halberd), you and teammates nearby take 8% less damage. | Level-up card, up to 4 copies |
| <img src="https://dontstarve.wiki.gg/images/Battle_R%C3%B6nd.png?b26d90" alt="wathgrithr_shield" height="48"> | [The More the Mermier](powerups.md#the-more-the-mermier) | Rare | In the paladin set (helm, plate, Halberd), you take 1% less damage for every enemy close to you, up to 10%. | Level-up card, up to 4 copies |
| <img src="https://dontstarve.wiki.gg/images/Honey_Poultice.png?2d75f8" alt="bandage" height="48"> | [Lay on Fins](powerups.md#lay-on-fins) | Rare | In the paladin set (helm, plate, Halberd), every enemy a swing hits heals you for 1, up to 6 a swing. | Level-up card, up to 4 copies |
| <img src="https://dontstarve.wiki.gg/images/Royal_Jelly.png?7b823e" alt="royal_jelly" height="48"> | [Generous Tithe](powerups.md#generous-tithe) | Common | In the paladin set (helm, plate, Halberd), your oath heals you and teammates nearby for 3 more. | Level-up card, any number of copies |
| <img src="https://dontstarve.wiki.gg/images/Night_Light.png?457474" alt="nightlight" height="48"> | [Divine Snooze Button](powerups.md#divine-snooze-button) | Unique | In the paladin set, a hit below 30% health: nothing hurts you or teammates nearby for 4s. Once every 60s. | Level-up card, once |

**For anyone, but they need the same kind of weapon as the Halberd (Sword):**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Unbalanced_Top.png?850df2" alt="trinket_19" height="48"> | [Unnecessary Spin](powerups.md#unnecessary-spin) | Rare | Every 5th attack with a sword-type weapon also hits everything around you for 60% of its damage. | Level-up card, up to 4 copies |

### Winona

<img src="https://dontstarve.wiki.gg/images/thumb/WinonaHead.png/64px-WinonaHead.png?3ee829" alt="head_winona" height="64">

Health 150. Hunger 150. Backpack 20 items.

On the selection screen: **The Fortress Engineer**. Shoots the Factory Arbalest: one heavy bolt goes through several enemies and hits bosses harder. Towers near her shoot faster. Ballistas aim at whatever she hits. Her critical hits are worse for enemies that are held or slowed.

**Only Winona:**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Trusty_Tape.png?19768f" alt="sewing_tape" height="48"> | [Overtime](#overtime) | Epic | Towers and the Keep within 12 units shoot 25% faster. Ballistas aim at what your arbalest hits. Critical hits deal 30% more to enemies that tendrils hold, 20% if held otherwise, 10% if slowed. | Trait, from the start |
| <img src="../art/factory_arbalest.png" alt="st_factory_arbalest" height="48"> | [Factory Arbalest](weapons.md#factory-arbalest) | Unique | A heavy bolt at the enemy with the most health, through up to 5 in its way. Ballistas aim at what it hits, for 20% more damage. 150 damage every 2.60s. +25% crit chance. 25% more to bosses. | Starting weapon |
| <img src="../art/other_side.png" alt="st_tendrils" height="48"> | [The Other Side](powerups.md#the-other-side) | Unique | Each attack has a 10% chance to let tendrils grow around its target. They hold every monster and player they touch until destroyed. Your attacks cut what holds you, and fire hurts it most. | Level-up card, once |
| <img src="https://dontstarve.wiki.gg/images/Bucket-o-poop.png?e34527" alt="fertilizer" height="48"> | [Miracle Grudge](powerups.md#miracle-grudge) | Common | Your tendrils have 50% more health. | Level-up card, any number of copies, after The Other Side |
| <img src="https://dontstarve.wiki.gg/images/Garden_Hoe.png?f0c642" alt="farm_hoe" height="48"> | [Green Thumbscrew](powerups.md#green-thumbscrew) | Common | Each attack has a 14% chance to let tendrils grow, instead of 10%. | Level-up card, up to 5 copies, after The Other Side |
| <img src="https://dontstarve.wiki.gg/images/Seeds.png?3b6169" alt="seeds" height="48"> | [Invasive Species Permit](powerups.md#invasive-species-permit) | Rare | 2 more tendrils grow at a time. | Level-up card, up to 3 copies, after The Other Side |

**For anyone, but they need the same kind of weapon as the Factory Arbalest (Bow):**

| Look | Name | Tier | What it does | How you get it |
|---|---|---|---|---|
| <img src="https://dontstarve.wiki.gg/images/Boomerang.png?6a121e" alt="boomerang" height="48"> | [Arrow with Commitment Issues](powerups.md#arrow-with-commitment-issues) | Rare | After its last hit, your arrow jumps to 1 more enemy for 50% of the damage. | Level-up card, up to 4 copies |

The sections below hold the numbers of the traits and the transformation.

## Passives

### Beard of Preparation

`passives.wilson` (Epic)

<img src="https://dontstarve.wiki.gg/images/thumb/Wilson_Head.png/64px-Wilson_Head.png?e312e4" alt="head_wilson" height="48"> <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="64">

Every night you survive grows your beard: +10 health and 2% less damage taken, up to 10 times. Dying resets it. Your guns jam 0.5% less per team level.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Levels `levels` | 10 |  |  |  | One for each night. DST draws three beard sizes, so he looks different about every third night. He loses them all when he dies |
| Health `base_health` | 150 |  |  |  | At the start, before traits and upgrades |
| Backpack `backpack_items` | 20 |  |  |  | Materials this character can carry, all kinds together |
| Armour `armor_per_level` | 2.5 | 5.0 | 7.5 |  | Damage taken is multiplied by 100 / (100 + armour) |
| Maximum health `max_health_per_level` | 10 | 20 | 30 |  |  |
| Guns jam less `jam_less_per_team_level` | 0.5% |  |  |  | Taken off the chance to jam, for each team level |

### Firestarter

`passives.willow` (Epic)

<img src="https://dontstarve.wiki.gg/images/thumb/Willow_Head.png/64px-Willow_Head.png?9d8150" alt="head_willow" height="48"> <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="64">

Your fire has a 35% chance to set enemies ablaze. Each second, a burning one has a 10% chance to explode for 50% of the hit's damage, which hurts teammates and the fort too. Fire hurts you 90% less.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health `base_health` | 150 |  | At the start, before traits and upgrades |
| Backpack `backpack_items` | 15 |  | Materials this character can carry, all kinds together |
| Sets enemies on fire `ignite_chance` | 35% |  | Chance for every hit that deals fire damage, if it has no higher one of its own |
| Burning enemies explode `explode_chance` | 10% |  | Chance in every second that an enemy burns from the character's hit. What an explosion sets on fire does not explode |
| Blast radius `blast_radius` | 3 units |  | Around the enemy |
| Blast damage `blast_share` | 50% |  | Of that hit before bonuses. The explosion then gets the bonuses itself |
| Damage to teammates `player_damage` | 5 |  | Per hit of the claws or per explosion. Before armour and resistance |
| Damage to the fortress `fort_damage` | 10 |  | Per hit of the claws or per explosion, to each wall, gate, tower and box, and to the Keep |

### Berserk

`passives.wolfgang` (Epic)

<img src="https://dontstarve.wiki.gg/images/thumb/Wolfgang_Head.png/64px-Wolfgang_Head.png?614698" alt="head_wolfgang" height="48"> <img src="https://dontstarve.wiki.gg/images/Dumbbell.png?2d6d41" alt="dumbbell" height="64">

Kills and a heavy backpack (60 items) give up to +60% damage, but only +30% at 50% hunger or less, and make you up to 15% slower. Kills fade after 6 seconds. Badly hurt: werewolf form. You take 20% less from blunt.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Fades after `calm_after` | 6s |  | Without a kill |
| Slowdown at full strength `slow_at_full` | 15% |  | Movement speed lost; grows the same way. Replaces the slowdown other characters get from a heavy backpack |
| Damage at full strength `damage_at_full` | 60% |  | Kills and the weight in the backpack add up to it; multiplies all other bonuses |
| Hungry at `hungry_below` | 50% |  | Of a full stomach, or less. Does not count as a werewolf |
| Lost while hungry `hungry_damage` | 50% |  | Of the extra damage. He stays just as slow |
| Health `base_health` | 250 |  | At the start, before traits and upgrades |
| Backpack `backpack_items` | 60 |  | Materials this character can carry, all kinds together |
| Fades by `fade_per_second` | 5 |  | Strength per second |
| Strength per kill `gain_per_kill` | 4 |  |  |
| Resting strength `rest` | 50 |  | Out of 100. DST draws him bigger from 75 and smaller below 25 |

### Paladin's Oath

`passives.wurt` (Epic)

<img src="https://dontstarve.wiki.gg/images/thumb/Wurt_Head.png/64px-Wurt_Head.png?27e9f4" alt="head_wurt" height="48"> <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="110">

Every 10 kills heal you and teammates nearby for 10. Your chest plate and helm stop 25% of the damage you take. You take 20% less from arcane, 20% more from fire.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Kills for a heal `kills_per_heal` | 10 |  |  |
| Health restored `oath_heal` | 10 |  | To the paladin and to teammates nearby |
| Heals teammates within `oath_radius` | 10 units |  |  |
| Health `base_health` | 200 |  | At the start, before traits and upgrades |
| Backpack `backpack_items` | 30 |  | Materials this character can carry, all kinds together |

### Overtime

`passives.winona` (Epic)

<img src="https://dontstarve.wiki.gg/images/thumb/WinonaHead.png/64px-WinonaHead.png?3ee829" alt="head_winona" height="48"> <img src="https://dontstarve.wiki.gg/images/Trusty_Tape.png?19768f" alt="sewing_tape" height="64">

Towers and the Keep within 12 units shoot 25% faster. Ballistas aim at what your arbalest hits. Critical hits deal 30% more to enemies that tendrils hold, 20% if held otherwise, 10% if slowed.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health `base_health` | 150 |  | At the start, before traits and upgrades |
| Backpack `backpack_items` | 20 |  | Materials this character can carry, all kinds together |
| Towers feel it within `overtime_radius` | 12 units |  | Of Winona. One side of the fortress is 24 long, so from the middle she reaches the walls, but not the corners |
| Towers near her shoot faster `overtime_speed` | 25% |  | Every type of tower, and the Keep. Multiplied with all other bonuses. Two Winonas do not add up, and a dead one does not help |
| Critical hits on held enemies `weak_held` | 30% |  | Added to the damage of her critical hits on an enemy that tendrils hold |
| Held by something else `weak_other` | 20% |  | The same when an enemy stands still for another reason: stunned, or eating rotten food |
| Critical hits on slowed enemies `weak_slowed` | 10% |  | Of all three, only the highest counts |

## Transformation

### Werewolf

`forms.werewolf` (Sword, Epic)

<img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="64">

At night, each hit below 25% health: 25% chance to be a werewolf for 30s. 60% faster, 3 swipes all around, 1s rest. Every 10 kills give 10 health and 10 food. Drops your backpack, hurts teammates and the fort.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Starts below `below_health` | 25% |  | Of maximum health, when a hit leaves him there |
| Chance `form_chance` | 25% |  | For each hit that leaves him below that health |
| How long `form_seconds` | 30s |  |  |
| Rest afterwards `form_rest` | 60s |  | It cannot happen again before this |
| Running speed `speed_bonus` | 60% |  | Added while transformed |
| Damage `base_damage` | 38 |  | Per hit, before bonuses |
| Claw swipes in a row `swipes` | 3 |  |  |
| Time between swipes `swipe_gap` | 0.5s |  | Attack speed does not change it |
| Rest after the last swipe `swipe_rest` | 1s |  | Attack speed from skills and the Forge shortens it |
| Shortest rest `swipe_rest_min` | 0.25s |  | Attack speed cannot go below this |
| Kills for a heal `kills_per_drain` | 10 |  | Kills in this form |
| Health for those kills `drain_heal` | 10 |  |  |
| Hunger for those kills `drain_food` | 10 |  | Food points, as if he had eaten |
| Range `range` | 4.5 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 360 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 100% |  | Multiplies the chance of on-hit powerups |
| Damage to teammates `player_damage` | 5 |  | Per hit of the claws or per explosion. Before armour and resistance |
| Damage to the fortress `fort_damage` | 10 |  | Per hit of the claws or per explosion, to each wall, gate, tower and box, and to the Keep |
| Light `light_radius` | 7 units |  | How far it shines; one ground tile is 4 units |

## Starting weapons

### Starting weapons

`starters.starters`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Wilson `wilson` | <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="48"> flintlock_repeater |  |  |
| Wendy `wendy` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Webber `webber` | <img src="../art/bow.png" alt="st_bow" height="48"> hunters_longbow |  |  |
| Willow `willow` | <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> fire_brigade_whistle |  |  |
| Waxwell `waxwell` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Wickerbottom `wickerbottom` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Wolfgang `wolfgang` | <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="48"> sledgehammer |  |  |
| Wortox `wortox` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Woodie `woodie` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Wonkey `wonkey` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> crossbow |  |  |
| Wathgrithr `wathgrithr` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Winona `winona` | <img src="../art/factory_arbalest.png" alt="st_factory_arbalest" height="48"> factory_arbalest |  |  |
| Wurt `wurt` | <img src="../art/halberd.png" alt="st_halberd" height="48"> halberd |  |  |
| Walter `walter` | <img src="../art/bow.png" alt="st_bow" height="48"> hunters_longbow |  |  |
| Wx78 `wx78` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> crossbow |  |  |
| Warly `warly` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Wanda `wanda` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Wormwood `wormwood` | <img src="../art/bow.png" alt="st_bow" height="48"> hunters_longbow |  |  |
| Wes `wes` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
