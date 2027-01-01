# Materials

<!-- GENERATED from manifests/materials.json. Only the "Change to" column is yours to edit. -->

What each material weighs in the backpack, from 1 (light) to 10 (heaviest). A heavy backpack slows its owner down. How rare each one is, and what monsters drop, is under Rarity.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

### Weight

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Most a backpack can slow you `max_slowdown` | 40% |  | Reached with a full backpack of the heaviest material. The owner set 40% as the absolute maximum |
| Weight of anything not listed `other_weight` | 3 |  | For materials missing from the list |

## How weight works

Slowdown = 40% x (weight of everything carried / 300). 300 is a full backpack of 30 items at weight 10.

It grows with every item, so half a backpack of rocks slows you by 20%. Emptying the backpack at the storage box ends it. Food, weapons, tools and the team's gold weigh nothing.

## Materials

| Material | Weight | Slowdown with 30 of them | Change to | Used for |
|---|---|---|---|---|
| Rocks `materials.rocks.weight` | 10 | 40% |  | Wall, Gate, Tower, Armour Padding, Stone Helmet, Marble Suit, Houndskull Helmet, Honed Edge, unlocking Weaponized Wet Goop |
| Marble `materials.marble.weight` | 10 | 40% |  | Marble Suit |
| Cut Stone `materials.cutstone.weight` | 10 | 40% |  | Nothing yet |
| Moon Rock `materials.moonrocknugget.weight` | 9 | 36% |  | Later: new types of towers |
| Gold Nugget `materials.goldnugget.weight` | 8 | 32% |  | Nothing yet |
| Guardian's Horn `materials.minotaurhorn.weight` | 8 | 32% |  | Houndskull Helmet |
| Nitre `materials.nitre.weight` | 7 | 28% |  | Nothing yet |
| Gears `materials.gears.weight` | 7 | 28% |  | Later: new types of towers |
| Flint `materials.flint.weight` | 6 | 24% |  | Stone Helmet, Marble Suit, Houndskull Helmet, Honed Edge, Weapon Cleaning Oil, Studded Collar, Axe, Pickaxe, unlocking Illegal Gate Spikes |
| Boards `materials.boards.weight` | 6 | 24% |  | Nothing yet |
| Deerclops Eyeball `materials.deerclops_eyeball.weight` | 6 | 24% |  | Nothing yet |
| Log `materials.log.weight` | 5 | 20% |  | Wall, Gate, Tower, Armour Padding, Log Suit |
| Living Log `materials.livinglog.weight` | 5 | 20% |  | Nothing yet |
| Driftwood Piece `materials.driftwood_log.weight` | 4 | 16% |  | Nothing yet |
| Scales `materials.dragon_scales.weight` | 4 | 16% |  | Nothing yet |
| Charcoal `materials.charcoal.weight` | 3 | 12% |  | Nothing yet |
| Pig Skin `materials.pigskin.weight` | 3 | 12% |  | Nothing yet |
| Bone Shards `materials.boneshard.weight` | 3 | 12% |  | Nothing yet |
| Steel Wool `materials.steelwool.weight` | 3 | 12% |  | Later: new types of towers |
| Electrical Doodad `materials.transistor.weight` | 3 | 12% |  | Nothing yet |
| Manure `materials.poop.weight` | 3 | 12% |  | Nothing yet |
| Iridescent Gem `materials.opalpreciousgem.weight` | 3 | 12% |  | Nothing yet |
| Twigs `materials.twigs.weight` | 2 | 8% |  | Stone Helmet, Football Helmet, Quickdraw Rig, Axe, Pickaxe, unlocking Spontaneous Combustion Muffin, unlocking Illegal Gate Spikes |
| Rope `materials.rope.weight` | 2 | 8% |  | Nothing yet |
| Hound's Tooth `materials.houndstooth.weight` | 2 | 8% |  | Nothing yet |
| Tentacle Spots `materials.tentaclespots.weight` | 2 | 8% |  | Nothing yet |
| Pine Cone `materials.pinecone.weight` | 2 | 8% |  | Nothing yet |
| Cut Grass `materials.cutgrass.weight` | 1 | 4% |  | Wall, Gate, Armour Padding, Football Helmet, Log Suit, Quickdraw Rig, Weapon Cleaning Oil, Studded Collar, Healing Salve, unlocking Weaponized Wet Goop |
| Cut Reeds `materials.cutreeds.weight` | 1 | 4% |  | Nothing yet |
| Papyrus `materials.papyrus.weight` | 1 | 4% |  | Nothing yet |
| Silk `materials.silk.weight` | 1 | 4% |  | Nothing yet |
| Beefalo Wool `materials.beefalowool.weight` | 1 | 4% |  | Nothing yet |
| Beard Hair `materials.beardhair.weight` | 1 | 4% |  | Nothing yet |
| Stinger `materials.stinger.weight` | 1 | 4% |  | Nothing yet |
| Ashes `materials.ash.weight` | 1 | 4% |  | Nothing yet |
