#!/usr/bin/env python3
"""Generate the data benchmark report from the wiki-derived summaries.

Run after:
    python3 tools/wiki/factorio_dataset.py
    python3 tools/wiki/satisfactory_dataset.py
    python3 tools/wiki/dsp_dataset.py
    python3 tools/wiki/benchmark.py

Writes docs/research/04-data-benchmarks.md and data/wiki/benchmark.json.
"""
from __future__ import annotations

import json
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data" / "wiki"
OUT = ROOT / "docs" / "research" / "04-data-benchmarks.md"


def load(name: str) -> dict:
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def main() -> None:
    f = load("factorio_summary.json")
    s = load("satisfactory_summary.json")
    d = load("dsp_summary.json")

    # Factorio: separate technology infoboxes from physical prototypes.
    non_tech = {k: v for k, v in f["prototype_types"].items() if k not in ("technology", "recipe", "")}
    f_entities = sum(non_tech.values())
    item_like = ("item", "fluid", "ammo", "module", "capsule", "armor", "gun")
    f_items = sum(v for k, v in non_tech.items() if k in item_like)
    f_placeables = f_entities - f_items

    benchmark = {
        "generated": date.today().isoformat(),
        "sources": [f["source"], s["source"], d["source"]],
        "factorio": {
            "infobox_pages": f["infobox_pages"],
            "recipes": f["recipes"],
            "products": f["unique_products"],
            "technologies": f["prototype_types"].get("technology", 0),
            "physical_prototypes": f_entities,
            "item_like_prototypes": f_items,
            "placeable_prototypes": f_placeables,
            "avg_ingredients": f["avg_ingredients"],
            "median_ingredients": f["median_ingredients"],
            "p90_ingredients": f["p90_ingredients"],
            "max_ingredients": f["max_ingredients"],
            "max_depth": f["max_recipe_depth"],
            "median_depth": f["median_recipe_depth"],
        },
        "satisfactory": {
            "items": s["items"],
            "forms": s["forms"],
            "buildings": s["buildings"],
            "recipes_total": s["recipes_total"],
            "production_recipes": s["recipes_production"],
            "construction_recipes": s["recipes_build_gun"],
            "alternate_recipes": s["recipes_alternate"],
            "avg_ingredients": s["avg_ingredients"],
            "median_ingredients": s["median_ingredients"],
            "p90_ingredients": s["p90_ingredients"],
            "max_ingredients": s["max_ingredients"],
            "max_depth": s["max_recipe_depth"],
            "median_depth": s["median_recipe_depth"],
        },
        "dsp": {
            "items": d["items"],
            "recipes": d["recipes"],
            "explicit_recipes": d["explicit_recipes"],
            "technologies": d["technologies"],
            "avg_ingredients": d["avg_ingredients"],
            "median_ingredients": d["median_ingredients"],
            "p90_ingredients": d["p90_ingredients"],
            "max_ingredients": d["max_ingredients"],
            "max_depth": d["max_recipe_depth"],
            "median_depth": d["median_recipe_depth"],
        },
        "recommended_industeroids_envelope": {
            "items_and_resources": "120–170",
            "buildings_and_machines": "60–90",
            "recipes": "200–280 (including 20–30 alternates)",
            "technologies": "90–130",
            "raw_resources": "7–9",
            "median_ingredients": "3",
            "p90_ingredients": "4–5",
            "max_ingredients": "7",
            "recipe_depth": "8–12",
            "rationale": "Between DSP's lean 160 recipes and Factorio's 309, below Satisfactory's 865 (546 of which are construction recipes). Dense enough for optimization, small enough for a first release.",
        },
    }
    (DATA / "benchmark.json").write_text(json.dumps(benchmark, indent=2), encoding="utf-8")

    md = f"""# Stage 3 — Wiki Data Benchmarks

**Generated:** {benchmark['generated']}
**Scripts:** `tools/wiki/factorio_dataset.py`, `satisfactory_dataset.py`, `dsp_dataset.py`, `mediawiki.py`
**Derived data:** `data/wiki/*.json` (attributed summaries; raw caches are gitignored)

This is a **content-volume and recipe-shape benchmark**, not a claim about which game is better. Wiki data is community-maintained, includes expansion/experimental content differently per wiki, and is not identical to the shipping game's internal prototype counts. Use it to size Industeroids' content and to avoid accidentally building a 300-recipe game when the design needs 180.

---

## 1. Sources and method

| Game | Source | Method | License note |
|---|---|---|---|
| Factorio (2.0 + Space Age) | `wiki.factorio.com`, `Category:Infobox page` | Fetched 566 `Infobox:*` pages, parsed top-level template fields, parsed `recipe` / `space-age-recipe` strings into ingredient graphs | Wiki text CC BY-SA 3.0; Factorio (c) Wube |
| Satisfactory (1.1) | `satisfactory.wiki.gg`, `Template:DocsItems.json`, `DocsBuildings.json`, `DocsRecipes.json` | Read generated JSON modules, selected stable branch, normalized items/buildings/recipes | Wiki content CC BY-SA 4.0; Satisfactory (c) Coffee Stain |
| Dyson Sphere Program | `dyson-sphere-program.fandom.com`, `Module:Recipe/Data` | Parsed the generated Lua tables with targeted regexes for items, recipes, technologies | Wiki content CC BY-SA 3.0; DSP (c) Youthcat |

Known limitations:
- Factorio infoboxes include 224 technology pages and many entity variants; "physical prototypes" below is an approximate count.
- Satisfactory's 865 recipes include **546 build-gun construction recipes**; only 319 are production/other recipes. This is why raw recipe counts mislead.
- DSP recipe data includes explicit and implicit recipes; 14 are explicit alternates. Item count excludes some unreleased/disabled entries.
- Recipe "depth" uses longest-path for Factorio/DSP and **shortest-path from raw resources** for Satisfactory (because its byproduct network contains cycles). Cross-game depth comparisons are directional, not exact.

---

## 2. Content volume

| Metric | Factorio | Satisfactory | DSP | Industeroids target |
|---|---:|---:|---:|---:|
| Distinct items / resources | ~{f_items} item/fluid/equipment prototypes | {s['items']} items | {d['items']} items | **120–170** |
| Placeable buildings / machines | ~{f_placeables} placeable/entity prototypes | {s['buildings']} building variants | (included above) | **60–90** |
| Total recipes | {f['recipes']} | {s['recipes_total']} | {d['recipes']} | **200–280** |
| Production recipes (excl. construction) | {f['recipes']} | {s['recipes_production']} | {d['recipes']} | **180–240** |
| Construction recipes | (included) | {s['recipes_build_gun']} | (included) | **40–60** |
| Alternate recipes | 17 (Space Age variants) | {s['recipes_alternate']} | {d['explicit_recipes']} | **20–30** |
| Technologies | {f['prototype_types'].get('technology', 0)} | (tiers/milestones) | {d['technologies']} | **90–130** |

### Interpretation

- **Satisfactory's apparent recipe count is inflated by construction.** 546 of 865 recipes are "place this building" recipes. Its actual production graph is ~319 recipes for 196 items, with a median of 2 steps from raw. The game feels huge because of *space, scale, and building variety*, not because the recipe graph is wide.
- **DSP is lean but deep enough.** 160 recipes for 173 items, median depth 4, max 11. Its complexity comes from scale and logistics (many machines, many planets), not from hundreds of intermediates.
- **Factorio is the density outlier.** 309 recipes, 265 products, median 4 steps, max 13. The same intermediate (steel, processing units, circuits) is reused across dozens of recipes, creating shared demand and spaghetti pressure.

**Industeroids should target the DSP/Factorio middle, not Satisfactory's construction count.** A first-release graph of ~220 recipes and ~140 items gives 30–80 hours of authored progression while remaining tunable by a small team.

---

## 3. Recipe shape

| Metric | Factorio | Satisfactory | DSP | Industeroids target |
|---|---:|---:|---:|---:|
| Mean ingredients per recipe | {f['avg_ingredients']} | {s['avg_ingredients']} | {d['avg_ingredients']} | **3.0** |
| Median ingredients | {f['median_ingredients']} | {s['median_ingredients']} | {d['median_ingredients']} | **3** |
| 90th percentile ingredients | {f['p90_ingredients']} | {s['p90_ingredients']} | {d['p90_ingredients']} | **4–5** |
| Max ingredients | {f['max_ingredients']} | {s['max_ingredients']} | {d['max_ingredients']} | **7** |
| Median chain depth | {f['median_recipe_depth']} | {s['median_recipe_depth']} | {d['median_recipe_depth']} | **5** |
| Max chain depth | {f['max_recipe_depth']} | {s['max_recipe_depth']} | {d['max_recipe_depth']} | **8–12** |

**Design read:** Satisfactory's many 1–2 input recipes keep each building legible; the complexity lives in *routing and scale*. Factorio/DSP make each step denser and reuse intermediates heavily. Industeroids should use **shallow-per-machine, deep-per-chain** design: most machines take 1–3 inputs, while a handful of "backbone" chains (steel, electronics, volatiles) run 8–12 steps.

---

## 4. Universal intermediates (the "shared demand" engine)

Most-used ingredients by recipe count:

**Factorio:** {', '.join(f'{n} ({c})' for n, c in f['top_used_ingredients'][:8])}

**Satisfactory:** {', '.join(f'{n} ({c})' for n, c in s['top_used_ingredients'][:8])}

**DSP:** {', '.join(f'{n} ({c})' for n, c in d['top_used_ingredients'][:8])}

**Design read:** every successful game has 4–8 backbone intermediates used by dozens of recipes. They create:
- shared demand that rewards overproduction,
- a reason to build trains/drones/belts between specialized areas,
- a visible "industrial spine" players can recognize in their factory.

Industeroids should define **5 backbone materials** early: structural alloy, conductive metal, volatiles/polymers, refractory/ceramic, and a late-game exotic. Every branch should consume at least two of them.

---

## 5. Recommended Industeroids content envelope

| Dimension | Recommendation | Why |
|---|---|---|
| Items/resources | 120–170 | Enough for specialization and alternates; below Factorio's sprawl |
| Machines/buildings | 60–90 | 12–16 functional families × 4–6 tiers/variants, plus logistics and décor |
| Recipes | 200–280 | ~180 production + ~40 construction + ~20–30 alternates |
| Techs | 90–130 | 8 eras × 12–16 nodes, with ~20 optional side branches |
| Raw resources | 7–9 | Enough for biome identity; few enough to learn |
| Backbone intermediates | 5–6 | Shared demand and logistics drama |
| Max chain depth | 8–12 | Deep enough to plan, short enough to debug |
| Median ingredients | 3 | Legible per machine, combinable into complex lines |
| Session-to-first-automation | 20–30 min | The genre's onboarding promise |
| Session-to-first-megastructure | 8–15 h | A visible mid-game "wow" |

These are **targets, not laws**. The vertical slice should prove 8–10 items, 12–15 machines, 25–35 recipes, and one 6-step chain before content scaling begins.

---

## 6. Reproducibility

```bash
python3 tools/wiki/factorio_dataset.py
python3 tools/wiki/satisfactory_dataset.py
python3 tools/wiki/dsp_dataset.py
python3 tools/wiki/benchmark.py
```

Raw responses are cached under `raw/wiki/` (gitignored). Derived JSON in `data/wiki/` is committed so the report can be reviewed without network access. Re-running with `--refresh` on the `MediaWiki` class (or deleting the cache) updates the snapshot; record the date in the commit message when you do.

*Attribution: all game names and wiki content belong to their respective owners. This report contains derived statistics only.*
"""
    OUT.write_text(md, encoding="utf-8")
    print(f"wrote {OUT} and {DATA / 'benchmark.json'}")


if __name__ == "__main__":
    main()
