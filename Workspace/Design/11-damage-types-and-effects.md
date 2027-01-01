# 11: Damage types and effects

**Status:** proposal from 2027-01-01, waiting for the owner. The game does not use it yet.
**Numbers and lists:** [damage types](../Testing/v0.1.0/P0/review/damage_types.md) ([JSON](../Testing/v0.1.0/P0/manifests/damage_types.json)) and [effects](../Testing/v0.1.0/P0/review/effects.md) ([JSON](../Testing/v0.1.0/P0/manifests/effects.json)).

## Why

- Willow's fire resistance is a special case: one number for one character that only two attacks look at.
- Nothing else has a type. A hammer and an arrow do the same to a spider and to a metal horse, so the weapon only matters for its speed and reach.
- Towers and wall spikes use damage rules of their own. They ignore Weaponized Wet Goop, which should make an enemy take more damage from everything.
- Every monster is pushed equally far, so a gun can hold off a lone Clockwork Knight for 6 to 9 seconds (TODO-11).

## Choices

- **Five types, not more.** Blade, blunt and piercing for weapons, fire and arcane for the rest. Each type has at least one weapon, skill or tower, and each of the four towers gets its own.
- **Resistance comes on top of armour.** Armour stays the protection against everything. Resistances are the reason to choose one piece over another.
- **No immunity to damage.** Resistance stops at 75%, so no weapon is ever useless. Effects can be immune: metal does not burn.
- **Small numbers first.** Spiders are most of every wave and only fire gets a bonus against them. The differences show against the Clockwork Knight and the Butcher Mole.
- **Burning grows with the hit that lit it,** so it stays useful late in a run, but adds only about 6% damage for most sources.

"Knock off" in the owner's request is read as knockback: being pushed away.

## How it would be built

1. One function for all damage to monsters, and one for all damage to players. Towers, spikes and rubble use them too.
2. Cards, Forge and skill plan show the type, and Forge armour shows what it resists.
3. Willow's `fire_resistance` moves from `characters.json` into `damage_types.json`, and the staff's `burn_damage` into the burning rules, so that every number keeps one home.
4. Slowed, stunned and weakened move to the same rules later.

## Risks

- **Fire gets stronger** against early waves (+25%), and Willow with it. Measure on a copy before it goes in.
- **The Clockwork Knight gets harder** for Wilson's gun in two ways: less damage and less pushing. Wilson may need an answer, such as the hammer tower or a blunt weapon.
- **More to read.** If a player has to study a table to choose a card, it is too much. One small icon per card has to be enough.
