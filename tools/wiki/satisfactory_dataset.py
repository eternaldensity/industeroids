#!/usr/bin/env python3
"""Extract Satisfactory item, building, and recipe data from wiki JSON modules.

The Satisfactory wiki stores generated game data in three JSON pages:
    Template:DocsItems.json
    Template:DocsBuildings.json
    Template:DocsRecipes.json

We normalize the stable branch into compact records and compute content-volume
and recipe-graph statistics. Data is derived from the community wiki; Satisfactory
is (c) Coffee Stain Studios.

Outputs:
    data/wiki/satisfactory_recipes.json
    data/wiki/satisfactory_summary.json
"""
from __future__ import annotations

import json
import statistics
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mediawiki import MediaWiki  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data" / "wiki"


def stable_entry(value):
    """Wiki JSON maps className -> list of branch objects."""
    if isinstance(value, list):
        for item in value:
            if item.get("stable"):
                return item
        return value[0] if value else None
    return value


def main() -> None:
    wiki = MediaWiki("satisfactory")
    items_raw = json.loads(wiki.raw_page("Template:DocsItems.json"))
    buildings_raw = json.loads(wiki.raw_page("Template:DocsBuildings.json"))
    recipes_raw = json.loads(wiki.raw_page("Template:DocsRecipes.json"))

    items = {}
    for key, value in items_raw.items():
        entry = stable_entry(value)
        if entry:
            items[key] = {
                "name": entry.get("name", key),
                "stack_size": entry.get("stackSize"),
                "sink_points": entry.get("sinkPoints"),
                "form": entry.get("form", "solid"),
                "energy": entry.get("energy"),
            }
    buildings = {}
    for key, value in buildings_raw.items():
        entry = stable_entry(value)
        if entry:
            buildings[key] = {
                "name": entry.get("name", key),
                "size_width": entry.get("size_width"),
                "size_length": entry.get("size_length"),
                "size_height": entry.get("size_height"),
                "power_usage": entry.get("powerUsage"),
                "power_generated": entry.get("powerGenerated"),
            }

    recipes = []
    for key, value in recipes_raw.items():
        entry = stable_entry(value)
        if not entry or not entry.get("products"):
            continue
        ingredients = [
            {"item": items.get(i["item"], {}).get("name", i["item"]), "class": i["item"], "amount": i["amount"]}
            for i in entry.get("ingredients", [])
        ]
        products = [
            {"item": items.get(p["item"], {}).get("name", p["item"]), "class": p["item"], "amount": p["amount"]}
            for p in entry.get("products", [])
        ]
        recipes.append({
            "name": entry.get("name", key),
            "time_s": entry.get("duration"),
            "ingredients": ingredients,
            "products": products,
            "produced_in": [buildings.get(b, {}).get("name", b) for b in entry.get("producedIn", [])],
            "alternate": bool(entry.get("alternate")),
            "in_build_gun": bool(entry.get("inBuildGun")),
            "unlocked_by": entry.get("unlockedBy", ""),
            "temp": key.startswith("TempRecipe_"),
        })

    graph: dict[str, list[str]] = {}
    primary: dict[str, str] = {}
    for r in recipes:
        if r["temp"]:
            continue
        for p in r["products"]:
            graph.setdefault(p["item"], [])
            graph[p["item"]].extend(i["item"] for i in r["ingredients"])
        if not r["alternate"] and r["products"]:
            primary.setdefault(r["products"][0]["item"], r["name"])

    # Shortest-path "tier" from known raw resources. Longest-path depth is
    # meaningless here because many recipes have byproducts and form cycles.
    raw_names = {
        "Iron Ore", "Copper Ore", "Limestone", "Coal", "Crude Oil", "Caterium Ore",
        "Raw Quartz", "Sulfur", "Bauxite", "SAM", "Uranium", "Water", "Nitrogen Gas",
    }
    depth: dict[str, int] = {name: 0 for name in raw_names}
    from collections import deque
    queue = deque(depth)
    reverse: dict[str, list[str]] = {}
    for product, ingredients in graph.items():
        for ing in ingredients:
            reverse.setdefault(ing, []).append(product)
    while queue:
        node = queue.popleft()
        for nxt in reverse.get(node, []):
            if nxt not in depth:
                depth[nxt] = depth[node] + 1
                queue.append(nxt)

    input_counts = [len(r["ingredients"]) for r in recipes]
    raw_like = sorted(set(i["item"] for r in recipes for i in r["ingredients"]) - set(graph))
    alt = [r for r in recipes if r["alternate"]]
    forms = Counter(i["form"] for i in items.values())
    summary = {
        "source": "https://satisfactory.wiki.gg (Template:DocsItems.json, DocsBuildings.json, DocsRecipes.json)",
        "license": "Wiki content CC BY-SA 4.0; Satisfactory is (c) Coffee Stain Studios",
        "items": len(items),
        "forms": dict(forms),
        "buildings": len(buildings),
        "recipes_total": len(recipes),
        "recipes_alternate": len(alt),
        "recipes_non_alternate": len(recipes) - len(alt),
        "recipes_build_gun": sum(1 for r in recipes if r["in_build_gun"]),
        "recipes_production": sum(1 for r in recipes if not r["in_build_gun"]),
        "raw_inputs_not_produced": len(raw_like),
        "avg_ingredients": round(statistics.mean(input_counts), 2),
        "median_ingredients": statistics.median(input_counts),
        "p90_ingredients": sorted(input_counts)[int(len(input_counts) * 0.9)],
        "max_ingredients": max(input_counts),
        "max_recipe_depth": max(depth.values()),
        "median_recipe_depth": statistics.median(depth.values()),
        "craftable_products": len(primary),
        "top_used_ingredients": Counter(i["item"] for r in recipes for i in r["ingredients"]).most_common(20),
        "power_buildings": sum(1 for b in buildings.values() if b["power_usage"] not in (None, 0, "0")),
        "raw_inputs": raw_like,
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "satisfactory_recipes.json").write_text(json.dumps({
        "meta": {"source": summary["source"], "license": summary["license"], "fetched": "2026-11-24"},
        "recipes": recipes,
    }, indent=1, ensure_ascii=False), encoding="utf-8")
    (OUT / "satisfactory_summary.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(summary, indent=2)[:3000])


if __name__ == "__main__":
    main()
