# 12: Marksmen: the crossbow, Winona and a scoped Flintlock

**Status:** the Crossbow and Winona are in the game since 2027-01-02. The owner changed one number: the bolt goes through up to 5 enemies, not 1. Winona's own cards and the scoped Flintlock are ideas only.

## The Crossbow

One heavy bolt for the biggest enemy.

| | Before | Now |
|---|---|---|
| Damage, level 1 | 62 | 150 |
| Time between shots | 1.9 s | 2.6 s |
| Enemies per bolt | 5 | 5. However many stand in between, the last hit is kept for the one it was aimed at |
| Critical chance of its own | 10% | 25% |
| Aims at | The nearest | The enemy in reach with the most health |

Measured in the damage simulation with the finished weapon: median of 16 random builds for each character, every weapon at its top level, everything from the Forge. Damage per second to **one tough enemy**, and to a crowd in brackets. Winona's own weapon is the Factory Arbalest; what the Ballistas add is not counted.

| | 0 cards: own weapon | Crossbow | 10 cards: own weapon | Crossbow | 20 cards: own weapon | Crossbow |
|---|---|---|---|---|---|---|
| **Wilson** | 59 (134) | **259** (132) | 159 (372) | **415** (202) | 566 (1,237) | **728** (428) |
| **Willow** | 123 (568) | **259** (132) | 228 (876) | **404** (202) | 628 (1,304) | **717** (461) |
| **Wolfgang** | 289 (673) | **415** (137) | 396 (1,060) | **530** (213) | 544 (1,220) | **649** (440) |
| **Wurt** | 147 (914) | **259** (132) | 221 (1,143) | **410** (263) | 426 (1,405) | **657** (548) |
| **Winona** | 235 (132) | 259 (132) | 376 (202) | 415 (202) | 663 (498) | 728 (428) |

- **Against one big enemy** it beats the four others' own weapons: by 34 to 161% with 10 cards, and by 14 to 54% with 20.
- **Against a crowd** five enemies per bolt make it about two to four times as good as the one-enemy bolt first proposed, but it still does only 20 to 54% of what their own weapon does with 10 cards.
- **With the very best 20 cards it falls behind.** Fast weapons gain more from cards that trigger on every hit. Winona's best build deals 2,817 to one enemy with the Iron Broadsword and 1,475 with her arbalest ([character balance](../Testing/v0.1.0/P0/review/character-balance.md)). The simulation lets a sword stand next to the enemy for free, so a real boss fight will be kinder to the Crossbow. By how much is for a playtest.

## Who carries it: Winona

Of DST's characters she fits best: an engineer, and the Ballista Spire is a crossbow too. Walter is also a shooter, but the slingshot is his own weapon.

- **Trait, Overtime:** towers within 12 units of her shoot 25% faster.
- **Unique weapon, Factory Arbalest:** the Crossbow above, and its hit marks the target for 5 seconds. Every Ballista aims at a marked enemy first and deals 20% more damage to it.
- **Role:** the first character who is stronger through the fortress. Weak alone in a crowd, so she needs her towers or a teammate.
- **Health and backpack:** 150 and 20, to be balanced with the others.
- **Skin:** The Industrious, by default (our choice).

The plain Crossbow stays a card for everybody, without the mark. Health, backpack and reach are our starting points.

### Ideas for cards of her own

Not built; the other characters have between one and seven.

| Card | Tier | What it would do |
|---|---|---|
| **Percussive Maintenance** | Common, up to 5 | While she stands next to a wall, gate or tower, it gets 1% of its health back every second for each copy |
| **Unpaid Overtime** | Rare, up to 3 | Towers near her shoot another 10% faster, and she reaches 3 units further, for each copy |
| **Union Rules** | Unique | When a marked enemy dies, the mark jumps to the next one, and every Ballista in reach shoots at once |

## First epic card: Long-Distance Relationship (Wilson)

Concept only. It is on the [rarity page](../Testing/v0.1.0/P0/review/rarity.md#proposal-epic-cards) with the other epic ideas.

- A scope turns the Flintlock Repeater into a marksman's rifle: it aims at the biggest enemy, hits about 8 times as hard, is three times slower and reaches 20 units instead of 13.5.
- **Buy One Bullet, Get Two Free becomes inactive** if he already has it, and is no longer offered.
- Jams and the close-range rule stay, so he wants distance or the roof of the Keep.
- First measurement, one tough enemy (crowd): 198 (43) without skills, 328 (58) with 10 and 693 (177) with 20. That is close to the proposed Crossbow. With 5 times the damage it was weaker than his normal Flintlock at 20 cards (456 against 566), so 5 is not enough.
- Open: what the lost bullet cards give him. Proposal: each copy becomes 10% critical chance, so an epic card never destroys earlier choices.
