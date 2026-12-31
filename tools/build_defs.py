"""Balance numbers: <sandbox>/manifests/*.json are the source. From them this writes
  survive_together/scripts/defs/*.lua   what the game reads
  review/*.md                           what a person reads

Usage: python tools/build_defs.py            write both
       python tools/build_defs.py --apply    first take the "Change to" values from review/*.md into the manifests
       python tools/build_defs.py --check    change nothing; fail if anything is out of date
       [--target <sandbox>]

manifests/fields.json describes every setting: label, unit, meaning and allowed range.
"""
import argparse
import json
import re
import sys
from pathlib import Path

from bench_lua import active_sandbox, lua51

NAMES = ["weapons", "powerups", "forge", "characters", "fortress", "enemies", "player"]
DOC_ONLY = {"about", "issue"}  # for the review pages, not for the game
PLAIN = {"name", "icon", "color", "colour", "school", "pattern", "rarity", "flavor", "group", "gathers", "gives", "component"}
MATERIALS = ["log", "rocks", "flint", "twigs", "cutgrass", "berries", "carrot", "petals", "gold"]
STACKS = (1, 2, 3)


# ---------------------------------------------------------------- manifests

def load(box):
    folder = box / "manifests"
    fields = json.loads((folder / "fields.json").read_text(encoding="utf-8"))
    return {n: json.loads((folder / f"{n}.json").read_text(encoding="utf-8")) for n in NAMES}, fields


def dump(obj):
    text = json.dumps(obj, indent=2, ensure_ascii=False)
    def flat(m):
        one = re.sub(r"\s*\n\s*", " ", m.group())
        return one if len(one) < 90 and '"name"' not in one else m.group()
    text = re.sub(r"[\[{][^\[\]{}]*[\]}]", flat, text)
    return re.sub(r"\[\s*\n\s*(\{[^\n]*\}(?:,\s*\n\s*\{[^\n]*\})*)\s*\n\s*\]", lambda m: "[" + re.sub(r"\s*\n\s*", " ", m.group(1)) + "]", text) + "\n"


def groups(manifest):
    return {k: v for k, v in manifest.items() if isinstance(v, dict)}


def settings(item, fields, starters=False):
    """Yields (path, field, value) for every number of an item; costs and lists give one row per level."""
    for key, value in item.items():
        if key in DOC_ONLY or key in PLAIN:
            continue
        field = {"label": key.capitalize(), "kind": "weapon", "text": ""} if starters else fields.get(key)
        if field is None:
            raise SystemExit(f"FAIL '{key}' is not described in manifests/fields.json")
        if isinstance(value, list):
            for i, part in enumerate(value, 1):
                yield f"{key}.{i}", {**field, "label": f"{field['label']}, level {i}"}, part
        else:
            yield key, field, value


def problem(field, value, weapons):
    if field["kind"] == "cost":
        bad = [k for k, n in value.items() if k not in MATERIALS or not isinstance(n, int) or n < 1]
        return f"unknown material or amount: {', '.join(bad)}" if bad else None
    if field["kind"] == "weapon":
        return None if value in weapons else f"no weapon called {value}"
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return f"{value!r} is not a number"
    if value < field.get("min", 0) or value > field.get("max", float("inf")):
        return f"{value} is outside {field.get('min', 0)} to {field.get('max', 'any')}"


def validate(data, fields):
    errors = []
    weapons = data["weapons"]["weapons"]
    for name, manifest in data.items():
        for group, items in groups(manifest).items():
            for id_, item in items.items():
                for path, field, value in settings(item, fields, group == "starters"):
                    why = problem(field, value, weapons)
                    if why:
                        errors.append(f"{name}.json {id_} {path}: {why}")
    def dps(d):
        return d["base_damage"] / d["base_cd"]
    weakest = min(weapons.values(), key=dps)
    for tool in data["weapons"]["tools"].values():
        if dps(tool) >= dps(weakest):
            errors.append(f"weapons.json: {tool['name']} ({dps(tool):.1f} damage per second) must stay weaker than "
                          f"every weapon; the weakest is {weakest['name']} ({dps(weakest):.1f})")
    return errors


# ---------------------------------------------------------------- Lua

def lua(value, depth=0):
    if isinstance(value, bool):
        return str(value).lower()
    if isinstance(value, (int, float)):
        return repr(value)
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    pad = "    " * (depth + 1)
    if isinstance(value, list):
        parts = [lua(v, depth + 1) for v in value]
    else:
        parts = [f"{k} = {lua(v, depth + 1)}" for k, v in value.items()]
    one = "{ " + ", ".join(parts) + " }" if parts else "{}"
    if "\n" not in one and len(one) < 100 and depth > 0:
        return one
    return "{\n" + "".join(f"{pad}{p},\n" for p in parts) + "    " * depth + "}"


def clean(items, with_id=True):
    return {k: {**({"id": k} if with_id else {}), **{a: b for a, b in v.items() if a not in DOC_ONLY}} for k, v in items.items()}


def rules(item):
    return {k: v for k, v in item.items() if k != "name" and k not in DOC_ONLY}


def lua_modules(d):
    """What each scripts/defs module returns."""
    gear = clean(d["forge"]["gear"])
    for g in gear.values():
        if not ("heal" in g or "gives" in g):
            g["levels"] = len(g["costs"])  # absent means it never runs out
    fort, enemies, player = d["fortress"], d["enemies"], d["player"]["rules"]
    return {
        "weapons": {**rules(d["weapons"]["rules"]["rules"]), "WEAPONS": clean(d["weapons"]["weapons"]), "TOOLS": clean(d["weapons"]["tools"]),
                    "CHARACTER_STARTERS": rules(d["characters"]["starters"]["starters"])},
        "powerups": clean(d["powerups"]["powerups"]),
        "gear": {"GEAR": gear, "ORDER": list(gear)},
        "characters": clean(d["characters"]["passives"], False),
        "fortress": {"RULES": rules(fort["rules"]["rules"]), "STRUCTURES": clean(fort["structures"], False), "TOWERS": clean(fort["towers"], False)},
        "enemies": {"SWARMER": rules(enemies["enemies"]["swarmer"]), "SPAWNING": rules(enemies["rules"]["spawning"])},
        "player": {k.upper(): rules(v) for k, v in player.items()},
    }


SOURCE = {"gear": "forge.json", "weapons": "weapons.json and characters.json"}


def lua_files(d):
    return {f"survive_together/scripts/defs/{n}.lua":
            f"-- GENERATED from manifests/{SOURCE.get(n, n + '.json')} by tools/build_defs.py. Do not edit this file.\nreturn {lua(m)}\n"
            for n, m in lua_modules(d).items()}


# ---------------------------------------------------------------- review pages

def show(field, value):
    kind = field["kind"]
    if kind == "cost":
        return ", ".join(f"{value[m]} {m}" for m in MATERIALS if m in value) or "free"
    if kind == "percent":
        return f"{value * 100:.6g}%"
    if kind == "mult":
        return f"x{value:.6g}"
    if kind in ("seconds", "units"):
        return f"{value:.6g}{'s' if kind == 'seconds' else ' units'}"
    return str(value)


def parse(field, text):
    text, kind = text.strip(), field["kind"]
    if kind == "weapon":
        return text
    if kind == "cost":
        if text == "free":
            return {}
        parts = [re.fullmatch(r"(\d+) (\w+)", p.strip()) for p in text.split(",")]
        if not all(parts):
            raise ValueError("write a price like: 4 log, 2 rocks")
        return {m[2]: int(m[1]) for m in parts}
    if kind == "percent" and not text.endswith("%"):
        raise ValueError("write a percentage like: 25%")
    number = re.fullmatch(r"x?(-?\d+(?:\.\d+)?) ?(?:%|s|units)?", text)
    if not number:
        raise ValueError("this is not a number")
    value = float(number[1]) / (100 if kind == "percent" else 1)
    value = round(value, 6)
    return int(value) if value.is_integer() else value


def card_texts(box, files):
    """Reads the card text through the game's own code, so the page shows what players see."""
    rt = lua51.LuaRuntime()
    rt.globals().SCRIPTS = (box / "survive_together/scripts").as_posix()
    rt.execute("package.path = SCRIPTS .. '/?.lua;' .. package.path")
    preload = rt.eval("function(name, src) package.preload[name] = assert(loadstring(src, name)) end")
    for path, text in files.items():
        preload("defs/" + Path(path).stem, text)
    describe = rt.eval("require('draft_card_text').Describe")
    def body(kind, id_):
        card = describe(kind, id_, 0)
        return card and card.body
    return body


CARD_KIND = {"weapons": "weapon", "powerups": "powerup", "gear": "gear", "passives": "passive"}
GROUP_TITLE = {"tools": "Tools", "weapons": "Weapons", "towers": "Towers", "structures": "Structures", "starters": "Starting weapons"}


def page(name, manifest, fields, body):
    out = [f"# {manifest['title']}", "", f"<!-- GENERATED from manifests/{name}.json. Only the \"Change to\" column is yours to edit. -->", "",
           manifest["about"], "", 'To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.', ""]
    for group, items in groups(manifest).items():
        if group in GROUP_TITLE and len(groups(manifest)) > 1:
            out += [f"## {GROUP_TITLE[group]}", ""]
        for id_, item in items.items():
            title = item["name"][0].upper() + item["name"][1:]
            extras = [str(item[k]) for k in ("rarity", "school", "group") if k in item]
            out += [f"### {title}", "", f"`{group}.{id_}`" + (f" ({', '.join(extras)})" if extras else ""), ""]
            text = item.get("about") or (body(CARD_KIND[group], id_) if group in CARD_KIND else None)
            if text:
                out += [text, ""]
            if "issue" in item:
                out += [f"**Not working as designed:** {item['issue']}", ""]
            rows = list(settings(item, fields, group == "starters"))
            stacks = any(f.get("stacks") for _, f, _ in rows)
            word = "level" if group in ("gear", "passives") else "copies"
            head = ["Setting", "Value"] + ([f"At {word} 2", f"At {word} 3"] if stacks and word == "level" else ["2 copies", "3 copies"] if stacks else []) + ["Change to", "What it does"]
            out += ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
            for path, field, value in rows:
                more = []
                if stacks:
                    top = 1 if path == "base_proc_chance" else float("inf")
                    more = [show(field, min(top, value * n)) if field.get("stacks") else "" for n in STACKS[1:]]
                out.append("| " + " | ".join([f"{field['label']} `{path}`", show(field, value), *more, "", field["text"]]) + " |")
            out.append("")
    return "\n".join(out).rstrip("\n") + "\n"


def overview(d, body):
    w, r, p = d["weapons"], d["weapons"]["rules"]["rules"], d["player"]["rules"]
    wolf = d["characters"]["passives"]["wolfgang"]
    out = ["# Balance review", "", "<!-- GENERATED by tools/build_defs.py. Do not edit. -->", "",
           "Every skill, effect and multiplier in the mod, one page per manifest:", ""]
    out += [f"- [{m['title']}]({n}.md): {m['about']}" for n, m in d.items()]
    out += ["", "## Changing a number", "",
            '1. Open a page and write the new value under "Change to", in the same form as the old one (`30%`, `1.2s`, `4 log, 2 rocks`).',
            "2. Run `python tools/build_defs.py --apply`. It checks the value, updates the manifest and the game, and clears the column.",
            "3. Restart the game's world to play with it.", "",
            "You can also edit `manifests/*.json` directly and run `python tools/build_defs.py`.", "",
            "## How damage is worked out", "", "These are multiplied, in this order:", "",
            "| Step | Value | Comes from |", "|---|---|---|",
            f"| Weapon damage | base x (1 + {r['LEVEL_DAMAGE_BONUS'] * 100:.6g}% per level after the first) | [Weapons](weapons.md) |",
            "| Damage bonuses | 1 + all of them added together | Honed Edge, Best-Friend Bracelets, full weapon slots |",
            f"| Strength | up to x{1 + wolf['damage_at_full']:.6g} | Wolfgang's passive |",
            f"| Fallen fortress | x{p['fallen']['damage']:.6g} | Only while the Citadel is destroyed |",
            f"| Critical hit | 1 + {p['combat']['crit_damage'] * 100:.6g}% per critical level | {p['combat']['crit_chance'] * 100:.6g}% base chance, Magnifying Glass, Maxwell Dice, Bracelets, Longbow |",
            "| Weakened enemy | 1 + extra damage taken | Weaponized Wet Goop |", "",
            "Bonuses of the same step add up, and steps multiply each other. So the first bonus in a new step is worth more than another one in a step you already have.",
            "", "Time between attacks is the weapon's time / (1 + all attack speed bonuses), but never below its fastest possible time.",
            "", "## Damage per second, without any bonus", "", "One enemy; no criticals. Swings and blasts deal this to each enemy they hit.", "",
            "| | Damage per second | Range | Hits |", "|---|---|---|---|"]
    kinds = {"cleave": "Everything in front", "pierce_line": "Up to {pierce} in a line", "bullet": "{pierce} enemy", "fireburst": "Everything near the target"}
    rows = [(x["base_damage"] / x["base_cd"], x["name"], x["range"], kinds[x["pattern"]].format(**x)) for g in ("weapons", "tools") for x in w[g].values()]
    rows += [(x["base_damage"] / x["base_cd"], x["name"] + " (tower)", x["range"], "Everything near the target" if "aoe" in x else "1 enemy") for x in d["fortress"]["towers"].values()]
    out += [f"| {n} | {dps:.1f} | {rng:.6g} | {hits} |" for dps, n, rng, hits in sorted(rows, reverse=True)]
    issues = [(f"[{x['name']}]({n}.md)", x["issue"]) for n, m in d.items() for g in groups(m).values() for x in g.values() if "issue" in x]
    if issues:
        out += ["", "## Not working as designed", ""] + [f"- {a}: {b}" for a, b in issues]
    return "\n".join(out) + "\n"


def outputs(box, data, fields):
    files = lua_files(data)
    body = card_texts(box, files)
    files["review/README.md"] = overview(data, body)
    for name, manifest in data.items():
        files[f"review/{name}.md"] = page(name, manifest, fields, body)
    return files


def pending(box, data, fields):
    """The filled "Change to" cells: (manifest, group, id, path, field, text)."""
    found = []
    for name in NAMES:
        md = box / "review" / f"{name}.md"
        where = col = None
        for line in md.read_text(encoding="utf-8").splitlines() if md.exists() else []:
            header = re.match(r"`(\w+)\.(\w+)`", line)
            if header:
                where = header.groups()
            elif line.startswith("| Setting |"):
                col = [c.strip() for c in line.strip("| ").split("|")].index("Change to")
            elif line.startswith("| ") and where and col:
                cells = [c.strip() for c in line.strip()[1:-1].split("|")]
                path = re.search(r"`([\w.]+)`$", cells[0])
                if path and cells[col]:
                    group, id_ = where
                    row = {p: f for p, f, _ in settings(data[name][group][id_], fields, group == "starters")}
                    if path[1] in row:
                        found.append((name, group, id_, path[1], row[path[1]], cells[col]))
    return found


def apply(box, data, changes):
    errors = []
    for name, group, id_, path, field, text in changes:
        try:
            value = parse(field, text)
            why = problem(field, value, data["weapons"]["weapons"])
            if why:
                raise ValueError(why)
        except ValueError as e:
            errors.append(f"review/{name}.md {id_} {path} = '{text}': {e}")
            continue
        item, key = data[name][group][id_], path.split(".")
        old = item[key[0]][int(key[1]) - 1] if len(key) > 1 else item[key[0]]
        if len(key) > 1:
            item[key[0]][int(key[1]) - 1] = value
        else:
            item[key[0]] = value
        print(f"{name}.json {id_} {path}: {show(field, old)} to {show(field, value)}")
    return errors


def run(box, mode="write"):
    """Returns a list of problems. mode: write, apply or check."""
    data, fields = load(box)
    changes = pending(box, data, fields)
    if changes and mode != "apply":
        return [f'review/{c[0]}.md {c[2]} {c[3]}: "Change to" says {c[5]}, not applied yet. Run tools/build_defs.py --apply' for c in changes]
    errors = apply(box, data, changes) if mode == "apply" else []
    errors += validate(data, fields)
    if errors:
        return errors
    files = outputs(box, data, fields)
    if mode == "apply":
        files.update({f"manifests/{n}.json": dump(m) for n, m in data.items()})
    for path, text in files.items():
        f = box / path
        if mode == "check":
            if not f.exists() or f.read_text(encoding="utf-8") != text:
                errors.append(f"{path} is out of date: run tools/build_defs.py")
        elif not f.exists() or f.read_text(encoding="utf-8") != text:
            f.parent.mkdir(exist_ok=True)
            f.write_text(text, encoding="utf-8", newline="\n")
            print("wrote", path)
    return errors


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", type=Path)
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    problems = run((args.target or active_sandbox()).resolve(), "apply" if args.apply else "check" if args.check else "write")
    for text in problems:
        print("FAIL", text)
    print("FAIL: nothing was written" if problems and not args.check else "FAIL" if problems else "PASS: manifests, Lua and review pages agree")
    sys.exit(bool(problems))
