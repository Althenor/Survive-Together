# 10: Ideas for new skills, fortress upgrades and unique items

**Status:** the owner approved the first batch on 2027-01-01; those eight, marked "Built", are in the game, together with three cards for the werewolf (Anger Mismanagement, Overdue Manicure, Moonlight Savings Time). Their numbers now live in the manifests. Everything else is still a proposal.
**What exists today:** [skills and fortress upgrades](../Testing/v0.1.0/P0/review/powerups.md), [rarity](../Testing/v0.1.0/P0/review/rarity.md).

All numbers are starting values. **Work:** S = one rule added to code that exists, M = a new behaviour, L = also needs new drawings or a new system.

## Where the gaps were, before the first batch

1. **Guns and magic have skills of their own, swords and bows have none.** Wolfgang and Wurt both start with a sword-type weapon.
2. **No skill belongs to one character.** The passives are all that sets the four apart after the first few cards.
3. **Hunger, the backpack, swapping weapons and dying** are all in the game, but no card touches them.
4. **Fire walls and werewolf claws hurt friends.** That is fun, but there should be a way to build it out.
5. **Unique materials pile up.** Several can drop in a night and only the Guardian's Horn has a use (`TODO-18`).

## Weapon skills

| Idea | Tier | Needs | Effect | Work |
|---|---|---|---|---|
| **Arrow with Commitment Issues** (built) | Rare, 4 copies | Bow | After its last hit the arrow jumps to another enemy nearby for 50% damage. +1 jump per copy | M |
| **Unnecessary Spin** (built) | Rare, 4 copies | Sword | Every 5th swing also hits all the way around you for 60% damage. +20% per copy | S |
| **Quick-Change Artist** | Rare | Two weapons | The first attack after swapping weapons deals +60% damage, at most once every 4 seconds | S |

## Character skills

Only offered to that character, like their weapons.

| Idea | For | Tier | Effect | Work |
|---|---|---|---|---|
| **Beard Insurance** (built) | Wilson | Unique | A deadly hit shaves off the whole beard instead: he survives with 30% health and grows it back night by night. Needs at least one beard level | S |
| **Peer-Reviewed Ballistics** | Wilson | Rare | Each beard level also gives +5% critical chance (from when there were 3 levels; with 10 since C68 it needs a smaller number) | S |
| **Friendly Fire Department** (built) | Willow | Unique | Her fire walls no longer hurt teammates or the fortress | S |
| **Chain Reaction** | Willow | Rare, 3 copies | Enemies killed by her explosions explode too. One more link in the chain per copy | S |
| **Full Moon Subscription** (built) | Wolfgang | Unique | The werewolf comes out below 40% health instead of 25%, and every kill makes it last 0.5 seconds longer, up to 15 seconds | S |
| **Obedience School** | Wolfgang | Unique | The werewolf no longer hurts teammates or the fortress, but his claws deal 20% less damage | S |
| **Holy Smackdown** (built) | Wurt | Rare | When the Paladin's Oath heals, golden light also deals 50 damage to enemies close by. More per copy | S |
| **Guardian of the Gate** | Wurt | Unique | Near a standing wall or gate, Wurt deals 25% more damage and takes 15% less | S |

## Skills for everyone

| Idea | Tier | Effect | Work |
|---|---|---|---|
| **Second Breakfast** | Common | +6% damage while your hunger is above 75% | S |
| **Bottomless Pockets** | Common | +5 places in the backpack. The 40% limit on the slowdown stays | S |
| **Pocket Vacuum** | Common | Collect gems from 25% further away | S |
| **Panic Button** | Rare | +15% damage while you are below half health. Suits Wolfgang, who wants to be hurt | S |
| **Refund Policy** | Unique | You come back after 30 seconds instead of 60, and your return pushes all enemies near the Fortress away | M |

## Fortress upgrades

| Idea | Tier | Effect | Work |
|---|---|---|---|
| **Express Lane** | Common | Running through a gate makes you 20% faster for 3 seconds | S |
| **Home Advantage** | Rare | +10% damage for every player inside the walls | S |
| **Overtime Pay** | Rare | When a wall or gate breaks, all towers fire 50% faster for 10 seconds | S |
| **Courier Pigeons** (built) | Unique | Materials dropped by monsters go straight to the storage box. Solves drops lying outside the walls at night | S |

## Uses for unique materials

Made in the Forge. The first three once per team, like the Houndskull.

| Idea | Costs | Effect | Work |
|---|---|---|---|
| **Scaled Battlements** | Scales | All walls and gates have 40% more health and cannot be burned | M |
| **Evil Eye** | Deerclops Eyeball | The Fortress sends out a cold wave every 8 seconds that slows enemies close to it | M |
| **Prismatic Whetstone** | Iridescent Gem | One weapon of your choice can go 2 levels higher | M |
| **Curiosity Trade-In** (built) | Any one unique material | One set of cards with the Butcher Mole's chances. Once per day for the team, so spare Horns are worth something | S |

## Does a bigger pool hurt stacking?

Slightly. Simulated with 20 skill cards per player, today's chances and a random pick each time:

| Cards a player can be offered | Biggest stack | Different skills |
|---|---|---|
| Before the first batch | 6.1 copies | 7.6 |
| With the first batch below | 6.0 copies | 7.9 |
| With every idea here | 5.3 copies | 8.9 |

So all of it fits, but in batches. Character and weapon skills cost the least, because only players who can use them are offered them.

## Suggested first batch

One for each weapon type without a skill, one for each character, and two that fix known problems:

1. Unnecessary Spin
2. Arrow with Commitment Issues
3. Beard Insurance (Wilson)
4. Friendly Fire Department (Willow)
5. Full Moon Subscription (Wolfgang)
6. Holy Smackdown (Wurt)
7. Courier Pigeons
8. Curiosity Trade-In

**Watch the balance of Full Moon Subscription and Panic Button together:** both reward Wolfgang for staying hurt. If that is too strong, offer only one of them per player.

## Left out on purpose

- **More plain damage, attack speed or critical chance.** Three common skills already do this, and more would thin out the stacks.
- **Pets and summons**, such as Bernie. They need their own movement, art and targeting, and the [backlog](../Backlog/README.md) is frozen.
- **Skills on a key press.** So far you only move and choose. Changing that is a decision of its own.
