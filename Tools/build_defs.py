"""Balance numbers: <sandbox>/manifests/*.json are the source. From them this writes
  survive_together/scripts/defs/*.lua   what the game reads
  review/*.md                           what a person reads

Usage: python Tools/build_defs.py            write both
       python Tools/build_defs.py --apply    first take the "Change to" values from review/*.md into the manifests
       python Tools/build_defs.py --check    change nothing; fail if anything is out of date
       [--target <sandbox>]

manifests/fields.json describes every setting: label, unit, meaning and allowed range.
"""
import argparse
import json
import hashlib
import math
import re
import sys
from pathlib import Path

from bench_lua import active_sandbox, lua51

NAMES = ["weapons", "powerups", "forge", "characters", "fortress", "market", "materials", "equipment", "enemies", "wave_plan", "player", "rarity", "damage_types", "effects"]
DOC_ONLY = {"about", "issue", "active", "passive", "ability", "counter"}  # for the review pages, not for the game
PLAIN = {"name", "chance_only", "icon", "color", "colour", "school", "pattern", "rarity", "flavor", "group", "gathers", "gives", "places", "component", "level_names", "only", "outfit", "skin", "slot", "dst_protection", "dst_effect", "dst_damage", "used_as", "role", "stacks", "note", "drops", "coop_only", "needs", "who", "after", "bonus_cards", "needs_weapon", "needs_outfit", "boss", "wave_boss", "aim", "dst_hunger", "own_drop", "lobby_title", "lobby_text"}
MATERIALS = ["log", "rocks", "flint", "twigs", "cutgrass", "fruit_or_mushroom", "berries", "carrot", "petals", "gold", "goldnugget", "marble", "moonrocknugget", "gears", "silk", "houndstooth", "st_iron", "minotaurhorn", "any_unique"]
STACKS = (1, 2, 3)
TIERS = ("common", "rare", "unique")  # what cards and drops can be; epic is only for the traits so far
EPIC = "epic"
TYPES = ("blade", "blunt", "piercing", "fire", "arcane", "poison")  # of damage
HEAVIEST = 10  # top of the weight scale


# ---------------------------------------------------------------- manifests

def stamp(box):
    """Changes with every number that matters in a fight. Tools/balance.py writes it into review/character-balance.md."""
    names = ("weapons", "powerups", "characters", "forge", "enemies", "equipment", "player", "rarity", "damage_types", "effects")
    return hashlib.sha256(b"".join((box / "manifests" / f"{n}.json").read_bytes().replace(b"\r\n", b"\n") for n in names)).hexdigest()[:10]


def load(box):
    folder = box / "manifests"
    fields = json.loads((folder / "fields.json").read_text(encoding="utf-8"))
    return {n: json.loads((folder / f"{n}.json").read_text(encoding="utf-8")) for n in NAMES}, fields


def dump(obj):
    text = json.dumps(obj, indent=2, ensure_ascii=False)
    def flat(m):
        one = re.sub(r"\s*\n\s*", " ", m.group())
        return one if len(one) < 90 and ('"name"' not in one or '"weight"' in one) else m.group()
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
    if field["kind"] == "tier":
        return None if value in (*TIERS, EPIC) else f"{value} is not common, rare, unique or epic"
    if field["kind"] == "damage_type":
        two = value.split(" and ")
        return None if set(two) <= set(TYPES) and len(set(two)) == len(two) <= 2 else f"{value} is not one or two of {', '.join(TYPES)}"
    if field["kind"] == "resists":
        bad = [k for k, v in value.items() if k not in field.get("types", TYPES) or not field["min"] <= v <= field["max"]]
        return f"unknown type or more than 100%: {', '.join(bad)}" if bad else None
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
    errors += [f"characters.json {who}: {w} belongs to {weapons[w]['only']}" for who, w in data["characters"]["starters"]["starters"].items()
               if who != "name" and weapons.get(w, {}).get("only", who) != who]
    for id_, passive in data["characters"]["passives"].items():
        errors += [f"characters.json {id_} outfit: {piece} is not in the armour list of equipment.json"
                   for piece in passive.get("outfit", []) if piece not in data["equipment"]["armour"]]
    errors += [f"forge.json {id_} gives: {g['gives']} is neither a tool nor in the armour list of equipment.json"
               for id_, g in data["forge"]["gear"].items() if "gives" in g and g["gives"] not in {**data["weapons"]["tools"], **data["equipment"]["armour"]}]
    errors += [f"enemies.json {id_}: appears_wave and mix belong together" for id_, m in data["enemies"]["enemies"].items() if "wave_boss" not in m and ("appears_wave" in m) != ("mix" in m)]
    errors += [f"enemies.json {id_} own_drop: there is no {m['own_drop']} in materials.json" for id_, m in data["enemies"]["enemies"].items() if m.get("own_drop", "log") not in data["materials"]["materials"]]
    zones = data["weapons"]["rules"]["close_range"]
    if not zones["zone_1_to"] <= zones["zone_2_to"] <= zones["zone_3_to"] < 1:
        errors.append("weapons.json close_range: each zone must end after the one before it, and the last one before 100%")
    skills = data["powerups"]["powerups"]
    errors += [f"powerups.json {id_} after: there is no {x['after']}" for id_, x in skills.items() if x.get("after", id_) not in skills]
    errors += [f"powerups.json {id_} needs_weapon: there is no {x['needs_weapon']}" for id_, x in skills.items() if x.get("needs_weapon", "halberd") not in weapons]
    errors += [f"powerups.json {id_} only: there is no {x['only']}" for id_, x in skills.items() if "only" in x and x["only"] not in data["characters"]["passives"]]
    for group, (_, items) in tier_groups(data).items():
        listed = data["rarity"][group]
        errors += [f"rarity.json {group}: {id_} cannot be {x['tier']}" for id_, x in listed.items() if (x["tier"] == EPIC) != (group == "trait_tiers")]
        errors += [f"rarity.json {group}: {id_} has no tier" for id_ in items if id_ not in listed]
        errors += [f"rarity.json {group}: {id_} does not exist" for id_, x in listed.items() if id_ not in items]
    for file, find in (("damage_types", damage_groups), ("effects", effect_groups)):
        for group, (_, items, every) in find(data).items():
            listed = data[file][group]
            errors += [f"{file}.json {group}: {id_} is missing" for id_ in items if every and id_ not in listed]
            errors += [f"{file}.json {group}: {id_} does not exist" for id_ in listed if id_ not in items]
    for id_, x in data["rarity"]["chances"].items():
        if "common_card" in x and abs(sum(x[f"{t}_card"] for t in TIERS) - 1) > 1e-6:
            errors.append(f"rarity.json {id_}: the three chances must add up to 100%")
    return errors


def tier_groups(d):
    """The groups of rarity.json: a title, and the items that each need a tier."""
    pw = d["powerups"]["powerups"]
    return {
        "material_tiers": ("Materials", d["materials"]["materials"]),
        "weapon_tiers": ("Weapons", d["weapons"]["weapons"]),
        "skill_tiers": ("Skills", {k: v for k, v in pw.items() if "group" not in v}),
        "fortress_tiers": ("Fortress upgrades", {k: v for k, v in pw.items() if "group" in v}),
        "forge_tiers": ("Forge", d["forge"]["gear"]),
        "armour_tiers": ("Armour", d["equipment"]["armour"]),
        "trait_tiers": ("Character traits", {**d["characters"]["passives"], **d["characters"]["forms"]}),
    }


def damage_groups(d):
    """The groups of damage_types.json: a title, the items they describe, and whether each of those must be listed."""
    people, fort = {k: {**v, "name": cap(k)} for k, v in d["characters"]["passives"].items()}, d["fortress"]
    skills = {k: v for k, v in d["powerups"]["powerups"].items()}
    levels = {k: {"name": n} for k, n in zip(("hay", "wood", "stone"), ("Hay", "Wood", "Stone"))}
    return {
        "weapon_types": ("Weapons", {**d["weapons"]["weapons"], "werewolf": {**d["characters"]["forms"]["werewolf"], "name": "Werewolf claws"}}, True),
        "skill_types": ("Skills and traits", {**skills, "willow": {**d["characters"]["passives"]["willow"], "name": "Firestarter (Willow's explosions)"}}, False),
        "fortress_types": ("Fortress", {**skills, **fort["towers"], "GATE": {"name": "Gate spikes"}}, False),
        "monster_types": ("Monsters", d["enemies"]["enemies"], True),
        "special_types": ("Special attacks", {"mole_stone": {"name": "Butcher Mole's stones"}, "queen_poison": {"name": "Spider Queen's poison"}, "queen_spike": {"name": "Spider Queen's spikes"}}, True),
        "character_resists": ("Characters", people, True),
        "armour_resists": ("Armour", d["equipment"]["armour"], False),
        "monster_resists": ("Monsters", d["enemies"]["enemies"], True),
        "wall_resists": ("Walls, gates and towers", levels, True),
    }


def effect_groups(d):
    """The same for effects.json."""
    attacks = damage_groups(d)
    return {"burning_sources": ("What sets monsters on fire", {**attacks["fortress_types"][1], **attacks["skill_types"][1], **attacks["weapon_types"][1]}, False),
            "effect_resists": ("What monsters withstand", d["enemies"]["enemies"], True)}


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
        if not ("heal" in g or "gives" in g or "places" in g or "bonus_cards" in g):
            g["levels"] = len(g["costs"])  # absent means it never runs out
    fort, enemies, player = d["fortress"], d["enemies"], d["player"]["rules"]
    return {
        "weapons": {**rules(d["weapons"]["rules"]["rules"]), "CLOSE_RANGE": rules(d["weapons"]["rules"]["close_range"]), "WEAPONS": {k: {**w, "max_level": d["rarity"]["stacking"]["weapon_levels"][d["rarity"]["weapon_tiers"][k]["tier"] + "_level"]} for k, w in clean(d["weapons"]["weapons"]).items()}, "TOOLS": clean(d["weapons"]["tools"]),
                    "CHARACTER_STARTERS": rules(d["characters"]["starters"]["starters"])},
        "powerups": clean(d["powerups"]["powerups"]),
        "gear": {"GEAR": gear, "ORDER": list(gear)},
        "characters": clean(d["characters"]["passives"], False),
        "forms": clean(d["characters"]["forms"]),
        "fortress": {"RULES": rules(fort["rules"]["rules"]), "LOOKOUT": rules(fort["rules"]["lookout"]), "MARBLE": rules(fort["rules"]["suspicious_marble"]), "STRUCTURES": clean(fort["structures"], False), "TOWERS": clean(fort["towers"], False), "OTHER": clean(fort["other"], False)},
        "market": {"RULES": rules(d["market"]["rules"]["rules"]), "GOODS": clean(d["market"]["goods"], False), "LEVEL_PRICES": [v["level_price"] for v in d["market"]["levels"].values()], "ORDER": list(d["market"]["goods"])},
        "materials": {**rules(d["materials"]["rules"]["rules"]), "HEAVIEST": HEAVIEST, "WEIGHTS": {k: v["weight"] for k, v in d["materials"]["materials"].items()}},
        "equipment": {"ARMOUR": {k: {"name": v["name"], "slot": v["slot"], "worn_armor": v["worn_armor"], **{a: v[a] for a in ("only", "worn_speed") if a in v}} for k, v in d["equipment"]["armour"].items()},
                      "CANDIDATES": list(d["equipment"]["candidates"])},  # not used yet; the bot checks that DST still has them
        "enemies": {"ENEMIES": {k: {"name": v["name"], **rules(v)} for k, v in enemies["enemies"].items()}, "WAVES": rules(enemies["rules"]["waves"]), "SPAWNING": rules(enemies["rules"]["spawning"]), "AMBUSH": rules(enemies["rules"]["ambush"]), "FIRES": rules(enemies["rules"]["fires"]), "BAIT": rules(enemies["rules"]["bait"]), "WALL_FIRE": rules(enemies["rules"]["wall_fire"]), "LOOT": rules(enemies["rules"]["loot"]), "BOSSES": rules(enemies["rules"]["bosses"])},
        "player": {k.upper(): {**({"name": v["name"]} if "icon" in v else {}), **rules(v)} for k, v in player.items()},
        "rarity": rarity_module(d),
        "damage_types": damage_module(d),
        "effects": {**rules(d["effects"]["rules"]["burning"]), **rules(d["effects"]["rules"]["knockback"]), "BURN_ON_HIT": blasts({k: x["burn_on_hit"] for k, x in d["effects"]["burning_sources"].items()}),
                    "MONSTERS": {k: x["withstands"] for k, x in d["effects"]["effect_resists"].items()}},
    }


def blasts(by_attack):
    """The attack of Willow's trait has a name of its own in the game."""
    return {"willow_blast" if k == "willow" else k: v for k, v in by_attack.items()}


def damage_module(d):
    t = d["damage_types"]
    resists = lambda group: {k: x["resists"] for k, x in t[group].items()}
    types = {k: x["type"].split(" and ") for g in ("weapon_types", "skill_types", "fortress_types", "monster_types", "special_types") for k, x in t[g].items()}
    return {**rules(t["rules"]["rules"]), "TYPES": {**blasts(types), "burning": ["fire"]}, "CHARACTERS": resists("character_resists"), "ARMOUR": resists("armour_resists"),
            "MONSTERS": resists("monster_resists"), "WALLS": list(resists("wall_resists").values())}  # by level


def rarity_module(d):
    r, names = d["rarity"], d["materials"]["materials"]
    odds = {k: {t: x[f"{t}_{'card' if 'common_card' in x else 'drop'}"] for t in TIERS} for k, x in r["chances"].items()}
    copies = r["stacking"]["copies"]
    dropped = {k: x["tier"] for k, x in r["material_tiers"].items() if x.get("drops")}
    tier = lambda *gs: {k: x["tier"] for g in gs for k, x in r[g].items()}
    return {"ODDS": odds, "OWNED_CHANCE": copies["owned_chance"], "MASTERY_EVERY": copies["mastery_every"],
            "TIER": {"weapon": tier("weapon_tiers"), "powerup": tier("skill_tiers", "fortress_tiers"), "gear": tier("forge_tiers"), "passive": tier("trait_tiers")},
            "DROPS": {t: sorted(k for k, v in dropped.items() if v == t) for t in TIERS},
            "OWN_TIER": {m["own_drop"]: r["material_tiers"][m["own_drop"]]["tier"] for m in d["enemies"]["enemies"].values() if "own_drop" in m},
            "DROP_NAMES": {k: names[k]["name"] for k in dropped},
            "UNIQUE_MATERIALS": sorted(k for k, v in d["rarity"]["material_tiers"].items() if v["tier"] == "unique")}


SOURCE = {"rarity": "rarity.json and materials.json", "gear": "forge.json", "weapons": "weapons.json and characters.json", "forms": "characters.json"}


def lua_files(d):
    return {f"survive_together/scripts/defs/{n}.lua":
            f"-- GENERATED from manifests/{SOURCE.get(n, n + '.json')} by Tools/build_defs.py. Do not edit this file.\nreturn {lua(m)}\n"
            for n, m in lua_modules(d).items()}


# ---------------------------------------------------------------- review pages

def show(field, value):
    kind = field["kind"]
    if kind == "cost":
        return ", ".join(f"{value[m]} {m}" for m in MATERIALS if m in value).replace("any_unique", "unique material of any kind").replace("fruit_or_mushroom", "fruits or mushrooms").replace("st_iron", "iron") or "free"
    if kind == "resists":
        return ", ".join(f"{value[t] * 100:.6g}% {t}" for t in value if value[t]) or "none"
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
    if kind in ("tier", "damage_type"):
        return text.lower()
    if kind == "resists":
        if text == "none":
            return {}
        parts = [re.fullmatch(r"(-?\d+(?:\.\d+)?)% (\w+)", p.strip()) for p in text.split(",")]
        if not all(parts):
            raise ValueError("write resistances like: 20% blade, -25% fire")
        return {m[2]: round(float(m[1]) / 100, 6) for m in parts}
    if kind == "cost":
        if text == "free":
            return {}
        parts = [re.fullmatch(r"(\d+) (\w+)", p.strip()) for p in text.split(",")]
        if not all(parts):
            raise ValueError("write a price like: 4 log, 2 rocks")
        return {"st_iron" if m[2] == "iron" else m[2]: int(m[1]) for m in parts}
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
    pads = rt.eval("require('defs/pads')").FORTRESS
    counts = {}
    for pad in pads.pads.values():
        for kind in (pad.type, pad.branch):
            counts[kind] = counts.get(kind, 0) + 1
    return body, counts, pads.start_tier


PICTURES = {}  # {id: (link or path, made for this mod?)}; filled by read_pictures
SAME_LOOK = {"swarmer": "spider", "clockwork_knight": "knight", "butcher_mole": "mole", "WALL": "wall_stone_full", "GATE": "wall_stone_gate",
             "CITADEL": "keep_stone", "TREASURY": "treasury", "sales_stall": "stall", "cosy_hearth": "smoker", "keep": "keep_stone", "STORAGE": "storage", **{t: f"tower_{t}" for t in ("ballista", "bombard", "pylon", "sawkeep")}}


def read_pictures(box):
    """Our own drawings from art/, and links to the Don't Starve Wiki for what uses DST's art (Tools/find_pictures.py)."""
    art = json.loads((box / "art/art.json").read_text(encoding="utf-8"))
    PICTURES.clear()
    PICTURES.update({k: (v, False) for k, v in json.loads((box / "art/pictures.json").read_text(encoding="utf-8")).items()})
    for name, spec in art.items():
        if "anims" in spec:  # several looks; the ones with a picture per direction have a preview of one of them
            PICTURES.update({Path(x["image"]).stem: (f"../art/{'preview/' if 'views' in x else ''}{x['image']}", True) for x in spec["anims"].values()})
        else:
            PICTURES[name] = (f"../art/{spec.get('icon') or spec['image']}", True)


def look(id_, item=None, height=48):
    """The picture of an item, or nothing if there is none."""
    key = (item or {}).get("icon") or SAME_LOOK.get(id_, id_)
    if key not in PICTURES:
        return ""
    return f'<img src="{PICTURES[key][0]}" alt="{key}" height="{height}">'


def gallery(items, width=6):
    """All pictures of a page together, to compare their style."""
    cells = [(look(k, x, 64), x["name"] + (" (ours)" if PICTURES.get(x.get("icon") or SAME_LOOK.get(k, k), ("", False))[1] else "")) for k, x in items.items()]
    cells += [("", "")] * (-len(cells) % width)
    rows = [r for i in range(0, len(cells), width) for r in ([c[0] for c in cells[i:i + width]], [c[1] for c in cells[i:i + width]])]
    return ["## Side by side", "", "Pictures marked (ours) were drawn for this mod. The others are DST's own art, shown from the [Don't Starve Wiki](https://dontstarve.wiki.gg/); art by Klei Entertainment.", "",
            "| " + " | ".join(rows[0]) + " |", "|" + ":-:|" * width] + ["| " + " | ".join(r) + " |" for r in rows[1:]] + [""]


def table(head, rows):
    return ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)] + ["| " + " | ".join(r) + " |" for r in rows] + [""]


def cap(text):
    return text[0].upper() + text[1:]


def effect(d, item, key):
    """Fills the {numbers} in an active or passive effect, so the text cannot drift from the settings."""
    p = d["player"]["rules"]
    fallen = p["fallen"]
    numbers = {**d["fortress"]["rules"]["rules"], **d["fortress"]["rules"]["lookout"]}
    numbers.update({f"{k}_pct": f"{v * 100:.6g}%" for k, v in d["fortress"]["rules"]["lookout"].items() if isinstance(v, (int, float))})
    return item[key].format(**numbers, smoked_keeps=p["survival"]["smoked_keeps"], **{k: v for k, v in item.items() if isinstance(v, (int, float))},
                            drop_off_range=p["gathering"]["drop_off_range"],
                            less_damage=f"{(1 - fallen['damage']) * 100:.0f}%", slower=f"{(1 - fallen['speed']) * 100:.0f}%", hungrier=f"{(fallen['hunger'] - 1) * 100:.0f}%")


def fortress_list(d, counts, start):
    f, pw = d["fortress"], d["powerups"]["powerups"]
    s, r = f["structures"], f["rules"]["rules"]
    parts = [(s["WALL"], s["WALL"], counts["WALL"], start), (s["GATE"], s["GATE"], counts["GATE"], start)]
    parts += [(t, s["TOWER"], counts.get(id_, 0), start) for id_, t in f["towers"].items() if id_ != "keep"]
    parts += [(s["TREASURY"], s["TREASURY"], 1, start), (s["STORAGE"], s["STORAGE"], 1, start), (s["CITADEL"], s["CITADEL"], 1, 1)]
    other = f["other"]
    cost = {"kind": "cost"}
    ids = {id(x): k for g in (s, f["towers"]) for k, x in g.items()}
    def looks(x):  # most look different at every level
        k = ids[id(x)]
        if k in ("TREASURY", "STORAGE"):
            return " ".join(look(n, height=64) for n in (("treasury", "treasury_hut", "treasury_stone", "treasury_gold") if k == "TREASURY" else ("storage", "storage_barn", "storage_stone", "storage_gold")))
        if k in ("CITADEL", "ballista"):
            return " ".join(look(n, height=64) for n in ([f"keep_{m}" for m in ("hay", "mixed", "wood", "stone", "gold")] if k == "CITADEL" else ["tower_ballista_hay", "tower_ballista_wood", "tower_ballista"]))
        return " ".join(look(f"wall_{m}_{'full' if k == 'WALL' else 'gate'}", height=64) for m in ("hay", "wood", "stone")) if k in ("WALL", "GATE") else look(k, height=64)
    def prices(x, b):
        if "plan_cost" in x:  # only ever level 3
            return ["Not possible", "Not possible", "From a stone Ballista Spire: " + show(cost, x["plan_cost"]), ""]
        named = [(f"{cap(b['level_names'][i])}: " if "level_names" in b else "") + (show(cost, c) if c else "Already built") for i, c in enumerate(b["costs"][:4])]
        return named + [""] * (4 - len(named))
    out = ["## Every element at a glance", "", "Worked out from the settings further down; change the numbers there.", ""]
    out += table(["Element", "Look", "In a new fortress", "Health at each level", "Price, level 1", "Level 2", "Level 3", "Level 4"],
                 [[cap(x["name"]), looks(x), f"{n}, " + (f"level {lvl}" if lvl else "not built yet"), " / ".join(map(str, b["hp"])), *prices(x, b)] for x, b, n, lvl in parts]
                 + [[cap(x["name"]), look(k, height=64), "Only its plan, once somebody picks the card", "Cannot be damaged", show(cost, x["build_cost"]), "", "", ""] for k, x in other.items()])
    out += table(["Element", "Active effect", "Passive effect"], [[cap(x["name"]), effect(d, x, "active"), effect(d, x, "passive")] for x in [p[0] for p in parts] + list(other.values())])
    k, arrows, rows = s["CITADEL"], f["towers"]["keep"], []
    for i, c in enumerate(k["costs"]):
        dmg, cd = arrows["base_damage"] * (1 + r["tower_damage_per_level"] * i), arrows["base_cd"] / (1 + r["tower_speed_per_level"] * i)
        rows.append([str(i + 1), look("keep_" + ("hay", "mixed", "wood", "stone", "gold")[i], height=64), k["level_names"][i], str(k["hp"][i]), show(cost, c) if c else "Already built", f"{dmg:.0f} every {cd:.2f}s ({dmg / cd:.0f} per second)"])
    out += ["### The Keep, level by level", ""] + table(["Level", "Look", "Name", "Health", "Price", "Its arrows"], rows)
    rows = []
    for t in f["towers"].values():
        if t is arrows:
            continue
        cells = [t["name"]]
        for i in range(3):
            dmg, cd = t["base_damage"] * (1 + r["tower_damage_per_level"] * i), t["base_cd"] / (1 + r["tower_speed_per_level"] * i)
            cells.append(f"{dmg:.0f} every {cd:.2f}s ({dmg / cd:.0f} per second)")
        rows.append(cells)
    out += ["### Tower damage", ""] + table(["Tower", "Level 1", "Level 2", "Level 3"], rows)
    plans = {id_: pw[f"{id_}_plans"]["name"] for id_ in f["towers"] if f"{id_}_plans" in pw}
    out += ["### Upgrading the towers", "", "All four towers start as a hay Ballista Spire, which becomes wooden and then stone. Stand at a tower by day and press U. Only a stone one (level 3) can be rebuilt as another type, which then is level 3 too, and back. The plans for the other types come from level-up cards and gift boxes, and count for the whole team and every tower; the materials are paid for each tower.", ""]
    out += table(["What", "Needs the card", "Materials for one tower"],
                 [[f["towers"]["ballista"]["level_names"][i + 1], "None", show(cost, c)] for i, c in enumerate(s["TOWER"]["costs"][1:])]
                 + [[t["name"], plans.get(id_, "None"), show(cost, t["plan_cost"])] for id_, t in f["towers"].items() if "plan_cost" in t])
    kinds = [k for k in s if "rebuild_gold" in s[k]]
    many = {"WALL": counts["WALL"], "GATE": counts["GATE"], "TOWER": sum(counts.get(t, 0) for t in f["towers"]), "TREASURY": 1, "STORAGE": 1}
    gold = lambda k, lvl: s[k]["rebuild_gold"][min(lvl, len(s[k]["rebuild_gold"])) - 1]
    out += ["### Rebuilding for gold", "", f"Gold for one destroyed element. From the dawn after night {r['free_dawns'] + 1} on; before that, dawn is free. By hand, the materials of the last upgrade do as well.", ""]
    out += table(["Element", "In the fortress", "Level 1", "Level 2", "Level 3", "Level 4"], [[cap(s[k]["name"]), str(many[k]), *(str(x) if x else "Free at dawn" for x in s[k]["rebuild_gold"]), *[""] * (4 - len(s[k]["rebuild_gold"]))] for k in kinds]
                 + [["**All of them together**", str(sum(many.values())), *(f"**{sum(many[k] * gold(k, lvl) for k in kinds)}**" if lvl < 4 else "" for lvl in range(1, 5))]])
    return out + ["### Rules for every element", "",
                  "- Nothing can be built or upgraded at night. Only what is destroyed can be rebuilt then.",
                  "- **A destroyed wall, gate or tower** can be rebuilt at any time, day or night: stand at it and press U. It costs the materials of its last upgrade or, if you do not have them, gold (see below). It comes back at the level it had, with full health.",
                  f"- **At dawn, destroyed elements come back for free up to night {r['free_dawns']},** at the level they had. After that, dawn pays for each of them with the team's gold: first the Keep, then the storage box, gates, walls and towers, as long as the gold lasts. What is left stays in ruins until somebody rebuilds it, or a later dawn can pay. The treasure box always comes back for free, because its gold is already lost. From then on, the storage box can be rebuilt by hand too.",
                  f"- Damaged walls, gates and towers get back {r['dawn_repair'] * 100:.6g}% of their lost health at dawn. This is free for now; later it will cost half of what building them from scratch costs.",
                  f"- The Keep's health is restored at dawn for gold: {r['restore_gold']} gold for all of it after the first night, and {r['restore_gold_per_wave']} more every night. Less damage costs less. If the gold runs out, only part of it is restored, and a fallen Keep comes back with at least {r['restore_least'] * 100:.6g}% of its health for free, but only once in a game. When it falls again after that, the game is over.",
                  "- Level-up cards bring [fortress upgrades](powerups.md) for the whole team, such as more health, walls that kick and towers that slow.",
                  f"- For example, each Illegal Gate Spikes adds {pw['illegal_gate_spikes']['gate_thorns_per_stack']} damage to enemies that bite a gate or wall, "
                  f"at any level, and each Unionized Wrench makes towers fire {pw['unionized_wrench']['turret_rof_per_stack'] * 100:.0f}% faster.", "", "# Settings", ""]


def material_list(d):
    m, size = d["materials"], d["player"]["rules"]["gathering"]["backpack_size"]
    wolf = d["characters"]["passives"]["wolfgang"]
    top = m["rules"]["rules"]["max_slowdown"]
    priced = [(cap(x["name"]), c) for g in (d["fortress"]["structures"], d["forge"]["gear"]) for x in g.values() for c in x["costs"]]
    priced += [(f"rebuilding a tower as {x['name']}", x["plan_cost"]) for x in d["fortress"]["towers"].values() if "plan_cost" in x]
    priced += [(f"unlocking {x['name']}", x["unlock"]) for x in d["powerups"]["powerups"].values() if "unlock" in x]
    rows = []
    for id_, x in sorted(m["materials"].items(), key=lambda kv: -kv[1]["weight"]):
        uses = list(dict.fromkeys(n for n, c in priced if id_ in c))
        rows.append([f"{x['name']} `materials.{id_}.weight`", look(id_), str(x["weight"]), f"{x['weight'] / HEAVIEST * top * 100:.0f}%", "", ", ".join(uses) or "Nothing yet"])
    return ["## How weight works", "",
            f"Slowdown = {top * 100:.6g}% x (weight of everything carried / {size * HEAVIEST}). {size * HEAVIEST} is {size} items at weight {HEAVIEST}. How many items fit depends on the character: " + ", ".join(f"{cap(who)} {x['backpack_items']}" for who, x in d['characters']['passives'].items()) + ".", "",
            f"It grows with every item, so {size // 2} rocks slow you by {top * 50:.6g}%. Emptying the backpack at the storage box ends it. "
            "Food, weapons, tools and the team's gold weigh nothing.", "",
            f"**Wolfgang** carries {wolf['backpack_items']} items. The weight makes him up to {wolf['damage_at_full'] * 100:.6g}% stronger and only up to {wolf['slow_at_full'] * 100:.6g}% slower, both reached with {wolf['backpack_items']} rocks. He drops it all when he becomes a werewolf.", "",
            "## Materials", ""] + table(["Material", "Look", "Weight", f"Slowdown with {size} of them", "Change to", "Used for"], rows)


def equipment_lists(d):
    e = d["equipment"]
    wearers = {piece: cap(who) for who, p in d["characters"]["passives"].items() for piece in p.get("outfit", [])}
    sold = {g["gives"] for g in d["forge"]["gear"].values() if "gives" in g}
    speeds = [[f"{x['name']} `armour.{id_}.worn_speed`", show({"kind": "mult"}, x["worn_speed"]), ""] for id_, x in e["armour"].items() if "worn_speed" in x]
    armour = [[f"{x['name']} `armour.{id_}.worn_armor`", look(id_), cap(x["slot"]), x["dst_protection"], str(x["worn_armor"]), f"{100 - 10000 / (100 + x['worn_armor']):.0f}%", "",
               ". ".join(t for t in (f"Only {cap(x['only'])} can wear it" if "only" in x else "", x["dst_effect"]) if t), f"{wearers[id_]} starts with it" if id_ in wearers else "Sold in the Forge" if id_ in sold else ""] for id_, x in e["armour"].items()]
    return {
        "armour": ["## Armour", "", "DST's protection would make players nearly immortal here, so each piece has its own armour value for this mod. "
                   "Only the pieces with a note under \"In this mod\" can be had so far; those never wear out. Planar defence does nothing against this mod's enemies.", ""]
                  + table(["Piece", "Look", "Worn on", "Protection in DST", "Armour here", "Less damage taken", "Change to", "Other effects in DST", "In this mod"], armour)
                  + ["Pieces that change how fast you walk in this mod:", ""] + table(["Piece", "Walking speed", "Change to"], speeds),
        "candidates": ["## Weapons and traps that could be added", "", "They exist in the game, with art we can use. Each needs numbers in `weapons.json` before it can attack by itself.", ""]
                      + table(["Item", "Look", "Name in the game's code", "Damage in DST", "In this mod"], [[x["name"], look(id_), f"`{id_}`", x["dst_damage"], x["used_as"]] for id_, x in e["candidates"].items()]),
        "missing": ["## On the wiki, but not in DST", "", "The installed game has no item with these names, so there is no art to use: "
                    + ", ".join(x["name"] for x in e["missing"].values()) + ".", ""],
    }


def jump(page, name):
    """A link to an item's own section on another review page, spelled the way GitHub and VS Code name headings."""
    return f"[{cap(name)}]({page}.md#{re.sub(r'[^a-z0-9 _-]', '', name.lower()).replace(' ', '-')})"


HUNGER_PER_DAY = 75  # DST's own (tuning.lua), the same for these five


def stats(d, who):
    """Health, hunger and backpack of a character, as they start."""
    trait, size, slow = d["characters"]["passives"][who], d["player"]["rules"]["gathering"]["backpack_size"], d["materials"]["rules"]["rules"]["max_slowdown"]
    pct = lambda v: f"{v * 100:.3g}%"
    health, hunger, items = trait["base_health"], trait["dst_hunger"], trait["backpack_items"]
    grown = f", {health + trait['max_health_per_level'] * trait['levels']} after {trait['levels']} nights" if "max_health_per_level" in trait else ""
    own = "slow_at_full" in trait
    return [f"{health}{grown}", str(hunger), f"{hunger / HUNGER_PER_DAY:.1f} days".replace(".0 ", " "), f"{items} items",
            f"{pct(trait['slow_at_full'] if own else slow * min(1, items / size))} slower" + (f", and +{pct(trait['damage_at_full'])} damage" if own else "")]


def character_lists(d, body):
    """Opens the characters page: everything that belongs to each character, and what else fits their starting weapon."""
    c, r, weapons, skills, gear = d["characters"], d["rarity"], d["weapons"]["weapons"], d["powerups"]["powerups"], d["forge"]["gear"]
    tier = lambda group, id_: r["tiers"][r[group][id_]["tier"]]["name"]
    def skill(id_, x):
        unique = r["skill_tiers"][id_]["tier"] == "unique"
        count = "once" if unique else f"up to {x['max_copies']} copies" if "max_copies" in x else "any number of copies"
        first = ([f"after {skills[x['after']]['name']}"] if "after" in x else []) + ([f"gather {show({'kind': 'cost'}, x['unlock'])} first"] if "unlock" in x else [])
        return [look(id_, x), jump("powerups", x["name"]), tier("skill_tiers", id_), body("powerup", id_), "Level-up card, " + ", ".join([count, *first])]
    def item(id_, x):
        return [look(id_, x), jump("forge", x["name"]), tier("forge_tiers", id_), body("gear", id_), "Forge: " + ", then ".join(show({"kind": "cost"}, cost) for cost in x["costs"])]
    out = ["## Everything by character", "", "The names lead to the numbers. \"What it does\" is the text on the card, for the first copy or level. Each character can also get everything that isn't tied to somebody: see [Powerups](powerups.md), [Weapons](weapons.md) and [Forge](forge.md).", ""]
    fallen = d["player"]["rules"]["fallen"]["hunger"]
    out += table(["", "Character", "Health", "Hunger", "A full stomach lasts", "Backpack", "Full of rocks"], [[look("head_" + who), cap(who), *stats(d, who)] for who in c["passives"]])
    out += [f"Hunger is DST's own; health and backpack can be changed further down. A rock weighs the same for everybody but Wolfgang, so a smaller backpack also slows you down less. Everybody uses up {HUNGER_PER_DAY} hunger a day, {fallen:.6g} times as much while the Fortress is destroyed. Lighter materials slow you down less: see [Materials](materials.md).", ""]
    for who, trait in c["passives"].items():
        health, hunger, _, items, _ = stats(d, who)
        start = c["starters"]["starters"][who]
        school = weapons[start]["school"]
        own = [[look(who, trait), f"[{trait['name']}](#{jump('', trait['name']).split('#')[1]}", tier("trait_tiers", who), body("passive", who), "Trait, from the start"]]
        own += [[look(k, x), f"[{x['name']}](#{jump('', x['name']).split('#')[1]}", tier("trait_tiers", k), body("passive", k), "Trait, from the start"] for k, x in c["forms"].items() if x["who"] == who]
        own += [[look(k, x), jump("weapons", x["name"]), tier("weapon_tiers", k), body("weapon", k), "Starting weapon" if k == start else "Level-up card"] for k, x in weapons.items() if x.get("only") == who]
        for piece in trait.get("outfit", []):
            x = d["equipment"]["armour"][piece]
            own.append([look(piece), f"[{cap(x['name'])}](equipment.md)", tier("armour_tiers", piece), f"{100 - 10000 / (100 + x['worn_armor']):.0f}% less damage taken, worn alone.", "Worn from the start"])
        own += [skill(k, x) for k, x in skills.items() if x.get("only") == who] + [item(k, x) for k, x in gear.items() if x.get("only") == who]
        fits = [skill(k, x) for k, x in skills.items() if x.get("needs") == school and "only" not in x]
        fits += [item(k, x) for k, x in gear.items() if "jam_less_per_level" in x and school == "Gun"]
        head = ["Look", "Name", "Tier", "What it does", "How you get it"]
        out += [f"### {cap(who)}", "", look("head_" + who, height=64), "", f"Health {health}. Hunger {hunger}. Backpack {items}.", "", f"On the selection screen: **{trait['lobby_title']}**. " + " ".join(line.rstrip(".!") + "." for line in trait["lobby_text"]), "", f"**Only {cap(who)}:**", ""] + table(head, own)
        out += [f"**For anyone, but they need the same kind of weapon as the {weapons[start]['name']} ({school}):**", ""] + table(head, fits)
    return {"characters": out + ["The sections below hold the numbers of the traits and the transformation.", ""]}


def close_range(d):
    """Opens the weapons page: how far away each gun gets its damage back."""
    z, guns = d["weapons"]["rules"]["close_range"], {k: w for k, w in d["weapons"]["weapons"].items() if w["school"] == "Gun"}
    ends = [z[f"zone_{i}_to"] for i in (1, 2, 3)]
    blades = [w["range"] for w in d["weapons"]["weapons"].values() if w["school"] == "Sword"]
    pct = lambda v: f"{v * 100:.6g}%"
    cut = [f"{pct(1 - z[f'zone_{i}_less'])} of the damage" for i in (1, 2, 3)]
    return {"guns": ["## Guns at close range", "", f"Guns are weak up close. The distance is from the shooter to each enemy that is hit, in units; one ground tile is 4 units, and sword-type weapons reach {min(blades):.6g} to {max(blades):.6g}.", ""]
            + table(["", "Gun", *cut, f"{pct(1 - z['zone_3_less'])}, rising evenly to 100%"],
                    [["**Share of its range**", "", f"up to {pct(ends[0])}", f"{pct(ends[0])} to {pct(ends[1])}", f"{pct(ends[1])} to {pct(ends[2])}", f"{pct(ends[2])} to 100%"]]
                    + [[look(k, w), w["name"], f"up to {w['range'] * ends[0]:.1f}", f"{w['range'] * ends[0]:.1f} to {w['range'] * ends[1]:.1f}", f"{w['range'] * ends[1]:.1f} to {w['range'] * ends[2]:.1f}", f"{w['range'] * ends[2]:.1f} to {w['range']:.6g}"] for k, w in guns.items()])
            + ["On top of the Keep guns reach further, but the distances above stay the same. To change them, see [the settings](#guns-at-close-range-1).", ""]}


def tier_lists(d, body):
    """The summary of the rarity page, and one table per kind of item, sorted by tier."""
    r, kinds = d["rarity"], tier_groups(d)
    cards, gift, mole, drops, mole_drop = (r["chances"][k] for k in ("level_up_cards", "gift_cards", "mole_cards", "monster_drops", "mole_drop"))
    copies, levels = r["stacking"]["copies"], {t: r["stacking"]["weapon_levels"][f"{t}_level"] for t in TIERS}
    every = copies["mastery_every"]
    pct = lambda v: show({"kind": "percent"}, v)
    name = lambda group, id_, x: cap(kinds[group][1][id_]["name"])

    out = ["## The tiers", ""] + table(["Tier", "Colour", "What it is", "Stacks?"], [[x["name"], x["colour"], x["role"], x["stacks"]] for x in r["tiers"].values()])
    out += ["## Chances at a glance", ""] + table(["Where", *(r["tiers"][t]["name"] for t in TIERS)], [
        ["Level-up card", *(pct(cards[f"{t}_card"]) for t in TIERS)],  # epic has no column: nothing epic can be drawn
        ["Gift box card", *(pct(gift[f"{t}_card"]) for t in TIERS)],
        ["Butcher Mole, when it gives cards", *(pct(mole[f"{t}_card"]) for t in TIERS)],
        ["Any other monster, per kill", *(pct(drops[f"{t}_drop"]) for t in TIERS)],
        ["Butcher Mole, when it drops a material", *(pct(mole_drop[f"{t}_drop"]) for t in TIERS)]])
    out += ["Nothing epic can be drawn or dropped yet.", ""]
    out += ["## Everything at a glance", ""] + table(["", *(r["tiers"][t]["name"] for t in (*TIERS, EPIC))], [
        [title, *(", ".join(name(g, k, x) for k, x in r[g].items() if x["tier"] == t) or ("None yet" if t != EPIC and g != "trait_tiers" else "") for t in (*TIERS, EPIC))] for g, (title, _) in kinds.items()])
    out += ["## How a skill or fortress card is chosen", "",
            "1. The card rolls its tier with the chances above.",
            f"2. If you already have something of that tier, there is a {pct(copies['owned_chance'])} chance to be offered another copy of it. For fortress upgrades the whole team's copies count. This step is skipped for unique ones.",
            "3. Otherwise, any skill of that tier can come up. Left out are locked ones, unique ones you already have, and skills whose copies only raise a chance that is already 100%.",
            "4. If nothing of that tier is left, the next lower tier is used.", "",
            "The first card stays a weapon, the second a skill and the third a fortress upgrade. The weapon card mostly offers the next level of a weapon you have; the tier matters when it offers a new one.", "",
            "**Turning a card down for good:** right-click a weapon, skill or fortress upgrade. You take nothing this time, and it is never offered to you again in this world; your teammates still get it. If you already have it, you keep what you have. Healing, gem and material cards can't be turned down. If you turn down so many that nothing is left, you get a stack of materials instead.", ""]
    out += ["## How copies add up", ""]
    if every:
        ns = sorted({1, 2, every, every + 1, 2 * every, 3 * every, 4 * every})
        out += [f"Every copy number {every}, {2 * every}, {3 * every} and so on of a common or rare skill counts double, except for skills with a limited number of copies.", ""]
        out += table(["Copies you have", *map(str, ns)], [["They work like", *(str(n + n // every) for n in ns)]])
    out += ["A unique skill can be had once, so its numbers are higher from the start. A unique fortress upgrade can be had once by the whole team.", ""]

    lists = {"rarity": out, "tiers": []}
    pw, w = d["powerups"]["powerups"], d["weapons"]
    def dps(x, level):
        return x["base_damage"] * (1 + w["rules"]["rules"]["LEVEL_DAMAGE_BONUS"] * (level - 1)) / max(x["min_cd"], x["base_cd"] / (1 + x.get("speed_per_level", 0) * (level - 1)))
    wearers = {piece for p in d["characters"]["passives"].values() for piece in p.get("outfit", [])}
    sold = {g["gives"] for g in d["forge"]["gear"].values() if "gives" in g}
    now = min(levels.values())
    more = {  # extra columns for each kind of item
        "material_tiers": (["Weight", "Dropped by monsters"], lambda k, x, i: [str(i["weight"]), "; ".join((["All monsters"] if x.get("drops") else []) + [f"{m['name']} {pct(m['own_drop_chance'])}" for m in d["enemies"]["enemies"].values() if m.get("own_drop") == k])]),
        "weapon_tiers": (["Highest level", "Damage per second at level 1", f"At level {now}", "At the highest level"],
                         lambda k, x, i: [str(levels[x["tier"]])] + [f"{dps(i, n):.0f}" for n in (1, now, levels[x["tier"]])]),
        "skill_tiers": (["What one copy does"], lambda k, x, i: [body("powerup", k)]),
        "fortress_tiers": (["What one copy does"], lambda k, x, i: [body("powerup", k)]),
        "forge_tiers": (["Price"], lambda k, x, i: [" then ".join(show({"kind": "cost"}, c) for c in i["costs"])]),
        "trait_tiers": (["Who has it", "What it does"], lambda k, x, i: [cap(i.get("who", k)), body("passive", k)]),
        "armour_tiers": (["Less damage taken", "In the mod"], lambda k, x, i: [f"{100 - 10000 / (100 + i['worn_armor']):.0f}%", "Worn from the start" if k in wearers else "Sold in the Forge" if k in sold else "Not yet"]),
    }
    about = {"material_tiers": "Monsters only drop materials that have a use, or will get one with the new towers. \"All monsters\" have the chances in the table above, shared by everything of that tier. Some kinds also leave something of their own: the percentage is an extra chance with each of them, so clockworks are the best source of iron. The others can still be found in the world.",
             "weapon_tiers": "Weapons stack by levelling up. Damage per second is for one enemy, without bonuses.",
             "skill_tiers": "The numbers are on the [powerups page](powerups.md).", "fortress_tiers": "They work for the whole team.",
             "forge_tiers": "No luck here: the tier decides the price. A rare item also costs a rare material, a unique one a unique material.",
             "trait_tiers": "Every character starts with their own, and nobody else can get it. The numbers are on the [characters page](characters.md).",
             "armour_tiers": "Pieces marked \"Not yet\" cannot be had so far; their tier is for later."}
    for group, (title, items) in kinds.items():
        heads, cells = more[group]
        count = ", ".join(f"{sum(x['tier'] == t for x in r[group].values())} {t}" for t in (*TIERS, EPIC) if any(x["tier"] == t for x in r[group].values()))
        rows = [[f"{name(group, id_, x)} `{group}.{id_}.tier`", look(id_, items.get(id_)), x["tier"].capitalize(), "", *cells(id_, x, items.get(id_)),
                 x.get("note", "")]
                for id_, x in sorted(r[group].items(), key=lambda kv: (*TIERS, EPIC).index(kv[1]["tier"]))]
        lists[group] = [f"## {title}", "", f"{count}. {about[group]}", ""] + table(["Item", "Look", "Tier", "Change to", *heads, "Note"], rows)
    lists["epic_ideas"] = ["## Proposal: epic cards", "", "**Not in the game.** Ideas to choose from. Each one changes a core rule and has a price. The first card for each character has numbers, measurements and drawings in [its own proposal](../../../../Design/14-first-epic-cards.md).", ""]
    lists["epic_ideas"] += table(["Card", "For", "What changes", "The price"], [[f"**{x['name']}**", cap(x.get("only", "anyone")), x["about"], x["note"]] for x in r["epic_ideas"].values()])
    lists["epic_ideas"] += ["Proposed rules:", "", "- **Chance:** 0.5% of skill cards at a level-up, and 2% from the Butcher Mole. That is about 1 in 7 players over 30 level-ups. Never from gift boxes.",
                            "- **One per player** in a run. A character's own epic card **replaces the trait they start with, for good**. The other weapons they collected still work, except for a werewolf.",
                            "- Like every card, it can be turned down with a right click.", ""]
    return lists


def damage_lists(d):
    """The summary of the damage types page, and one table per kind of attack or target."""
    t, kinds, limits = d["damage_types"], damage_groups(d), d["damage_types"]["rules"]["rules"]
    name = lambda group, id_: cap(kinds[group][1][id_]["name"])
    attacks, targets = [[g for g in kinds if g.endswith(end)] for end in ("_types", "_resists")]
    sign = lambda v: f"{v * 100:+.6g}%" if v else ""
    out = ["## The six types", ""] + table(["Type", "What it is", *("Fortress" if g == "fortress_types" else kinds[g][0] for g in attacks)], [
        [x["name"], x["about"], *(", ".join(name(g, k) for k, a in t[g].items() if id_ in a["type"].split(" and ")) or "None yet" for g in attacks)] for id_, x in t["damage_kinds"].items()])
    out += ["Skills that add shots, jumps or swings to a weapon have the type of that weapon. This is separate from the weapon's school (Sword, Bow, Gun, Magic), which still decides which skills work with it.", ""]
    out += ["## Who resists what", "", "Plus means less damage taken, minus means more. Empty means normal damage.", ""]
    out += table(["", *(x["name"] for x in t["damage_kinds"].values())], [[f"**{kinds[g][0]}**", *[""] * len(TYPES)] if k is None else [name(g, k), *(sign(x["resists"].get(y, 0)) for y in TYPES)]
                 for g in targets for k, x in [(None, None), *t[g].items()]])
    out += ["## How it is worked out", "",
            f"1. Armour works as today and lowers every type of damage: damage x 100 / (100 + armour).",
            f"2. All resistances of the target to this type are added up, and kept between {limits['most_resistance'] * 100:.6g}% and -{limits['most_weakness'] * 100:.6g}%.",
            "3. The damage is multiplied by (1 - that sum).",
            "4. An attack with two types deals half of its damage with each.",
            f"5. While it rains, all fire damage is multiplied by {limits['rain_fire']:.3g}. Walls burn slower at the same rate, and lose less when a neighbour burns down.", ""]
    both = t["character_resists"]["willow"]["resists"].get("fire", 0) + t["armour_resists"]["armorwood"]["resists"].get("fire", 0)
    out += [f"Example: Willow in a Log Suit resists {both * 100:.6g}% of fire, because the wood burns.", ""]
    monsters, rule = d["enemies"]["enemies"], d["enemies"]["rules"]["waves"]
    def worth(kind, wave):  # how much faster or slower a horde of this wave dies, weighted by health
        share = 0 if wave < 3 else min(rule["new_share_max"], rule["new_share"] + rule["new_share_per_wave"] * (wave - 3))
        new = {k: m["mix"] for k, m in monsters.items() if "mix" in m and m["appears_wave"] <= wave}
        mix = {"swarmer": 1 - share, **{k: share * n / sum(new.values()) for k, n in new.items()}}
        health = {k: s * monsters[k]["health"] for k, s in mix.items()}
        return sum(health.values()) / sum(h / (1 - t["monster_resists"][k]["resists"].get(kind, 0)) for k, h in health.items()) - 1
    out += ["## What that means for a whole wave", "",
            "**Nothing extra is added per wave.** This table only adds up the monsters' own resistances from above, weighted by how many of each come. They stay the same in every wave; the totals change because other monsters join.", "",
            f"Example: every spider always takes {-t['monster_resists']['swarmer']['resists'].get('fire', 0) * 100:.6g}% more from fire. Wave 1 is only spiders, so the whole wave takes {-t['monster_resists']['swarmer']['resists'].get('fire', 0) * 100:.6g}% more. Later the Clockwork Knight joins, which takes {t['monster_resists']['clockwork_knight']['resists'].get('fire', 0) * 100:.6g}% less from fire, so the total gets smaller.", "",
            "It compares with monsters without resistances, if only one type of damage is used. Each monster counts by its health, and wasted damage is ignored.", ""]
    out += table(["", *(x["name"] for x in t["damage_kinds"].values())], [[f"Wave {w}", *(f"{worth(y, w) * 100:+.0f}%" for y in TYPES)] for w in (1, 3, 7, 11, 15, 18)]
                 + [[monsters[k]["name"], *(f"{-t['monster_resists'][k]['resists'].get(y, 0) * 100:+.0f}%" for y in TYPES)] for k in ("clockwork_knight", "butcher_mole")])
    lists = {"damage types": out, "damage_kinds": []}
    for g, (title, items, _) in kinds.items():
        setting = "type" if g in attacks else "resists"
        kind = {"kind": "damage_type" if g in attacks else "resists"}
        rows = [[f"{name(g, k)} `{g}.{k}.{setting}`", look(k, items[k]), cap(show(kind, x[setting])), "", x.get("note", "")] for k, x in t[g].items()]
        lists[g] = [f"## {title}: {'the type of their attacks' if g in attacks else 'what they resist'}", ""]
        lists[g] += table(["Item", "Look", "Type" if g in attacks else "Resists", "Change to", "Note"], rows)
    return lists


PUSH_TIME = 0.14  # seconds of a knockback, as in components/horde_unit.lua


def effect_lists(d):
    """The same for the effects page."""
    x, kinds = d["effects"], effect_groups(d)
    burn, monsters = x["rules"]["burning"], d["enemies"]["enemies"]
    out = ["## The effects", ""] + table(["Effect", "What it does", "State"], [[k["name"], k["about"], k["role"]] for k in x["effect_kinds"].values()])
    weapons = {**{k: w for k, w in d["weapons"]["weapons"].items()}, "werewolf": kinds["burning_sources"][1]["werewolf"]}
    some = ("swarmer", "hound", "clockwork_knight", "butcher_mole")
    out += ["## How far each weapon pushes", "", "In units; a wall piece is 1 unit wide. The Butcher Mole only moves while it is out of its hole.", ""]
    out += table(["Weapon", "Look", "Strength", *(monsters[k]["name"] for k in some)], [
        [w["name"], look(k, w), f"{w['knockback']:.6g}", *(f"{min(w['knockback'], x['rules']['knockback']['most_push']) * PUSH_TIME * (1 - x['effect_resists'][m]['withstands'].get('knockback', 0)):.1f}" for m in some)]
        for k, w in sorted(weapons.items(), key=lambda kv: -kv[1]["knockback"])])
    out += ["## Burning and the Ember Fire Staff", "",
            f"The staff fails on {d['weapons']['weapons']['ember_staff']['burn_chance'] * 100:.6g}% of attacks, and the user catches fire: "
            f"{burn['burning_player_damage']} per second for {burn['burning_seconds']} seconds, {burn['burning_player_damage'] * burn['burning_seconds']} in all. Teammates who touch a wall of fire, and everyone who walks over a [Campfire](forge.md), catch fire the same way.", ""]
    lists = {"effects": out, "effect_kinds": []}
    def row(g, k, setting, kind, *more):
        item = x[g][k]
        return [f"{cap(kinds[g][1][k]['name'])} `{g}.{k}.{setting}`", look(k, kinds[g][1][k]), cap(show({"kind": kind}, item[setting])), "", *more, item.get("note", "")]
    lists["burning_sources"] = [f"## {kinds['burning_sources'][0]}", ""] + table(["Item", "Look", "Chance per hit", "Change to", "Extra damage on average", "Note"],
        [row("burning_sources", k, "burn_on_hit", "percent", f"up to +{s['burn_on_hit'] * burn['burning_enemy_share'] * burn['burning_seconds'] * 100:.6g}%") for k, s in x["burning_sources"].items()])
    lists["effect_resists"] = [f"## {kinds['effect_resists'][0]}", "", "Burning lasts shorter and pushes are weaker by this much; 100% is immune, below 0 is worse. Players are not pushed by anything today.", ""]
    lists["effect_resists"] += table(["Item", "Look", "Withstands", "Change to", "Note"], [row("effect_resists", k, "withstands", "resists") for k in x["effect_resists"]])
    return lists


NIGHTFALL = 0.875  # night starts after this part of an autumn day


def wave_table(d):
    monsters, w = {k: m for k, m in d["enemies"]["enemies"].items() if m.get("role") != "ambusher" and "wave_boss" not in m}, d["enemies"]["rules"]["waves"]
    bosses = {m["appears_wave"]: m for m in d["enemies"]["enemies"].values() if "wave_boss" in m}
    spawning, aggro, rows, wave = d["enemies"]["rules"]["spawning"], d["enemies"]["rules"]["fires"], [], 0
    while True:
        wave += 1
        days = wave - 1 + NIGHTFALL
        strength = min(w["max_strength"], 1 + w["growth_per_wave"] * days)
        here = [m for m in monsters.values() if m.get("appears_wave", 1) <= wave]
        first = min((m["appears_wave"] for m in monsters.values() if "appears_wave" in m), default=1e9)
        share = min(w["new_share_max"], w["new_share"] + w["new_share_per_wave"] * (wave - first)) if wave >= first else 0
        group = spawning["night_group"] + spawning["night_group_per_wave"] * days
        fires = min(aggro["fire_aggro_max"], aggro["fire_aggro_per_wave"] * max(0, wave - aggro["fire_aggro_from_wave"] + 1))
        rows.append([str(wave), f"{group:.0f}", f"x{group / spawning['night_group']:.2f}", f"x{strength:.2f}", f"{share * 100:.0f}%" if share else "None", f"{min(1, fires * aggro['torch_aggro_mult']) * 100:.6g}%, {fires * 100:.6g}%" if fires else "None",
                     "; ".join(f"{m['name']} {m['health'] * strength:.0f} health, {m['attack_damage'] * strength:.0f} damage" for m in here)
                     + (f"; **boss: {bosses[wave]['name']}**, {bosses[wave]['health']:,} health" if wave in bosses else "")])
        if (share >= w["new_share_max"] or w["new_share_per_wave"] <= 0) and wave >= 21 or wave >= 60:
            break
    return ["## Night by night", "", "At nightfall, worked out from the settings further down. Numbers and strength are multiples of the first morning and are also shown at the top of the screen. After the last row the share of new monsters stays the same, the numbers keep growing, and the strength grows to its maximum.", ""] \
        + table(["Wave", f"Monsters every {spawning['interval']}s", "Numbers", "Strength of each", "New monsters", "Go for Torch Stands, Campfires", "Who comes, and how strong"], rows)


def mole_growth(d):
    """What growth_per_kill does to the Butcher Mole. The same sums are in scripts/ambush.lua."""
    m, r = d["enemies"]["enemies"]["butcher_mole"], d["enemies"]["rules"]["ambush"]
    step, rows = 1 + r["growth_per_kill"], []
    def cd(faster): return f"{max(r['min_attack_cd'], m['attack_cd'] / faster):.2f}s"
    for kills in (0, 1, 2, 5, 10, 20, 30, 50, 100):
        g = step ** kills
        rows.append([str(kills), f"x{g:.3f}", f"{m['health'] * g:,.0f}", f"{m['attack_damage'] * g:.0f}", f"{r['burst_damage'] * g:.0f}", f"{m['xp'] * g:.0f}", cd(g), cd(g * r["rage_speed"])])
    return ["**Every one you kill makes the next one stronger**", "",
            f"After each Butcher Mole the team kills, the next one has x{step:.6g} the health, damage and XP. One that leaves alive comes back just as strong. The time between its bites is divided by {step:.6g} with each kill, but never gets shorter than {r['min_attack_cd']:.6g} seconds. There is no limit to the rest. "
            "Health and damage are also multiplied by the strength of the current wave, which is not in this table.", ""] \
        + table(["Killed so far", "Stronger", "Health", "Bite damage", "Burst damage", "XP", "Time between bites", "Enraged"], rows)


def stall_levels(d):
    m = d["market"]
    prices = [d["fortress"]["other"]["sales_stall"]["build_cost"]["gold"]] + [v["level_price"] for v in m["levels"].values()]
    goods = lambda n: [(k, g) for k, g in m["goods"].items() if g["stall_level"] == n]
    return ["## What each level sells", "", "Every level also sells everything from the levels before it. The number in brackets is the price on the first day, in gold.", ""] \
        + table(["Level", "Costs", "New at this level", "Costs so far"],
                [[f"**{n}**", f"{price} gold" + (", once somebody has the card" if n == 1 else ""),
                  "<br>".join(f"{look(k, height=28)} {g['pieces']} {g['name'].lower()} ({g['price']})" for k, g in goods(n)), f"{sum(prices[:n])} gold"]
                 for n, price in enumerate(prices, 1)])


def wave_plan(box, d):
    plan, e, alive = d["wave_plan"], d["enemies"], mod_option(box, "horde_cap")
    w, sp, day = e["rules"]["waves"], e["rules"]["spawning"], sum(DAY.values())
    now = [(m["appears_wave"], m["name"], ", in the game") for m in e["enemies"].values() if "mix" in m]
    built = {k: m for k, m in e["enemies"].items() if "wave_boss" in m}
    bosses = {**built, **plan["bosses"]}
    now += [(1, e["enemies"]["swarmer"]["name"], ", in the game"), (e["rules"]["ambush"]["ambush_from_wave"], e["enemies"]["butcher_mole"]["name"], ", in the game")]
    new = sorted(now + [(m["appears_wave"], m["name"], "") for m in plan["new_monsters"].values()])
    rows = []
    for first in range(1, w["goal_waves"] + 1, 10):
        last = min(first + 9, w["goal_waves"])
        group = sp["night_group"] + sp["night_group_per_wave"] * (last - 1 + NIGHTFALL)
        rows.append([f"{first} to {last}", ", ".join(f"{n} ({at}{now})" for at, n, now in new if first <= at <= last) or "Nobody new",
                     ", ".join(f"{look(k, height=48)} {b['name']} ({b['appears_wave']}{', in the game' if k in built else ''})" for k, b in bosses.items() if first <= b["appears_wave"] <= last),
                     f"{last * day / 3600:.1f} h", f"{group:.0f}", f"x{min(w['max_strength'], 1 + w['growth_per_wave'] * (last - 1 + NIGHTFALL)):.2f}", f"{alive / group * sp['interval']:.0f} s"])
    table_of = lambda g: table(["Monster", "Look", "From wave", "Health", "Damage", "What makes it different"],
                               [[m["name"], look(k, height=56), str(m["appears_wave"]), f"{m['health']:,}", str(m["attack_damage"]), m["about"]] for k, m in sorted(plan[g].items(), key=lambda kv: kv[1]["appears_wave"])])
    return ["## The run in ten stretches", "", "The number behind a name is its first wave. The last four columns are worked out from today's settings, at the end of each stretch.", ""] \
        + table(["Waves", "New in this stretch", "Boss", "Hours played", f"Monsters every {sp['interval']}s", "Strength of each", f"Until {alive} are alive, if none die"], rows) \
        + ["## New monsters at a glance", "", "Those that are not in the game yet.", ""] + table_of("new_monsters") + ["## Bosses at a glance", "", "One boss at nightfall of every tenth wave, besides the usual monsters. Health is for one player; each further one adds " + show({"kind": "percent"}, e["rules"]["bosses"]["boss_health_more"]) + f". In the game: {' and '.join(m['name'] for m in built.values())}; their numbers are on the [enemies page](enemies.md).", ""] \
        + table(["Boss", "Look", "Wave", "Health", "Damage", "What makes him unique", "How to beat it"],
                [[f"**{m['name']}**", look(k, height=56), str(m["appears_wave"]), f"{m['health']:,}", str(m["attack_damage"]), m["ability"], m["counter"]] for k, m in bosses.items()]) \
        + ["### Why these numbers", "", "Measured on 2027-01-02 in the damage simulation: twelve random builds for each character, with the character's own weapon at its top level and everything from the Forge, against one enemy that is always in reach.", ""] \
        + table(["Skill cards", "About wave", "Damage per second of one player", "Spider Queen, 1 player", "Varg, 1 player", "Spider Queen with today's fixed health, 4 players"],
                [["10", "10", "170 to 400", "10 to 24 s", "20 to 47 s", "3 to 6 s"], ["20", "20", "390 to 710", "6 to 10 s", "11 to 21 s", "1 to 3 s"]]) \
        + ["In a real fight the crowd catches most shots and webs cost attacks, so expect two to three times as long. That fits a night of a minute for one player. Without health for each further player, a team of four kills either boss before he reaches the wall.", ""] \
        + ["## What has to be solved first", "",
           f"1. **Saving.** Done: {w['goal_waves']} waves are {w['goal_waves'] * day / 3600:.0f} hours, and a run can now be left and continued.",
           f"2. **Length.** Even with saving, {w['goal_waves'] * day / 3600:.0f} hours is long. Halving day and dusk would make it {w['goal_waves'] * (day - (DAY['Day'] + DAY['Dusk']) / 2) / 3600:.0f} hours, but also leaves half the time to gather.",
           f"3. **Numbers stop counting.** At most {alive} monsters are alive at a time. In the last stretches that many arrive within seconds, so more of them change nothing, and strength stops at x{w['max_strength']:.6g}. From about wave 30 on, new kinds of monsters and bosses have to make the waves harder, or strength has to grow further.",
           "4. **Players have to keep growing.** Weapons end at level 5 to 7 and towers at level 3, long before wave 100; only common and rare skills go on stacking. That needs more levels, more cards, or a second round of upgrades.",
           "5. **The Butcher Mole.** " + "It grows by " + show({"kind": "percent"}, e["rules"]["ambush"]["growth_per_kill"]) + " with every one that is killed, without a limit: " + ", ".join(f"x{(1 + e['rules']['ambush']['growth_per_kill']) ** n:.1f} after {n} kills" for n in (10, 25, 50, 100)) + ".", "",
           "# Numbers to change", "", "Starting points only. Before a monster is built, its numbers are measured against what players can deal.", ""]


CARD_KIND = {"weapons": "weapon", "powerups": "powerup", "gear": "gear", "passives": "passive", "forms": "passive"}
GROUP_TITLE = {"new_monsters": "New monsters", "bosses": "Bosses", "tools": "Tools", "weapons": "Weapons", "towers": "Towers", "structures": "Structures", "starters": "Starting weapons", "passives": "Passives", "forms": "Transformation", "chances": "Chances", "stacking": "Stacking", "levels": "Price of each level", "goods": "Goods"}


GALLERY = {"weapons": ["weapons", "tools"], "powerups": ["powerups"], "forge": ["gear"], "enemies": ["enemies"]}  # pages that open with all their pictures
INTRO = {"market": "stall levels", "wave_plan": "wave plan", "rarity": "rarity", "fortress": "fortress", "enemies": "night by night", "damage_types": "damage types", "effects": "effects", "characters": "characters", "weapons": "guns"}  # lists that open a page


def page(name, manifest, fields, body, lists, every=0):
    out = [f"# {manifest['title']}", "", f"<!-- GENERATED from manifests/{name}.json. Only the \"Change to\" column is yours to edit. -->", "",
           manifest["about"], "", 'To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.', ""]
    if name in GALLERY:
        out += gallery({k: x for g in GALLERY[name] for k, x in manifest[g].items()})
    if name in INTRO:
        out += lists[INTRO[name]]
    for group, items in groups(manifest).items():
        if group in lists:  # one table for the whole group
            out += lists[group]
            continue
        if group in GROUP_TITLE and len(groups(manifest)) > 1:
            out += [f"## {GROUP_TITLE[group]}", ""]
        for id_, item in items.items():
            title = item["name"][0].upper() + item["name"][1:]
            extras = [str(item[k]) for k in ("rarity", "school", "group") if k in item] + (["boss"] if item.get("boss") else []) + ([f"only {cap(item['only'])}"] if "only" in item else []) + (["Epic"] if group in ("passives", "forms") else [])
            out += [f"### {title}", "", f"`{group}.{id_}`" + (f" ({', '.join(extras)})" if extras else ""), ""]
            picture = look(id_, item, 110 if item.get("icon", "st_").startswith("st_") else 64)
            if group == "passives":
                picture = f"{look('head_' + id_)} {picture}"
            if picture:
                out += [picture, ""]
            text = item.get("about") or (f"See [the list](#every-element-at-a-glance) for its effects." if "active" in item else None) or (body(CARD_KIND[group], id_) if group in CARD_KIND else None)
            if text:
                out += [text, ""]
            if "ability" in item and "wave_boss" in item:
                out += [item["ability"], "", f"**How to beat it:** {item['counter']}", ""]
            if "issue" in item:
                out += [f"**Not working as designed:** {item['issue']}", ""]
            rows = list(settings(item, fields, group == "starters"))
            if not rows:
                out += ["It has no settings of its own.", ""]
                continue
            stacks = any(f.get("stacks") for _, f, _ in rows) and item.get("rarity") != "Unique"
            word = "level" if group in ("gear", "passives") else "copies"
            head = ["Setting", "Value"] + ([f"At {word} 2", f"At {word} 3"] if stacks and word == "level" else ["2 copies", "3 copies"] if stacks else []) + ["Change to", "What it does"]
            out += ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
            for path, field, value in rows:
                more = []
                if stacks:
                    top = 1 if path == "base_proc_chance" else float("inf")
                    more = [show(field, min(top, value * (n + (n // every if every and group == "powerups" and "max_copies" not in item else 0)))) if field.get("stacks") else "" for n in STACKS[1:]]
                out.append("| " + " | ".join([f"{field['label']} `{path}`", f"{look(value)} {value}" if group == "starters" else show(field, value), *more, "", field["text"]]) + " |")
            out.append("")
            out += lists.get(f"after {group}.{id_}", [])
    return "\n".join(out).rstrip("\n") + "\n"


DAY = {"Day": 240, "Dusk": 180, "Night": 60}  # seconds, in autumn, when every run starts (DST's components/seasons.lua)


def mod_option(box, name):
    """The default of a setting on DST's mod screen."""
    return int(re.search(r'name = "%s".*?default = (\d+)' % name, (box / "survive_together/modinfo.lua").read_text(encoding="utf-8"), re.S).group(1))


def game_rules(box, d, counts, start):
    p, e, f, pw = d["player"]["rules"], d["enemies"], d["fortress"], d["powerups"]["powerups"]
    s, fr, er, lv, rar = f["structures"], f["rules"]["rules"], e["rules"], p["levelling"], d["rarity"]["chances"]
    spawn, waves, monsters, gear = er["spawning"], er["waves"], e["enemies"], d["forge"]["gear"]
    pct = lambda v: show({"kind": "percent"}, v)
    cap_alive, seconds = mod_option(box, "horde_cap"), mod_option(box, "card_seconds")
    later = sorted((m for m in monsters.values() if "mix" in m), key=lambda m: m["appears_wave"])
    bosses = sorted((m for m in monsters.values() if "wave_boss" in m), key=lambda m: m["appears_wave"])
    need = lambda level: int(lv["xp_base"] + lv["xp_per_level"] * level + lv["xp_curve"] * level ** lv["xp_power"] + 0.5)
    spider = monsters["swarmer"]
    minutes = lambda sec: f"{sec / 60:.6g} min"

    def per_monster(wave, key):  # on average, for one monster of that night
        new = [m for m in later if m["appears_wave"] <= wave]
        share = min(waves["new_share_max"], waves["new_share"] + waves["new_share_per_wave"] * (wave - later[0]["appears_wave"])) if new else 0
        return (1 - share) * spider[key] + (share * sum(m["mix"] * m[key] for m in new) / sum(m["mix"] for m in new) if new else 0)
    calm = (DAY["Day"] + DAY["Dusk"]) / spawn["interval"]
    nights, xp, level = [], 0, 1
    for wave in range(1, 11):
        count = DAY["Night"] / spawn["interval"] * (spawn["night_group"] + spawn["night_group_per_wave"] * (wave - 1 + (1 + NIGHTFALL) / 2))
        xp += calm * spider["xp"] + count * per_monster(wave, "xp")
        while xp >= need(level):
            xp, level = xp - need(level), level + 1
        nights.append([str(wave), f"{count:.0f}", f"{calm * spider['gold_chance']:.0f}", f"{count * per_monster(wave, 'gold_chance'):.0f}", str(level)])

    costs, total = [], 0
    for kind, x in s.items():
        n = 1 if kind == "CITADEL" else counts[kind]
        first = 1 if kind in ("CITADEL", "TREASURY", "STORAGE") else start
        gold = [c.get("gold", 0) for c in x["costs"][first:]]
        if not sum(gold):
            continue  # towers cost gold nuggets
        total += n * sum(gold)
        costs.append([cap(x["name"]), str(n), ", then ".join(str(g) for g in gold), str(n * sum(gold))])
    fallen = p["fallen"]
    L = lambda text, name: f"[{text}]({name}.md)"
    return "\n".join(["# Game rules", "", "<!-- GENERATED by Tools/build_defs.py. Do not edit. -->", "",
        "How a run works: the day, the waves, and where experience, gold and materials come from and go. The numbers come from the manifests; each part links to the page where you can change them.", "",
        "## In short", "",
        f"You defend the Fortress together. Weapons attack by themselves. By day you gather, build and craft; at night the monsters come. Kills bring **experience** for cards and **gold** for the fortress, and gathering brings **materials** for the fortress and the Forge. The game is over when the Keep has used up its one free repair and falls again: see [Game over](#game-over). **You win at the dawn after wave {waves['waves_to_win']}**" + (f", for now, to test the balance. The end goal is {waves['goal_waves']} nights." if waves['goal_waves'] > waves['waves_to_win'] else ".") + f"", "",
        "## One day", "", *table(["Part", "Length in autumn", "Monsters", "What you can do"], [
            ["Day", minutes(DAY["Day"]), f"Spiders, one every {spawn['interval']}s, up to {spawn['day_cap']} at a time. They leave you alone within {fr['safe_radius']} units of the Keep", "Gather, build, craft"],
            ["Dusk", minutes(DAY["Dusk"]), f"The same, up to {spawn['dusk_cap']} at a time", "Last chance to build"],
            ["Night", minutes(DAY["Night"]), f"The wave: a group every {spawn['interval']}s, up to {cap_alive} monsters at a time (a setting of the mod)", "Fight, use the Forge, and rebuild what has been destroyed. Nothing new can be built"],
            ["Dawn", "A moment", "The next wave number begins", f"The fortress is repaired, after night {fr['free_dawns']} only for gold, and every player can {L('kiss a frog', 'player')} again"]]),
        "The lengths are DST's own and change with the season: winter nights last three times as long.", "",
        "## Game over", "",
        "The run ends with the Keep:", "",
        "1. **The Keep falls.** The night goes on. Everyone is weaker, slower and hungrier until dawn.",
        f"2. **Dawn puts it back up for gold.** As long as the treasury pays for at least {pct(d['fortress']['rules']['rules']['restore_least'])} of its health, it may fall any number of times.",
        f"3. **Without that gold it is patched up for free, to {pct(d['fortress']['rules']['rules']['restore_least'])} of its health, but only once in a game.** From then on the bar at the top says *Last stand*, also after the Keep has been repaired or built up.",
        "4. **When it falls after that, the game is over,** whatever the treasury holds. The screen turns black with *Game Over* in the middle, the number of nights the fortress stood and the team's level. The Menu button or Esc leads to the menu, to leave the world.", "",
        f"What the repair costs: {L('fortress', 'fortress')}.", "",
        "## Winning", "",
        f"The team wins when the fortress gets through wave {waves['waves_to_win']}: at the dawn after that night the screen shows *Victory!* and the run is over. The bar at the top counts the waves. With days of {sum(DAY.values()) // 60} minutes that is {waves['waves_to_win'] * sum(DAY.values()) / 3600:.1f} hours of play; you can leave and [continue later](#leaving-and-coming-back)." + (f" This is a test: the end goal is {waves['goal_waves']} nights." if waves['goal_waves'] > waves['waves_to_win'] else "") + f" What the later waves could bring: {L('wave plan', 'wave_plan')}.", "",
        "## Waves", "",
        f"- **Numbers:** a group starts at {spawn['night_group']} monsters and grows by {spawn['night_group_per_wave']} every day, without a limit.",
        f"- **Strength:** health and bite damage grow by {pct(waves['growth_per_wave'])} a day, up to x{waves['max_strength']}.",
        "- **New monsters:** " + ", ".join(f"{m['name']} from wave {m['appears_wave']}" for m in later) + f". Together they are {pct(waves['new_share'])} of a night at first and {pct(waves['new_share_max'])} at most.",
        "- **Bosses:** " + " and ".join(f"the {m['name']} at nightfall of wave {m['appears_wave']} ({m['health']:,} health)" for m in bosses) + f", besides the usual monsters, of which only {pct(er['bosses']['boss_others'])} come while a boss lives. A warning comes at dusk: *Horror Night*. **There is no dawn until the boss is dead:** the clock stops just before it, and monsters keep coming. He does not leave when the Keep falls either. He has {pct(er['bosses']['boss_health_more'])} more health for each further player, and every player picks a card when he dies. What each of them does and how to beat it: {L('enemies', 'enemies')}.",
        f"- **Targets:** every second spider heads for the Keep in the middle of the fortress, the others for the players. On the way they turn aside for the treasure box and the storage box. Walls and gates stop them until they break, and neither bites nor melee weapons reach through a standing wall. Arrows, shots and magic fly over it. While a player stands on top of the Keep, every monster goes for the treasure box at once, by day too. From wave {er['fires']['fire_aggro_from_wave']}, a few go for torches and campfires first.",
        f"- **The Butcher Mole** ambushes one player, day or night, from wave {er['ambush']['ambush_from_wave']}. It also digs into the fortress: every wall, gate or tower it digs under falls down. It can be rebuilt at once for materials or gold, or comes back at dawn. Every time the team kills one, the next is {pct(er['ambush']['growth_per_kill'])} stronger and brings as much more XP; one that leaves alive comes back just as strong. Besides cards or a material, it leaves 1 to {er['loot']['mole_nuggets']} gold nuggets in {pct(er['loot']['mole_nugget_chance'])} of kills. It throws stones at whoever runs away from it ({er['ambush']['stone_damage']} damage), over walls too. It does not dig under the Keep, but it stones those on top of it, and every stone costs the Keep {er['ambush']['stone_keep_damage']} health. At most three come in a wave: usually one, a second in {pct(er['ambush']['two_moles'])} of waves and a third in {pct(er['ambush']['three_moles'])}.",
        f"- **Crawling Horrors** set hay and wood on fire. A bitten hay wall is gone after {1 / er['wall_fire']['hay_burn']:.3g} seconds, a wooden one after {1 / er['wall_fire']['wood_burn']:.3g}, and the fire spreads: up to {er['wall_fire']['hay_reach']} pieces each way along hay, which lose {pct(er['wall_fire']['hay_spread'])} of their health, but only {er['wall_fire']['wood_reach']} along wood, which loses {pct(er['wall_fire']['wood_spread'])}. The Horror that lit the fire disappears, without experience, gold or drops. Stone does not burn.",
        f"- **Rain** multiplies all fire damage by {d['damage_types']['rules']['rules']['rain_fire']:.3g}, yours and the monsters': fire weapons and skills, the Bombard, burning, campfires and burning walls.",
        f"- **Suspicious Marble** put down outside the walls keeps monsters {f['rules']['suspicious_marble']['fear_radius']} units away: they run from it, attack nothing near it, and go around it. Inside the walls it does nothing. The Butcher Mole is not afraid of it.",
        f"- **Rotten food** on the ground holds monsters up. Those on their way past within {er['bait']['bait_range']} units stop and eat for {er['bait']['bait_seconds']} seconds, up to {er['bait']['bait_eaters']} at one piece; with {er['bait']['bait_eaters']} of them it is gone after {er['bait']['bait_seconds_full']}. Each piece of a stack is a meal of its own, and a monster eats only once. Bosses stop too: {er['bait']['boss_meal_seconds']} seconds a piece, and up to {er['bait']['boss_meals']} pieces each. The Butcher Mole comes out of the ground for it.",
        "- **Wild creatures** that attack a player, such as bees or a Treeguard, are fought like monsters: weapons, skills and towers hit them for as long as they do. They keep their usual loot, and give no experience or gold. Creatures that leave you alone are never hit.", "",
        f"Night by night: {L('enemies', 'enemies')}. Who is weak to what: {L('damage types', 'damage_types')}.", "",
        "## Experience and cards", "",
        f"Killed monsters drop gems. They fly to whoever comes within {p['gathering']['gem_range']} units and count for the whole team; holding space picks them up too, and gift boxes as well. The Light-Fingered Magpie skill widens that. With a stone Keep, the Morning Clean-Up Crew can come up: each dawn after a night in which the Keep did not fall, it brings in {pct(pw['morning_cleanup_crew']['dawn_gems'])} of what still lies there, and {pct(pw['morning_cleanup_crew']['dawn_gems_per_copy'])} more with each further copy. At each team level, every player picks one of three cards: a weapon, a skill and a fortress upgrade. " + f"There are {seconds} seconds to choose (a setting of the mod), then one is picked at random.", "",
        *table(["Team level", *map(str, (1, 2, 5, 10, 15, 20))], [["Experience for the next level", *(str(need(n)) for n in (1, 2, 5, 10, 15, 20))], ["That many spiders", *(f"{need(n) / spider['xp']:.0f}" for n in (1, 2, 5, 10, 15, 20))]]),
        f"More cards come from the Butcher Mole ({pct(er['loot']['mole_cards'])} of kills) and from gift boxes ({pct(er['loot']['gift_chance'])} of all kills). Sometimes one of the three cards is a special one instead: {pct(p['heal_card']['heal_card_chance'])} heal at once, {pct(p['gem_card']['gem_card_chance'])} collect every gem on the ground (only with at least {p['gem_card']['gem_card_least']} there), and {pct(p['supply_card']['supply_chance'])} bring {p['supply_card']['supply_least']} to {p['supply_card']['supply_most']} pieces of a material, more of them in later waves. How common, rare and unique cards are: {L('rarity', 'rarity')}. What they do: {L('weapons', 'weapons')} and {L('powerups', 'powerups')}.", "",
        "## Gold", "", f"The team shares one treasury, which starts with {p['economy']['start_gold']} gold.", "",
        "### Where it comes from", "", *table(["Source", "Gold"], [
            *[[f"Killing a {m['name']}", f"{m['boss_gold'] + 1}, always" if m.get("boss_gold") else "1, always" if m["gold_chance"] >= 1 else f"1, in {pct(m['gold_chance'])} of kills"] for m in monsters.values()],
            ["Loaded Maxwell Dice", f"1, in {pct(pw['loaded_maxwell_dice']['overcrit_gold_chance'])} of double critical hits for each copy"]]),
        "### What it pays for", "", *table(["Element", "In the fortress", "Gold for each step that is left", "Gold for all of them"], [*costs, ["**Together**", "", "", f"**{total}**"]]),
        f"Most steps also need materials: {L('fortress', 'fortress')}. The Forge takes no gold.", "",
        f"- **Towers** cost gold nuggets and rare materials instead: {L('fortress', 'fortress')}.",
        f"- **Restoring the Keep:** up to {fr['restore_gold']} gold at the first dawn and {fr['restore_gold_per_wave']} more every day, depending on how much health it lost.",
        f"- **Rebuilding what was destroyed** is free at dawn up to night {fr['free_dawns']}. Later dawns take {s['WALL']['rebuild_gold'][0]} to {s['WALL']['rebuild_gold'][-1]} gold for a wall and {s['TOWER']['rebuild_gold'][0]} to {s['TOWER']['rebuild_gold'][-1]} for a tower, depending on the level. Without gold, materials do it by hand: {L('fortress', 'fortress')}.",
        f"- **The Cosy Hearth** costs {d['fortress']['other']['cosy_hearth']['build_cost']['gold']} gold to build once somebody has picked its card.",
        f"- **The sales stall** costs {d['fortress']['other']['sales_stall']['build_cost']['gold']} gold to build once somebody has picked its card, and then sells materials and food for gold. Its levels cost gold too, {sum(v['level_price'] for v in d['market']['levels'].values()):,} for all of them: {L('sales stall', 'market')}.",
        "- **The treasure box** holds all of it. If monsters break the box, all the gold is gone. It can be built up to a hut, a stone treasury and a gilded one.", "",
        "### How much there can be", "", "If the team killed every monster of a wave and collected every gem. Real runs stay below this.", "",
        *table(["Wave", "Monsters at night", "Gold by day and dusk", "Gold at night", "Team level by dawn"], nights),
        "## Materials", "",
        f"1. **Gather.** How many pieces fit into a backpack depends on the character: " + ", ".join(f"{cap(who)} {x['backpack_items']}" for who, x in d['characters']['passives'].items()) + f". The heavier it is, the slower you walk: {L('materials', 'materials')}.",
        f"2. **Store.** Within {p['gathering']['drop_off_range']} units of the storage box it empties by itself. The storage belongs to the team and has no limit. If monsters break the box, all materials in it are gone, and backpacks are not emptied before it is rebuilt. It can be built up to a barn, a stone warehouse and a gilded one. When you die, everything in your backpack falls to the ground.",
        f"3. **Spend.** Gold nuggets, marble, moon rocks and gears pay for towers. Mine them, or buy them at the sales stall; they are not gold for the treasury. The {L('fortress', 'fortress')} and the {L('Forge', 'forge')} take what you need from your own backpack first, then from storage. Fruits and mushrooms for the Healing Salve are food, so whoever makes it has to carry them.", "",
        f"Monsters can drop materials too: a common one in {pct(rar['monster_drops']['common_drop'])} of kills, a rare one in {pct(rar['monster_drops']['rare_drop'])}, a unique one in {pct(rar['monster_drops']['unique_drop'])}, which can be any of {sum(1 for m in d['rarity']['material_tiers'].values() if m['tier'] == 'unique' and m.get('drops'))}. A Living Log becomes {d['materials']['rules']['rules']['logs_per_living_log']} logs in the storage box. Tree cones and everything else that can be planted stay in the inventory. The rest is under {L('rarity', 'rarity')}.", "",
        "## Health, food and death", "",
        f"- **Food** heals {p['survival']['heal_per_hunger']:.6g} health for each point of hunger it restores. Cooked food heals {p['survival']['cooked_heal']:.6g} times as much; cook it on a Campfire from the {L('Forge', 'forge')}. Food smoked on the Cosy Hearth heals the same and keeps {p['survival']['smoked_keeps']} times as long.",
        f"- **Dead players** return at the Keep after {p['survival']['respawn_seconds']} seconds.",
        f"- **When the Keep falls,** until dawn everyone deals {pct(1 - fallen['damage'])} less damage, walks {pct(1 - fallen['speed'])} slower and gets hungry {pct(fallen['hunger'] - 1)} faster. Whether it comes back: [Game over](#game-over).",
        f"- **Fires** from the Forge light the night. Towers deal {pct(gear['torch_stand']['tower_weakness'])} more damage in the light of a Torch Stand. A Campfire burns whoever walks over it: {L('effects', 'effects')}.", "",
        "## Leaving and coming back", "",
        "- **The world** is saved at every dawn and when the host leaves with *Disconnect*. After a crash the run goes on from the last dawn.",
        "- **The team keeps** the wave, level, experience and gold, every piece of the fortress with its level and health, the stored materials, the sales stall, the hearth, torches, campfires, and every monster where it was and with its wounds: bosses and the Butcher Mole too. Gems on the ground are kept as well.",
        "- **Each player keeps** weapons, skills, Forge levels, backpack, rejected cards, health and hunger. Whoever left dead comes back dead and waits the usual time.",
        "- **Levels the team reached without you** each give one pick of cards when you come back. Somebody who joins late for the first time gets one for every level so far.",
        "- **Not saved:** gift boxes on the ground, and tendrils. Materials that lie around are DST's own items, and DST keeps them.", "",
        "## All pages", "", *[f"- {L(m['title'], n)}" for n, m in d.items()], "- [Character balance](character-balance.md)", ""])


def overview(d, body):
    w, r, p = d["weapons"], d["weapons"]["rules"]["rules"], d["player"]["rules"]
    wolf = d["characters"]["passives"]["wolfgang"]
    out = ["# Balance review", "", "<!-- GENERATED by Tools/build_defs.py. Do not edit. -->", "",
           "Every skill, effect and multiplier in the mod, one page per manifest, with a picture of each item:", ""]
    out += ["- [Game rules](game-rules.md): **Start here.** How a run works: the day, the waves, experience, gold and materials."]
    out += [f"- [{m['title']}]({n}.md): {m['about']}" for n, m in d.items()]
    out += ["- [Character balance](character-balance.md): The best cards for each character, and how the characters compare. Made by `python Tools/balance.py`; run it again after changing numbers."]
    out += ["", "## Changing a number", "",
            '1. Open a page and write the new value under "Change to", in the same form as the old one (`30%`, `1.2s`, `4 log, 2 rocks`).',
            "2. Run `python Tools/build_defs.py --apply`. It checks the value, updates the manifest and the game, and clears the column.",
            "3. Restart the game's world to play with it.", "",
            "You can also edit `manifests/*.json` directly and run `python Tools/build_defs.py`.", "",
            "## How damage is worked out", "", "These are multiplied, in this order:", "",
            "| Step | Value | Comes from |", "|---|---|---|",
            f"| Weapon damage | base x (1 + {r['LEVEL_DAMAGE_BONUS'] * 100:.6g}% per level after the first) | [Weapons](weapons.md) |",
            "| Damage bonuses | 1 + all of them added together | Honed Edge, Best-Friend Bracelets, full weapon slots |",
            f"| Strength | up to x{1 + wolf['damage_at_full']:.6g} | Wolfgang's passive |",
            "| Werewolf | 1 + his claw bonuses added together | Only while changed: Overdue Manicure, Who's a Good Boy?, Paws for Applause, Studded Collar |",
            f"| Close range | x{1 - w['rules']['close_range']['zone_1_less']:.6g} next to you, x1 at full range | Guns only: [Weapons](weapons.md#guns-at-close-range) |",
            f"| Fallen fortress | x{p['fallen']['damage']:.6g} | Only while the Keep is destroyed |",
            f"| Critical hit | 1 + {p['combat']['crit_damage'] * 100:.6g}% per critical level | {p['combat']['crit_chance'] * 100:.6g}% base chance, Magnifying Glass, Maxwell Dice, Bracelets, Longbow |",
            "| Weakened enemy | 1 + extra damage taken | Weaponized Wet Goop |", "",
            "Bonuses of the same step add up, and steps multiply each other. So the first bonus in a new step is worth more than another one in a step you already have.",
            "", "Time between attacks is the weapon's time / (1 + all attack speed bonuses, including the weapon's own levels), but never below its fastest possible time.",
            "", "## Damage per second, without any bonus", "", "One enemy; no criticals. Swings and blasts deal this to each enemy they hit.", "",
            "| | Level 1 | Level 2 | Level 3 | Range | Hits |", "|---|---|---|---|---|---|"]
    kinds = {"cleave": "Everything in front", "pierce_line": "Up to {pierce} in a line", "bullet": "Up to {pierce} in a line", "fireburst": "Everything near the target", "slam": "Everything near the target"}
    def dps(x, damage, speed):
        return [x["base_damage"] * (1 + damage * i) / max(x.get("min_cd", 0), x["base_cd"] / (1 + speed * i)) for i in range(3)]
    fort = d["fortress"]["rules"]["rules"]
    rows = [(dps(x, r["LEVEL_DAMAGE_BONUS"], x.get("speed_per_level", 0)), x["name"], x["range"], "Everything around you" if x.get("arc_deg") == 360 else kinds[x["pattern"]].format(**x)) for x in w["weapons"].values()]
    rows += [(dps(x, fort["tower_damage_per_level"], fort["tower_speed_per_level"]), x["name"] + " (tower)", x["range"], "Everything near the target" if "aoe" in x else "1 enemy") for x in d["fortress"]["towers"].values()]
    out += [f"| {n} | {a:.1f} | {b:.1f} | {c:.1f} | {rng:.6g} | {hits} |" for (a, b, c), n, rng, hits in sorted(rows, reverse=True)]
    issues = [(f"[{x['name']}]({n}.md)", x["issue"]) for n, m in d.items() for g in groups(m).values() for x in g.values() if "issue" in x]
    if issues:
        out += ["", "## Not working as designed", ""] + [f"- {a}: {b}" for a, b in issues]
    return "\n".join(out) + "\n"


def outputs(box, data, fields):
    files = lua_files(data)
    read_pictures(box)
    SAME_LOOK.update({k: w["icon"] for k, w in data["weapons"]["weapons"].items()})
    body, counts, start = card_texts(box, files)
    lists = {"fortress": fortress_list(data, counts, start), "materials": material_list(data), **equipment_lists(data), **character_lists(data, body), **close_range(data), **tier_lists(data, body), **damage_lists(data), **effect_lists(data), "night by night": wave_table(data), "after enemies.butcher_mole": mole_growth(data), "stall levels": stall_levels(data), "wave plan": wave_plan(box, data)}
    files["review/README.md"] = overview(data, body)
    files["review/game-rules.md"] = game_rules(box, data, counts, start)
    for name, manifest in data.items():
        tiers = {k: x["tier"] for g in ("weapon_tiers", "skill_tiers", "fortress_tiers", "forge_tiers") for k, x in data["rarity"][g].items()} if name in ("weapons", "powerups", "forge") else {}
        shown = {g: {k: {**x, "rarity": tiers[k].capitalize()} if k in tiers else x for k, x in items.items()} if isinstance(items, dict) else items for g, items in manifest.items()}
        files[f"review/{name}.md"] = page(name, shown, fields, body, lists, data["rarity"]["stacking"]["copies"]["mastery_every"])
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
            elif line.startswith("| ") and "| Change to |" in line:
                col = [c.strip() for c in line.strip("| ").split("|")].index("Change to")
            elif line.startswith("| ") and col:
                cells = [c.strip() for c in line.strip()[1:-1].split("|")]
                path = re.search(r"`([\w.]+)`$", cells[0])
                if path and cells[col]:
                    whole = re.fullmatch(r"(\w+)\.(\w+)\.(\w+)", path[1])  # group.id.setting, in a table for a whole group
                    group, id_ = whole.groups()[:2] if whole else where
                    path = [None, whole[3]] if whole else path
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
        return [f'review/{c[0]}.md {c[2]} {c[3]}: "Change to" says {c[5]}, not applied yet. Run Tools/build_defs.py --apply' for c in changes]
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
                errors.append(f"{path} is out of date: run Tools/build_defs.py")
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
    compared = (args.target or active_sandbox()).resolve() / "review/character-balance.md"
    if compared.exists() and stamp(compared.parents[1]) not in compared.read_text(encoding="utf-8"):
        print("NOTE review/character-balance.md is from older numbers: run python Tools/balance.py")
    print("FAIL: nothing was written" if problems and not args.check else "FAIL" if problems else "PASS: manifests, Lua and review pages agree")
    sys.exit(bool(problems))
