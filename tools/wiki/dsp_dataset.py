#!/usr/bin/env python3
"""Extract Dyson Sphere Program item/recipe data from the wiki's Lua data module.

The DSP wiki generates ``Module:Recipe/Data`` from the game's Unity resources.
The module contains readable Lua tables; we use targeted regexes rather than a
full Lua interpreter. This is sufficient for content-volume and recipe-graph
statistics, not a canonical game database.

Outputs:
    data/wiki/dsp_summary.json
    data/wiki/dsp_recipes.json

Dyson Sphere Program is (c) Youthcat Studio / Gamera Game. Wiki data is
community-maintained under the wiki's license.
"""
from __future__ import annotations

import json
import re
import statistics
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mediawiki import MediaWiki  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data" / "wiki"


def section(text: str, start_marker: str, end_marker: str) -> str:
    start = text.find(start_marker)
    end = text.find(end_marker, start + len(start_marker))
    if start < 0 or end < 0:
        raise ValueError(f"could not find section {start_marker!r} .. {end_marker!r}")
    return text[start + len(start_marker):end]


def id_list(raw: str) -> list[tuple[int, int]]:
    nums = [int(n) for n in re.findall(r"-?\d+", raw)]
    return [(nums[i], nums[i + 1]) for i in range(0, len(nums) - 1, 2)]


def main() -> None:
    wiki = MediaWiki("dsp")
    text = wiki.page_wikitext("Module:Recipe/Data")

    item_text = section(text, "items = {", "game_recipes = {")
    items: dict[int, dict] = {}
    for m in re.finditer(r"\[(\d+)\] = \{(.*?)\n    \},", item_text, re.S):
        iid = int(m.group(1))
        body = m.group(2)
        name = re.search(r"name='([^']*)'", body)
        typ = re.search(r"type='([^']*)'", body)
        stack = re.search(r"stack_size=(\d+)", body)
        if name:
            items[iid] = {
                "id": iid,
                "name": name.group(1),
                "type": typ.group(1) if typ else "",
                "stack_size": int(stack.group(1)) if stack else None,
            }

    recipe_text = text[text.find("game_recipes = {"):text.find("game_techs = {")]
    raw_recipes = []
    for m in re.finditer(r"\{\s*id=(\d+),(.*?)\n    \}", recipe_text, re.S):
        rid, body = int(m.group(1)), m.group(2)
        name = re.search(r"name='([^']*)'", body)
        typ = re.search(r"type='([^']*)'", body)
        outputs = re.search(r"outputs=\{([^}]*)\}", body)
        inputs = re.search(r"inputs=\{([^}]*)\}", body)
        seconds = re.search(r"seconds=([\d.]+)", body)
        if not outputs:
            continue
        raw_recipes.append({
            "id": rid,
            "name": name.group(1) if name else f"recipe {rid}",
            "type": typ.group(1) if typ else "",
            "outputs": id_list(outputs.group(1)),
            "inputs": id_list(inputs.group(1)) if inputs else [],
            "seconds": float(seconds.group(1)) if seconds else 0.0,
            "explicit": "explicit=true" in body,
        })

    def item_name(iid: int) -> str:
        return items.get(iid, {}).get("name", f"#{iid}")

    recipes = []
    for r in raw_recipes:
        recipes.append({
            "name": r["name"],
            "type": r["type"],
            "time_s": r["seconds"],
            "explicit": r["explicit"],
            "inputs": [{"item": item_name(i), "amount": c} for i, c in r["inputs"]],
            "products": [{"item": item_name(i), "amount": c} for i, c in r["outputs"]],
        })

    graph: dict[str, list[str]] = {}
    for r in recipes:
        for p in r["products"]:
            graph.setdefault(p["item"], [])
            graph[p["item"]].extend(i["item"] for i in r["inputs"])

    depth: dict[str, int] = {}
    visiting: set[str] = set()

    def visit(node: str) -> int:
        if node in depth:
            return depth[node]
        if node in visiting or node not in graph:
            depth[node] = 0
            return 0
        visiting.add(node)
        best = max((visit(i) + 1 for i in graph[node]), default=0)
        visiting.discard(node)
        depth[node] = best
        return best

    for node in list(graph):
        visit(node)

    tech_count = len(re.findall(r"\n        id=\d+,\n        name=", text[text.find("game_techs = {"):]))
    counts = [len(r["inputs"]) for r in recipes]
    summary = {
        "source": "https://dyson-sphere-program.fandom.com (Module:Recipe/Data)",
        "license": "Wiki content CC BY-SA 3.0; DSP is (c) Youthcat Studio",
        "items": len(items),
        "item_types": dict(Counter(i["type"] for i in items.values()).most_common()),
        "recipes": len(recipes),
        "explicit_recipes": sum(1 for r in recipes if r["explicit"]),
        "recipe_types": dict(Counter(r["type"] for r in recipes).most_common()),
        "technologies": tech_count,
        "avg_ingredients": round(statistics.mean(counts), 2),
        "median_ingredients": statistics.median(counts),
        "p90_ingredients": sorted(counts)[int(len(counts) * 0.9)],
        "max_ingredients": max(counts),
        "max_recipe_depth": max(depth.values()),
        "median_recipe_depth": statistics.median(depth.values()),
        "top_used_ingredients": Counter(i["item"] for r in recipes for i in r["inputs"]).most_common(15),
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "dsp_recipes.json").write_text(json.dumps({
        "meta": {"source": summary["source"], "license": summary["license"], "fetched": "2026-11-24"},
        "recipes": recipes,
    }, indent=1, ensure_ascii=False), encoding="utf-8")
    (OUT / "dsp_summary.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(summary, indent=2)[:3000])


if __name__ == "__main__":
    main()
