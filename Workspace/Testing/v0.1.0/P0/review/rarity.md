# Rarity

<!-- GENERATED from manifests/rarity.json. Only the "Change to" column is yours to edit. -->

How common, rare and unique work, and the tier of every material, weapon, skill, fortress upgrade, Forge item and piece of armour. This is the only place where tiers and chances are set.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

## The three tiers

| Tier | Colour | What it is | Stacks? |
|---|---|---|---|
| Common | Grey | Small bonuses that always help. The base of every build | Yes, without a limit |
| Rare | Violet | Stronger, but tied to a condition, such as a chance on hit | Yes. A few stop at 3 to 5 copies |
| Unique | Gold | Changes how you play. Strong at once, but never grows | No, one copy only |

## Chances at a glance

| Where | Common | Rare | Unique |
|---|---|---|---|
| Level-up card | 65% | 28% | 7% |
| Butcher Mole, when it gives cards | 10% | 50% | 40% |
| Any other monster, per kill | 5% | 2% | 1% |
| Butcher Mole, when it drops a material | 0% | 80% | 20% |

## Everything at a glance

|  | Common | Rare | Unique |
|---|---|---|---|
| Materials | Rocks, Cut Stone, Gold Nugget, Nitre, Flint, Boards, Log, Driftwood Piece, Charcoal, Pig Skin, Bone Shards, Manure, Twigs, Rope, Hound's Tooth, Tentacle Spots, Pine Cone, Cut Grass, Cut Reeds, Papyrus, Silk, Beefalo Wool, Beard Hair, Stinger, Ashes | Marble, Moon Rock, Gears, Living Log, Steel Wool, Electrical Doodad | Deerclops Eyeball, Scales, Guardian's Horn, Iridescent Gem |
| Weapons | Iron Broadsword, Hunter's Longbow, Ember Fire Staff | Battle Spear, Ham Bat, Morning Star, Black Powder Revolver, Crossbow, Hand Cannon | Halberd, Flintlock Repeater, Sledgehammer, Fire Brigade Whistle |
| Skills | Beefalo Boot of Yeeting, Comically Large Magnifying Glass, Angry Bee in a Mason Jar, Coward's Running Shoes, Overcaffeinated Jellybeans, Overdue Manicure, Generous Tithe, Off the Leash | Loaded Maxwell Dice, Volt Goat Static Socks, Spontaneous Combustion Muffin, Weaponized Wet Goop, Buy One Bullet, Get Two Free, Echoing Fire Alarm, Unlicensed Firewall, Unnecessary Spin, Arrow with Commitment Issues, Anger Mismanagement, Moonlight Savings Time, Holy Smackdown, Aura of Personal Space, The More the Mermier, Lay on Fins, Who's a Good Boy?, Paws for Applause | Screaming Mandrake in a Pocket, Matching Best-Friend Bracelets, Impatient War Horn, Beard Insurance, Friendly Fire Department, Full Moon Subscription, Divine Snooze Button |
| Fortress upgrades | Unionized Catapult Wrench, Trampoline Battlements, Beefalo-Wool Insulation, Pointier Ammunition, Nosy Lookout | Illegal Gate Spikes, Night-Shift Masons, Frozen Cannon Grease, Pop-Up Spikes | Explosive Rubble, Cosy Hearth, Courier Pigeons |
| Forge | Armour Padding, Stone Helmet, Football Helmet, Log Suit, Honed Edge, Quickdraw Rig, Weapon Cleaning Oil, Studded Collar, Healing Salve, Axe, Pickaxe | Marble Suit, Curiosity Trade-In | Houndskull Helmet |
| Armour | Grass Suit, Log Suit, Beekeeper Hat, Hardwood Hat, Cookie Cutter Cap, Football Helmet, Scrappy Chapauldron | Night Armor, Marble Suit, Snurtle Shell Armor, W.A.R.B.I.S. Armor, Brambleshade Armor, Bramble Husk, Gilded Knight's Chest Plate, Eye Mask, Battle Helm, Commander's Helm, W.A.R.B.I.S. Head Gear, Shelmet, Gilded Knight's Helmet | Knight's Plate, Bascinet, Houndskull Helmet, Thulecite Suit, Scalemail, Bone Armor, Dreadstone Armor, Void Robe, Brightshade Armor, Bee Queen Crown, Bone Helm, Brightshade Helm, Void Cowl, Dreadstone Helm, Thulecite Crown |

## How a skill or fortress card is chosen

1. The card rolls its tier with the chances above.
2. If you already have something of that tier, there is a 50% chance to be offered another copy of it. For fortress upgrades the whole team's copies count. This step is skipped for unique ones.
3. Otherwise, any skill of that tier can come up. Left out are locked ones, unique ones you already have, and skills whose copies only raise a chance that is already 100%.
4. If nothing of that tier is left, the next lower tier is used.

The first card stays a weapon, the second a skill and the third a fortress upgrade. The weapon card mostly offers the next level of a weapon you have; the tier matters when it offers a new one.

## How copies add up

Every copy number 3, 6, 9 and so on of a common or rare skill counts double, except for skills with a limited number of copies.

| Copies you have | 1 | 2 | 3 | 4 | 6 | 9 | 12 |
|---|---|---|---|---|---|---|---|
| They work like | 1 | 2 | 4 | 5 | 8 | 12 | 16 |

A unique skill can be had once, so its numbers are higher from the start. A unique fortress upgrade can be had once by the whole team.

## Chances

### Level-up cards

`chances.level_up_cards`

The tier is rolled first, then a skill or fortress upgrade of that tier. A tier with nothing left to offer passes its turn to the one below. For the weapon card this only matters when it offers a new weapon.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_card` | 65% |  | The three must add up to 100% |
| Rare `rare_card` | 28% |  |  |
| Unique `unique_card` | 7% |  |  |

### Butcher Mole cards

`chances.mole_cards`

Better odds than a level-up, as a reward for the fight.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_card` | 10% |  | The three must add up to 100% |
| Rare `rare_card` | 50% |  |  |
| Unique `unique_card` | 40% |  |  |

### Monster drops

`chances.monster_drops`

One piece each time. Every monster but the Butcher Mole.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_drop` | 5% |  | One piece |
| Rare `rare_drop` | 2% |  | One piece |
| Unique `unique_drop` | 1% |  | One piece |

### Butcher Mole drop

`chances.mole_drop`

When it drops a material instead of giving cards.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_drop` | 0% |  | One piece |
| Rare `rare_drop` | 80% |  | One piece |
| Unique `unique_drop` | 20% |  | One piece |

## Stacking

### Copies of a skill

`stacking.copies`

Common and rare skills stack without a limit, except a few that say how many copies there are. A unique one can be had only once.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Chance of one you already have `owned_chance` | 50% |  | Once the tier is rolled, if you have any of that tier. Without it, stacks are pure luck |
| Mastery: every `mastery_every` | 3 |  | This copy counts double: with 3, the 3rd, 6th, 9th and so on. 0 switches it off |

### Highest weapon level

`stacking.weapon_levels`

Weapons stack by levelling up. Common ones go further.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_level` | 7 |  |  |
| Rare `rare_level` | 6 |  |  |
| Unique `unique_level` | 5 |  |  |

## Materials

25 common, 6 rare, 4 unique. Monsters only drop materials that have a use, or will get one with the new towers. The others can still be found in the world.

| Item | Tier | Change to | Weight | Dropped by monsters | Note |
|---|---|---|---|---|---|
| Rocks `material_tiers.rocks.tier` | Common |  | 10 | Yes |  |
| Cut Stone `material_tiers.cutstone.tier` | Common |  | 10 |  |  |
| Gold Nugget `material_tiers.goldnugget.tier` | Common |  | 8 |  |  |
| Nitre `material_tiers.nitre.tier` | Common |  | 7 |  |  |
| Flint `material_tiers.flint.tier` | Common |  | 6 |  |  |
| Boards `material_tiers.boards.tier` | Common |  | 6 |  |  |
| Log `material_tiers.log.tier` | Common |  | 5 | Yes |  |
| Driftwood Piece `material_tiers.driftwood_log.tier` | Common |  | 4 |  |  |
| Charcoal `material_tiers.charcoal.tier` | Common |  | 3 |  |  |
| Pig Skin `material_tiers.pigskin.tier` | Common |  | 3 |  |  |
| Bone Shards `material_tiers.boneshard.tier` | Common |  | 3 |  |  |
| Manure `material_tiers.poop.tier` | Common |  | 3 |  |  |
| Twigs `material_tiers.twigs.tier` | Common |  | 2 |  |  |
| Rope `material_tiers.rope.tier` | Common |  | 2 |  |  |
| Hound's Tooth `material_tiers.houndstooth.tier` | Common |  | 2 |  |  |
| Tentacle Spots `material_tiers.tentaclespots.tier` | Common |  | 2 |  |  |
| Pine Cone `material_tiers.pinecone.tier` | Common |  | 2 |  |  |
| Cut Grass `material_tiers.cutgrass.tier` | Common |  | 1 | Yes |  |
| Cut Reeds `material_tiers.cutreeds.tier` | Common |  | 1 |  |  |
| Papyrus `material_tiers.papyrus.tier` | Common |  | 1 |  |  |
| Silk `material_tiers.silk.tier` | Common |  | 1 |  |  |
| Beefalo Wool `material_tiers.beefalowool.tier` | Common |  | 1 |  |  |
| Beard Hair `material_tiers.beardhair.tier` | Common |  | 1 |  |  |
| Stinger `material_tiers.stinger.tier` | Common |  | 1 |  |  |
| Ashes `material_tiers.ash.tier` | Common |  | 1 |  |  |
| Marble `material_tiers.marble.tier` | Rare |  | 10 | Yes |  |
| Moon Rock `material_tiers.moonrocknugget.tier` | Rare |  | 9 | Yes |  |
| Gears `material_tiers.gears.tier` | Rare |  | 7 | Yes |  |
| Living Log `material_tiers.livinglog.tier` | Rare |  | 5 |  |  |
| Steel Wool `material_tiers.steelwool.tier` | Rare |  | 3 | Yes |  |
| Electrical Doodad `material_tiers.transistor.tier` | Rare |  | 3 |  |  |
| Deerclops Eyeball `material_tiers.deerclops_eyeball.tier` | Unique |  | 6 |  |  |
| Scales `material_tiers.dragon_scales.tier` | Unique |  | 4 |  |  |
| Guardian's Horn `material_tiers.minotaurhorn.tier` | Unique |  | 8 | Yes |  |
| Iridescent Gem `material_tiers.opalpreciousgem.tier` | Unique |  | 3 |  |  |

## Weapons

3 common, 6 rare, 4 unique. Weapons stack by levelling up. Damage per second is for one enemy, without bonuses.

| Item | Tier | Change to | Highest level | Damage per second at level 1 | At level 5 | At the highest level | Note |
|---|---|---|---|---|---|---|---|
| Iron Broadsword `weapon_tiers.iron_broadsword.tier` | Common |  | 7 | 24 | 67 | 96 |  |
| Hunter's Longbow `weapon_tiers.hunters_longbow.tier` | Common |  | 7 | 30 | 52 | 63 |  |
| Ember Fire Staff `weapon_tiers.ember_staff.tier` | Common |  | 7 | 22 | 38 | 45 |  |
| Battle Spear `weapon_tiers.battle_spear.tier` | Rare |  | 6 | 30 | 52 | 57 |  |
| Ham Bat `weapon_tiers.ham_bat.tier` | Rare |  | 6 | 24 | 42 | 46 |  |
| Morning Star `weapon_tiers.morning_star.tier` | Rare |  | 6 | 23 | 39 | 43 |  |
| Black Powder Revolver `weapon_tiers.black_powder_revolver.tier` | Rare |  | 6 | 36 | 100 | 121 |  |
| Crossbow `weapon_tiers.crossbow.tier` | Rare |  | 6 | 33 | 56 | 62 |  |
| Hand Cannon `weapon_tiers.handcannon.tier` | Rare |  | 6 | 28 | 48 | 52 |  |
| Halberd `weapon_tiers.halberd.tier` | Unique |  | 5 | 25 | 69 | 69 | Wurt starts with it, only Wurt can have it |
| Flintlock Repeater `weapon_tiers.flintlock_repeater.tier` | Unique |  | 5 | 35 | 95 | 95 | Wilson starts with it, only he can have it |
| Sledgehammer `weapon_tiers.sledgehammer.tier` | Unique |  | 5 | 27 | 74 | 74 | Wolfgang starts with it, only he can have it |
| Fire Brigade Whistle `weapon_tiers.fire_brigade_whistle.tier` | Unique |  | 5 | 25 | 68 | 68 | Willow starts with it, only she can have it |

## Skills

8 common, 17 rare, 7 unique. The numbers are on the [powerups page](powerups.md).

| Item | Tier | Change to | What one copy does | Note |
|---|---|---|---|---|
| Beefalo Boot of Yeeting `skill_tiers.beefalo_boot.tier` | Common |  | Hits knock enemies back 25% further. |  |
| Comically Large Magnifying Glass `skill_tiers.magnifying_glass.tier` | Common |  | +10% crit chance and +15% crit damage. |  |
| Angry Bee in a Mason Jar `skill_tiers.angry_bee_jar.tier` | Common |  | Hits have up to a 12% chance to sting for 24 and slow the enemy. |  |
| Coward's Running Shoes `skill_tiers.cowards_shoes.tier` | Common |  | You move 12% faster. |  |
| Overcaffeinated Jellybeans `skill_tiers.overcaffeinated_jellybeans.tier` | Common |  | All your weapons attack 10% faster. |  |
| Overdue Manicure `skill_tiers.overdue_manicure.tier` | Common |  | As a werewolf you deal 100% more damage to enemies, on-hit skills too. | Wolfgang only |
| Generous Tithe `skill_tiers.generous_tithe.tier` | Common |  | In the paladin set (helm, plate, Halberd), your oath heals you and teammates nearby for 3 more. | Wurt only, works in the full paladin set |
| Off the Leash `skill_tiers.off_the_leash.tier` | Common |  | Your werewolf rests 1.7s between rows of swipes instead of 2s. | Wolfgang only. Up to 4 copies |
| Loaded Maxwell Dice `skill_tiers.loaded_maxwell_dice.tier` | Rare |  | +15% crit chance. Double crits have a 15% chance to drop 1 gold. |  |
| Volt Goat Static Socks `skill_tiers.volt_goat_socks.tier` | Rare |  | Hits have up to a 14% chance to zap 3 nearby enemies for 18. |  |
| Spontaneous Combustion Muffin `skill_tiers.spontaneous_muffin.tier` | Rare |  | Hits have up to a 16% chance to explode for 28 damage. |  |
| Weaponized Wet Goop `skill_tiers.weaponized_wet_goop.tier` | Rare |  | Hits have up to a 15% chance to slow an enemy and make it take 25% more damage, for 4s. |  |
| Buy One Bullet, Get Two Free `skill_tiers.bonus_bullets.tier` | Rare |  | Your guns fire 3 shots at once. Each extra one deals 35% of the damage. The revolver then waits 50% longer between shots. | Up to 4 copies. Only offered when you have a gun |
| Echoing Fire Alarm `skill_tiers.echoing_fire_alarm.tier` | Rare |  | Your staffs throw 2 fireballs at once. Each extra one deals 40% of the damage. | Up to 5 copies. Only offered when you have a magic weapon |
| Unlicensed Firewall `skill_tiers.unlicensed_firewall.tier` | Rare |  | Magic attacks have a 5% chance to raise a wall of fire: 25 damage a second. It also burns teammates and the fort! | Up to 4 copies. Only offered when you have a magic weapon |
| Unnecessary Spin `skill_tiers.unnecessary_spin.tier` | Rare |  | Every 5th attack with a sword-type weapon also hits everything around you for 60% of its damage. | Up to 4 copies. Only offered when you have a sword-type weapon |
| Arrow with Commitment Issues `skill_tiers.commitment_issues.tier` | Rare |  | After its last hit, your arrow jumps to 1 more enemy for 50% of the damage. | Up to 4 copies. Only offered when you have a bow or crossbow |
| Anger Mismanagement `skill_tiers.anger_mismanagement.tier` | Rare |  | Each hit while you are badly hurt has a 50% chance to turn you into a werewolf, instead of 25%. | Wolfgang only, up to 3 copies |
| Moonlight Savings Time `skill_tiers.moonlight_savings_time.tier` | Rare |  | You stay a werewolf for 40 seconds instead of 30. | Wolfgang only, up to 3 copies |
| Holy Smackdown `skill_tiers.holy_smackdown.tier` | Rare |  | When your oath heals, golden light deals 50 damage to enemies close to you. | Wurt only |
| Aura of Personal Space `skill_tiers.aura_of_personal_space.tier` | Rare |  | In the paladin set (helm, plate, Halberd), you and teammates nearby take 8% less damage. | Wurt only, works in the full paladin set. Up to 4 copies |
| The More the Mermier `skill_tiers.more_the_mermier.tier` | Rare |  | In the paladin set (helm, plate, Halberd), you take 1% less damage for every enemy close to you, up to 10%. | Wurt only, works in the full paladin set. Up to 4 copies |
| Lay on Fins `skill_tiers.lay_on_fins.tier` | Rare |  | In the paladin set (helm, plate, Halberd), every enemy a swing hits heals you for 1, up to 6 a swing. | Wurt only, works in the full paladin set. Up to 4 copies |
| Who's a Good Boy? `skill_tiers.whos_a_good_boy.tier` | Rare |  | Every kill as a werewolf gives +4% damage until you change back, up to +100%, and heals you for 1. | Wolfgang only. Up to 4 copies |
| Paws for Applause `skill_tiers.paws_for_applause.tier` | Rare |  | Your werewolf swipes 4 times in a row instead of 3, each one 30% stronger than the last. | Wolfgang only. Up to 3 copies |
| Screaming Mandrake in a Pocket `skill_tiers.screaming_mandrake.tier` | Unique |  | When you are hurt, stuns nearby enemies for 1.5s. Recharges in 14s. |  |
| Matching Best-Friend Bracelets `skill_tiers.best_friend_bracelets.tier` | Unique |  | +20% damage and +10% crit chance for each teammate who also has these. | Only offered when you play with others |
| Impatient War Horn `skill_tiers.impatient_war_horn.tier` | Unique |  | Each kill makes you attack 10% faster for 4s, up to 5 kills in a row. |  |
| Beard Insurance `skill_tiers.beard_insurance.tier` | Unique |  | A deadly hit costs you your beard, not your life: you survive with 30% health. The beard grows back night by night. | Wilson only |
| Friendly Fire Department `skill_tiers.friendly_fire_department.tier` | Unique |  | Your walls of fire no longer burn teammates or the fort. | Willow only, once she has the Unlicensed Firewall |
| Full Moon Subscription `skill_tiers.full_moon_subscription.tier` | Unique |  | You can turn into a werewolf below 40% health instead of 25%. Each kill as one adds 0.5s, up to 15s. | Wolfgang only |
| Divine Snooze Button `skill_tiers.divine_snooze_button.tier` | Unique |  | In the paladin set, a hit below 30% health: nothing hurts you or teammates nearby for 4s. Once every 60s. | Wurt only, works in the full paladin set |

## Fortress upgrades

5 common, 4 rare, 3 unique. They work for the whole team.

| Item | Tier | Change to | What one copy does | Note |
|---|---|---|---|---|
| Unionized Catapult Wrench `fortress_tiers.unionized_wrench.tier` | Common |  | All towers fire 15% faster. |  |
| Trampoline Battlements `fortress_tiers.trampoline_battlements.tier` | Common |  | Gates and walls kick back every enemy that hits them. More copies kick harder. |  |
| Beefalo-Wool Insulation `fortress_tiers.beefalo_wool_insulation.tier` | Common |  | Walls, gates and towers have 25% more health. |  |
| Pointier Ammunition `fortress_tiers.pointier_ammunition.tier` | Common |  | All towers deal 20% more damage. |  |
| Nosy Lookout `fortress_tiers.nosy_lookout.tier` | Common |  | All towers reach 15% further. |  |
| Illegal Gate Spikes `fortress_tiers.illegal_gate_spikes.tier` | Rare |  | Gates and walls deal 30 damage to enemies that hit them. |  |
| Night-Shift Masons `fortress_tiers.night_shift_masons.tier` | Rare |  | Walls, gates and towers that still stand repair 0.5% of their health every second. |  |
| Frozen Cannon Grease `fortress_tiers.frozen_cannon_grease.tier` | Rare |  | Enemies hit by a tower are 20% slower for 2s. |  |
| Pop-Up Spikes `fortress_tiers.pop_up_spikes.tier` | Rare |  | Every 3 seconds, spikes shoot out of gates and walls and deal 18 damage to enemies close by. |  |
| Explosive Rubble `fortress_tiers.explosive_rubble.tier` | Unique |  | A wall, gate or tower that breaks explodes and deals 180 damage to enemies nearby. |  |
| Cosy Hearth `fortress_tiers.cosy_hearth.tier` | Unique |  | Players inside the walls heal 1.0 health every second. |  |
| Courier Pigeons `fortress_tiers.courier_pigeons.tier` | Unique |  | Materials that monsters drop fly straight into the storage box. |  |

## Forge

11 common, 2 rare, 1 unique. No luck here: the tier decides the price. A rare item also costs a rare material, a unique one a unique material.

| Item | Tier | Change to | Price | Note |
|---|---|---|---|---|
| Armour Padding `forge_tiers.armour_padding.tier` | Common |  | 4 log, 4 cutgrass then 8 log, 6 rocks then 10 log, 14 rocks |  |
| Stone Helmet `forge_tiers.stone_helmet.tier` | Common |  | 4 rocks, 2 twigs then 8 rocks, 4 twigs then 14 rocks, 4 flint |  |
| Football Helmet `forge_tiers.football_helmet.tier` | Common |  | 4 twigs, 6 cutgrass |  |
| Log Suit `forge_tiers.log_suit.tier` | Common |  | 8 log, 4 cutgrass |  |
| Honed Edge `forge_tiers.honed_edge.tier` | Common |  | 2 rocks, 2 flint then 5 rocks, 5 flint then 10 rocks, 8 flint |  |
| Quickdraw Rig `forge_tiers.quickdraw_rig.tier` | Common |  | 4 twigs, 4 cutgrass then 8 twigs, 8 cutgrass then 12 twigs, 12 cutgrass |  |
| Weapon Cleaning Oil `forge_tiers.cleaning_oil.tier` | Common |  | 1 flint, 3 cutgrass then 2 flint, 6 cutgrass then 4 flint, 10 cutgrass | Only helps with guns |
| Studded Collar `forge_tiers.studded_collar.tier` | Common |  | 2 flint, 4 cutgrass then 4 flint, 6 cutgrass then 8 flint, 8 cutgrass | Wolfgang only |
| Healing Salve `forge_tiers.healing_salve.tier` | Common |  | 3 cutgrass |  |
| Axe `forge_tiers.axe.tier` | Common |  | 1 flint, 1 twigs |  |
| Pickaxe `forge_tiers.pickaxe.tier` | Common |  | 2 flint, 2 twigs |  |
| Marble Suit `forge_tiers.marble_suit.tier` | Rare |  | 20 rocks, 4 flint, 1 marble |  |
| Curiosity Trade-In `forge_tiers.curiosity_trade_in.tier` | Rare |  | 1 unique material of any kind | Once a day for the team |
| Houndskull Helmet `forge_tiers.houndskull.tier` | Unique |  | 10 rocks, 6 flint, 1 minotaurhorn | Once per team |

## Armour

7 common, 13 rare, 15 unique. Pieces marked "Not yet" cannot be had so far; their tier is for later.

| Item | Tier | Change to | Less damage taken | In the mod | Note |
|---|---|---|---|---|---|
| Grass Suit `armour_tiers.armorgrass.tier` | Common |  | 13% | Not yet |  |
| Log Suit `armour_tiers.armorwood.tier` | Common |  | 17% | Sold in the Forge |  |
| Beekeeper Hat `armour_tiers.beehat.tier` | Common |  | 0% | Not yet |  |
| Hardwood Hat `armour_tiers.woodcarvedhat.tier` | Common |  | 11% | Not yet |  |
| Cookie Cutter Cap `armour_tiers.cookiecutterhat.tier` | Common |  | 11% | Not yet |  |
| Football Helmet `armour_tiers.footballhat.tier` | Common |  | 12% | Sold in the Forge |  |
| Scrappy Chapauldron `armour_tiers.scraphat.tier` | Common |  | 12% | Not yet |  |
| Night Armor `armour_tiers.armor_sanity.tier` | Rare |  | 19% | Not yet |  |
| Marble Suit `armour_tiers.armormarble.tier` | Rare |  | 29% | Sold in the Forge |  |
| Snurtle Shell Armor `armour_tiers.armorsnurtleshell.tier` | Rare |  | 13% | Not yet |  |
| W.A.R.B.I.S. Armor `armour_tiers.armorwagpunk.tier` | Rare |  | 17% | Not yet |  |
| Brambleshade Armor `armour_tiers.armor_lunarplant_husk.tier` | Rare |  | 17% | Not yet |  |
| Bramble Husk `armour_tiers.armor_bramble.tier` | Rare |  | 17% | Not yet |  |
| Gilded Knight's Chest Plate `armour_tiers.armor_yoth_knight.tier` | Rare |  | 18% | Not yet |  |
| Eye Mask `armour_tiers.eyemaskhat.tier` | Rare |  | 12% | Not yet |  |
| Battle Helm `armour_tiers.wathgrithrhat.tier` | Rare |  | 12% | Not yet |  |
| Commander's Helm `armour_tiers.wathgrithr_improvedhat.tier` | Rare |  | 12% | Not yet |  |
| W.A.R.B.I.S. Head Gear `armour_tiers.wagpunkhat.tier` | Rare |  | 12% | Not yet |  |
| Shelmet `armour_tiers.slurtlehat.tier` | Rare |  | 13% | Not yet |  |
| Gilded Knight's Helmet `armour_tiers.yoth_knighthat.tier` | Rare |  | 13% | Not yet |  |
| Knight's Plate `armour_tiers.st_knight_plate.tier` | Unique |  | 17% | Worn from the start |  |
| Bascinet `armour_tiers.st_bascinet.tier` | Unique |  | 12% | Worn from the start |  |
| Houndskull Helmet `armour_tiers.st_houndskull.tier` | Unique |  | 20% | Sold in the Forge |  |
| Thulecite Suit `armour_tiers.armorruins.tier` | Unique |  | 18% | Not yet |  |
| Scalemail `armour_tiers.armordragonfly.tier` | Unique |  | 15% | Not yet |  |
| Bone Armor `armour_tiers.armorskeleton.tier` | Unique |  | 0% | Not yet |  |
| Dreadstone Armor `armour_tiers.armordreadstone.tier` | Unique |  | 18% | Not yet |  |
| Void Robe `armour_tiers.armor_voidcloth.tier` | Unique |  | 17% | Not yet |  |
| Brightshade Armor `armour_tiers.armor_lunarplant.tier` | Unique |  | 17% | Not yet |  |
| Bee Queen Crown `armour_tiers.hivehat.tier` | Unique |  | 11% | Not yet |  |
| Bone Helm `armour_tiers.skeletonhat.tier` | Unique |  | 11% | Not yet |  |
| Brightshade Helm `armour_tiers.lunarplanthat.tier` | Unique |  | 12% | Not yet |  |
| Void Cowl `armour_tiers.voidclothhat.tier` | Unique |  | 12% | Not yet |  |
| Dreadstone Helm `armour_tiers.dreadstonehat.tier` | Unique |  | 13% | Not yet |  |
| Thulecite Crown `armour_tiers.ruinshat.tier` | Unique |  | 13% | Not yet |  |
