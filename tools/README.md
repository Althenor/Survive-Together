# Tools

Setup: `pip install -r tools/requirements.txt` (installs `lupa`, a Lua runtime for Python).

| Script | Purpose |
|---|---|
| `check_lua.py` | G0: compile, check global names, load the entry files |
| `run_tests.py` | G1: headless tests |
| `deploy.py --dst <game>` | Link the sandbox into DST's `mods` folder (symbolic link); dry run unless `--apply` |
| `refresh_dst_names.py --dst <game>` | Re-read the names DST provides; run after a game update |

The first two use the newest sandbox unless you pass `--target <sandbox>`.

`ds_mod_tools/` is Klei's asset compiler, git-ignored (187 MB). To restore it, clone
`https://github.com/kleientertainment/ds_mod_tools.git` and check out `3fe0cad89848c9d0fca8a4139a0491d188497636`.
