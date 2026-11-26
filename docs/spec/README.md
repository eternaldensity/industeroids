# Industeroids — Game Specification

**Version:** 0.2.10 (Alpha Phases 1–5 + hardening and code audit: cargo authority, rollback, reconnect, atomic saves)
**Date:** 2026-11-25
**Status:** Vertical slice complete; Alpha Phases 1–5 plus co-op depth and hardening implemented and verified. See `docs/vertical_slice.md`, `docs/alpha.md`, `docs/alpha_a2.md`, `docs/alpha_a3.md`, `docs/alpha_a4.md`, `docs/alpha_a5.md`, `docs/alpha_hardening.md`, and `docs/code_audit.md`.

> **The rock is the factory. The factory has mass.**

This directory contains the implementation-oriented specification for **Industeroids**, a first-person asteroid mining, factory-building, and space-logistics game built with **Godot 4.5+ (validated on Godot 4.7.2)**, **Rust GDExtension (`godot-rust` / `gdext`)**, **Blender**, and **ComfyUI**.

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
| Asteroid radius | 18–150 m (starter slice 18 m; typical 25–120 m) |
| Voxel | 1.0 m starter / 0.5 m full production; 16³ bricks; LOD 1/2/4 m |
| Resource unit | 1 u = 50 kg (suit cargo scale: 10–50 kg/u by tier) |
| Belts | 240 / 720 / 1,800 / 3,600 u/min |
| Hand drill | Timed hardness-scaled (Mk I–III: 3.5–6.5 m range, 1×–4× power; 120 u/min nominal) |
| Demolition charge | Placeable (G) + remote detonate (H); 2–4 m blast radius |
| Mining rig | Autonomous downward column bore; filters waste rock; 600 u/min industrial |
| Player cargo | 100–200 u capacity; 7-material Suit Cargo Manifest (`I`) with rock jettison |
| Items | 120–170 (target 150) |
| Machines | 60–90 (target 75) |
| Recipes | 200–280 (target 245); playable Alpha tier: 59 |
| Playable Alpha Phase 1 | 10 machines, 10 materials, 4 data processors, 2 contracts |
| Playable Alpha Phase 2 | 3 persistent claim profiles, Claim Board (`M`), per-claim save state |
| Playable Alpha Phase 3 | host/join co-op (`C`), remote players, shared voxel edits/machines, shared pickups/charges, belt visuals |
| Playable Alpha Phase 4 | machine art kit, 11 procedural audio files, blast/drill/scan VFX, deploy/onboarding polish |
| Co-op depth | shared crew bank/contracts, client visuals, basic edit/build validation |
| Playable Alpha Phase 5 | copper/silicon ores, electronics chain, 13 machines, 17-slot manifest, 11-row terminal |
| Alpha hardening | host-authoritative crew economy, range/rate validation, atomic save backup, headless host |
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

**Locked (design identity — proven in vertical slice):**
- First-person carve/build/mass loop with **no "world down"** (radial local gravity, parallel-transported player basis, surface-normal machine placement with automatic foundation plinths).
- **Tactile extraction & physical drops**: hardness-timed drilling, range/power tool tiers, placeable remote-detonated demolition charges, magnetized physical 3D pickups, and explicit waste-rock handling (suit cargo manifest with selective jettison and one-click rock venting).
- **Sub-surface wave scanner**: faint permanent vein tinting + active emissive ore-highlighting shader pulse and O(1) live asteroid composition telemetry.
- **Processed-goods charter economy**: raw ore and waste rock cannot be sold at assay terminals; itemised partial/full terminal trading and direct contract deliveries drive factory automation from minute one.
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
