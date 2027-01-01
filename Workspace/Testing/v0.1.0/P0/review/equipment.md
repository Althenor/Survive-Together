# Equipment

<!-- GENERATED from manifests/equipment.json. Only the "Change to" column is yours to edit. -->

DST's own armour and weapons, checked against the installed game. The first list works in this mod: whoever wears a piece gets its armour.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

## Armour

DST's protection would make players nearly immortal here, so each piece has its own armour value for this mod. Only the pieces with a note under "In this mod" can be had so far; those never wear out. Planar defence does nothing against this mod's enemies.

| Piece | Worn on | Protection in DST | Armour here | Less damage taken | Change to | Other effects in DST | In this mod |
|---|---|---|---|---|---|---|---|
| Knight's Plate `armour.st_knight_plate.worn_armor` | Body | Our own item | 20 | 17% |  |  | Wurt starts with it |
| Bascinet `armour.st_bascinet.worn_armor` | Head | Our own item | 13 | 12% |  |  | Wurt starts with it |
| Houndskull Helmet `armour.st_houndskull.worn_armor` | Head | Our own item | 25 | 20% |  | Hides the face | Sold in the Forge |
| Grass Suit `armour.armorgrass.worn_armor` | Body | 60% | 15 | 13% |  |  |  |
| Log Suit `armour.armorwood.worn_armor` | Body | 80% | 20 | 17% |  |  | Sold in the Forge |
| Night Armor `armour.armor_sanity.worn_armor` | Body | 95% | 24 | 19% |  | Drains sanity |  |
| Marble Suit `armour.armormarble.worn_armor` | Body | 95% | 40 | 29% |  | 30% slower, prevents knockback | Sold in the Forge |
| Snurtle Shell Armor `armour.armorsnurtleshell.worn_armor` | Body | 60% | 15 | 13% |  | Hide inside it |  |
| Thulecite Suit `armour.armorruins.worn_armor` | Body | 90% | 22 | 18% |  |  |  |
| Scalemail `armour.armordragonfly.worn_armor` | Body | 70% | 18 | 15% |  | Fire immunity, ignites attackers |  |
| Bone Armor `armour.armorskeleton.worn_armor` | Body | 0% | 0 | 0% |  | Blocks one attack every 5 seconds |  |
| Dreadstone Armor `armour.armordreadstone.worn_armor` | Body | 90% | 22 | 18% |  | Repairs itself from sanity |  |
| W.A.R.B.I.S. Armor `armour.armorwagpunk.worn_armor` | Body | 85% | 21 | 17% |  | Speeds up while chasing one enemy |  |
| Void Robe `armour.armor_voidcloth.worn_armor` | Body | 80% | 20 | 17% |  |  |  |
| Brightshade Armor `armour.armor_lunarplant.worn_armor` | Body | 80% | 20 | 17% |  | Reflects damage |  |
| Brambleshade Armor `armour.armor_lunarplant_husk.worn_armor` | Body | 80% | 20 | 17% |  | Only Wormwood can wear it. Damages enemies around when hit |  |
| Bramble Husk `armour.armor_bramble.worn_armor` | Body | 80% | 20 | 17% |  | Damages enemies around when hit |  |
| Gilded Knight's Chest Plate `armour.armor_yoth_knight.worn_armor` | Body | 90% | 22 | 18% |  | Luck bonus together with the Gilded Knight's Helmet |  |
| Beekeeper Hat `armour.beehat.worn_armor` | Head | 0% | 0 | 0% |  | Only protects against bees |  |
| Hardwood Hat `armour.woodcarvedhat.worn_armor` | Head | 70% | 12 | 11% |  |  |  |
| Cookie Cutter Cap `armour.cookiecutterhat.worn_armor` | Head | 70% | 12 | 11% |  |  |  |
| Bee Queen Crown `armour.hivehat.worn_armor` | Head | 70% | 12 | 11% |  |  |  |
| Bone Helm `armour.skeletonhat.worn_armor` | Head | 70% | 12 | 11% |  | Drains sanity |  |
| Football Helmet `armour.footballhat.worn_armor` | Head | 80% | 14 | 12% |  |  | Sold in the Forge |
| Eye Mask `armour.eyemaskhat.worn_armor` | Head | 80% | 14 | 12% |  | Repaired by feeding it |  |
| Battle Helm `armour.wathgrithrhat.worn_armor` | Head | 80% | 14 | 12% |  |  |  |
| Commander's Helm `armour.wathgrithr_improvedhat.worn_armor` | Head | 80% | 14 | 12% |  | Prevents knockback, keeps out the cold |  |
| Scrappy Chapauldron `armour.scraphat.worn_armor` | Head | 85% | 14 | 12% |  |  |  |
| Brightshade Helm `armour.lunarplanthat.worn_armor` | Head | 80% | 14 | 12% |  |  |  |
| Void Cowl `armour.voidclothhat.worn_armor` | Head | 80% | 14 | 12% |  |  |  |
| Dreadstone Helm `armour.dreadstonehat.worn_armor` | Head | 90% | 15 | 13% |  | Repairs itself from sanity |  |
| W.A.R.B.I.S. Head Gear `armour.wagpunkhat.worn_armor` | Head | 85% | 14 | 12% |  |  |  |
| Shelmet `armour.slurtlehat.worn_armor` | Head | 90% | 15 | 13% |  |  |  |
| Thulecite Crown `armour.ruinshat.worn_armor` | Head | 90% | 15 | 13% |  | Sometimes a force field |  |
| Gilded Knight's Helmet `armour.yoth_knighthat.worn_armor` | Head | 90% | 15 | 13% |  | Luck bonus together with the chest plate |  |

Pieces that change how fast you walk in this mod:

| Piece | Walking speed | Change to |
|---|---|---|
| Marble Suit `armour.armormarble.worn_speed` | x0.85 |  |

## Weapons and traps that could be added

They exist in the game, with art we can use. Each needs numbers in `weapons.json` before it can attack by itself.

| Item | Name in the game's code | Damage in DST | In this mod |
|---|---|---|---|
| Charged Elding Spear | `spear_wathgrithr_lightning_charged` | 59.5 (89.25 wet) |  |
| Elding Spear | `spear_wathgrithr_lightning` | 59.5 (89.25 wet) |  |
| Alarming Clock | `pocketwatch_weapon` | 81.6 (27.2 out of fuel) |  |
| Dark Sword | `nightsword` | 68 | Not yet |
| Glass Cutter | `glasscutter` | 68 |  |
| Thulecite Club | `ruins_bat` | 59.5 |  |
| Ham Bat | `hambat` | 29.75 to 59.5 | Level-up card |
| Rabbit King Cudgel | `rabbitkingspear` | 51 |  |
| Tentacle Spike | `tentaclespike` | 51 |  |
| Battle Paddle | `oar_monkey` | 51 |  |
| Strident Trident | `trident` | 51 (76.5 at sea) |  |
| Battle Rönd | `wathgrithr_shield` | 51 |  |
| Shield of Terror | `shieldofterror` | 51 |  |
| Morning Star | `nightstick` | 43.35 (72.25 wet) | Level-up card |
| Bat Bat | `batbat` | 42.5 |  |
| Battle Spear | `spear_wathgrithr` | 42.5 | Level-up card |
| Shadow Reaper | `voidcloth_scythe` | 38 + 18 planar |  |
| Shadow Maul | `shadow_battleaxe` | 38 + 10 to 22 planar |  |
| Brightshade Sword | `sword_lunarplant` | 38 + 30 planar |  |
| Spear | `spear` | 34 |  |
| Fencing Sword | `fence_rotator` | 34 |  |
| Moon Glass Axe | `moonglassaxe` | 34 |  |
| Cutless | `cutless` | 27.2 |  |
| Tail o' Three Cats | `whip` | 27.2 |  |
| Bull Kelp Stalk | `bullkelp_root` | 27.2 |  |
| Boomerang | `boomerang` | 27.2 |  |
| Lucy the Axe | `lucy` | 13.6 |  |
| Blow Dart | `blowdart_pipe` | 100 | Art of the Hunter's Longbow |
| Pith Pike | `spear_gungnir` | Not on the wiki page | Not yet |
| Fire Staff | `firestaff` | Not on the wiki page | Art of the Ember Staff |
| Ice Staff | `icestaff` | Not on the wiki page |  |
| Weather Pain | `staff_tornado` | Not on the wiki page |  |
| Brightshade Bomb | `bomb_lunarplant` | Not on the wiki page |  |
| Gunpowder | `gunpowder` | 200 |  |
| Bee Mine | `beemine` | Not on the wiki page |  |
| Tooth Trap | `trap_teeth` | Not on the wiki page |  |
| Walking Cane | `cane` | Not on the wiki page |  |
| Umbrella | `umbrella` | Not on the wiki page |  |

## On the wiki, but not in DST

The installed game has no item with these names, so there is no art to use: Blunderbuss, Boat Cannon, Cactus Spike, Coconade, Cork Bat, Cutlass Supreme, Executive Hammer, Eyeshot, Gunpowder Barrel, Halberd, Harpoon, Magnifying Glass, Obsidian Machete, Obsidian Spear, Peg Leg, Pew-matic Horn, Poison Spear, Quackering Ram, Spear Gun, Stalking Stick, Trident.
