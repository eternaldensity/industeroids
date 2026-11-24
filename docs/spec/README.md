# Industeroids — Game Specification

**Version:** 0.1.1 (reviewed first draft)
**Date:** 2026-11-24
**Status:** Ready for review; not yet implementation-locked.

> **The rock is the factory. The factory has mass.**

This directory contains the implementation-oriented specification for **Industeroids**, a first-person asteroid mining, factory-building, and space-logistics game built with **Godot 4.5+**, **Blender**, and **ComfyUI**.

## Reading order

1. `00-vision.md` — high concept, setting, pillars, audience, success criteria.
2. `01-core-loop.md` — loops, pacing, failure, onboarding.
3. `02-world-and-asteroids.md` — belt, generation, voxel representation, hazards.
4. `03-mining-and-construction.md` — tools, mass, structure, build grammar.
5. `04-industry.md` — recipes, machines, power, heat, fluids, ratios.
6. `05-logistics.md` — belts, drones, ships, stations, orbital windows.
7. `06-progression-and-economy.md` — tech, licenses, contracts, market, charters.
8. `07-experience.md` — UI/UX, accessibility, art, audio, narrative, co-op, modding.
9. `08-content-plan.md` — launch content matrix, post-launch.
10. `09-technology.md` — Godot architecture, data, save, multiplayer, performance.
11. `10-production.md` — team, schedule, budget, Blender/ComfyUI, risks.
12. `11-numbers-audit.md` — constants, formulas, corrections, tunables.
13. `99-references.md` — sources, glossary, provenance, decision log.

Research inputs are in `../research/`; derived data is in `../../data/`.

## Numbers at a glance

| Thing | Value |
|---|---|
| Perspective | First-person 3D |
| Players | 1–4 co-op |
| Engine | Godot 4.7+ (Forward+), Rust GDExtension (godot-rust) |
| Platform | Windows/Linux, Steam Deck Verified |
| Price | $29.99 |
| Campaign | 40–80 h; 8 charters; 6 sectors; 3 endings |
| Long tail | Endless Belt, blueprints, mods, co-op |
| Asteroid radius | 20–150 m (typical 25–120 m) |
| Voxel | 0.5 m gameplay; 16³ bricks; LOD 1/2/4 m |
| Resource unit | 1 u = 50 kg |
| Belts | 240 / 720 / 1,800 / 3,600 u/min |
| Hand drill | 120 u/min |
| Mining rig | 600 u/min |
| Player cargo | 100 u (5 t) standard; 200 u upgraded |
| Items | 120–170 (target 150) |
| Machines | 60–90 (target 75) |
| Recipes | 200–280 (target 245) |
| Technologies | 90–130 (target 110) |
| Raw resources | 15 (8 families) |
| Backbone intermediates | 5 |
| Max chain depth | 8–12 |
| Contracts | 12 story + 40 templates |
| Vugs | 12 |
| Tech eras | 8 |
| Time acceleration | 1× / 10× / 60×; offline 8 h |
| Save size | ≤50 MB for 100 h |
| Perf target | 1080p60 min spec; 1440p60 recommended |

## What is locked vs. tunable

**Locked (design identity):**
- First-person carve/build/mass loop.
- Finite claims and diegetic charters.
- Coarse structural simulation with telegraphing.
- 1–4 co-op.
- Data-driven content and mod API.
- No hunger/thirst, no PvP, no forced prestige.

**Tunable (balance/production):**
- Exact ore budgets, recipe times, power/heat numbers, market prices.
- Asteroid sizes, sector counts, content counts within the envelope.
- Difficulty multipliers, offline cap, prestige formula.
- Art/audio specifics, story beats, faction names (within tone).

## How to review this spec

1. **Read 00–01 first.** If the fantasy and loop do not excite you, the rest does not matter.
2. **Check the numbers.** Every system has rates/budgets; flag inconsistencies.
3. **Check the pillar tests.** Does each feature serve a pillar? If not, cut it.
4. **Check the cut list.** Is P0 achievable by a 10–12 person team in 24 months?
5. **Check the risks.** Are the kill criteria honest?

Feedback should be filed as issues or committed notes with the chapter/section reference.
