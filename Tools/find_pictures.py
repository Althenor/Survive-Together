"""Finds a picture on the Don't Starve Wiki for everything in the manifests that uses DST's own art, and writes the links to
<sandbox>/art/pictures.json. Tools/build_defs.py shows them on the review pages. Run it after adding an item that uses DST art.

Usage: python Tools/find_pictures.py "<path to Don't Starve Together>"

The pictures are linked, not copied: the art is Klei's. Names come from the installed game. Needs an internet connection.
"""
import json
import re
import sys
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

from bench_lua import active_sandbox

API = "https://dontstarve.wiki.gg/api.php?"
# Where the wiki's picture has another name than the item
TITLES = {"hermithouse_laundry_socks": "Stockings", "wateringcan": "Watering Can", "winona_catapult_item": "Winona's Catapult",
          "treasurechest": "Chest", "dragonflychest": "Scaled Chest", "head_wilson": "Wilson Head", "head_willow": "Willow Head", "head_wolfgang": "Wolfgang Head", "head_wurt": "Wurt Head", "head_winona": "WinonaHead", "spider": "Spider", "spider_spitter": "Spitter", "spider_hider": "Cave Spider", "firehound": "Red Hound", "rook": "Clockwork Rook", "eyeofterror": "Eye of Terror Phase 1", "rook_nightmare": "Damaged Rook", "spiderqueen": "Spider Queen", "warg": "Varg", "crawling_horror": "Crawling Horror", "spider_warrior": "Spider Warrior", "hound": "Hound", "knight": "Clockwork Knight", "mole": "Moleworm"}


def game_names(dst):
    """{prefab: name} from the game's own list."""
    with zipfile.ZipFile(dst / "data/databundles/scripts.zip") as z:
        text = z.read("scripts/strings.lua").decode("utf-8", "ignore")
    start = re.search(r"^\s*NAMES\s*=\s*$", text, re.M).end()
    end = text.index("\n    },", start)
    return {m[1].lower(): m[2] for m in re.finditer(r'^\s*([A-Z0-9_]+)\s*=\s*"([^"]*)"', text[start:end], re.M)}


def wanted(box):
    """{id: name in our manifests or None} of everything drawn by Klei."""
    load = lambda n: json.loads((box / "manifests" / f"{n}.json").read_text(encoding="utf-8"))
    ids = {}
    for name, group in (("powerups", "powerups"), ("forge", "gear"), ("weapons", "weapons"), ("weapons", "tools"), ("characters", "passives"), ("characters", "forms")):
        ids.update({x["icon"]: None for x in load(name)[group].values() if "icon" in x})
    for name, group in (("materials", "materials"), ("equipment", "armour"), ("equipment", "candidates"), ("market", "goods"), ("wave_plan", "new_monsters"), ("wave_plan", "bosses")):
        ids.update({k: x["name"] for k, x in load(name)[group].items()})
    ids.update({k: None for k in TITLES})
    return {k: v for k, v in ids.items() if not k.startswith("st_")}  # st_: our own drawings


def links(titles):
    """{title: link} for the pictures the wiki has."""
    out = {}
    for i in range(0, len(titles), 50):
        query = urllib.parse.urlencode({"action": "query", "titles": "|".join(f"File:{t}.png" for t in titles[i:i + 50]), "prop": "imageinfo",
                                        "iiprop": "url", "iiurlheight": 64, "format": "json"})
        request = urllib.request.Request(API + query, headers={"User-Agent": "picture-link-checker/1.0"})
        for page in json.load(urllib.request.urlopen(request, timeout=30))["query"]["pages"].values():
            if "imageinfo" in page:
                out[page["title"][5:-4]] = page["imageinfo"][0]["thumburl"]
    return out


def main():
    box, names = active_sandbox(), game_names(Path(sys.argv[1]))
    tries = {k: [t for t in (TITLES.get(k), names.get(k), own) if t] for k, own in wanted(box).items()}
    found = links(sorted({t for v in tries.values() for t in v}))
    result = {k: next((found[t] for t in v if t in found), None) for k, v in sorted(tries.items())}
    (box / "art/pictures.json").write_text(json.dumps({k: v for k, v in result.items() if v}, indent=2) + "\n", encoding="utf-8", newline="\n")
    missing = [f"{k} {tries[k]}" for k, v in result.items() if not v]
    print(f"{len(result) - len(missing)} pictures linked" + (", none found for: " + "; ".join(missing) if missing else ""))


if __name__ == "__main__":
    main()
