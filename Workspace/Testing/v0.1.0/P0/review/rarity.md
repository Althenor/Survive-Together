# Rarity

<!-- GENERATED from manifests/rarity.json. Only the "Change to" column is yours to edit. -->

How common, rare, unique and epic work, and the tier of every material, weapon, skill, fortress upgrade, Forge item, piece of armour and character trait. This is the only place where tiers and chances are set.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## The tiers

| Tier | Colour | What it is | Stacks? |
|---|---|---|---|
| Common | Grey | Small bonuses that always help. The base of every build | Yes, without a limit |
| Rare | Violet | Stronger, but tied to a condition, such as a chance on hit | Yes. A few stop at 3 to 10 copies |
| Unique | Gold | Changes how you play. Strong at once, but never grows | No, one copy only |
| Epic | Turquoise | Changes a core rule of the game, and how you play. Incredibly rare | No. Every character starts with their own: the trait. No cards yet, see the proposal |

## Chances at a glance

| Where | Common | Rare | Unique |
|---|---|---|---|
| Level-up card | 65% | 28% | 7% |
| Gift box card | 93% | 6% | 1% |
| Butcher Mole, when it gives cards | 10% | 50% | 40% |
| Any other monster, per kill | 2.5% | 0.4% | 0.1% |
| Butcher Mole, when it drops a material | 0% | 80% | 20% |

Nothing epic can be drawn or dropped yet.

## Everything at a glance

|  | Common | Rare | Unique | Epic |
|---|---|---|---|---|
| Materials | Rocks, Cut Stone, Nitre, Flint, Boards, Log, Driftwood Piece, Charcoal, Pig Skin, Bone Shards, Manure, Twigs, Rope, Hound's Tooth, Tentacle Spots, Pine Cone, Cut Grass, Cut Reeds, Papyrus, Silk, Beefalo Wool, Beard Hair, Stinger, Ashes | Marble, Iron, Moon Rock, Gold Nugget, Gears, Living Log, Steel Wool, Electrical Doodad | Deerclops Eyeball, Scales, Guardian's Horn, Iridescent Gem |  |
| Weapons | Iron Broadsword, Hunter's Longbow, Ember Fire Staff | Battle Spear, Ham Bat, Morning Star, Black Powder Revolver, Crossbow, Hook Gun | Halberd, Flintlock Repeater, Sledgehammer, Fire Brigade Whistle, Factory Arbalest |  |
| Skills | Miracle Grudge, Green Thumbscrew, Beefalo Boot of Yeeting, Comically Large Magnifying Glass, Angry Bee in a Mason Jar, Coward's Running Shoes, Brine-Pickled Cucumbers, Light-Fingered Magpie, Overcaffeinated Jellybeans, Retroactive Permit, Overdue Manicure, Generous Tithe, Off the Leash | Invasive Species Permit, Loaded Maxwell Dice, Volt Goat Static Socks, Spontaneous Combustion Muffin, Weaponized Wet Goop, Buy One Bullet, Get Two Free, Echoing Fire Alarm, Unlicensed Firewall, Unnecessary Spin, Arrow with Commitment Issues, Anger Mismanagement, Moonlight Savings Time, Holy Smackdown, Aura of Personal Space, The More the Mermier, Lay on Fins, Who's a Good Boy?, Paws for Applause | The Other Side, Screaming Mandrake in a Pocket, Matching Best-Friend Bracelets, Impatient War Horn, Beard Insurance, Friendly Fire Department, Full Moon Subscription, Divine Snooze Button |  |
| Fortress upgrades | Unionized Catapult Wrench, Trampoline Battlements, Beefalo-Wool Insulation, Pointier Ammunition, Nosy Lookout | Bombard Cannon Plans, Arcane Moon Pylon Plans, Blade-Whirl Bastion Plans, Illegal Gate Spikes, Night-Shift Masons, Frozen Cannon Grease, Gunpowder-Filled Torches, Morning Clean-Up Crew, Sales Stall, Pop-Up Spikes | Explosive Rubble, Cosy Hearth, Courier Pigeons |  |
| Forge | Armour Padding, Stone Helmet, Football Helmet, Log Suit, Honed Edge, Quickdraw Rig, Weapon Cleaning Oil, Studded Collar, Healing Salve, Axe, Pickaxe, Torch Stand, Campfire | Marble Suit, Curiosity Trade-In | Houndskull Helmet |  |
| Armour | Grass Suit, Log Suit, Beekeeper Hat, Hardwood Hat, Cookie Cutter Cap, Football Helmet, Scrappy Chapauldron | Night Armor, Marble Suit, Snurtle Shell Armor, W.A.R.B.I.S. Armor, Brambleshade Armor, Bramble Husk, Gilded Knight's Chest Plate, Eye Mask, Battle Helm, Commander's Helm, W.A.R.B.I.S. Head Gear, Shelmet, Gilded Knight's Helmet | Knight's Plate, Bascinet, Houndskull Helmet, Thulecite Suit, Scalemail, Bone Armor, Dreadstone Armor, Void Robe, Brightshade Armor, Bee Queen Crown, Bone Helm, Brightshade Helm, Void Cowl, Dreadstone Helm, Thulecite Crown |  |
| Character traits |  |  |  | Beard of Preparation, Firestarter, Berserk, Werewolf, Overtime, Paladin's Oath |

## How a skill or fortress card is chosen

1. The card rolls its tier with the chances above.
2. If you already have something of that tier, there is a 50% chance to be offered another copy of it. For fortress upgrades the whole team's copies count. This step is skipped for unique ones.
3. Otherwise, any skill of that tier can come up. Left out are locked ones, unique ones you already have, and skills whose copies only raise a chance that is already 100%.
4. If nothing of that tier is left, the next lower tier is used.

The first card stays a weapon, the second a skill and the third a fortress upgrade. The weapon card mostly offers the next level of a weapon you have; the tier matters when it offers a new one.

**Turning a card down for good:** right-click a weapon, skill or fortress upgrade. You take nothing this time, and it is never offered to you again in this world; your teammates still get it. If you already have it, you keep what you have. Healing, gem and material cards can't be turned down. If you turn down so many that nothing is left, you get a stack of materials instead.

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

### Gift box cards

`chances.gift_cards`

Gift boxes are mostly for common skills and upgrades.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_card` | 93% |  | The three must add up to 100% |
| Rare `rare_card` | 6% |  |  |
| Unique `unique_card` | 1% |  |  |

### Monster drops

`chances.monster_drops`

One piece each time. Every monster but the Butcher Mole.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_drop` | 2.5% |  | One piece |
| Rare `rare_drop` | 0.4% |  | One piece |
| Unique `unique_drop` | 0.1% |  | One piece |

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

24 common, 8 rare, 4 unique. Monsters only drop materials that have a use, or will get one with the new towers. "All monsters" have the chances in the table above, shared by everything of that tier. Some kinds also leave something of their own: the percentage is an extra chance with each of them, so clockworks are the best source of iron. The others can still be found in the world.

| Item | Look | Tier | Change to | Weight | Dropped by monsters | Note |
|---|---|---|---|---|---|---|
| Rocks `material_tiers.rocks.tier` | <img src="https://dontstarve.wiki.gg/images/Rocks.png?466be3" alt="rocks" height="48"> | Common |  | 10 | All monsters |  |
| Cut Stone `material_tiers.cutstone.tier` | <img src="https://dontstarve.wiki.gg/images/Cut_Stone.png?c2eb47" alt="cutstone" height="48"> | Common |  | 10 |  |  |
| Nitre `material_tiers.nitre.tier` | <img src="https://dontstarve.wiki.gg/images/Nitre.png?3786a1" alt="nitre" height="48"> | Common |  | 7 |  |  |
| Flint `material_tiers.flint.tier` | <img src="https://dontstarve.wiki.gg/images/Flint.png?aadd11" alt="flint" height="48"> | Common |  | 6 |  |  |
| Boards `material_tiers.boards.tier` | <img src="https://dontstarve.wiki.gg/images/Boards.png?79a528" alt="boards" height="48"> | Common |  | 6 |  |  |
| Log `material_tiers.log.tier` | <img src="https://dontstarve.wiki.gg/images/Log.png?ddd681" alt="log" height="48"> | Common |  | 5 | All monsters |  |
| Driftwood Piece `material_tiers.driftwood_log.tier` | <img src="https://dontstarve.wiki.gg/images/Driftwood_Piece.png?4006fa" alt="driftwood_log" height="48"> | Common |  | 4 |  |  |
| Charcoal `material_tiers.charcoal.tier` | <img src="https://dontstarve.wiki.gg/images/Charcoal.png?af2788" alt="charcoal" height="48"> | Common |  | 3 |  |  |
| Pig Skin `material_tiers.pigskin.tier` | <img src="https://dontstarve.wiki.gg/images/Pig_Skin.png?3a7624" alt="pigskin" height="48"> | Common |  | 3 |  |  |
| Bone Shards `material_tiers.boneshard.tier` | <img src="https://dontstarve.wiki.gg/images/Bone_Shards.png?291c61" alt="boneshard" height="48"> | Common |  | 3 |  |  |
| Manure `material_tiers.poop.tier` | <img src="https://dontstarve.wiki.gg/images/Manure.png?f3cf48" alt="poop" height="48"> | Common |  | 3 |  |  |
| Twigs `material_tiers.twigs.tier` | <img src="https://dontstarve.wiki.gg/images/Twigs.png?2fb15c" alt="twigs" height="48"> | Common |  | 2 |  |  |
| Rope `material_tiers.rope.tier` | <img src="https://dontstarve.wiki.gg/images/Rope.png?41fbab" alt="rope" height="48"> | Common |  | 2 |  |  |
| Hound's Tooth `material_tiers.houndstooth.tier` | <img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="48"> | Common |  | 2 | Hound 2%; Red Hound 2% |  |
| Tentacle Spots `material_tiers.tentaclespots.tier` | <img src="https://dontstarve.wiki.gg/images/Tentacle_Spots.png?49ca00" alt="tentaclespots" height="48"> | Common |  | 2 |  |  |
| Pine Cone `material_tiers.pinecone.tier` | <img src="https://dontstarve.wiki.gg/images/Pine_Cone.png?572e0c" alt="pinecone" height="48"> | Common |  | 2 |  |  |
| Cut Grass `material_tiers.cutgrass.tier` | <img src="https://dontstarve.wiki.gg/images/Cut_Grass.png?90b46e" alt="cutgrass" height="48"> | Common |  | 1 | All monsters |  |
| Cut Reeds `material_tiers.cutreeds.tier` | <img src="https://dontstarve.wiki.gg/images/Cut_Reeds.png?1ce430" alt="cutreeds" height="48"> | Common |  | 1 |  |  |
| Papyrus `material_tiers.papyrus.tier` | <img src="https://dontstarve.wiki.gg/images/Papyrus.png?5e1602" alt="papyrus" height="48"> | Common |  | 1 |  |  |
| Silk `material_tiers.silk.tier` | <img src="https://dontstarve.wiki.gg/images/Silk.png?22ef7f" alt="silk" height="48"> | Common |  | 1 | Spider Warrior 2%; Spitter 2%; Cave Spider 2% |  |
| Beefalo Wool `material_tiers.beefalowool.tier` | <img src="https://dontstarve.wiki.gg/images/Beefalo_Wool.png?a13eb8" alt="beefalowool" height="48"> | Common |  | 1 |  |  |
| Beard Hair `material_tiers.beardhair.tier` | <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="48"> | Common |  | 1 |  |  |
| Stinger `material_tiers.stinger.tier` | <img src="https://dontstarve.wiki.gg/images/Stinger.png?79372d" alt="stinger" height="48"> | Common |  | 1 |  |  |
| Ashes `material_tiers.ash.tier` | <img src="https://dontstarve.wiki.gg/images/Ashes.png?fa8e86" alt="ash" height="48"> | Common |  | 1 |  |  |
| Marble `material_tiers.marble.tier` | <img src="https://dontstarve.wiki.gg/images/Marble.png?f93e19" alt="marble" height="48"> | Rare |  | 10 | All monsters |  |
| Iron `material_tiers.st_iron.tier` | <img src="../art/iron.png" alt="st_iron" height="48"> | Rare |  | 9 | All monsters; Clockwork Knight 5%; Clockwork Rook 30% |  |
| Moon Rock `material_tiers.moonrocknugget.tier` | <img src="https://dontstarve.wiki.gg/images/Moon_Rock.png?189e68" alt="moonrocknugget" height="48"> | Rare |  | 9 | All monsters |  |
| Gold Nugget `material_tiers.goldnugget.tier` | <img src="https://dontstarve.wiki.gg/images/Gold_Nugget.png?f67236" alt="goldnugget" height="48"> | Rare |  | 8 |  |  |
| Gears `material_tiers.gears.tier` | <img src="https://dontstarve.wiki.gg/images/Gears.png?bb1d64" alt="gears" height="48"> | Rare |  | 7 | All monsters |  |
| Living Log `material_tiers.livinglog.tier` | <img src="https://dontstarve.wiki.gg/images/Living_Log.png?bdc25f" alt="livinglog" height="48"> | Rare |  | 5 |  |  |
| Steel Wool `material_tiers.steelwool.tier` | <img src="https://dontstarve.wiki.gg/images/Steel_Wool.png?7ec401" alt="steelwool" height="48"> | Rare |  | 3 | All monsters |  |
| Electrical Doodad `material_tiers.transistor.tier` | <img src="https://dontstarve.wiki.gg/images/Electrical_Doodad.png?d7bfec" alt="transistor" height="48"> | Rare |  | 3 |  |  |
| Deerclops Eyeball `material_tiers.deerclops_eyeball.tier` | <img src="https://dontstarve.wiki.gg/images/Deerclops_Eyeball.png?ef9ac6" alt="deerclops_eyeball" height="48"> | Unique |  | 6 | All monsters |  |
| Scales `material_tiers.dragon_scales.tier` | <img src="https://dontstarve.wiki.gg/images/Scales.png?e8adf4" alt="dragon_scales" height="48"> | Unique |  | 4 | All monsters |  |
| Guardian's Horn `material_tiers.minotaurhorn.tier` | <img src="https://dontstarve.wiki.gg/images/Guardian%27s_Horn.png?ef155d" alt="minotaurhorn" height="48"> | Unique |  | 8 | All monsters |  |
| Iridescent Gem `material_tiers.opalpreciousgem.tier` | <img src="https://dontstarve.wiki.gg/images/Iridescent_Gem.png?d67b6f" alt="opalpreciousgem" height="48"> | Unique |  | 3 | All monsters |  |

## Weapons

3 common, 6 rare, 5 unique. Weapons stack by levelling up. Damage per second is for one enemy, without bonuses.

| Item | Look | Tier | Change to | Highest level | Damage per second at level 1 | At level 5 | At the highest level | Note |
|---|---|---|---|---|---|---|---|---|
| Iron Broadsword `weapon_tiers.iron_broadsword.tier` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> | Common |  | 7 | 24 | 67 | 96 |  |
| Hunter's Longbow `weapon_tiers.hunters_longbow.tier` | <img src="../art/bow.png" alt="st_bow" height="48"> | Common |  | 7 | 30 | 52 | 63 |  |
| Ember Fire Staff `weapon_tiers.ember_staff.tier` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> | Common |  | 7 | 22 | 38 | 45 |  |
| Battle Spear `weapon_tiers.battle_spear.tier` | <img src="https://dontstarve.wiki.gg/images/Battle_Spear.png?ea18b7" alt="spear_wathgrithr" height="48"> | Rare |  | 6 | 30 | 52 | 57 |  |
| Ham Bat `weapon_tiers.ham_bat.tier` | <img src="https://dontstarve.wiki.gg/images/Ham_Bat.png?5d0157" alt="hambat" height="48"> | Rare |  | 6 | 24 | 42 | 46 |  |
| Morning Star `weapon_tiers.morning_star.tier` | <img src="../art/morning_star.png" alt="st_morning_star" height="48"> | Rare |  | 6 | 23 | 39 | 43 |  |
| Black Powder Revolver `weapon_tiers.black_powder_revolver.tier` | <img src="../art/black_powder_revolver.png" alt="st_black_powder_revolver" height="48"> | Rare |  | 6 | 36 | 100 | 121 |  |
| Crossbow `weapon_tiers.crossbow.tier` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> | Rare |  | 6 | 58 | 99 | 110 |  |
| Hook Gun `weapon_tiers.hook_gun.tier` | <img src="../art/hook_gun.png" alt="st_hook_gun" height="48"> | Rare |  | 6 | 45 | 77 | 86 |  |
| Halberd `weapon_tiers.halberd.tier` | <img src="../art/halberd.png" alt="st_halberd" height="48"> | Unique |  | 5 | 25 | 86 | 86 | Wurt starts with it, only Wurt can have it |
| Flintlock Repeater `weapon_tiers.flintlock_repeater.tier` | <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="48"> | Unique |  | 5 | 17 | 48 | 48 | Wilson starts with it, only he can have it |
| Sledgehammer `weapon_tiers.sledgehammer.tier` | <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="48"> | Unique |  | 5 | 27 | 111 | 111 | Wolfgang starts with it, only he can have it |
| Fire Brigade Whistle `weapon_tiers.fire_brigade_whistle.tier` | <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> | Unique |  | 5 | 25 | 68 | 68 | Willow starts with it, only she can have it |
| Factory Arbalest `weapon_tiers.factory_arbalest.tier` | <img src="../art/factory_arbalest.png" alt="st_factory_arbalest" height="48"> | Unique |  | 5 | 58 | 99 | 99 | Winona starts with it, only Winona can have it |

## Skills

13 common, 18 rare, 8 unique. The numbers are on the [powerups page](powerups.md).

| Item | Look | Tier | Change to | What one copy does | Note |
|---|---|---|---|---|---|
| Miracle Grudge `skill_tiers.miracle_grudge.tier` | <img src="https://dontstarve.wiki.gg/images/Bucket-o-poop.png?e34527" alt="fertilizer" height="48"> | Common |  | Your tendrils have 50% more health. |  |
| Green Thumbscrew `skill_tiers.green_thumbscrew.tier` | <img src="https://dontstarve.wiki.gg/images/Garden_Hoe.png?f0c642" alt="farm_hoe" height="48"> | Common |  | Each attack has a 14% chance to let tendrils grow, instead of 10%. |  |
| Beefalo Boot of Yeeting `skill_tiers.beefalo_boot.tier` | <img src="https://dontstarve.wiki.gg/images/Saddle.png?af2973" alt="saddle_basic" height="48"> | Common |  | Hits knock enemies back 25% further. |  |
| Comically Large Magnifying Glass `skill_tiers.magnifying_glass.tier` | <img src="../art/magnifying_glass.png" alt="st_magnifying_glass" height="48"> | Common |  | +10% crit chance and +15% crit damage. |  |
| Angry Bee in a Mason Jar `skill_tiers.angry_bee_jar.tier` | <img src="../art/bee_jar.png" alt="st_bee_jar" height="48"> | Common |  | Hits have up to a 12% chance to sting for 24 and slow the enemy. |  |
| Coward's Running Shoes `skill_tiers.cowards_shoes.tier` | <img src="../art/worn_shoes.png" alt="st_worn_shoes" height="48"> | Common |  | You move 12% faster. |  |
| Brine-Pickled Cucumbers `skill_tiers.brine_pickled_cucumbers.tier` | <img src="../art/pickles.png" alt="st_pickles" height="48"> | Common |  | +15% maximum health, counted from what you started with. Also heals you completely right now. |  |
| Light-Fingered Magpie `skill_tiers.light_fingered_magpie.tier` | <img src="https://dontstarve.wiki.gg/images/Jet_Feather.png?447c3b" alt="feather_crow" height="48"> | Common |  | Experience gems come to you from 3.4 units away instead of 2.2. |  |
| Overcaffeinated Jellybeans `skill_tiers.overcaffeinated_jellybeans.tier` | <img src="https://dontstarve.wiki.gg/images/Jellybeans.png?fc2068" alt="jellybean" height="48"> | Common |  | All your weapons attack 10% faster. |  |
| Retroactive Permit `skill_tiers.retroactive_permit.tier` | <img src="../art/permit.png" alt="st_permit" height="48"> | Common |  | Your walls of fire are 2 units longer, burn 2 seconds longer and deal 25% more damage. To everyone. |  |
| Overdue Manicure `skill_tiers.overdue_manicure.tier` | <img src="https://dontstarve.wiki.gg/images/Back_Scratcher.png?163f0c" alt="trinket_20" height="48"> | Common |  | As a werewolf you deal 100% more damage to enemies, on-hit skills too. | Wolfgang only |
| Generous Tithe `skill_tiers.generous_tithe.tier` | <img src="https://dontstarve.wiki.gg/images/Royal_Jelly.png?7b823e" alt="royal_jelly" height="48"> | Common |  | In the paladin set (helm, plate, Halberd), your oath heals you and teammates nearby for 3 more. | Wurt only, works in the full paladin set |
| Off the Leash `skill_tiers.off_the_leash.tier` | <img src="https://dontstarve.wiki.gg/images/Cat_Tail.png?cdaf67" alt="coontail" height="48"> | Common |  | Your werewolf rests 0.85s between rows of swipes instead of 1s. | Wolfgang only. Up to 4 copies |
| Invasive Species Permit `skill_tiers.invasive_species.tier` | <img src="https://dontstarve.wiki.gg/images/Seeds.png?3b6169" alt="seeds" height="48"> | Rare |  | 2 more tendrils grow at a time. |  |
| Loaded Maxwell Dice `skill_tiers.loaded_maxwell_dice.tier` | <img src="../art/maxwell_dice.png" alt="st_maxwell_dice" height="48"> | Rare |  | +15% crit chance. Double crits have a 15% chance to drop 1 gold. |  |
| Volt Goat Static Socks `skill_tiers.volt_goat_socks.tier` | <img src="https://dontstarve.wiki.gg/images/Stockings.png?b9ade0" alt="hermithouse_laundry_socks" height="48"> | Rare |  | Hits have up to a 14% chance to zap 3 nearby enemies for 18. |  |
| Spontaneous Combustion Muffin `skill_tiers.spontaneous_muffin.tier` | <img src="https://dontstarve.wiki.gg/images/Powdercake.png?51199b" alt="powcake" height="48"> | Rare |  | Hits have up to a 16% chance to explode for 28 damage. |  |
| Weaponized Wet Goop `skill_tiers.weaponized_wet_goop.tier` | <img src="https://dontstarve.wiki.gg/images/Wet_Goop.png?b4ce7e" alt="wetgoop" height="48"> | Rare |  | Hits have up to a 15% chance to slow an enemy and make it take 25% more damage for 4s, up to 100% if it happens again. |  |
| Buy One Bullet, Get Two Free `skill_tiers.bonus_bullets.tier` | <img src="https://dontstarve.wiki.gg/images/Gold_Rounds.png?439eba" alt="slingshotammo_gold" height="48"> | Rare |  | Your guns fire 3 shots at once. Each extra one deals 20% of the damage and adds 1% to the chance of a jam. They fire 20% slower, the revolver 50%. Bosses take 20% less from your guns. | Up to 4 copies. Only offered when you have a gun |
| Echoing Fire Alarm `skill_tiers.echoing_fire_alarm.tier` | <img src="../art/ember.png" alt="st_ember" height="48"> | Rare |  | Your staffs throw 2 fireballs at once. Each extra one deals 40% of the damage. | Up to 5 copies. Only offered when you have a magic weapon |
| Unlicensed Firewall `skill_tiers.unlicensed_firewall.tier` | <img src="../art/flame_wall.png" alt="st_flame_wall" height="48"> | Rare |  | Magic attacks have a 5% chance to raise a wall of fire: 25 damage a second, critical hits too. Teammates and the fort burn just as much! | Up to 4 copies. Only offered when you have a magic weapon |
| Unnecessary Spin `skill_tiers.unnecessary_spin.tier` | <img src="https://dontstarve.wiki.gg/images/Unbalanced_Top.png?850df2" alt="trinket_19" height="48"> | Rare |  | Every 5th attack with a sword-type weapon also hits everything around you for 60% of its damage. | Up to 4 copies. Only offered when you have a sword-type weapon |
| Arrow with Commitment Issues `skill_tiers.commitment_issues.tier` | <img src="https://dontstarve.wiki.gg/images/Boomerang.png?6a121e" alt="boomerang" height="48"> | Rare |  | After its last hit, your arrow jumps to 1 more enemy for 50% of the damage. | Up to 4 copies. Only offered when you have a bow or crossbow |
| Anger Mismanagement `skill_tiers.anger_mismanagement.tier` | <img src="https://dontstarve.wiki.gg/images/Spicy_Chili.png?ec866b" alt="hotchili" height="48"> | Rare |  | Each hit while you are badly hurt has a 50% chance to turn you into a werewolf, instead of 25%. | Wolfgang only, up to 3 copies |
| Moonlight Savings Time `skill_tiers.moonlight_savings_time.tier` | <img src="https://dontstarve.wiki.gg/images/Ageless_Watch.png?bfdc67" alt="pocketwatch_heal" height="48"> | Rare |  | You stay a werewolf for 40 seconds instead of 30. | Wolfgang only, up to 3 copies |
| Holy Smackdown `skill_tiers.holy_smackdown.tier` | <img src="https://dontstarve.wiki.gg/images/Yellow_Gem.png?933935" alt="yellowgem" height="48"> | Rare |  | When your oath heals, golden light deals 50 damage to enemies close to you. | Wurt only |
| Aura of Personal Space `skill_tiers.aura_of_personal_space.tier` | <img src="https://dontstarve.wiki.gg/images/Magiluminescence.png?c5999c" alt="yellowamulet" height="48"> | Rare |  | In the paladin set (helm, plate, Halberd), you and teammates nearby take 8% less damage. | Wurt only, works in the full paladin set. Up to 4 copies |
| The More the Mermier `skill_tiers.more_the_mermier.tier` | <img src="https://dontstarve.wiki.gg/images/Battle_R%C3%B6nd.png?b26d90" alt="wathgrithr_shield" height="48"> | Rare |  | In the paladin set (helm, plate, Halberd), you take 1% less damage for every enemy close to you, up to 10%. | Wurt only, works in the full paladin set. Up to 4 copies |
| Lay on Fins `skill_tiers.lay_on_fins.tier` | <img src="https://dontstarve.wiki.gg/images/Honey_Poultice.png?2d75f8" alt="bandage" height="48"> | Rare |  | In the paladin set (helm, plate, Halberd), every enemy a swing hits heals you for 1, up to 6 a swing. | Wurt only, works in the full paladin set. Up to 4 copies |
| Who's a Good Boy? `skill_tiers.whos_a_good_boy.tier` | <img src="https://dontstarve.wiki.gg/images/Meat.png?ff3bf2" alt="meat" height="48"> | Rare |  | Every kill as a werewolf gives +4% damage until you change back, up to +100%, and heals you for 1. | Wolfgang only. Up to 4 copies |
| Paws for Applause `skill_tiers.paws_for_applause.tier` | <img src="https://dontstarve.wiki.gg/images/Walrus_Tusk.png?c4f71d" alt="walrus_tusk" height="48"> | Rare |  | Your werewolf swipes 4 times in a row instead of 3, each one 30% stronger than the last. | Wolfgang only. Up to 3 copies |
| The Other Side `skill_tiers.the_other_side.tier` | <img src="../art/other_side.png" alt="st_tendrils" height="48"> | Unique |  | Each attack has a 10% chance to let tendrils grow around its target. They hold every monster and player they touch until destroyed. Your attacks cut what holds you, and fire hurts it most. |  |
| Screaming Mandrake in a Pocket `skill_tiers.screaming_mandrake.tier` | <img src="https://dontstarve.wiki.gg/images/Mandrake.png?c94a2f" alt="mandrake" height="48"> | Unique |  | When you are hurt, stuns nearby enemies for 1.5s. Recharges in 14s. |  |
| Matching Best-Friend Bracelets `skill_tiers.best_friend_bracelets.tier` | <img src="https://dontstarve.wiki.gg/images/Life_Giving_Amulet.png?4edda4" alt="amulet" height="48"> | Unique |  | +20% damage and +10% crit chance for each teammate who also has these. | Only offered when you play with others |
| Impatient War Horn `skill_tiers.impatient_war_horn.tier` | <img src="https://dontstarve.wiki.gg/images/Beefalo_Horn.png?3c485e" alt="horn" height="48"> | Unique |  | Each kill makes you attack 10% faster for 4s, up to 5 kills in a row. |  |
| Beard Insurance `skill_tiers.beard_insurance.tier` | <img src="https://dontstarve.wiki.gg/images/Razor.png?daafd5" alt="razor" height="48"> | Unique |  | A deadly hit costs you your beard, not your life: you survive with 30% health. The beard grows back night by night. | Wilson only |
| Friendly Fire Department `skill_tiers.friendly_fire_department.tier` | <img src="https://dontstarve.wiki.gg/images/Watering_Can.png?b8551d" alt="wateringcan" height="48"> | Unique |  | Your explosions and walls of fire no longer hurt teammates or the fort. | Willow only |
| Full Moon Subscription `skill_tiers.full_moon_subscription.tier` | <img src="https://dontstarve.wiki.gg/images/Moon_Shard.png?50cae4" alt="moonglass" height="48"> | Unique |  | You can turn into a werewolf below 40% health instead of 25%. Each kill as one adds 0.5s, up to 15s. | Wolfgang only |
| Divine Snooze Button `skill_tiers.divine_snooze_button.tier` | <img src="https://dontstarve.wiki.gg/images/Night_Light.png?457474" alt="nightlight" height="48"> | Unique |  | In the paladin set, a hit below 30% health: nothing hurts you or teammates nearby for 4s. Once every 60s. | Wurt only, works in the full paladin set |

## Fortress upgrades

5 common, 10 rare, 3 unique. They work for the whole team.

| Item | Look | Tier | Change to | What one copy does | Note |
|---|---|---|---|---|---|
| Unionized Catapult Wrench `fortress_tiers.unionized_wrench.tier` | <img src="https://dontstarve.wiki.gg/images/Winona%27s_Catapult.png?9264d6" alt="winona_catapult_item" height="48"> | Common |  | All towers and the Keep fire 15% faster. |  |
| Trampoline Battlements `fortress_tiers.trampoline_battlements.tier` | <img src="https://dontstarve.wiki.gg/images/Straw_Roll.png?79f3a2" alt="bedroll_straw" height="48"> | Common |  | Gates and walls kick back every enemy that hits them. More copies kick harder. |  |
| Beefalo-Wool Insulation `fortress_tiers.beefalo_wool_insulation.tier` | <img src="https://dontstarve.wiki.gg/images/Beefalo_Wool.png?a13eb8" alt="beefalowool" height="48"> | Common |  | The Keep, walls, gates, towers and both boxes have 15% more health. | Up to 10 copies for the team |
| Pointier Ammunition `fortress_tiers.pointier_ammunition.tier` | <img src="https://dontstarve.wiki.gg/images/Stinger.png?79372d" alt="stinger" height="48"> | Common |  | All towers and the Keep deal 20% more damage. |  |
| Nosy Lookout `fortress_tiers.nosy_lookout.tier` | <img src="https://dontstarve.wiki.gg/images/Compass.png?35630a" alt="compass" height="48"> | Common |  | All towers and the Keep reach 15% further. |  |
| Bombard Cannon Plans `fortress_tiers.bombard_plans.tier` | <img src="../art/bombard_icon.png" alt="st_bombard" height="48"> | Rare |  | The team can rebuild any stone Ballista as a Bombard Cannon: 42 damage to everything near its target. Stand at a tower and press U. |  |
| Arcane Moon Pylon Plans `fortress_tiers.pylon_plans.tier` | <img src="../art/pylon_icon.png" alt="st_pylon" height="48"> | Rare |  | The team can rebuild any stone Ballista as an Arcane Moon Pylon: 28 damage that jumps to 3 enemies. Stand at a tower and press U. |  |
| Blade-Whirl Bastion Plans `fortress_tiers.sawkeep_plans.tier` | <img src="../art/sawkeep_icon.png" alt="st_sawkeep" height="48"> | Rare |  | The team can rebuild any stone Ballista as a Blade-Whirl Bastion: 30 damage to everything near its target, very fast. Stand at a tower and press U. |  |
| Illegal Gate Spikes `fortress_tiers.illegal_gate_spikes.tier` | <img src="https://dontstarve.wiki.gg/images/Tooth_Trap.png?1617ba" alt="trap_teeth" height="48"> | Rare |  | Gates and walls deal 30 more damage to enemies that hit them. |  |
| Night-Shift Masons `fortress_tiers.night_shift_masons.tier` | <img src="https://dontstarve.wiki.gg/images/Hammer.png?f51f0a" alt="hammer" height="48"> | Rare |  | Walls, gates and towers that still stand repair 0.5% of their health every second. |  |
| Frozen Cannon Grease `fortress_tiers.frozen_cannon_grease.tier` | <img src="https://dontstarve.wiki.gg/images/Ice.png?8c6842" alt="ice" height="48"> | Rare |  | Enemies hit by a tower or the Keep are 20% slower for 2s. |  |
| Gunpowder-Filled Torches `fortress_tiers.gunpowder_torches.tier` | <img src="../art/torch_bomb.png" alt="st_torch_bomb" height="48"> | Rare |  | A Torch Stand that monsters destroy explodes: 150 damage to every enemy up to 3 squares away in each direction. |  |
| Morning Clean-Up Crew `fortress_tiers.morning_cleanup_crew.tier` | <img src="https://dontstarve.wiki.gg/images/Clean_Sweeper.png?18cf81" alt="reskin_tool" height="48"> | Rare |  | At dawn, 50% of the experience gems on the ground fly in and count for the team, unless the Keep fell that night. | Up to 3 copies for the team. Only offered once the Keep is stone |
| Sales Stall `fortress_tiers.sales_stall.tier` | <img src="../art/stall_icon.png" alt="st_stall" height="48"> | Rare |  | Plans for a stall in the fort: build it for 50 gold. It sells logs, rocks, hay and berries for gold. Purchases raise prices until dawn. Gold also buys the stall more goods. |  |
| Pop-Up Spikes `fortress_tiers.pop_up_spikes.tier` | <img src="https://dontstarve.wiki.gg/images/Bramble_Trap.png?8c32fc" alt="trap_bramble" height="48"> | Rare |  | Every 4 seconds, spikes shoot out of gates and walls and deal 13.5 damage to enemies close by. |  |
| Explosive Rubble `fortress_tiers.explosive_rubble.tier` | <img src="https://dontstarve.wiki.gg/images/Gunpowder.png?4b1084" alt="gunpowder" height="48"> | Unique |  | A wall, gate or tower that breaks explodes and deals 180 damage to enemies nearby. |  |
| Cosy Hearth `fortress_tiers.cosy_hearth.tier` | <img src="../art/hearth.png" alt="st_hearth" height="48"> | Unique |  | Plans for a hearth in the fort: build it for 50 gold. Players inside the walls then heal 1.0 health every second, and food smoked on it keeps 10 times as long as cooked food. |  |
| Courier Pigeons `fortress_tiers.courier_pigeons.tier` | <img src="https://dontstarve.wiki.gg/images/Snowbird.png?1ad8a5" alt="robin_winter" height="48"> | Unique |  | Materials that monsters drop fly straight into the storage box. |  |

## Forge

13 common, 2 rare, 1 unique. No luck here: the tier decides the price. A rare item also costs a rare material, a unique one a unique material.

| Item | Look | Tier | Change to | Price | Note |
|---|---|---|---|---|---|
| Armour Padding `forge_tiers.armour_padding.tier` | <img src="https://dontstarve.wiki.gg/images/Grass_Suit.png?ea9b5d" alt="armorgrass" height="48"> | Common |  | 4 log, 4 cutgrass then 8 log, 6 rocks then 10 log, 14 rocks, 2 iron |  |
| Stone Helmet `forge_tiers.stone_helmet.tier` | <img src="https://dontstarve.wiki.gg/images/Cookie_Cutter_Cap.png?8ec02b" alt="cookiecutterhat" height="48"> | Common |  | 4 rocks, 2 twigs then 8 rocks, 4 twigs then 14 rocks, 4 flint |  |
| Football Helmet `forge_tiers.football_helmet.tier` | <img src="https://dontstarve.wiki.gg/images/Football_Helmet.png?34b12f" alt="footballhat" height="48"> | Common |  | 4 twigs, 6 cutgrass |  |
| Log Suit `forge_tiers.log_suit.tier` | <img src="https://dontstarve.wiki.gg/images/Log_Suit.png?52bcd2" alt="armorwood" height="48"> | Common |  | 8 log, 4 cutgrass |  |
| Honed Edge `forge_tiers.honed_edge.tier` | <img src="https://dontstarve.wiki.gg/images/Spear.png?63081f" alt="spear" height="48"> | Common |  | 2 rocks, 2 flint then 5 rocks, 5 flint then 10 rocks, 8 flint, 2 iron |  |
| Quickdraw Rig `forge_tiers.quickdraw_rig.tier` | <img src="https://dontstarve.wiki.gg/images/Rope.png?41fbab" alt="rope" height="48"> | Common |  | 4 twigs, 4 cutgrass then 8 twigs, 8 cutgrass then 12 twigs, 12 cutgrass, 2 silk |  |
| Weapon Cleaning Oil `forge_tiers.cleaning_oil.tier` | <img src="../art/cleaning_oil.png" alt="st_cleaning_oil" height="48"> | Common |  | 1 flint, 3 cutgrass then 2 flint, 6 cutgrass then 4 flint, 10 cutgrass | Only helps with guns |
| Studded Collar `forge_tiers.studded_collar.tier` | <img src="../art/studded_collar.png" alt="st_studded_collar" height="48"> | Common |  | 2 flint, 4 cutgrass then 4 flint, 6 cutgrass then 8 flint, 8 cutgrass, 2 houndstooth | Wolfgang only |
| Healing Salve `forge_tiers.healing_salve.tier` | <img src="https://dontstarve.wiki.gg/images/Healing_Salve.png?e600cb" alt="healingsalve" height="48"> | Common |  | 3 cutgrass, 2 fruits or mushrooms |  |
| Axe `forge_tiers.axe.tier` | <img src="https://dontstarve.wiki.gg/images/Axe.png?e4d46a" alt="axe" height="48"> | Common |  | 1 flint, 1 twigs |  |
| Pickaxe `forge_tiers.pickaxe.tier` | <img src="https://dontstarve.wiki.gg/images/Pickaxe.png?322f3c" alt="pickaxe" height="48"> | Common |  | 2 flint, 2 twigs |  |
| Torch Stand `forge_tiers.torch_stand.tier` | <img src="../art/torch_icon.png" alt="st_torch_stand" height="48"> | Common |  | 1 log, 2 twigs, 3 cutgrass |  |
| Campfire `forge_tiers.campfire.tier` | <img src="https://dontstarve.wiki.gg/images/Campfire.png?fc5405" alt="campfire" height="48"> | Common |  | 2 log, 3 cutgrass |  |
| Marble Suit `forge_tiers.marble_suit.tier` | <img src="https://dontstarve.wiki.gg/images/Marble_Suit.png?6019ed" alt="armormarble" height="48"> | Rare |  | 20 rocks, 4 flint, 1 marble, 2 iron |  |
| Curiosity Trade-In `forge_tiers.curiosity_trade_in.tier` | <img src="https://dontstarve.wiki.gg/images/Red_Pouch.png?2677bb" alt="redpouch" height="48"> | Rare |  | 1 unique material of any kind | Once a day for the team |
| Houndskull Helmet `forge_tiers.houndskull.tier` | <img src="../art/houndskull_side.png" alt="st_houndskull" height="48"> | Unique |  | 10 rocks, 6 flint, 3 iron, 1 minotaurhorn | Once per team |

## Armour

7 common, 13 rare, 15 unique. Pieces marked "Not yet" cannot be had so far; their tier is for later.

| Item | Look | Tier | Change to | Less damage taken | In the mod | Note |
|---|---|---|---|---|---|---|
| Grass Suit `armour_tiers.armorgrass.tier` | <img src="https://dontstarve.wiki.gg/images/Grass_Suit.png?ea9b5d" alt="armorgrass" height="48"> | Common |  | 13% | Not yet |  |
| Log Suit `armour_tiers.armorwood.tier` | <img src="https://dontstarve.wiki.gg/images/Log_Suit.png?52bcd2" alt="armorwood" height="48"> | Common |  | 17% | Sold in the Forge |  |
| Beekeeper Hat `armour_tiers.beehat.tier` | <img src="https://dontstarve.wiki.gg/images/Beekeeper_Hat.png?19d36f" alt="beehat" height="48"> | Common |  | 0% | Not yet |  |
| Hardwood Hat `armour_tiers.woodcarvedhat.tier` | <img src="https://dontstarve.wiki.gg/images/Hardwood_Hat.png?57f0fe" alt="woodcarvedhat" height="48"> | Common |  | 11% | Not yet |  |
| Cookie Cutter Cap `armour_tiers.cookiecutterhat.tier` | <img src="https://dontstarve.wiki.gg/images/Cookie_Cutter_Cap.png?8ec02b" alt="cookiecutterhat" height="48"> | Common |  | 11% | Not yet |  |
| Football Helmet `armour_tiers.footballhat.tier` | <img src="https://dontstarve.wiki.gg/images/Football_Helmet.png?34b12f" alt="footballhat" height="48"> | Common |  | 12% | Sold in the Forge |  |
| Scrappy Chapauldron `armour_tiers.scraphat.tier` | <img src="https://dontstarve.wiki.gg/images/Scrappy_Chapauldron.png?82c00a" alt="scraphat" height="48"> | Common |  | 12% | Not yet |  |
| Night Armor `armour_tiers.armor_sanity.tier` | <img src="https://dontstarve.wiki.gg/images/Night_Armor.png?a9008d" alt="armor_sanity" height="48"> | Rare |  | 19% | Not yet |  |
| Marble Suit `armour_tiers.armormarble.tier` | <img src="https://dontstarve.wiki.gg/images/Marble_Suit.png?6019ed" alt="armormarble" height="48"> | Rare |  | 29% | Sold in the Forge |  |
| Snurtle Shell Armor `armour_tiers.armorsnurtleshell.tier` | <img src="https://dontstarve.wiki.gg/images/Snurtle_Shell_Armor.png?42096b" alt="armorsnurtleshell" height="48"> | Rare |  | 13% | Not yet |  |
| W.A.R.B.I.S. Armor `armour_tiers.armorwagpunk.tier` | <img src="https://dontstarve.wiki.gg/images/W.A.R.B.I.S._Armor.png?b0fc5a" alt="armorwagpunk" height="48"> | Rare |  | 17% | Not yet |  |
| Brambleshade Armor `armour_tiers.armor_lunarplant_husk.tier` | <img src="https://dontstarve.wiki.gg/images/Brambleshade_Armor.png?e81ae3" alt="armor_lunarplant_husk" height="48"> | Rare |  | 17% | Not yet |  |
| Bramble Husk `armour_tiers.armor_bramble.tier` | <img src="https://dontstarve.wiki.gg/images/Bramble_Husk.png?f49297" alt="armor_bramble" height="48"> | Rare |  | 17% | Not yet |  |
| Gilded Knight's Chest Plate `armour_tiers.armor_yoth_knight.tier` | <img src="https://dontstarve.wiki.gg/images/Gilded_Knight%27s_Chest_Plate.png?b523aa" alt="armor_yoth_knight" height="48"> | Rare |  | 18% | Not yet |  |
| Eye Mask `armour_tiers.eyemaskhat.tier` | <img src="https://dontstarve.wiki.gg/images/Eye_Mask.png?1d3ac5" alt="eyemaskhat" height="48"> | Rare |  | 12% | Not yet |  |
| Battle Helm `armour_tiers.wathgrithrhat.tier` | <img src="https://dontstarve.wiki.gg/images/Battle_Helm.png?dc32f5" alt="wathgrithrhat" height="48"> | Rare |  | 12% | Not yet |  |
| Commander's Helm `armour_tiers.wathgrithr_improvedhat.tier` | <img src="https://dontstarve.wiki.gg/images/Commander%27s_Helm.png?790989" alt="wathgrithr_improvedhat" height="48"> | Rare |  | 12% | Not yet |  |
| W.A.R.B.I.S. Head Gear `armour_tiers.wagpunkhat.tier` | <img src="https://dontstarve.wiki.gg/images/W.A.R.B.I.S._Head_Gear.png?782a5c" alt="wagpunkhat" height="48"> | Rare |  | 12% | Not yet |  |
| Shelmet `armour_tiers.slurtlehat.tier` | <img src="https://dontstarve.wiki.gg/images/Shelmet.png?e58296" alt="slurtlehat" height="48"> | Rare |  | 13% | Not yet |  |
| Gilded Knight's Helmet `armour_tiers.yoth_knighthat.tier` | <img src="https://dontstarve.wiki.gg/images/Gilded_Knight%27s_Helmet.png?94e2dd" alt="yoth_knighthat" height="48"> | Rare |  | 13% | Not yet |  |
| Knight's Plate `armour_tiers.st_knight_plate.tier` | <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="48"> | Unique |  | 17% | Worn from the start |  |
| Bascinet `armour_tiers.st_bascinet.tier` | <img src="../art/bascinet_front.png" alt="st_bascinet" height="48"> | Unique |  | 12% | Worn from the start |  |
| Houndskull Helmet `armour_tiers.st_houndskull.tier` | <img src="../art/houndskull_side.png" alt="st_houndskull" height="48"> | Unique |  | 20% | Sold in the Forge |  |
| Thulecite Suit `armour_tiers.armorruins.tier` | <img src="https://dontstarve.wiki.gg/images/Thulecite_Suit.png?57e14d" alt="armorruins" height="48"> | Unique |  | 18% | Not yet |  |
| Scalemail `armour_tiers.armordragonfly.tier` | <img src="https://dontstarve.wiki.gg/images/Scalemail.png?f9bcc6" alt="armordragonfly" height="48"> | Unique |  | 15% | Not yet |  |
| Bone Armor `armour_tiers.armorskeleton.tier` | <img src="https://dontstarve.wiki.gg/images/Bone_Armor.png?4f27e7" alt="armorskeleton" height="48"> | Unique |  | 0% | Not yet |  |
| Dreadstone Armor `armour_tiers.armordreadstone.tier` | <img src="https://dontstarve.wiki.gg/images/Dreadstone_Armor.png?804838" alt="armordreadstone" height="48"> | Unique |  | 18% | Not yet |  |
| Void Robe `armour_tiers.armor_voidcloth.tier` | <img src="https://dontstarve.wiki.gg/images/Void_Robe.png?5b2fae" alt="armor_voidcloth" height="48"> | Unique |  | 17% | Not yet |  |
| Brightshade Armor `armour_tiers.armor_lunarplant.tier` | <img src="https://dontstarve.wiki.gg/images/Brightshade_Armor.png?4834b4" alt="armor_lunarplant" height="48"> | Unique |  | 17% | Not yet |  |
| Bee Queen Crown `armour_tiers.hivehat.tier` | <img src="https://dontstarve.wiki.gg/images/Bee_Queen_Crown.png?3941bd" alt="hivehat" height="48"> | Unique |  | 11% | Not yet |  |
| Bone Helm `armour_tiers.skeletonhat.tier` | <img src="https://dontstarve.wiki.gg/images/Bone_Helm.png?ddb219" alt="skeletonhat" height="48"> | Unique |  | 11% | Not yet |  |
| Brightshade Helm `armour_tiers.lunarplanthat.tier` | <img src="https://dontstarve.wiki.gg/images/Brightshade_Helm.png?7d2404" alt="lunarplanthat" height="48"> | Unique |  | 12% | Not yet |  |
| Void Cowl `armour_tiers.voidclothhat.tier` | <img src="https://dontstarve.wiki.gg/images/Void_Cowl.png?b39874" alt="voidclothhat" height="48"> | Unique |  | 12% | Not yet |  |
| Dreadstone Helm `armour_tiers.dreadstonehat.tier` | <img src="https://dontstarve.wiki.gg/images/Dreadstone_Helm.png?da4dc0" alt="dreadstonehat" height="48"> | Unique |  | 13% | Not yet |  |
| Thulecite Crown `armour_tiers.ruinshat.tier` | <img src="https://dontstarve.wiki.gg/images/Thulecite_Crown.png?752966" alt="ruinshat" height="48"> | Unique |  | 13% | Not yet |  |

## Character traits

6 epic. Every character starts with their own, and nobody else can get it. The numbers are on the [characters page](characters.md).

| Item | Look | Tier | Change to | Who has it | What it does | Note |
|---|---|---|---|---|---|---|
| Beard of Preparation `trait_tiers.wilson.tier` | <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="48"> | Epic |  | Wilson | Every night you survive grows your beard: +10 health and 2% less damage taken, up to 10 times. Dying resets it. Your guns jam 0.5% less per team level. |  |
| Firestarter `trait_tiers.willow.tier` | <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="48"> | Epic |  | Willow | Your fire has a 35% chance to set enemies ablaze. Each second, a burning one has a 10% chance to explode for 50% of the hit's damage, which hurts teammates and the fort too. Fire hurts you 90% less. |  |
| Berserk `trait_tiers.wolfgang.tier` | <img src="https://dontstarve.wiki.gg/images/Dumbbell.png?2d6d41" alt="dumbbell" height="48"> | Epic |  | Wolfgang | Kills and a heavy backpack (60 items) give up to +60% damage, but only +30% at 50% hunger or less, and make you up to 15% slower. Kills fade after 6 seconds. Badly hurt: werewolf form. You take 20% less from blunt. |  |
| Werewolf `trait_tiers.werewolf.tier` | <img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="48"> | Epic |  | Wolfgang | At night, each hit below 25% health: 25% chance to be a werewolf for 30s. 60% faster, 3 swipes all around, 1s rest. Every 10 kills give 10 health and 10 food. Drops your backpack, hurts teammates and the fort. |  |
| Overtime `trait_tiers.winona.tier` | <img src="https://dontstarve.wiki.gg/images/Trusty_Tape.png?19768f" alt="sewing_tape" height="48"> | Epic |  | Winona | Towers and the Keep within 12 units shoot 25% faster. Ballistas aim at what your arbalest hits. Critical hits deal 30% more to enemies that tendrils hold, 20% if held otherwise, 10% if slowed. |  |
| Paladin's Oath `trait_tiers.wurt.tier` | <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="48"> | Epic |  | Wurt | Every 10 kills heal you and teammates nearby for 10. Your chest plate and helm stop 25% of the damage you take. You take 20% less from arcane, 20% more from fire. |  |

## Proposal: epic cards

**Not in the game.** Ideas to choose from. Each one changes a core rule and has a price. The first card for each character has numbers, measurements and drawings in [its own proposal](../../../../Design/14-first-epic-cards.md).

| Card | For | What changes | The price |
|---|---|---|---|
| **1000 Yard Stare** | Wilson | Puts a scope on the Flintlock Repeater: 8 times the damage, 20 units of reach, always at the biggest enemy. | Three times slower, one enemy per shot, and half the damage up to 60% of the range: 12 units on the ground, and from the roof of the Keep to one tile behind the corner towers. Each copy of Buy One Bullet, Get Two Free becomes 10% critical chance instead |
| **No Fireplace Like Home** | Willow | The whistle stops shooting. A ring of fire burns everything within 4.5 units of you for 60 damage every 0.5 s. Fire never hurts you. 30% less other damage taken, and once a night a deadly hit becomes an explosion and you stand up again. | No reach at all, and the ring also burns teammates for 15 a second and walls for 30 |
| **Double or Nothing** | Anyone | Each level-up shows one card instead of three, but you get it twice. | No choice, and unique cards still come only once |
| **Stand Your Ground** | Anyone | While you stand still, your damage doubles every 2 seconds, up to x8. One step and it starts again. | You do not attack at all while you walk |
| **Two-Handed Nonsense** | Anyone | Your two best weapons attack at the same time. | Each attacks 30% slower, and you cannot use tools any more |
| **Walking Tower** | Anyone | The nearest tower packs up, sits on your back and shoots while you walk. | You are 30% slower, its corner of the fortress stays empty, and if you die it is gone until dawn |
| **Blood Bank** | Anyone | Attacks cost health instead of time: three times as fast, 1 health each. Every kill gives back 2. | Food, frogs and healing cards no longer heal you |
| **Point Blank Diploma** | Wilson | Turns the close-range rule of guns around: double damage next to you, half at full range. | Your guns reach only half as far |
| **Phoenix Complex** | Willow | Once a night, death is an explosion across the screen, and you stand up again with half your health. | You always burn a little, and hay and wooden walls you touch catch fire |
| **No Way Back** | Wolfgang | You are a werewolf from dusk to dawn, every night, at any health, with long claws on both hands. Cards for more chance or time become 25% claw damage each. | You get hungry three times as fast: kill to eat. No weapon, tools, storage or Forge at night, and your claws hurt the fortress twice as much |
| **Please Form a Queue** | Wurt | Every ordinary monster within 12 units goes for you. Standing still, you take 1% less damage each second, up to 60%. A Templar Sword and Shield replace the Halberd: your critical chance, at most 50%, is also the chance to deflect a hit, and half of it heals a random player. | You do not attack while you stand still, you walk at half speed, one step resets the protection, and the sword is weak |
| **The Mountaintop** | Winona | The Arbalest fires five micro-missiles, 0.15 s apart. Each explodes for 60 fire damage to everything within 2.5 units. | 4 seconds to reload, the blasts hurt teammates and the fortress, and your towers get nothing from you any more |
| **Merm Court** | Wurt | Four merm guards fight for you, stand under your auras and come back at dawn. | Your Halberd no longer attacks. You lead, you do not fight |

Proposed rules:

- **Chance:** 0.5% of skill cards at a level-up, and 2% from the Butcher Mole. That is about 1 in 7 players over 30 level-ups. Never from gift boxes.
- **One per player** in a run. A character's own epic card **replaces the trait they start with, for good**. The other weapons they collected still work, except for a werewolf.
- Like every card, it can be turned down with a right click.
