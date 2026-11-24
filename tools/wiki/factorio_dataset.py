#!/usr/bin/env python3
"""Extract Factorio item/building infoboxes and recipe graph statistics.

The Factorio wiki stores one ``Infobox:<name>`` page per prototype. We read the
``Category:Infobox page`` members, batch-fetch their wikitext, and parse the
top-level infobox fields. No game files are read or redistributed; this is a
derived statistical summary of community-maintained wiki data.

Outputs:
    data/wiki/factorio.json          normalized infobox records
    data/wiki/factorio_summary.json  content-volume and recipe-graph metrics
"""
from __future__ import annotations

import json
import statistics
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mediawiki import MediaWiki, parse_factorio_recipe, parse_infobox, split_list  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data" / "wiki"


def graph_depth(recipes: dict[str, list[str]]) -> tuple[dict[str, int], list[str]]:
    """Longest recipe chain length, guarding against cycles. Returns depth + cycles."""
    depth: dict[str, int] = {}
    visiting: set[str] = set()
    cycles: list[str] = []

    def visit(node: str) -> int:
        if node in depth:
            return depth[node]
        if node in visiting:
            cycles.append(node)
            return 0
        if node not in recipes:
            depth[node] = 0
            return 0
        visiting.add(node)
        best = 0
        for ing in recipes[node]:
            best = max(best, visit(ing) + 1)
        visiting.discard(node)
        depth[node] = best
        return best

    for node in list(recipes):
        visit(node)
    return depth, cycles


def main() -> None:
    wiki = MediaWiki("factorio")
    titles = wiki.category_members("Infobox page", namespace=3002)
    print(f"infobox pages: {len(titles)}")
    pages = wiki.pages_wikitext(titles, chunk=40)
    print(f"fetched wikitext: {len(pages)}")

    records = []
    for title, text in pages.items():
        info = parse_infobox(text)
        if not info:
            continue
        name = title.split(":", 1)[1] if title.startswith("Infobox:") else title
        rec = {
            "name": name,
            "prototype_type": info.get("prototype-type", ""),
            "category": info.get("category", ""),
            "internal_name": info.get("internal-name", ""),
            "stack_size": info.get("stack-size", ""),
            "recipe_raw": info.get("recipe", ""),
            "space_age_recipe_raw": info.get("space-age-recipe", ""),
            "producers": split_list(info.get("producers", "")),
            "consumers": split_list(info.get("consumers", "")),
            "required_technologies": split_list(info.get("required-technologies", "")),
        }
        base = parse_factorio_recipe(rec["recipe_raw"])
        sa = parse_factorio_recipe(rec["space_age_recipe_raw"])
        rec["recipe"] = base
        rec["space_age_recipe"] = sa
        records.append(rec)

    by_type = Counter(r["prototype_type"] for r in records)
    by_category = Counter(r["category"] for r in records if r["category"])

    recipes: dict[str, list[str]] = {}
    recipe_rows = []
    for r in records:
        for key, rec in (("base", r["recipe"]), ("space_age", r["space_age_recipe"])):
            if not rec:
                continue
            outputs = rec["outputs"] or [(r["name"], 1.0)]
            for out_name, out_qty in outputs:
                recipes.setdefault(out_name, [])
                recipes[out_name].extend(name for name, _ in rec["inputs"])
                recipe_rows.append({
                    "variant": key,
                    "product": out_name,
                    "output_qty": out_qty,
                    "time_s": rec["time"],
                    "inputs": rec["inputs"],
                    "producers": r["producers"],
                })

    depth, cycles = graph_depth(recipes)
    ingredients = [len(r["inputs"]) for r in recipe_rows]
    uses = Counter()
    for r in recipe_rows:
        for name, _ in r["inputs"]:
            uses[name] += 1

    summary = {
        "source": "https://wiki.factorio.com (Category:Infobox page)",
        "license": "Wiki text CC BY-SA 3.0; Factorio is (c) Wube Software",
        "infobox_pages": len(records),
        "prototype_types": dict(by_type.most_common()),
        "categories": dict(by_category.most_common(30)),
        "recipes": len(recipe_rows),
        "unique_products": len(recipes),
        "raw_or_recipe_less_products": len(recipes) - sum(1 for r in records if r["recipe"] or r["space_age_recipe"]),
        "avg_ingredients": round(statistics.mean(ingredients), 2) if ingredients else 0,
        "median_ingredients": statistics.median(ingredients) if ingredients else 0,
        "p90_ingredients": sorted(ingredients)[int(len(ingredients) * 0.9)] if ingredients else 0,
        "max_ingredients": max(ingredients) if ingredients else 0,
        "max_recipe_depth": max(depth.values()) if depth else 0,
        "median_recipe_depth": statistics.median(depth.values()) if depth else 0,
        "top_used_ingredients": uses.most_common(20),
        "cycle_nodes": sorted(set(cycles))[:20],
        "space_age_recipes": sum(1 for r in records if r["space_age_recipe"]),
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "factorio.json").write_text(json.dumps({
        "meta": {"source": summary["source"], "license": summary["license"], "fetched": "2026-11-24"},
        "records": records,
        "recipes": recipe_rows,
    }, indent=1, ensure_ascii=False), encoding="utf-8")
    (OUT / "factorio_summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2)[:3000])


if __name__ == "__main__":
    main()
