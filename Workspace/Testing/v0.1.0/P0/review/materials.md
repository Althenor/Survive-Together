# Materials

<!-- GENERATED from manifests/materials.json. Only the "Change to" column is yours to edit. -->

What each material weighs in the backpack, from 1 (light) to 10 (heaviest). A heavy backpack slows its owner down. How rare each one is, and what monsters drop, is under Rarity.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

### Weight

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Most a backpack can slow you `max_slowdown` | 40% |  | Reached with 30 of the heaviest material. The owner set 40% as the absolute maximum |
| Weight of anything not listed `other_weight` | 3 |  | For materials missing from the list |
| Logs from a Living Log `logs_per_living_log` | 10 |  | It turns into this many logs when it goes into the storage box |

## How weight works

Slowdown = 40% x (weight of everything carried / 300). 300 is 30 items at weight 10. How many items fit depends on the character: Wilson 20, Willow 15, Wolfgang 60, Wurt 30, Winona 20.

It grows with every item, so 15 rocks slow you by 20%. Emptying the backpack at the storage box ends it. Food, weapons, tools and the team's gold weigh nothing.

**Wolfgang** carries 60 items. The weight makes him up to 60% stronger and only up to 15% slower, both reached with 60 rocks. He drops it all when he becomes a werewolf.

## Materials

| Material | Look | Weight | Slowdown with 30 of them | Change to | Used for |
|---|---|---|---|---|---|
| Rocks `materials.rocks.weight` | <img src="https://dontstarve.wiki.gg/images/Rocks.png?466be3" alt="rocks" height="48"> | 10 | 40% |  | Wall, Gate, Tower, Treasure box, Storage box, Fortress Keep, Armour Padding, Stone Helmet, Marble Suit, Houndskull Helmet, Honed Edge, unlocking Weaponized Wet Goop |
| Marble `materials.marble.weight` | <img src="https://dontstarve.wiki.gg/images/Marble.png?f93e19" alt="marble" height="48"> | 10 | 40% |  | Tower, Treasure box, Storage box, Fortress Keep, Marble Suit, rebuilding a tower as Bombard Cannon |
| Cut Stone `materials.cutstone.weight` | <img src="https://dontstarve.wiki.gg/images/Cut_Stone.png?c2eb47" alt="cutstone" height="48"> | 10 | 40% |  | Nothing yet |
| Iron `materials.st_iron.weight` | <img src="../art/iron.png" alt="st_iron" height="48"> | 9 | 36% |  | Armour Padding, Marble Suit, Houndskull Helmet, Honed Edge |
| Moon Rock `materials.moonrocknugget.weight` | <img src="https://dontstarve.wiki.gg/images/Moon_Rock.png?189e68" alt="moonrocknugget" height="48"> | 9 | 36% |  | rebuilding a tower as Arcane Moon Pylon |
| Gold Nugget `materials.goldnugget.weight` | <img src="https://dontstarve.wiki.gg/images/Gold_Nugget.png?f67236" alt="goldnugget" height="48"> | 8 | 32% |  | Tower, Treasure box, Storage box, Fortress Keep, rebuilding a tower as Ballista Spire, rebuilding a tower as Bombard Cannon, rebuilding a tower as Arcane Moon Pylon, rebuilding a tower as Blade-Whirl Bastion |
| Guardian's Horn `materials.minotaurhorn.weight` | <img src="https://dontstarve.wiki.gg/images/Guardian%27s_Horn.png?ef155d" alt="minotaurhorn" height="48"> | 8 | 32% |  | Houndskull Helmet |
| Nitre `materials.nitre.weight` | <img src="https://dontstarve.wiki.gg/images/Nitre.png?3786a1" alt="nitre" height="48"> | 7 | 28% |  | Nothing yet |
| Gears `materials.gears.weight` | <img src="https://dontstarve.wiki.gg/images/Gears.png?bb1d64" alt="gears" height="48"> | 7 | 28% |  | rebuilding a tower as Blade-Whirl Bastion |
| Flint `materials.flint.weight` | <img src="https://dontstarve.wiki.gg/images/Flint.png?aadd11" alt="flint" height="48"> | 6 | 24% |  | Stone Helmet, Marble Suit, Houndskull Helmet, Honed Edge, Weapon Cleaning Oil, Studded Collar, Axe, Pickaxe, unlocking Illegal Gate Spikes |
| Boards `materials.boards.weight` | <img src="https://dontstarve.wiki.gg/images/Boards.png?79a528" alt="boards" height="48"> | 6 | 24% |  | Nothing yet |
| Deerclops Eyeball `materials.deerclops_eyeball.weight` | <img src="https://dontstarve.wiki.gg/images/Deerclops_Eyeball.png?ef9ac6" alt="deerclops_eyeball" height="48"> | 6 | 24% |  | Nothing yet |
| Log `materials.log.weight` | <img src="https://dontstarve.wiki.gg/images/Log.png?ddd681" alt="log" height="48"> | 5 | 20% |  | Wall, Gate, Tower, Treasure box, Storage box, Fortress Keep, Armour Padding, Log Suit, Torch Stand, Campfire, rebuilding a tower as Ballista Spire |
| Living Log `materials.livinglog.weight` | <img src="https://dontstarve.wiki.gg/images/Living_Log.png?bdc25f" alt="livinglog" height="48"> | 5 | 20% |  | Nothing yet |
| Driftwood Piece `materials.driftwood_log.weight` | <img src="https://dontstarve.wiki.gg/images/Driftwood_Piece.png?4006fa" alt="driftwood_log" height="48"> | 4 | 16% |  | Nothing yet |
| Scales `materials.dragon_scales.weight` | <img src="https://dontstarve.wiki.gg/images/Scales.png?e8adf4" alt="dragon_scales" height="48"> | 4 | 16% |  | Nothing yet |
| Charcoal `materials.charcoal.weight` | <img src="https://dontstarve.wiki.gg/images/Charcoal.png?af2788" alt="charcoal" height="48"> | 3 | 12% |  | Nothing yet |
| Pig Skin `materials.pigskin.weight` | <img src="https://dontstarve.wiki.gg/images/Pig_Skin.png?3a7624" alt="pigskin" height="48"> | 3 | 12% |  | Nothing yet |
| Bone Shards `materials.boneshard.weight` | <img src="https://dontstarve.wiki.gg/images/Bone_Shards.png?291c61" alt="boneshard" height="48"> | 3 | 12% |  | Nothing yet |
| Steel Wool `materials.steelwool.weight` | <img src="https://dontstarve.wiki.gg/images/Steel_Wool.png?7ec401" alt="steelwool" height="48"> | 3 | 12% |  | Nothing yet |
| Electrical Doodad `materials.transistor.weight` | <img src="https://dontstarve.wiki.gg/images/Electrical_Doodad.png?d7bfec" alt="transistor" height="48"> | 3 | 12% |  | Nothing yet |
| Manure `materials.poop.weight` | <img src="https://dontstarve.wiki.gg/images/Manure.png?f3cf48" alt="poop" height="48"> | 3 | 12% |  | Nothing yet |
| Iridescent Gem `materials.opalpreciousgem.weight` | <img src="https://dontstarve.wiki.gg/images/Iridescent_Gem.png?d67b6f" alt="opalpreciousgem" height="48"> | 3 | 12% |  | Nothing yet |
| Twigs `materials.twigs.weight` | <img src="https://dontstarve.wiki.gg/images/Twigs.png?2fb15c" alt="twigs" height="48"> | 2 | 8% |  | Stone Helmet, Football Helmet, Quickdraw Rig, Axe, Pickaxe, Torch Stand, unlocking Spontaneous Combustion Muffin, unlocking Illegal Gate Spikes |
| Rope `materials.rope.weight` | <img src="https://dontstarve.wiki.gg/images/Rope.png?41fbab" alt="rope" height="48"> | 2 | 8% |  | Nothing yet |
| Hound's Tooth `materials.houndstooth.weight` | <img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="48"> | 2 | 8% |  | Studded Collar |
| Tentacle Spots `materials.tentaclespots.weight` | <img src="https://dontstarve.wiki.gg/images/Tentacle_Spots.png?49ca00" alt="tentaclespots" height="48"> | 2 | 8% |  | Nothing yet |
| Pine Cone `materials.pinecone.weight` | <img src="https://dontstarve.wiki.gg/images/Pine_Cone.png?572e0c" alt="pinecone" height="48"> | 2 | 8% |  | Nothing yet |
| Cut Grass `materials.cutgrass.weight` | <img src="https://dontstarve.wiki.gg/images/Cut_Grass.png?90b46e" alt="cutgrass" height="48"> | 1 | 4% |  | Wall, Gate, Tower, Armour Padding, Football Helmet, Log Suit, Quickdraw Rig, Weapon Cleaning Oil, Studded Collar, Healing Salve, Torch Stand, Campfire, unlocking Weaponized Wet Goop |
| Cut Reeds `materials.cutreeds.weight` | <img src="https://dontstarve.wiki.gg/images/Cut_Reeds.png?1ce430" alt="cutreeds" height="48"> | 1 | 4% |  | Nothing yet |
| Papyrus `materials.papyrus.weight` | <img src="https://dontstarve.wiki.gg/images/Papyrus.png?5e1602" alt="papyrus" height="48"> | 1 | 4% |  | Nothing yet |
| Silk `materials.silk.weight` | <img src="https://dontstarve.wiki.gg/images/Silk.png?22ef7f" alt="silk" height="48"> | 1 | 4% |  | Quickdraw Rig |
| Beefalo Wool `materials.beefalowool.weight` | <img src="https://dontstarve.wiki.gg/images/Beefalo_Wool.png?a13eb8" alt="beefalowool" height="48"> | 1 | 4% |  | Nothing yet |
| Beard Hair `materials.beardhair.weight` | <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="48"> | 1 | 4% |  | Nothing yet |
| Stinger `materials.stinger.weight` | <img src="https://dontstarve.wiki.gg/images/Stinger.png?79372d" alt="stinger" height="48"> | 1 | 4% |  | Nothing yet |
| Ashes `materials.ash.weight` | <img src="https://dontstarve.wiki.gg/images/Ashes.png?fa8e86" alt="ash" height="48"> | 1 | 4% |  | Nothing yet |
