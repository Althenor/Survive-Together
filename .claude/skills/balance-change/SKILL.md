---
name: balance-change
description: Change how strong something is in Survive Together - damage, speed, chances, health, costs, resistances, waves - by measuring it first and showing before/after damage tables. Use it whenever the owner asks to balance, buff, nerf, strengthen, weaken or compare weapons, skills, characters or monsters, asks "how would the tables change", or says something feels too strong, too weak, too easy or too hard, even if they only name one number.
---

# Balance change

The owner decides from tables, so they come before the change, not after it.

## Which path

- **The owner gave an exact number** ("make it 10%"): put it in, then check and report what it did. No need to ask again.
- **The change is large, or the number is ours:** measure on a copy, show the tables, and stop until the owner answers.
- **A whole new system** (a new kind of rule): first a review page with a matching JSON manifest, then the tables, then the build. See the skill `new-item` for how a manifest becomes a page.

## Measure on a copy

1. Copy the sandbox (`Workspace/Testing/vX.Y.Z/P#`) to a temporary folder outside the repo. The mod folder is linked into the owner's game, so an experiment in the real one can end up in their next world.
2. Change `manifests/*.json` in the copy, then run `python Tools/build_defs.py --target <copy>`. For a rule that does not exist yet, edit the Lua in the copy too.
3. `python Tools/balance.py --target <copy>` writes the copy's `review/character-balance.md` in about a minute. For several versions at once, import `balance` in a small script and call `measure` and `final` from one pool of processes.

**Use the same cards in every version.** `balance.py` searches for the best cards, and a new search can find a different build. That alone moves numbers by up to 30%, which hides the real effect. Search once with today's rules, then measure those builds in all versions. Search again only to answer "what would people play now?".

Differences below 5% are noise. More seeds make them smaller.

## What to show

- Start, 5, 10 and 20 cards, for a crowd and for one tough enemy, today and after, for all four characters and the werewolf.
- The monsters it matters for, such as the Clockwork Knight or the Butcher Mole.
- In words: what gets better, what gets worse, and what you recommend. Say which numbers were measured and which are worked out.
- Say clearly that nothing in the game has changed yet.

## After a yes

1. Change the manifest in the sandbox. Every number has one home; never edit `scripts/defs/*.lua` or `review/*.md` by hand, because the next build overwrites them.
2. Update tests and bot steps that expect the old number, and card texts that mention it.
3. Run `python Tools/balance.py` so the comparison matches, and check that it agrees with the tables you showed.
4. Add a row to `Workspace/conflict-tracker.md`: what the owner said, what was built, and our reading if it was unclear. Mark the row it replaces with "Later: C..".
5. Continue with the skill `check-and-publish`.

## Rules of thumb from earlier rounds

- Unique items are not meant to be the best. Stacking common and rare ones should win in the long run.
- Waves grow mostly in numbers, little in strength.
- More damage is wasted on weak monsters that die in one hit anyway; more attack speed is not.
- Skills that multiply both chance and damage per copy run away. Let copies raise one of them.
