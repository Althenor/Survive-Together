# 11: Damage types and effects

**Status:** built on 2027-01-01 with the owner's change: spiders take 20% more from fire, not 25% (C60). Slowed, stunned and weakened do not follow these rules yet.
**Numbers and lists:** [damage types](../Testing/v0.1.0/P0/review/damage_types.md) ([JSON](../Testing/v0.1.0/P0/manifests/damage_types.json)) and [effects](../Testing/v0.1.0/P0/review/effects.md) ([JSON](../Testing/v0.1.0/P0/manifests/effects.json)).

## Why

- Willow's fire resistance is a special case: one number for one character that only two attacks look at.
- Nothing else has a type. A hammer and an arrow do the same to a spider and to a metal horse, so the weapon only matters for its speed and reach.
- Towers and wall spikes use damage rules of their own. They ignore Weaponized Wet Goop, which should make an enemy take more damage from everything.
- Every monster is pushed equally far, so a gun can hold off a lone Clockwork Knight for 6 to 9 seconds (TODO-11).

## Choices

- **Five types, not more.** Blade, blunt and piercing for weapons, fire and arcane for the rest. Each type has at least one weapon, skill or tower, and each of the four towers gets its own.
- **Two types for one weapon** are possible: the Hook Gun deals half of its damage as piercing and half as fire (owner), and can set enemies on fire.
- **Resistance comes on top of armour.** Armour stays the protection against everything. Resistances are the reason to choose one piece over another.
- **No immunity to damage.** Resistance stops at 90%, which only Willow reaches, against fire. So no weapon is ever useless. Effects can be immune: metal does not burn.
- **Small numbers first.** Spiders are most of every wave and only fire gets a bonus against them. The differences show against the Clockwork Knight and the Butcher Mole.
- **Burning grows with the hit that lit it,** so it stays useful late in a run, but adds only about 6% damage for most sources.

"Knock off" in the owner's request is read as knockback: being pushed away.

## Measured before building

On copies of the mod, 2027-01-01, with each character's own weapon and the same cards in every version. Differences below 5% are noise. "Milder fire" is the proposal with spiders taking 10% more from fire instead of 25%.

**Start, damage per second to a crowd.** Wilson, Wolfgang and Wurt stay within 2%.

| Willow | Today | As proposed | Milder fire |
|---|---|---|---|
| Wave 1 | 315 | 401 (+27%) | 337 (+7%) |
| Wave 3 | 279 | 402 (+44%) | 314 (+13%) |
| Wave 7 | 274 | 334 (+22%) | 331 (+21%) |
| Wave 11 | 290 | 316 (+9%) | 328 (+13%) |

**10 cards, damage per second to one special monster.** Milder fire changes nothing here.

| | Clockwork Knight today | After | Butcher Mole today | After |
|---|---|---|---|---|
| Wilson | 1,316 | 914 (-30%) | 1,316 | 1,454 (+11%) |
| Willow | 998 | 701 (-30%) | 998 | 1,215 (+22%) |
| Wolfgang | 1,493 | 1,941 (+30%) | 1,493 | 1,120 (-25%) |
| Wolfgang, werewolf | 1,786 | 1,250 (-30%) | 1,786 | 1,929 (+8%) |
| Wurt | 680 | 476 (-30%) | 680 | 680 |

**With 5, 10 or 20 cards** everyone stays within 5% of today against the wave 11 crowd, and within 3% against one tough enemy without resistances.

**Weapons at level 1 against a crowd:** Ember Fire Staff +25%, all others within 4%. The Hook Gun (then called Hand Cannon) was measured as a blunt weapon; since C62 it is piercing and fire.

**Bites** hurt the same at the start, except that Wurt takes 25% less from the Butcher Mole and Wolfgang 20% less from the Clockwork Knight. With the Marble Suit and the Houndskull, bites of spiders, hounds and the mole hurt about 35% less than today, and the Clockwork Knight's kick 15% more (Wolfgang: 5% less).

## How it is built

1. One function for all damage to monsters, and one for all damage to players. Towers, spikes and rubble use them too.
2. Cards, Forge and skill plan show the type, and Forge armour shows what it resists.
3. Willow's `fire_resistance` moves from `characters.json` into `damage_types.json`, and the staff's `burn_damage` into the burning rules, so that every number keeps one home.
4. Slowed, stunned and weakened move to the same rules later.

## Risks to watch

- **Fire gets stronger** against early waves, and Willow with it: up to +44% at the start. With spiders 10% weak to fire instead of 25%, it is at most +21%.
- **The Clockwork Knight gets harder** for Wilson's gun in two ways: less damage and less pushing. Wilson may need an answer, such as the hammer tower or a blunt weapon.
- **More to read.** If a player has to study a table to choose a card, it is too much. One small icon per card has to be enough.
