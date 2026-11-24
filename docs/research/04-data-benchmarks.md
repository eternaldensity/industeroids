# Stage 3 — Wiki Data Benchmarks

**Generated:** 2026-11-24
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
| Distinct items / resources | ~135 item/fluid/equipment prototypes | 196 items | 173 items | **120–170** |
| Placeable buildings / machines | ~162 placeable/entity prototypes | 485 building variants | (included above) | **60–90** |
| Total recipes | 309 | 865 | 160 | **200–280** |
| Production recipes (excl. construction) | 309 | 319 | 160 | **180–240** |
| Construction recipes | (included) | 546 | (included) | **40–60** |
| Alternate recipes | 17 (Space Age variants) | 108 | 14 | **20–30** |
| Technologies | 224 | (tiers/milestones) | 306 | **90–130** |

### Interpretation

- **Satisfactory's apparent recipe count is inflated by construction.** 546 of 865 recipes are "place this building" recipes. Its actual production graph is ~319 recipes for 196 items, with a median of 2 steps from raw. The game feels huge because of *space, scale, and building variety*, not because the recipe graph is wide.
- **DSP is lean but deep enough.** 160 recipes for 173 items, median depth 4, max 11. Its complexity comes from scale and logistics (many machines, many planets), not from hundreds of intermediates.
- **Factorio is the density outlier.** 309 recipes, 265 products, median 4 steps, max 13. The same intermediate (steel, processing units, circuits) is reused across dozens of recipes, creating shared demand and spaghetti pressure.

**Industeroids should target the DSP/Factorio middle, not Satisfactory's construction count.** A first-release graph of ~220 recipes and ~140 items gives 30–80 hours of authored progression while remaining tunable by a small team.

---

## 3. Recipe shape

| Metric | Factorio | Satisfactory | DSP | Industeroids target |
|---|---:|---:|---:|---:|
| Mean ingredients per recipe | 2.68 | 1.75 | 2.73 | **3.0** |
| Median ingredients | 3 | 1 | 3.0 | **3** |
| 90th percentile ingredients | 4 | 3 | 4 | **4–5** |
| Max ingredients | 8 | 6 | 6 | **7** |
| Median chain depth | 4 | 2 | 4.0 | **5** |
| Max chain depth | 13 | 5 | 11 | **8–12** |

**Design read:** Satisfactory's many 1–2 input recipes keep each building legible; the complexity lives in *routing and scale*. Factorio/DSP make each step denser and reuse intermediates heavily. Industeroids should use **shallow-per-machine, deep-per-chain** design: most machines take 1–3 inputs, while a handful of "backbone" chains (steel, electronics, volatiles) run 8–12 steps.

---

## 4. Universal intermediates (the "shared demand" engine)

Most-used ingredients by recipe count:

**Factorio:** Steel plate (73), Processing unit (53), Electronic circuit (51), Iron gear wheel (42), Advanced circuit (42), Iron plate (40), Copper plate (17), Copper cable (15)

**Satisfactory:** Concrete (376), Iron Plate (67), Iron Rod (59), Steel Beam (44), Wire (32), Steel Pipe (32), Reinforced Iron Plate (30), Copper Sheet (30)

**DSP:** Iron Ingot (25), Processor (25), Circuit Board (25), Steel (22), Super-Magnetic Ring (18), Titanium Alloy (16), Copper Ingot (13), Magnetic Coil (12)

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
