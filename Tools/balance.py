"""Finds the strongest build of each character and writes review/character-balance.md.

Usage: python Tools/balance.py [--target <sandbox>] [--jobs 14]     takes about a minute
A build is a weapon at its top level, some skill cards, and everything the Forge sells. Each one is tried in the simulated
fight of balance_sim.lua, which runs the mod's own Lua code. Run it again after changing numbers.
"""
import argparse
import math
import multiprocessing as mp
import time
from pathlib import Path

from bench_lua import active_sandbox, lua51
from build_defs import TIERS, load, look, read_pictures, stamp

CARDS = 20  # skill cards in the strongest builds: what 20 level-ups give
STAGES = (5, 10, 20)  # where the characters are compared with their own weapons
WAVE, CROWD = 11, 40  # monsters as strong and as mixed as in this wave; this many around the player at all times
CROWD_SECONDS, BOSS_SECONDS = 15, 20  # of one simulated fight
BITE_EVERY = 2  # seconds between the hits a wounded Wolfgang takes: how long he waits for the werewolf
NAME = {"wilson": "Wilson", "willow": "Willow", "wolfgang": "Wolfgang", "wurt": "Wurt", "winona": "Winona"}
WOLF = "wolfgang, werewolf"
WIKI = "https://dontstarve.wiki.gg/images/thumb/{0}.png/50px-{0}.png?{1}"  # linked, not copied: the art is Klei's
HEADS = {"wilson": "e312e4", "willow": "9d8150", "wolfgang": "614698", "wurt": "27e9f4", "winona": "3ee829"}
ALWAYS = {"wilson": "beard_insurance", "willow": "friendly_fire_department"}  # worth a card although they add no damage
HALBERD = {"aura_of_personal_space": 3, "more_the_mermier": 3, "lay_on_fins": 3, "divine_snooze_button": 1}  # ten cards for a paladin who stays alive
ALONE = {"best_friend_bracelets",  # does nothing without a teammate
         "the_other_side", "miracle_grudge", "green_thumbscrew", "invasive_species"}  # holding is not damage, and the simulation does not show it

D = F = BOX = RT = None


def setup(box):
    global D, F, BOX, RT
    BOX = box
    D, F = load(box)
    read_pictures(box)
    RT = lua51.LuaRuntime()
    g = RT.globals()
    g.SCRIPTS, g.TESTS = (box / "survive_together/scripts").as_posix(), (box / "tests").as_posix()
    RT.execute("package.path = SCRIPTS..'/?.lua;'..TESTS..'/?.lua;'..package.path; RESULTS = {}; require('stubs')")
    RT.execute((Path(__file__).parent / "balance_sim.lua").read_text(encoding="utf-8"))


def table(x):
    if isinstance(x, dict):
        return RT.table_from({k: table(v) for k, v in x.items()})
    return RT.table_from([table(v) for v in x]) if isinstance(x, list) else x


def monsters():
    """Health, speed, share, and bite of each kind in the chosen wave."""
    rules, kinds = D["enemies"]["rules"]["waves"], D["enemies"]["enemies"]
    strength = min(rules["max_strength"], 1 + rules["growth_per_wave"] * (WAVE - 1))
    share = min(rules["new_share_max"], rules["new_share"] + rules["new_share_per_wave"] * (WAVE - 3))
    new = [k for k in kinds.values() if "mix" in k and k["appears_wave"] <= WAVE]
    total = sum(k["mix"] for k in new)
    return [[k["health"] * strength, k["move_speed"], part, k["attack_damage"] * strength, k["attack_cd"], k["attack_range"], next(i for i, x in kinds.items() if x is k)]
            for k, part in [(kinds["swarmer"], 1 - share)] + [(k, share * k["mix"] / total) for k in new]]


def top_level(weapon):
    return D["rarity"]["stacking"]["weapon_levels"][D["rarity"]["weapon_tiers"][weapon]["tier"] + "_level"]


def most(skill):
    return 1 if D["rarity"]["skill_tiers"][skill]["tier"] == "unique" else D["powerups"]["powerups"][skill].get("max_copies", 999)


def fight(who, weapon, build, seeds, maxed=True, form=None, trait=True, loaded=True):
    """Average damage and kills per second in the crowd, and damage per second to one tough monster."""
    gear = {k: len(g["costs"]) for k, g in D["forge"]["gear"].items() if "might_per_level" in g or "attack_speed_per_level" in g or "armor_per_level" in g or "max_health_per_level" in g or "jam_less_per_level" in g or "claw_damage_per_level" in g}
    pieces = list(D["characters"]["passives"][who].get("outfit", []) if not maxed or any("needs_outfit" in D["powerups"]["powerups"][k] for k in build) else armour(who))
    o = {"who": who if trait else "nobody", "health": D["characters"]["passives"][who]["base_health"], "weapon": weapon, "level": top_level(weapon) if maxed else 1, "powerups": build,
         "gear": gear if maxed else {}, "traits_grown": maxed, "loaded": loaded and maxed and not form, "size": CROWD,
         "pieces": pieces, "armour": sum(D["equipment"]["armour"][x]["worn_armor"] for x in pieces)}
    if form:
        o["form"] = form
    out = {"crowd": 0, "kills": 0, "boss": 0, "healed": 0, "taken": 0}
    for seed in seeds:
        r = RT.globals().Fight(table({**o, "kinds": monsters(), "seconds": CROWD_SECONDS, "seed": seed}))
        b = RT.globals().Fight(table({**o, "seconds": BOSS_SECONDS, "seed": seed}))
        for k, v in (("crowd", r.damage), ("kills", r.kills), ("healed", r.healed), ("taken", r.taken), ("boss", b.damage)):
            out[k] += v / len(seeds)
        out["max_health"], out["armor"] = r.max_health, b.armor
    return out


def wolf_share(build):
    """The largest part of the time Wolfgang can be a werewolf, if he stays badly hurt."""
    w, p = D["characters"]["forms"]["werewolf"], D["powerups"]["powerups"]
    chance = min(1, w["form_chance"] + build.get("anger_mismanagement", 0) * p["anger_mismanagement"]["chance_per_stack"])
    active = w["form_seconds"] + build.get("moonlight_savings_time", 0) * p["moonlight_savings_time"]["seconds_per_stack"] + build.get("full_moon_subscription", 0) * p["full_moon_subscription"]["most_extra_seconds"]
    return active / (active + w["form_rest"] + BITE_EVERY / chance)


def measure(hero, weapon, build, seeds, **kw):
    who = hero.split(",")[0]
    r = fight(who, weapon, build, seeds, loaded=hero != WOLF, **kw)  # the werewolf has dropped his backpack
    if hero == WOLF:
        w, share = fight(who, weapon, build, seeds, form="werewolf", **kw), wolf_share(build)
        r.update({k: share * w[k] + (1 - share) * r[k] for k in ("crowd", "kills", "boss")}, share=share, claws=w)
    fights = r["claws"] if hero == WOLF else r  # he collects cards for his claws
    r["score"] = math.sqrt(fights["crowd"] * fights["boss"])  # good at both, not at one of them
    return r


def choices(hero, weapon):
    """Skills this character can use with this weapon."""
    who, school = hero.split(",")[0], D["weapons"]["weapons"][weapon]["school"]
    return [k for k, s in D["powerups"]["powerups"].items() if "group" not in s and s.get("only", who) == who and s.get("needs", school) == school and k not in ALONE
            and k not in ALWAYS.values() and "needs_weapon" not in s and "move_speed_per_stack" not in s and "stun_duration" not in s]


def safety(hero, cards):
    """Cards kept for a skill that only adds safety; not in the first few level-ups."""
    return 1 if hero in ALWAYS and cards >= 10 else 0


def own_weapon(hero):
    return D["characters"]["starters"]["starters"][hero.split(",")[0]]


def with_safety(hero, build, cards):
    if not safety(hero, cards):
        return build
    always = ALWAYS[hero]
    if D["powerups"]["powerups"][always].get("after", next(iter(build))) not in build:  # no wall of fire to make safe: one more of the most used skill
        always = max((k for k in build if most(k) > build[k]), key=build.get)
    return {**build, always: build.get(always, 0) + 1}


def search(job):
    """Adds the best card one at a time, then swaps cards while that helps."""
    hero, weapon, build, polish, total = job
    options, seeds = choices(hero, weapon), (1, 2)
    cards = total - safety(hero, total)
    def score(b, s=seeds):
        return measure(hero, weapon, b, s)["score"]
    def plus(b, k, n):
        return {**b, k: b.get(k, 0) + n}
    if not build:
        while sum(build.values()) < cards:  # two at a time: every third copy counts double, so one alone can look poor
            left = cards - sum(build.values())
            tries = [plus(build, k, n) for k in options for n in (1, 2, 3) if n <= left and build.get(k, 0) + n <= most(k)]
            base = score(build) if build else 1
            build = max(tries, key=lambda b: (score(b) / base) ** (1 / (sum(b.values()) - sum(build.values()))))
    if polish:
        seeds, best = (3, 4, 5, 6), None
        best = score(build, seeds)
        for _ in range(3):
            better = None
            for a in list(build):
                for n in (1, 2, 3):
                    if build[a] < n:
                        continue
                    for b in options:
                        if b != a and build.get(b, 0) + n <= most(b):
                            new = plus(plus(build, a, -n), b, n)
                            quick = score(new, seeds[:1])
                            if quick > best * 0.97:
                                s = score(new, seeds)
                                if s > best * 1.01:
                                    best, better = s, new
            if better is None:
                break
            build = {k: v for k, v in better.items() if v}
    return hero, weapon, build, score(build, (7, 8, 9)), total


def final(job):
    hero, weapon, build, kw = job
    return measure(hero, weapon, build, tuple(range(20, 32)), **kw)


# ---------------------------------------------------------------- the document

def skill(k):
    return D["powerups"]["powerups"][k]["name"]


def weapon_name(w):
    return D["weapons"]["weapons"][w]["name"]


def pic(group, k, height=28):
    """The picture of a skill, weapon, trait, form, or piece of armour."""
    items = {"skill": D["powerups"]["powerups"], "weapon": D["weapons"]["weapons"], "gear": D["forge"]["gear"], "armour": D["equipment"]["armour"],
             "trait": D["characters"]["passives"], "form": D["characters"]["forms"]}[group]
    return look(k, items[k], height)


def head(h, height=32):
    return look("head_" + h.split(",")[0], None, height)


def bought(weapon, who):
    """Forge upgrades with three levels that count in these fights."""
    gun = D["weapons"]["weapons"][weapon]["school"] == "Gun"
    return [(k, g) for k, g in D["forge"]["gear"].items() if len(g["costs"]) == 3 and "only" not in g and "gives" not in g and (gun or "jam_less_per_level" not in g)
            and any(s in g for s in ("might_per_level", "attack_speed_per_level", "armor_per_level", "max_health_per_level", "jam_less_per_level"))]


def bar(value, top, width=20):
    return "█" * max(1, round(width * value / top))


def armour(who):
    """The best body and head armour: what anyone can buy, or the character's own if that is better."""
    worn, outfit = D["equipment"]["armour"], D["characters"]["passives"][who].get("outfit", [])
    sold = [g["gives"] for g in D["forge"]["gear"].values() if g.get("gives") in worn]
    return [max((x for x in sold + outfit if worn[x]["slot"] == slot), key=lambda x: worn[x]["worn_armor"]) for slot in ("body", "head")]


def toughness(r):
    """Damage a character survives from full health, without healing."""
    return r["max_health"] * (100 + r["armor"]) / 100


def start_toughness(who):
    return D["characters"]["passives"][who]["base_health"] * (100 + sum(D["equipment"]["armour"][x]["worn_armor"] for x in D["characters"]["passives"][who].get("outfit", []))) / 100


def same_as_wave(kills):
    s = D["enemies"]["rules"]["spawning"]
    return max(1, round((kills * s["interval"] - s["night_group"]) / s["night_group_per_wave"]))


def title(h):
    return "Wolfgang, playing for the werewolf" if h == WOLF else NAME[h]


def listed(build):
    return ", ".join(f"{pic('skill', k)} {n} x {skill(k)}" for k, n in sorted(build.items(), key=lambda x: (-x[1], skill(x[0]))))


def level_note():
    lv = D["player"]["rules"]["levelling"]
    def xp(n):
        return sum(round(lv["xp_base"] + lv["xp_per_level"] * i + lv["xp_curve"] * i ** lv["xp_power"]) for i in range(1, n + 1))
    return ", ".join(f"{n} level-ups about {round(xp(n) / D['enemies']['enemies']['swarmer']['xp'], -1):,.0f}" for n in STAGES)


def write(stage, strongest, other, start, wolf_start, without, plain, guarded, drop, drop_all):
    """stage[(hero, cards)] and strongest[hero]: (weapon, build, result)."""
    heroes, four, last, mid = list(NAME) + [WOLF], list(NAME), STAGES[-1], STAGES[1]
    ranked = sorted(heroes, key=lambda h: -stage[h, last][2]["score"])
    def table_of(key, text):
        rows = {title(h): [start[h.split(',')[0]][key]] + [stage[h, n][2][key] for n in STAGES] for h in heroes}
        rows["Wolfgang, while he is a werewolf"] = [wolf_start[key]] + [stage[WOLF, n][2]["claws"][key] for n in STAGES]
        top = max(r[-1] for r in rows.values())
        out = [f"| {text} | Start | " + " | ".join(f"{n} cards" for n in STAGES) + f" | At {last} cards |", "|---|" + "---|" * (len(STAGES) + 2)]
        for name, r in sorted(rows.items(), key=lambda x: -x[1][-1]):
            out.append(f"| {pic('form', 'werewolf', 32) if 'while he is' in name else head(name.split(',')[0].lower())} **{name}** | " + " | ".join(f"{v:,.0f}" for v in r) + f" | {bar(r[-1], top)} |")
        return out
    def spread(key, n):
        order = sorted(four, key=lambda h: -stage[h, n][2][key])
        return order[0], order[-1], stage[order[0], n][2][key] / stage[order[-1], n][2][key]
    c, b = spread("crowd", mid), spread("boss", mid)
    main_skill = max({k for h in four for k in drop_all[h]}, key=lambda k: sum(drop_all[h].get(k, 0) for h in four))
    lost = [drop_all[h].get(main_skill, 0) * 100 for h in four]
    same = len({strongest[h][0] for h in four}) == 1
    gap = [strongest[h][2]["boss"] / stage[h, last][2]["boss"] for h in four]
    p = D["characters"]
    first = sorted(four, key=lambda h: -start[h]["crowd"])
    out = ["# Character balance", "", f"<!-- GENERATED by Tools/balance.py from numbers {stamp(BOX)}. Do not edit: change the numbers in the other pages, then run it again. -->", "",
           "How the characters compare when each one gets the best cards for them. A search tried thousands of combinations in a simulated fight that runs the mod's own code.", "",
           "## In short", "",
           f"- **At the start, against a crowd,** {NAME[first[0]]} deals {start[first[0]]['crowd']:.0f} damage per second and {NAME[first[-1]]} only {start[first[-1]]['crowd']:.0f}.",
           f"- **Against a crowd**, {NAME[c[0]]} is the strongest and {NAME[c[1]]} the weakest: {c[2]:.1f} times apart with {mid} cards.",
           f"- **Against one tough enemy**, {NAME[b[0]]} is the strongest and {NAME[b[1]]} the weakest: {b[2]:.1f} times apart with {mid} cards.",
           (f"- **With {last} perfect cards, everyone is strongest with the same weapon,** the {weapon_name(strongest['wilson'][0])}. " if same else f"- **With {last} perfect cards** the strongest weapon is not the same for everyone. ")
           + f"Against one enemy it does {min(gap):.1f} to {max(gap):.1f} times the damage of the character's own weapon.",
           f"- **One skill does most of the work:** without {skill(main_skill)}, those strongest builds lose {min(lost):.0f} to {max(lost):.0f}% of their damage." if min(lost) >= 50
           else f"- **No single skill decides it for everyone.** The biggest is {skill(main_skill)}: up to {max(lost):.0f}% of the damage of a strongest build that uses it.",
           "- **There is no true maximum:** common and rare skills stack without a limit.", "",
           "## Each character with their own weapon", "", "Damage per second. *Start* is the weapon at level 1 with nothing else. The other columns have it at its top level, with that many skill cards and everything from the Forge.", ""]
    out += table_of("crowd", "To a crowd") + [""] + table_of("boss", "To one tough enemy") + ["", "The tough enemy resists nothing. Against a Clockwork Knight or the Butcher Mole the type of the weapon counts as well: [damage types](damage_types.md)."]
    longest = {k: most(k) for k in ("anger_mismanagement", "moonlight_savings_time", "full_moon_subscription")}
    out += ["", f"*Playing for the werewolf* is the average of both forms: he is changed for up to {wolf_share({}) * 100:.0f}% of the time, or {wolf_share(longest) * 100:.0f}% with {listed(longest)}.", "", f"In spiders, {level_note()} for the whole team.", "", "## How much they survive", "",
            "| | Start | With everything from the Forge | What the character adds |", "|---|---|---|---|"]
    oath = p["passives"]["wurt"]
    adds = {"wilson": f"The beard after {D['characters']['passives']['wilson']['levels']} nights, already included; dying resets it. Beard Insurance survives one deadly hit per beard with {D['powerups']['powerups']['beard_insurance']['survive_health'] * 100:.0f}% health",
            "willow": f"Takes {D['damage_types']['character_resists']['willow']['resists']['fire'] * 100:.0f}% less fire damage", "wolfgang": f"More health from the start. The damage above is for a full stomach: at half or less he loses half of Berserk's extra damage, but not as a werewolf. As a werewolf he runs {p['forms']['werewolf']['speed_bonus'] * 100:.0f}% faster",
            "wurt": f"Heals {oath['oath_heal']} for every {oath['kills_per_heal']} kills, teammates close by too. His Halberd skills are under Staying alive",
            "winona": f"Nothing for herself: towers near her shoot {p['passives']['winona']['overtime_speed'] * 100:.0f}% faster, and Ballistas aim at what her Factory Arbalest hits. **No tower is counted in any table here**, so she is worth more than her own damage"}
    out += [f"| {head(h)} **{NAME[h]}** | {start_toughness(h):.0f} | {toughness(stage[h, last][2]):.0f} | {adds[h]} |" for h in sorted(four, key=lambda h: -toughness(stage[h, last][2]))]
    out += ["", "This is the damage that kills them from full health: health and armour together, without healing.", "", "## Staying alive in a crowd", "", "Health lost to bites and healed again, per second, standing in the middle of the crowd.", "",
            "| | Lost | Healed | Falls after |", "|---|---|---|---|"]
    def alive(name, r):
        net = r["taken"] - r["healed"]
        return f"| {name} | {r['taken']:.1f} | {r['healed']:.1f} | {'Holds out' if net <= 0 else 'More than 2 minutes' if r['max_health'] / net > 120 else format(r['max_health'] / net, '.0f') + ' seconds'} |"
    out += [alive(f"{NAME[h]}, at the start", start[h]) for h in four]
    out += [alive("**Wurt, at the start with one of each Halberd skill**", guarded[0]), alive("**Wurt, at the start with ten Halberd cards**", guarded[1])]
    out += [alive(f"{NAME[h]}, {mid} cards for damage", stage[h, mid][2]) for h in four] + [alive(f"**Wurt, {STAGES[0]} cards for damage and {sum(HALBERD.values())} Halberd cards**", guarded[2])]
    out += ["", "The Halberd skills matter most early and against tough monsters. Once a build kills everything at once, nothing is left to bite.", "", f"*Ten Halberd cards* are {listed(HALBERD)}.", "", "They only work in the full paladin set, so the last row wears the bascinet and Knight's Plate instead of the better armour from the Forge.", "", "## What the trait is worth", "", f"More damage than the same character without the trait, with their own weapon.", "", f"| | Trait | Crowd, at the start | Crowd, {mid} cards | One tough enemy, {mid} cards |", "|---|---|---|---|---|"]
    def more(a, b, key="crowd"):
        gain = a[key] / b[key] - 1
        return "No difference" if abs(gain) < 0.03 else f"{gain * 100:+.0f}%"
    out += [f"| {head(h)} {NAME[h]} | {pic('trait', h)} {p['passives'][h]['name']} | {more(start[h], plain[h])} | {more(stage[h, mid][2], without[h])} | {more(stage[h, mid][2], without[h], 'boss')} |" for h in four]
    out += ["", "Wilson's beard and Wurt's healing keep them alive instead; see the table above. Wolfgang's werewolf is not part of this.", "", "## The best cards for each character", "", "Some pictures were drawn for this mod. The others are DST's own art, shown from the [Don't Starve Wiki](https://dontstarve.wiki.gg/); art by Klei Entertainment.", ""]
    for h in ranked:
        who, (weapon, build, r) = h.split(",")[0], stage[h, last]
        worn = armour(who)
        out += [f"### {title(h)}", "", f"![{NAME[who]}]({WIKI.format("WinonaHead" if who == "winona" else NAME[who] + "_Head", HEADS[who])})", "", f"- **Weapon:** {pic('weapon', weapon, 48)} {weapon_name(weapon)}, level {top_level(weapon)}",
                f"- **Armour:** {' and '.join(pic('armour', x, 40) + ' ' + D['equipment']['armour'][x]['name'] for x in worn)}" + (" (the helmet can be made only once per team; the next best is the Football Helmet)" if "st_houndskull" in worn else ""),
                "- **Forge:** " + ", ".join(f"{pic('gear', k)} {g['name']}" for k, g in bought(weapon, who)) + ", all at level 3" + (f", and the {pic('gear', 'studded_collar')} {D['forge']['gear']['studded_collar']['name']}" if who == "wolfgang" else "")]
        out += [f"- **First {n} cards:** {listed(stage[h, n][1])}" for n in STAGES[:-1]]
        out += ["", f"| | With {last} cards | Copies | Tier | Damage lost without it |", "|---|---|---|---|---|"]
        for k, n in sorted(build.items(), key=lambda x: -drop[h].get(x[0], 0)):
            lost_here = "Adds safety, not damage" if k in ALWAYS.values() else f"{max(0, drop[h][k]) * 100:.0f}%"
            out.append(f"| {pic('skill', k, 40)} | {skill(k)} | {n} | {D['rarity']['skill_tiers'][k]['tier'].capitalize()} | {lost_here} |")
        out.append("")
        if h == WOLF:
            w, moon = p["forms"]["werewolf"], "full_moon_subscription" in build
            limit = D["powerups"]["powerups"]["full_moon_subscription"]["below_health"] if moon else w["below_health"]
            out += [f"He is a werewolf for up to {r['share'] * 100:.0f}% of the time, but only if he stays below {limit * 100:.0f}% health. "
                    f"While transformed he deals {r['claws']['crowd']:,.0f} to a crowd and {r['claws']['boss']:,.0f} to one enemy. His claws also hurt teammates and the fortress.", ""]
    out += [f"## The strongest builds with any weapon, {last} cards", "", "| | Weapon | Crowd | One tough enemy | Cards |", "|---|---|---|---|---|"]
    for h in sorted(heroes, key=lambda h: -strongest[h][2]["score"]):
        weapon, build, r = strongest[h]
        held = f"{pic('form', 'werewolf', 40)} Claws, and the {pic('weapon', weapon, 40)} {weapon_name(weapon)} before he changes" if h == WOLF else f"{pic('weapon', weapon, 40)} {weapon_name(weapon)}" + (" (own)" if weapon == own_weapon(h) else "")
        out.append(f"| {head(h)} **{title(h)}** | {held} | {r['crowd']:,.0f} | {r['boss']:,.0f} | {listed(build)} |")
    same_weapon, switched = ([h for h in heroes if (strongest[h][0] == own_weapon(h)) == own] for own in (True, False))
    out += ["", "How this fits the tables under *Each character with their own weapon*:", "", f"- **Same numbers:** {'; '.join(title(h) for h in same_weapon)}. Their own weapon is their strongest."] if same_weapon else [""]
    out += [f"- **{NAME[h]}** is {'stronger' if strongest[h][2]['score'] > stage[h, last][2]['score'] * 1.05 else 'about as strong'} with the {weapon_name(strongest[h][0])} {'than' if strongest[h][2]['score'] > stage[h, last][2]['score'] * 1.05 else 'as'} with the {weapon_name(own_weapon(h))}: {strongest[h][2]['crowd']:,.0f} instead of {stage[h, last][2]['crowd']:,.0f} to a crowd, and {strongest[h][2]['boss']:,.0f} instead of {stage[h, last][2]['boss']:,.0f} to one tough enemy." for h in switched]
    out += ["", f"They kill monsters as fast as about wave {same_as_wave(min(strongest[h][2]['kills'] for h in four))} would send them, if all of them came to one player.", "",
            "## Weapon by weapon", "", f"The best build found for each weapon with {last} cards, as a share of the character's strongest one. Crowd and tough enemy count the same. The werewolf fights only with his claws, so the weapons do not apply to him.", "",
            "| | | " + " | ".join(f"{head(h)} {title(h)}" for h in heroes) + " |", "|---|---|" + "---|" * len(heroes)]
    out.append(f"| {pic('form', 'werewolf', 40)} | Werewolf claws | " + " | ".join("100%" if h == WOLF else "–" for h in heroes) + " |")
    for w in sorted(D["weapons"]["weapons"], key=lambda w: -max(other[h].get(w, 0) / max(other[h].values()) for h in four)):
        cells = ["N/A" if h == WOLF else f"{other[h][w] / max(other[h].values()) * 100:.0f}%" if w in other[h] else "–" for h in heroes]
        out.append(f"| {pic('weapon', w, 40)} | {weapon_name(w)}{' (starting weapon)' if 'only' in D['weapons']['weapons'][w] else ''} | " + " | ".join(cells) + " |")
    out += ["", "## How it was worked out", "",
            f"- **Crowd:** {CROWD} monsters on all sides at all times, as strong and as mixed as in wave {WAVE}. They walk up, bite, get knocked back, and a killed one is replaced at once. Only damage a monster still had health for counts, so very strong builds level off: the monsters cannot reach them any faster.",
            "- **Tough enemy:** one monster two steps away that does not die. So close, all shots of a split gun hit it, but guns are at their weakest. It counts as a boss. Nothing that needs kills works here: Wolfgang's strength from kills and the Impatient War Horn.",
            "- **Wolfgang's backpack:** except at the start, he fights with 60 rocks in it, which alone gives him his full strength. Playing for the werewolf he has dropped them.",
            f"- **Werewolf:** he takes a hit every {BITE_EVERY} seconds while he waits for the change.",
            f"- **Best build:** the highest crowd damage times tough-enemy damage. From {mid} cards on, one card goes to Beard Insurance, and for Willow to Friendly Fire Department. They add safety, not damage.",
            "- **Left out:** towers, teammates and the Best-Friend Bracelets, dodging, food and the daily frog. When the Ember Fire Staff burns its user, the lost attack counts here but the lost health does not. The player stands still, so a real player with a short-range weapon does better by walking towards the monsters.",
            "- **Luck:** these players always get the card they want. Real ones get three random cards, so they end up well below this.",
            "- **Accuracy:** the results vary by a few percent, so treat differences below 5% as equal.", ""]
    (BOX / "review/character-balance.md").write_text("\n".join(out), encoding="utf-8", newline="\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", type=Path)
    ap.add_argument("--jobs", type=int, default=min(14, max(1, mp.cpu_count() - 4)))
    args = ap.parse_args()
    box, began = (args.target or active_sandbox()).resolve(), time.time()
    setup(box)
    heroes, four, last = list(NAME) + [WOLF], list(NAME), STAGES[-1]
    with mp.Pool(args.jobs, setup, (box,)) as pool:
        jobs = [(h, own_weapon(h), {}, False, n) for h in heroes for n in STAGES[:-1]]
        jobs = [(h, w, {}, False, CARDS) for h in heroes for w, x in D["weapons"]["weapons"].items() if (w == own_weapon(h) if h == WOLF else x.get("only", h) == h)] + jobs
        found = pool.map(search, jobs, chunksize=1)
        print(f"first search: {time.time() - began:.0f}s")
        other = {h: {f[1]: f[3] for f in found if f[0] == h and f[4] == CARDS} for h in heroes}
        again = [(h, w, b, True, n) for h, w, b, _, n in found if w == own_weapon(h) or w in sorted(other[h], key=other[h].get)[-2:]]
        better = pool.map(search, again, chunksize=1)
        print(f"swapped cards: {time.time() - began:.0f}s")
        builds = {(h, w, n): with_safety(h, b, n) for h, w, b, _, n in found + better}  # the better ones replace the first ones
        all_weapons = [k for k in builds if k[2] == CARDS]
        for (h, w, n), r in zip(all_weapons, pool.map(final, [(h, w, builds[h, w, n], {}) for h, w, n in all_weapons], chunksize=1)):
            other[h][w] = r["score"]  # the same fights as all the numbers in the document
        best = {h: max((w for hh, w, n in builds if hh == h and n == CARDS), key=other[h].get) for h in heroes}
        keys = list(dict.fromkeys([(h, own_weapon(h), n) for h in heroes for n in STAGES] + [(h, best[h], CARDS) for h in heroes]))
        less = [(key, k) for key in keys if key[2] == CARDS for k in builds[key]]
        todo = [(h, w, builds[h, w, n], {}) for h, w, n in keys] + [(h, own_weapon(h), {}, {"maxed": False}) for h in four] \
            + [(h, own_weapon(h), builds[h, own_weapon(h), STAGES[1]], {"trait": False}) for h in four] \
            + [(h, own_weapon(h), {}, {"maxed": False, "trait": False}) for h in four] \
            + [("wurt", "halberd", {**{k: 1 for k in HALBERD}, "generous_tithe": 1}, {"maxed": False}), ("wurt", "halberd", HALBERD, {"maxed": False}), ("wurt", "halberd", {**builds["wurt", "halberd", STAGES[0]], **HALBERD}, {}), ("wolfgang", own_weapon("wolfgang"), {}, {"maxed": False, "form": "werewolf"})] \
            + [(key[0], key[1], {a: n for a, n in builds[key].items() if a != k}, {}) for key, k in less]
        results = pool.map(final, todo, chunksize=2)
    full = dict(zip(keys, results))
    start, without, plain = (dict(zip(four, results[len(keys) + i * len(four):])) for i in (0, 1, 2))
    after = len(keys) + 3 * len(four)
    guarded, wolf_start = results[after:after + 3], results[after + 3]
    drops = {}
    for (key, k), r in zip(less, results[after + 4:]):
        drops.setdefault(key, {})[k] = 1 - r["score"] / full[key]["score"]
    stage = {(h, n): (own_weapon(h), builds[h, own_weapon(h), n], full[h, own_weapon(h), n]) for h in heroes for n in STAGES}
    strongest = {h: (best[h], builds[h, best[h], CARDS], full[h, best[h], CARDS]) for h in heroes}
    write(stage, strongest, other, start, wolf_start, without, plain, guarded, {h: drops[h, own_weapon(h), last] for h in heroes}, {h: drops[h, best[h], last] for h in heroes})
    print(f"wrote review/character-balance.md in {time.time() - began:.0f}s")


if __name__ == "__main__":
    main()
