# 09: Rarity, and why it works this way

**Status:** built on 2027-01-01 with the owner's chances (C34). "Today" below means before that.
**The system itself, with every number and tier:** [rarity document](../Testing/v0.1.0/P0/review/rarity.md) ([JSON](../Testing/v0.1.0/P0/manifests/rarity.json)).

## Goal

Every material, weapon, skill and item is common, rare or unique, and each tier has its own chance. Unique is not simply "best": a player who keeps stacking common and rare things should end up stronger.

## Today

- Cards say Common, Uncommon or Rare, but that is only a label. Every skill comes up equally often.
- Because of that, getting the same skill several times is luck.
- Monsters drop common materials only. The Butcher Mole drops one of three rare ones.

## What each tier means

| Tier | Role | Stacks? |
|---|---|---|
| **Common** | Small, always useful bonuses. The base of every build | Without a limit |
| **Rare** | Works under a condition, such as a chance on hit | Without a limit |
| **Unique** | Changes how you play | No, one copy only |

Best-Friend Bracelets become unique: extra copies do nothing today. They are only offered when playing with others, because they do nothing alone.

Uncommon goes away. Its skills move to rare, or to unique if they change how you play.

## Cards

1. The card rolls its tier: 65% common, 28% rare, 7% unique. Cards from the Butcher Mole: 10%, 50%, 40%. Gift boxes use the chances of a level-up.
2. If you already have something of that tier, half of the time the card offers another copy of it.
3. Every third copy of a common or rare skill counts double (mastery).
4. A unique got twice its old numbers, and it can be had once: per player for a skill, per team for a fortress upgrade.
5. Weapons stack by level. The highest level is 7 for common, 6 for rare and 5 for unique weapons. It is 5 for all of them today.

The first card stays a weapon, the second a skill and the third a fortress upgrade.

## Does stacking win in the long run?

Attack speed from a common skill against a unique one:

| Copies of Overcaffeinated Jellybeans (common) | Today | Proposal |
|---|---|---|
| 1 | +10% | +10% |
| 3 | +30% | +40% |
| 4 | +40% | +50% |
| 6 | +60% | +80% |
| 9 | +90% | +120% |

Impatient War Horn (unique) gives up to +50%, but only right after five kills in a row, and never grows. Four Jellybeans match it, and they always work.

Weapons, damage per second to one enemy: the Halberd (unique) ended at 69 on level 5. The Iron Broadsword (common) has 67 on level 5 and ends at 96 on level 7. Since C59 the Halberd ends at 86 and the Sledgehammer at 111, but with 20 ideal cards the Broadsword still leads them by 8 to 9% ([character balance](../Testing/v0.1.0/P0/review/character-balance.md)).

Can players really build such stacks? A simulation of 20,000 runs in which a player alone takes 20 skill cards, with every skill unlocked:

| Rules | Biggest stack, average | Runs with 6 or more copies | Runs that were offered a unique skill |
|---|---|---|---|
| Today | 4.0 | 5% | 97% |
| Tier chances only | 4.7 | 19% | 77% |
| Proposal | 6.1 | 58% | 77% |

Tier chances alone are not enough; rule 2 is what makes stacking a plan instead of luck.

## Materials

| Tier | Chance per kill | Pieces in night 1 | Pieces in night 7 | Used for |
|---|---|---|---|---|
| Common | 5% | 9 | 29 | Walls, gates, tower levels, most of the Forge |
| Rare | 2% | 3 | 11 | New tower types (TODO-17), strong Forge items |
| Unique | 1% | 2 | 6 | One special building or item each |

The pieces are the most a team can get at night, if it kills everything that spawns. The Butcher Mole drops a rare material (80%) or a unique one (20%) when it does not give cards.

Monsters should only drop materials that have a use. To begin with: grass, logs and rocks; gears, moon rocks, steel wool and marble; and the Guardian's Horn, the only unique one with a use so far.

## Forge and armour

The Forge has no luck in it. The tier decides the price instead: a rare item also costs a rare material, and a unique item costs a unique material and can be made once per team. Two first steps:

- The Marble Suit (rare) costs a piece of marble.
- The Houndskull Helmet, which is finished but not in the game yet, becomes the first unique Forge item, for a Guardian's Horn. Its protection goes from 12% to 20%, or it would be no better than a Football Helmet.

The rule already holds for armour: Armour Padding (common) at level 3 stops 43% of the damage, the Marble Suit 29%.

## On screen

Cards, Forge and skill plan use one colour for each tier: grey, violet and gold. Dropped rare and unique materials glow in their colour, and a unique find is announced to the team.

## Risks

- Stacking could get too strong late in a run. If so, lower mastery first.
- All skills are weaker on average early on, since commons come up more often.
- Unique materials drop far more often than they can be used: one horn is enough for the whole team. The Curiosity Trade-In takes one a day; they still need more uses (TODO-18).
- There are few unique skills: three for everyone (two when playing alone) and one for each of the four characters, plus three unique fortress upgrades.
