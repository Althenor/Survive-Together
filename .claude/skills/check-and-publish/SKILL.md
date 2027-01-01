---
name: check-and-publish
description: Run every check of Survive Together, bring the documents and trackers up to date, scan for private data, then commit and push to GitHub. Use it at the end of every round of work on the mod, and whenever the owner says commit, push, publish to GitHub, "is everything up to date", "let me know when I can test", or asks to review the documents and trackers. Not for the Steam Workshop or for promoting a build to Production - both need the owner's explicit approval.
---

# Check and publish

The repo is **public**, and the owner tests what you hand over. So: nothing untested, nothing private, and no document that says something else than the game.

## 1. Checks

`python .claude/skills/check-and-publish/scripts/checks.py --bot`

It runs the quick checks side by side (manifests agree with the Lua and the pages, G0, G1, drawings) and then the bot in the real engine, about two minutes in all. Leave out `--bot` only if no file under `survive_together/` or `Tools/bot/` changed. If `lupa` is missing: `pip install -r Tools/requirements.txt`.

- Do not change mod files while the bot runs: its servers load the same folder.
- A failure is either a bug or a wrong expectation. Find out which; never loosen a check just to pass. Something that fails once and not again is not fixed: log it in the todo tracker.
- If numbers of weapons, skills, characters or monsters changed, run `python Tools/balance.py` too. `build_defs.py` prints a NOTE when it is due.

## 2. Documents

| File | Update when |
|---|---|
| `Workspace/conflict-tracker.md` | The owner decided something. New row; the replaced row gets "Later: C.." |
| `Workspace/todo-tracker.md` | Something is done, new, or waits for a playtest. Done items go out, with the evidence in the version tracker |
| `Workspace/version-tracker.md` | Every round: one row with the commit and its contents |
| `Workspace/review-tracker.md` | A finding is fixed (name the test or log that proves it) |
| `README.md`, `index.md`, `Tools/README.md` | Counts, features, files or commands changed |
| `Workspace/Design/` | A proposal was built or rejected: update its status |
| `PROJECT-MEMORY.md` | The state of the project changed. It stays on this computer |

Then look for what went stale elsewhere: search for the old number or name. Generated files are fixed in their source.

## 3. Private data

`git add -A`, then `python .claude/skills/check-and-publish/scripts/scan_private.py`

It looks through the staged lines for the owner's name and email, local paths and secrets. If it reports something, take it out before committing; deleting it later does not help, because the history is public. The same goes for DST's own art and scripts: link to them, never add them.

## 4. Commit and push

Short message that says what changed for the player or the project. Do not change the git settings. After pushing, compare the local commit with `git ls-remote origin`.

## 5. Report

Lead with whether the owner can test now and how: leave to the main menu and host a **new world**, because a running world keeps the old code. Then what changed, in short tables; what you could not check (the bot has no screen); what you would like them to look at; and at most one decision for them.
