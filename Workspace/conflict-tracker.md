# Conflict tracker

The docs disagree on these. The owner decides; the value then goes into `scripts/defs/` and both docs link to it.

| ID | Topic | Versions | Decision |
|---|---|---|---|
| C1 | Day and dusk length | 90s and 60s (doc 01); 2:00 and 1:30 (doc 05) | Open |
| C2 | Tower cost, levels 1 to 3 | 25/50/90 Scrap (doc 04); 4/7/11 Gold (doc 07) | **Owner, 2026-12-31:** wood and stone. Prices are in `scripts/defs/pads.lua`; higher levels also take some gold |
| C3 | Time to revive a teammate | 3s (doc 02); 2.5s (doc 08) | Open |
| C4 | Barracks | Deferred until after v1.0 (docs 01, 02); core feature (docs 05, 07) | Open |
| C5 | Run length | 15 to 20 minutes (doc 01); fixed 20 minutes (docs 04, 05) | Open |
| C6 | Starting keep | Pre-built (doc 02); ruined, to be repaired (owner's playtest feedback) | **Owner, 2026-12-31:** ruined, with a tower site in each corner |
| C7 | Crafting | Stripped out (doc 02); armour and weapon upgrades from gathered materials (owner's playtest feedback) | **Owner, 2026-12-31:** a small Forge replaces DST's recipes; see `scripts/defs/gear.lua` |
