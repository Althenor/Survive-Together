# Rarity

<!-- GENERATED from manifests/rarity.json. Only the "Change to" column is yours to edit. -->

PROPOSAL: the game does not use this page yet. It gives every material, weapon, skill, fortress upgrade, Forge item and piece of armour a tier, and every tier its own chance. Why it works this way is in Workspace/Design/09-rarity.md.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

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
| Common `common_card` | 30% |  | The three must add up to 100% |
| Rare `rare_card` | 50% |  |  |
| Unique `unique_card` | 20% |  |  |

### Monster drops

`chances.monster_drops`

One piece each time. Every monster but the Butcher Mole.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_drop` | 5% |  | Chance per kill |
| Rare `rare_drop` | 0.5% |  | Chance per kill |
| Unique `unique_drop` | 0.05% |  | Chance per kill |

### Butcher Mole drop

`chances.mole_drop`

When it drops a material instead of giving cards.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_drop` | 0% |  | Chance per kill |
| Rare `rare_drop` | 80% |  | Chance per kill |
| Unique `unique_drop` | 20% |  | Chance per kill |

## Stacking

### Copies of a skill

`stacking.copies`

Common and rare skills stack without a limit. A unique one can be had only once.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Chance of one you already have `owned_chance` | 50% |  | Once the tier is rolled, if you have any of that tier. Without it, stacks are pure luck |
| Mastery: every `mastery_every` | 3 |  | This copy counts double: with 3, the 3rd, 6th, 9th and so on. 0 switches it off |
| A unique is worth `unique_worth` | 2 |  | Copies at today's numbers |

### Highest weapon level

`stacking.weapon_levels`

Weapons stack by levelling up. Common ones go further.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Common `common_level` | 7 |  |  |
| Rare `rare_level` | 6 |  |  |
| Unique `unique_level` | 5 |  |  |

## Materials

25 common, 6 rare, 4 unique.

| Item | Tier | Change to | Note |
|---|---|---|---|
| Rocks `material_tiers.rocks.tier` | Common |  |  |
| Cut Stone `material_tiers.cutstone.tier` | Common |  |  |
| Gold Nugget `material_tiers.goldnugget.tier` | Common |  |  |
| Nitre `material_tiers.nitre.tier` | Common |  |  |
| Flint `material_tiers.flint.tier` | Common |  |  |
| Boards `material_tiers.boards.tier` | Common |  |  |
| Log `material_tiers.log.tier` | Common |  |  |
| Driftwood Piece `material_tiers.driftwood_log.tier` | Common |  |  |
| Charcoal `material_tiers.charcoal.tier` | Common |  |  |
| Pig Skin `material_tiers.pigskin.tier` | Common |  |  |
| Bone Shards `material_tiers.boneshard.tier` | Common |  |  |
| Manure `material_tiers.poop.tier` | Common |  |  |
| Twigs `material_tiers.twigs.tier` | Common |  |  |
| Rope `material_tiers.rope.tier` | Common |  |  |
| Hound's Tooth `material_tiers.houndstooth.tier` | Common |  |  |
| Tentacle Spots `material_tiers.tentaclespots.tier` | Common |  |  |
| Pine Cone `material_tiers.pinecone.tier` | Common |  |  |
| Cut Grass `material_tiers.cutgrass.tier` | Common |  |  |
| Cut Reeds `material_tiers.cutreeds.tier` | Common |  |  |
| Papyrus `material_tiers.papyrus.tier` | Common |  |  |
| Silk `material_tiers.silk.tier` | Common |  |  |
| Beefalo Wool `material_tiers.beefalowool.tier` | Common |  |  |
| Beard Hair `material_tiers.beardhair.tier` | Common |  |  |
| Stinger `material_tiers.stinger.tier` | Common |  |  |
| Ashes `material_tiers.ash.tier` | Common |  |  |
| Marble `material_tiers.marble.tier` | Rare |  |  |
| Moon Rock `material_tiers.moonrocknugget.tier` | Rare |  |  |
| Gears `material_tiers.gears.tier` | Rare |  |  |
| Living Log `material_tiers.livinglog.tier` | Rare |  |  |
| Steel Wool `material_tiers.steelwool.tier` | Rare |  |  |
| Electrical Doodad `material_tiers.transistor.tier` | Rare |  |  |
| Deerclops Eyeball `material_tiers.deerclops_eyeball.tier` | Unique |  | New: not in the mod yet |
| Scales `material_tiers.dragon_scales.tier` | Unique |  | New: not in the mod yet |
| Guardian's Horn `material_tiers.minotaurhorn.tier` | Unique |  | New: not in the mod yet |
| Iridescent Gem `material_tiers.opalpreciousgem.tier` | Unique |  | New: not in the mod yet |

## Weapons

4 common, 3 rare, 1 unique.

| Item | Tier | Change to | Note |
|---|---|---|---|
| Iron Broadsword `weapon_tiers.iron_broadsword.tier` | Common |  |  |
| Hunter's Longbow `weapon_tiers.hunters_longbow.tier` | Common |  |  |
| Flintlock Repeater `weapon_tiers.flintlock_repeater.tier` | Common |  |  |
| Ember Fire Staff `weapon_tiers.ember_staff.tier` | Common |  |  |
| Battle Spear `weapon_tiers.battle_spear.tier` | Rare |  |  |
| Ham Bat `weapon_tiers.ham_bat.tier` | Rare |  |  |
| Morning Star `weapon_tiers.morning_star.tier` | Rare |  |  |
| Halberd `weapon_tiers.halberd.tier` | Unique |  |  |

## Skills

5 common, 5 rare, 2 unique.

| Item | Tier | Change to | Note |
|---|---|---|---|
| Beefalo Boot of Yeeting `skill_tiers.beefalo_boot.tier` | Common |  |  |
| Comically Large Magnifying Glass `skill_tiers.magnifying_glass.tier` | Common |  |  |
| Angry Bee in a Mason Jar `skill_tiers.angry_bee_jar.tier` | Common |  |  |
| Coward's Running Shoes `skill_tiers.cowards_shoes.tier` | Common |  |  |
| Overcaffeinated Jellybeans `skill_tiers.overcaffeinated_jellybeans.tier` | Common |  |  |
| Loaded Maxwell Dice `skill_tiers.loaded_maxwell_dice.tier` | Rare |  |  |
| Volt Goat Static Socks `skill_tiers.volt_goat_socks.tier` | Rare |  |  |
| Spontaneous Combustion Muffin `skill_tiers.spontaneous_muffin.tier` | Rare |  |  |
| Weaponized Wet Goop `skill_tiers.weaponized_wet_goop.tier` | Rare |  |  |
| Matching Best-Friend Bracelets `skill_tiers.best_friend_bracelets.tier` | Rare |  |  |
| Screaming Mandrake in a Pocket `skill_tiers.screaming_mandrake.tier` | Unique |  |  |
| Impatient War Horn `skill_tiers.impatient_war_horn.tier` | Unique |  |  |

## Fortress upgrades

5 common, 4 rare, 2 unique.

| Item | Tier | Change to | Note |
|---|---|---|---|
| Unionized Catapult Wrench `fortress_tiers.unionized_wrench.tier` | Common |  |  |
| Trampoline Battlements `fortress_tiers.trampoline_battlements.tier` | Common |  |  |
| Beefalo-Wool Insulation `fortress_tiers.beefalo_wool_insulation.tier` | Common |  |  |
| Pointier Ammunition `fortress_tiers.pointier_ammunition.tier` | Common |  |  |
| Nosy Lookout `fortress_tiers.nosy_lookout.tier` | Common |  |  |
| Illegal Gate Spikes `fortress_tiers.illegal_gate_spikes.tier` | Rare |  |  |
| Night-Shift Masons `fortress_tiers.night_shift_masons.tier` | Rare |  |  |
| Frozen Cannon Grease `fortress_tiers.frozen_cannon_grease.tier` | Rare |  |  |
| Pop-Up Spikes `fortress_tiers.pop_up_spikes.tier` | Rare |  |  |
| Explosive Rubble `fortress_tiers.explosive_rubble.tier` | Unique |  |  |
| Cosy Hearth `fortress_tiers.cosy_hearth.tier` | Unique |  |  |

## Forge

9 common, 1 rare, 0 unique.

| Item | Tier | Change to | Note |
|---|---|---|---|
| Armour Padding `forge_tiers.armour_padding.tier` | Common |  |  |
| Stone Helmet `forge_tiers.stone_helmet.tier` | Common |  |  |
| Football Helmet `forge_tiers.football_helmet.tier` | Common |  |  |
| Log Suit `forge_tiers.log_suit.tier` | Common |  |  |
| Honed Edge `forge_tiers.honed_edge.tier` | Common |  |  |
| Quickdraw Rig `forge_tiers.quickdraw_rig.tier` | Common |  |  |
| Healing Salve `forge_tiers.healing_salve.tier` | Common |  |  |
| Axe `forge_tiers.axe.tier` | Common |  |  |
| Pickaxe `forge_tiers.pickaxe.tier` | Common |  |  |
| Marble Suit `forge_tiers.marble_suit.tier` | Rare |  |  |

## Armour

7 common, 13 rare, 15 unique.

| Item | Tier | Change to | Note |
|---|---|---|---|
| Grass Suit `armour_tiers.armorgrass.tier` | Common |  |  |
| Log Suit `armour_tiers.armorwood.tier` | Common |  |  |
| Beekeeper Hat `armour_tiers.beehat.tier` | Common |  |  |
| Hardwood Hat `armour_tiers.woodcarvedhat.tier` | Common |  |  |
| Cookie Cutter Cap `armour_tiers.cookiecutterhat.tier` | Common |  |  |
| Football Helmet `armour_tiers.footballhat.tier` | Common |  |  |
| Scrappy Chapauldron `armour_tiers.scraphat.tier` | Common |  |  |
| Night Armor `armour_tiers.armor_sanity.tier` | Rare |  |  |
| Marble Suit `armour_tiers.armormarble.tier` | Rare |  |  |
| Snurtle Shell Armor `armour_tiers.armorsnurtleshell.tier` | Rare |  |  |
| W.A.R.B.I.S. Armor `armour_tiers.armorwagpunk.tier` | Rare |  |  |
| Brambleshade Armor `armour_tiers.armor_lunarplant_husk.tier` | Rare |  |  |
| Bramble Husk `armour_tiers.armor_bramble.tier` | Rare |  |  |
| Gilded Knight's Chest Plate `armour_tiers.armor_yoth_knight.tier` | Rare |  |  |
| Eye Mask `armour_tiers.eyemaskhat.tier` | Rare |  |  |
| Battle Helm `armour_tiers.wathgrithrhat.tier` | Rare |  |  |
| Commander's Helm `armour_tiers.wathgrithr_improvedhat.tier` | Rare |  |  |
| W.A.R.B.I.S. Head Gear `armour_tiers.wagpunkhat.tier` | Rare |  |  |
| Shelmet `armour_tiers.slurtlehat.tier` | Rare |  |  |
| Gilded Knight's Helmet `armour_tiers.yoth_knighthat.tier` | Rare |  |  |
| Knight's Plate `armour_tiers.st_knight_plate.tier` | Unique |  |  |
| Bascinet `armour_tiers.st_bascinet.tier` | Unique |  |  |
| Houndskull Helmet `armour_tiers.st_houndskull.tier` | Unique |  |  |
| Thulecite Suit `armour_tiers.armorruins.tier` | Unique |  |  |
| Scalemail `armour_tiers.armordragonfly.tier` | Unique |  |  |
| Bone Armor `armour_tiers.armorskeleton.tier` | Unique |  |  |
| Dreadstone Armor `armour_tiers.armordreadstone.tier` | Unique |  |  |
| Void Robe `armour_tiers.armor_voidcloth.tier` | Unique |  |  |
| Brightshade Armor `armour_tiers.armor_lunarplant.tier` | Unique |  |  |
| Bee Queen Crown `armour_tiers.hivehat.tier` | Unique |  |  |
| Bone Helm `armour_tiers.skeletonhat.tier` | Unique |  |  |
| Brightshade Helm `armour_tiers.lunarplanthat.tier` | Unique |  |  |
| Void Cowl `armour_tiers.voidclothhat.tier` | Unique |  |  |
| Dreadstone Helm `armour_tiers.dreadstonehat.tier` | Unique |  |  |
| Thulecite Crown `armour_tiers.ruinshat.tier` | Unique |  |  |
