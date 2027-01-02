# 12: Marksmen: the crossbow, Winona and a scoped Flintlock

**Status:** proposal from 2027-01-02, nothing is built. The owner wants the Crossbow to be the weapon against bosses, a character who starts with a unique one, and a scoped Flintlock as the first epic card (concept only).

## The Crossbow

Today it pierces 5 enemies for 62 damage every 1.9 seconds: a weaker Longbow, good at nothing.

**Proposal: one heavy bolt for the biggest enemy.**

| | Today | Proposed |
|---|---|---|
| Damage, level 1 | 62 | 150 |
| Time between shots | 1.9 s | 2.6 s |
| Enemies per bolt | 5 | 1 |
| Critical chance of its own | 10% | 25% |
| Aims at | The nearest | The enemy in reach with the most health. The bolt flies over the small ones |

Measured in the damage simulation: median of 16 random builds for each character, every weapon at its top level, everything from the Forge. Damage per second to **one tough enemy**, and to a **crowd** in brackets:

| | 0 skill cards: own weapon | Crossbow now | Proposed | 10 cards: own weapon | Crossbow now | Proposed | 20 cards: own weapon | Crossbow now | Proposed |
|---|---|---|---|---|---|---|---|---|---|
| **Wilson** | 59 (134) | 138 (159) | **259** (29) | 159 (372) | 213 (255) | **415** (50) | 566 (1,237) | 386 (554) | **728** (225) |
| **Willow** | 123 (568) | 138 (159) | **259** (29) | 228 (876) | 218 (255) | **404** (65) | 628 (1,304) | 386 (576) | **717** (199) |
| **Wolfgang** | 289 (673) | 220 (167) | **415** (29) | 396 (1,060) | 287 (319) | **530** (87) | 544 (1,220) | 357 (496) | **649** (202) |
| **Wurt** | 147 (914) | 138 (159) | **259** (29) | 221 (1,143) | 210 (331) | **410** (88) | 426 (1,405) | 364 (853) | **657** (283) |

- Against one big enemy it beats everybody's own weapon: by 34 to 161% with 10 cards, and by 14 to 54% with 20.
- Useless against a crowd: 3 to 23% of the own weapon. So it is a weapon to swap to when the boss comes, and a reason to spend cards on a second weapon.
- No extra damage against bosses is needed on top. 200 damage every 3 seconds was also tried: another 12 to 19%, too much.
- The simulation has only one enemy or only a crowd. That the bolt finds the boss inside a crowd is new code, and has to be tested.

## Who carries it: Winona

Of DST's characters she fits best: an engineer, and the Ballista Spire is a crossbow too. Walter is also a shooter, but the slingshot is his own weapon.

- **Trait, Overtime:** towers within 12 units of her shoot 25% faster.
- **Unique weapon, Factory Arbalest:** the Crossbow above, and its hit marks the target for 5 seconds. Every Ballista aims at a marked enemy first and deals 20% more damage to it.
- **Role:** the first character who is stronger through the fortress. Weak alone in a crowd, so she needs her towers or a teammate.
- **Health and backpack:** 150 and 20, to be balanced with the others.
- **Needs:** our own drawing of the arbalest, one default skin, the trait, two or three cards of her own, a column in the character balance.

The plain Crossbow stays a card for everybody, without the mark. All numbers here are starting points and not measured.

## First epic card: Long-Distance Relationship (Wilson)

Concept only. It is on the [rarity page](../Testing/v0.1.0/P0/review/rarity.md#proposal-epic-cards) with the other epic ideas.

- A scope turns the Flintlock Repeater into a marksman's rifle: it aims at the biggest enemy, hits about 8 times as hard, is three times slower and reaches 20 units instead of 13.5.
- **Buy One Bullet, Get Two Free becomes inactive** if he already has it, and is no longer offered.
- Jams and the close-range rule stay, so he wants distance or the roof of the Keep.
- First measurement, one tough enemy (crowd): 198 (43) without skills, 328 (58) with 10 and 693 (177) with 20. That is close to the proposed Crossbow. With 5 times the damage it was weaker than his normal Flintlock at 20 cards (456 against 566), so 5 is not enough.
- Open: what the lost bullet cards give him. Proposal: each copy becomes 10% critical chance, so an epic card never destroys earlier choices.
