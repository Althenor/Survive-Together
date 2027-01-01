# Conflict tracker

The docs disagree on these. The owner decides; the value then goes into the sandbox's `manifests/` and both docs link to it.

| ID | Topic | Versions | Decision |
|---|---|---|---|
| C1 | Day and dusk length | 90s and 60s (doc 01); 2:00 and 1:30 (doc 05) | Open |
| C2 | Tower cost, levels 1 to 3 | 25/50/90 Scrap (doc 04); 4/7/11 Gold (doc 07) | **Owner, 2026-12-31:** wood and stone. Prices are in `manifests/fortress.json`; higher levels also take some gold |
| C3 | Time to revive a teammate | 3s (doc 02); 2.5s (doc 08) | Open |
| C4 | Barracks | Deferred until after v1.0 (docs 01, 02); core feature (docs 05, 07) | Open |
| C5 | Run length | 15 to 20 minutes (doc 01); fixed 20 minutes (docs 04, 05) | Open |
| C6 | Starting keep | Pre-built (doc 02); ruined, to be repaired (owner's playtest feedback) | **Owner, 2026-12-31:** ruined, with a tower site in each corner |
| C7 | Crafting | Stripped out (doc 02); armour and weapon upgrades from gathered materials (owner's playtest feedback) | **Owner, 2026-12-31:** a small Forge replaces DST's recipes; see `manifests/forge.json` |
| C8 | Time to pick a level-up card | 5s (docs 01, 02); longer (owner's playtest feedback) | **Owner, 2026-12-31:** 5s is too short. 15s by default, set with the `card_seconds` option |
| C9 | Hunger | Frozen or stripped (docs 01, 02); kept (owner's playtest feedback) | **Owner, 2026-12-31:** kept. Food also heals; see `manifests/player.json` |
| C10 | Which weapons attack | All four slots at once (doc 01); the one in hand (owner's playtest feedback) | **Owner, 2026-12-31:** a weapon must be equipped to work. The slots are now a choice of weapons to swap between |
| C11 | Coming back from death | A teammate revives you (doc 02); a timer (owner) | **Owner, 2026-12-31:** back at the Citadel after 60s, as a placeholder. Teammates can still revive sooner |
| C12 | When the Citadel falls | The run is lost (docs, first prototype); players are weakened (owner) | **Owner, 2026-12-31:** less damage, slower and hungrier until it is rebuilt at dawn; see `fallen` in `manifests/player.json` |
| C13 | Starting keep, for now | Ruined (C6); intact (owner, to test waves) | **Owner, 2026-12-31:** intact for now. Set `start_tier` in `scripts/defs/pads.lua` to 0 for ruins |
| C14 | Carrying materials | Unlimited, stored at once (owner, second playtest); 30 per player, emptied at a storage box in the fort (owner) | **Owner, 2026-12-31:** the backpack. The box itself has no limit and is shared by the team. Sizes are in `manifests/player.json` |
| C15 | Home of the balance numbers | `scripts/defs/*.lua` (old rule 4); JSON manifests with Markdown review pages (owner) | **Owner, 2026-12-31:** manifests. The Lua is generated from them |
| C16 | DST's own skill tree | Its bonuses still applied under the skill plan; off (owner) | **Owner, 2026-12-31:** off in this mode, see `scripts/dst_skills_off.lua`. The account's saved skills are not changed (bot run) |
| C17 | Weight of a full backpack | None (C14); it slows you by up to 40%, depending on the material (owner) | **Owner, 2026-12-31:** weights 1 to 10 in `manifests/materials.json`. The slowdown grows with every item (confirmed by the owner) |
| C18 | Wall and gate levels | Logs, then stone (C2); hay, wood, stone (owner) | **Owner, 2026-12-31:** hay, wood, stone, see `manifests/fortress.json`. Health per level is unchanged |
| C19 | Walls, gates and players | Players walked through everything; walls and towers block players, and gates open only for them (owner) | **Owner, 2026-12-31:** see `scripts/pad_body.lua` |
| C20 | Damage left after a night | It stayed; walls, gates and towers are repaired at dawn (owner) | **Owner, 2026-12-31:** free for now, half the building price later (TODO-14) |
| C21 | Wurt | Merm warlord with a trident (backlog doc 03); a paladin with a knight's gear (owner) | **Owner, 2026-12-31:** paladin, as the fourth test character. Starts with our own Knight's Plate and open Bascinet (Wurt's face stays visible; the closed Houndskull is kept for later), and the Halberd. The Halberd stays now that the knight's sword is drawn |
| C22 | How waves grow | Twelve waves with their own multipliers and monsters (design doc 05); 10% stronger each night up to 200%, new monsters from 150% (owner) | **Owner, 2026-12-31, later the same day:** grow in numbers more than in strength, like classic games of this kind; new monsters from wave 3 as 5% to 15% of the horde. The values are in `manifests/enemies.json` |
| C23 | Weapons and the inventory | Weapons were items in the hand slot; they are chosen from the icons on the left, and the hand slot is for an axe or pickaxe (owner) | **Owner, 2027-01-01:** tools no longer fight; the weapon does. An axe beside the Halberd doubles its chopping |
| C24 | Size and look of the fortress | 21 floor tiles with DST's walls; 50% more area and our own art (owner) | **Owner, 2027-01-01:** 32 floor tiles (+52%), see `scripts/defs/pads.lua`. "Walking around the walls from inside" is read as: along their inner side, with walls that turn see-through when they hide the player. Walking on top of them is not planned |
| C25 | Character selection | DST's wardrobe and every character; only the skill plan, unready characters dark, Wurt as The Triumphant (owner) | **Owner, 2027-01-01:** other characters wear their plain look. The skins saved on the account are not changed |
| C26 | Ambushes | None in the design docs; a moleworm that tunnels and attacks like the Butcher in Diablo (owner) | **Owner, 2027-01-01:** the Butcher Mole, outside the waves, day or night from wave 2. Walls do not stop it below ground. DST has no art of a mole walking, so it bursts out, slashes and dives instead of running |
| C27 | How fast monsters get stronger | 3% per wave up to 130% (C22); significantly slower, with both factors shown and rising gradually (owner) | **Owner, 2027-01-01:** strength grows 1% per day, still up to 130%. Strength and numbers rise through the day instead of jumping at each wave, and the top of the screen shows both |
| C28 | What the level-up cards offer | Three random cards; one weapon, one skill and one fortress upgrade (owner) | **Owner, 2027-01-01.** Our reading: weapons go to level 5; while a weapon slot is free, 25% of weapon cards offer a new one; with nothing left to upgrade, the card gives +10% damage. Fortress upgrades count for the whole team |
| C29 | Frogs | DST's frogs attack; "Kiss Frog" heals and the frog runs away (owner) | **Owner, 2027-01-01:** heals half of the maximum health, once a day per player. Our reading: frogs no longer attack first, and a kiss at full health is not used up |
| C30 | Spikes on walls | Gate spikes hurt only enemies that bite; damage every 3 seconds (owner) | **Owner, 2027-01-01:** Pop-Up Spikes, a fortress upgrade card: 18 damage every 3 seconds to enemies close to a standing wall or gate. Illegal Gate Spikes stay |
| C31 | How the fortress looks | Flat drawings that always face the player; "more 3D like" (owner) | **Owner, 2027-01-01:** walls, gates and towers are rendered from 3D shapes for each of the camera's 8 directions. Towers moved from 10 to 11 units so that they stand on the corners of the wall |
| C32 | The Butcher Mole | Dangerous but easy to ignore; much more dangerous, and worth killing (owner) | **Owner, 2027-01-01:** a kill gives every player cards, or drops one rare material. Our reading: half of the time each, and the rare ones are gears, moon rocks and steel wool, one for each tower but the Ballista |
| C33 | Loot from monsters | XP and gold only; a 5% chance of one piece of a fortress material (owner) | **Owner, 2027-01-01:** grass, logs or rocks, from every monster but the mole |
| C34 | How rarity works | A label without effect (today); common, rare and unique with their own chances, where stacking common and rare wins in the long run (owner) | **Open.** [Proposal](Design/09-rarity.md), 2027-01-01, waiting for the owner |
