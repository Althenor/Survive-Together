# 13: Team size and the long run

**Status:** proposal from 2027-01-02, nothing here is built except the health of bosses per player. The owner wants everything tested solo first, so these numbers wait for that.

## More players: more monsters, not tougher ones

Today a wave is the same size for one player and for six. Proposal, for every player who is in the game at nightfall:

| | 1 player | 2 | 3 | 4 | Each further one |
|---|---|---|---|---|---|
| **Monsters in a wave** | x1 | x1.6 | x2.2 | x2.8 | +0.6 |
| **Health of a boss** (built) | x1 | x1.85 | x2.7 | x3.55 | +0.85 |
| **Experience for a level** | x1 | x1.6 | x2.2 | x2.8 | as the monsters |
| **Gold of the whole wave** | x1 | x1.2 | x1.4 | x1.6 | +0.2 |

- **Why 0.6 and not 1:** players stand apart, overkill each other's targets and have to come back after dying. And Wilson is weak at the start on purpose: the team has to carry him.
- **Why bosses get more:** everybody can shoot one big target at the same time, so there is less waste.
- **Experience** belongs to the whole team and everybody picks a card at every level. Without a higher price per level, four players would each get almost three times the cards of somebody playing alone.
- **Gold** pays for one fortress, whatever the team's size. A little more covers the damage of bigger waves.
- **The limit of 250 living monsters** stays. What does not fit becomes strength instead. In wave 40 even one player's monsters would fill that limit within 6 seconds if none died, so from there on a bigger team would hardly notice more of them.
- **Somebody leaves during the night:** the wave keeps its size until dawn.

## The long run: what grows, and what does not

Ordinary monsters are not the danger: they get 1% stronger per wave and stop at x1.3, by about wave 30. Bosses and new kinds of monsters are, because their bites grow on the [wave plan](../Testing/v0.1.0/P0/review/wave_plan.md) while a player's health stays at about 150.

**Proposal: every beaten boss gives all players and the whole fortress 10% more health, for the rest of the run.** That is +100% after wave 100.

| Boss | Bite | Health of a player with 150: today | Bites to fall: today | With the bonus | Bites to fall: then |
|---|---|---|---|---|---|
| Spider Queen, wave 10 | 60 | 150 | 2.5 | 150 | 2.5 |
| Varg, wave 20 | 50 | 150 | 3.0 | 165 | 3.3 |
| Bearger, wave 50 | 110 | 150 | 1.4 | 210 | 1.9 |
| Klaus, wave 80 | 120 | 150 | 1.3 | 255 | 2.1 |
| Ancient Fuelweaver, wave 100 | 160 | 150 | 0.9 | 285 | 1.8 |

Without armour, Forge and cards. A gilded Keep would go from 3,000 to 5,700 health by the last night.

- **Why from bosses and not with time:** it is a reward for winning, everybody sees where it comes from, and it cannot run ahead of the danger.
- **Why the same for structures:** otherwise either the walls or the players stop mattering.
- **Why 10%:** it keeps late bosses at about two bites. Without it, the last one kills with a single bite; with 20% he would need two and a half, and armour comes on top.
- **Not solved by this:** the players' damage also has to grow for 100 waves, because weapons end at level 5 to 7. See "What has to be solved first" on the wave plan.

**Since 2027-01-02** players have a first answer in the game: Brine-Pickled Cucumbers, a common card with 15% more health per copy (C166). Whether bosses should still give health is open, and the fortress has only Beefalo-Wool Insulation.

## What to find out in the solo test

1. Does a player alone reach the dawn after wave 20, and how full is the Keep by then?
2. How long do the Spider Queen and the Varg live? The owner beat the first Queen alone without trouble. She now has 8,000 health, like the Varg (C169): in the simulation a player with 10 random cards needs about 18 to 52 seconds for that, with 20 cards 11 to 23, if nothing interrupts them.
3. Are two and a half bites from a boss fair, or already too few?
