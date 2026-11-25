# 99 — References, Glossary, and Provenance

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2

---

## 1. Annotated references

### 1.1 Market and comparables
- **Steam Store API + SteamSpy snapshot** (`data/market/comparables.json`, 46 titles). Public, undocumented endpoints; owner bands are estimates. Used for order-of-magnitude market sizing, not accounting.
- **Satisfactory — IGN review (2024).** Praise for first-person factory building; documented performance issues at scale. Source for the "embodiment vs. performance" tradeoff.
- **Factorio — Space Age reviews and wiki.** Quality/recycling/space platforms; source for vertical item upgrades and mobile factories.
- **Dyson Sphere Program — Rise of the Dark Fog press release / dev log.** Combat toggle and threat scaling; source for optional hostility.
- **EVE Online — Equinox mining balance devblog (2025).** Mining economy, phased fields, crits; source for resource-market lessons and the cost of scarcity.
- **Astronomics — Beebom review (2025), PC Gamer preview (2025), official site.** Timed asteroid windows, bot automation, slow early game, content limits.
- **Astro Colony — Game8 review (2026), Steam discussions (2024), official site.** Mobile voxel base; UI/onboarding/grind/performance failures.
- **Deep Rock Galactic — Ghost Ship Games cave generation article (2024), 2017 dev blog, wiki.** 119 room templates/10 biomes; class roles; mission types.
- **Hardspace: Shipbreaker — GDC Summer 2020 talk, Rock Paper Shotgun (2020), wiki.** 4 m panels, cut-line preview, mass/tethers, hazards.
- **ΔV: Rings of Saturn — PC Gamer (2023), community documentation.** Hard-sci-fi mining, Newtonian consequence, licenses/crew.

### 1.2 Design theory
- **Anthony Pecorella / Kongregate, "The Math of Idle Games" I–III (Game Developer).** Exponential cost/growth, prestige formulas, offline caps.
- **Eric Guan, "Idle Game Design Principles."** Cost curves, generator balancing, prestige cadence.
- **Satisfactory Wiki — Clock speed, Miner, Conveyor Belt.** 1.321928 power exponent, belt tiers, miner purity.
- **Factorio Wiki — Transport belts/Physics, Space platform, Quality.** Belt density/throughput, platform constraints, quality tiers.
- **DSP Wiki — Conveyor Belts, Logistics Stations, Vessels.** 6/12/30 items/s, station slots/drones, vessel capacity/warp.

### 1.3 Technical
- **Godot Engine documentation** (4.5+): GDExtension, rendering, physics, multiplayer, audio, import.
- **Godot GDExtension / godot-cpp** examples.
- **Jolt physics** (evaluate for Godot 4.4+).
- **zstd** compression for save chunks.
- **glTF 2.0** specification for Blender → Godot.
- **ComfyUI documentation** and model licenses (verify each model before use).

### 1.4 Data and tools
- `tools/wiki/mediawiki.py` — cached MediaWiki client, infobox/recipe parsers.
- `tools/wiki/factorio_dataset.py` — 566 infobox pages → 309 recipe variants.
- `tools/wiki/satisfactory_dataset.py` — 972 recipes (865 with products; 546 construction).
- `tools/wiki/dsp_dataset.py` — 173 items, 160 recipes, 306 technologies.
- `tools/wiki/benchmark.py` — `docs/research/04-data-benchmarks.md`.
- `tools/market/steam_snapshot.py` — 46 comparables.
- `tests/test_wikitext.py` — parser tests.

---

## 2. Data provenance and licenses

| Dataset | Source | License/attribution | Notes |
|---|---|---|---|
| `data/market/comparables.*` | Steam Store API, SteamSpy | Valve/SteamSpy terms; derived stats | Estimates; not redistributed store text |
| `data/wiki/factorio*` | Official Factorio Wiki | Wiki CC BY-SA 3.0; Factorio (c) Wube | Derived statistics + record fields |
| `data/wiki/satisfactory*` | Satisfactory Wiki (wiki.gg) | CC BY-SA 4.0; Satisfactory (c) Coffee Stain | Stable branch; derived |
| `data/wiki/dsp*` | DSP Wiki (Fandom) | CC BY-SA 3.0; DSP (c) Youthcat | Regex-derived; approximate |
| Game names/screenshots | Respective owners | Fair use for analysis/marketing only | No assets copied into repo |

**Rules:**
- No game assets, wiki articles, or store text are redistributed wholesale.
- Derived datasets include source URL, license note, and fetch date.
- Raw API caches live in `raw/` and are gitignored.
- ComfyUI outputs require model license review and human art pass before shipping.

---

## 3. Glossary

| Term | Definition |
|---|---|
| **Asteroid** | A finite, destructible body with mass, spin, ore, and structure. |
| **Belt** | The Vesper Reach; the orbital setting and the economic region. |
| **Charter** | A campaign chapter/claim package; also the legal claim. |
| **Charter Mark (CM)** | Permanent prestige currency earned from charters. |
| **Claim** | A licensed asteroid (or group) with a finite ore budget. |
| **Claim window** | The period an asteroid is logistically accessible; affected by orbit/travel. |
| **Holding** | A depleted claim converted to an AI-run production node. |
| **Legacy choice** | The end-of-claim decision: hold, sell, keep, tow, hollow. |
| **Vug** | An authored interior space inside an asteroid (crystal cavern, vault, etc.). |
| **u** | Resource unit: 50 kg of solid or 1 m³ of fluid (approximation). |
| **Brick** | 16³ voxels (8 m cube); storage/meshing unit. |
| **Chunk** | 2×2×2 bricks (16 m); streaming/collision unit. |
| **Structural cell** | 2–4 m cluster used in the structural graph. |
| **Mass budget** | The player's accounting of asteroid/module mass, spin, and load. |
| **Backbone intermediate** | One of 5 shared materials used across many recipes. |
| **Era** | A tech/progression tier (0–7). |
| **Doctrine** | A permanent Charter Mark upgrade. |
| **Nyx** | The shattered moon; the source of the belt and the endgame. |
| **Erebus** | The gas giant the belt orbits. |
| **The Reach** | The Vesper Reach; the game's setting. |
| **Foundry Ring** | The endgame megastructure. |

---

## 4. Decision log (summary)

| # | Decision | Rationale | Chapter |
|---|---|---|---|
| D1 | First-person 3D | Embodiment is the differentiator vs. Factorio/DSP; proven by Satisfactory | 00 |
| D2 | Finite asteroids | Depletion drives campaign/charter; infinite ore erases thesis | 00, 02 |
| D3 | Diegetic charter prestige | Preserves attachment; avoids forced reset | 00, 06 |
| D4 | Coarse structural sim | Full physics unshippable; no structure loses fantasy | 03, 09 |
| D5 | Heat as network budget | Distinctive vacuum puzzle; full thermo too complex | 04 |
| D6 | Deterministic material quality | Avoids RNG/upcycling tedium; ties to ore/process | 04 |
| D7 | 1–4 co-op | Roles/performance sweet spot; 8 strains sync | 00, 07 |
| D8 | PC first | Scope; Godot/Steam; VR later | 00, 10 |
| D9 | 200–280 recipes | Content budget; depth over breadth | 04, 08 |
| D10 | 1 u = 50 kg; belts 240–3,600 u/min | Makes manual/automated scale legible | 03, 04, 05 |
| D11 | No hunger/thirst | Protects factory fantasy; oxygen/power are environmental | 00, 03 |
| D13 | Rust GDExtension preferred over C++ | Memory safety, tooling, concurrency; C++ fallback retained | 09 |
| D14 | No "World Down" (parallel-transported radial local gravity & surface-normal building) | Asteroids are 3D bodies; quaternion frame transport prevents pole snap (2° max vs 178°); multi-column plinth extrusion keeps machines flush on uneven rock | 02, 03, 09 |
| D15 | Tactile hardness-timed drilling, physical pickups, and waste-rock jettison | Instant click-to-mine felt weightless; timed drilling + remote demolition charges + basalt/regolith clogging the 200 u Suit Cargo Manifest (`I`) create genuine progression relief | 01, 03, 04, 07 |
| D16 | Sub-surface scanner shader (`asteroid.gdshader`) + O(1) incremental composition | Faint 0.12× permanent mineral tint + 30 m active emissive pulse (`Hold Q`) and O(1) `set_voxel` accounting make prospecting readable and lag-free | 02, 07, 09 |
| D17 | Processed-only Assay Terminal with itemised SpinBox selling & starter ice-flux steel | Refusing raw ore/rock forces the factory loop; `10 iron + 5 ice → 8 steel → 4 beams` gives a zero-menu 2-stage chain; per-material SpinBox + Sell/All avoids all-or-nothing dumps | 04, 05, 06, 07 |
| D18 | De-overlapped 3D machine telemetry | Always-on ambient nameplates automatically hide and yield to the look-at diagnostic card when aimed at, preventing 3D text collision | 04, 07 |
| D19 | Data-driven processor runtime for Alpha content | Shared `processor.gd` + `ContentDB` recipes scales to 50+ machines without bespoke simulation code; JSON validation guards references | 04, 08, 09 |
| D20 | Persistent live-claim swapping for Alpha claims | ClaimManager keeps one asteroid live, snapshots edits/machines/terminal/return point on travel; per-claim edit log preserves carved holes; save v3 stores all visited claims | 02, 06, 07, 09 |
| D21 | Host-authoritative co-op foundation before full replication | ENet host/join, remote proxies, batched voxel edits, net-id machines, 4 Hz state snapshots, freeze clients, request-based placement/E interactions; local pickups/belts deferred to A3.2 | 07, 09, 10 |
| D22 | Shared pickups/charges and belt visuals in A3.2 | Host owns pickup/charge spawn and collection; clients request; belt item positions replicate at 4 Hz while clients keep simulation frozen | 07, 09, 10 |
| D23 | Procedural audio + reusable machine art kit before commissioned assets | 11 synthesized WAVs and primitive-kit machine detailing deliver a coherent, zero-dependency art/audio pass; hand-authored models/VO/music remain later production work | 07, 09, 10 |
| D24 | Shared crew bank/contracts before full server authority | Host-owned wallet/contracts and range/cost checks make 2–4 player co-op coherent; terminal purchases and rollback remain A3.4/Beta work | 07, 09, 10 |
| D25 | Add copper/silicon before exotic tiers | A four-ore economy and three-stage electronics chain broadens the factory without adding a new sector yet; cap/wafer/wire/circuit/control gives T2–T3 content | 04, 08, 11 |
| D26 | Harden authority/saves before Alpha content sweep | Host-owned crew economy, range/rate validation, atomic save backups, and headless host reduce the cost of later 4-player/content scale | 07, 09, 10 |
| D27 | Host-side peer cargo corrections for co-op actions | Peer cargo snapshots and host corrections make sells/deposits/collects authoritative enough for A3 hardening; full cargo authority and rollback remain later | 07, 09, 10 |
| D28 | Audit and harden before content scale | Fixing contract/pickup/deposit exploits, making reconnect real, and removing duplicate startup/registry code lowers risk before the 3-sector/50-machine/120-recipe sweep | 07, 09, 10, 99 |

---

## 5. Open questions and research gaps

| Question | Why it matters | Next step |
|---|---|---|
| What is the minimum structural sim that feels meaningful? | Could become a chore | Vertical slice H7 test |
| How large can a claim get before navigation is tedious? | Affects asteroid sizes/sectors | Playtest 50/80/120 m claims |
| What is the right voxel resolution/performance tradeoff? | Core tech risk | Spike 0.5 vs. 1.0 m |
| How does co-op share voxel edit authority at scale? | Core multiplayer risk | 4-player prototype |
| What heat model is legible without a spreadsheet? | Distinctive but risky | Playtest simplified vs. network |
| How do we make the charter choice emotional? | Core narrative loop | Playtest legacy choices |
| What is the optimal prestige cadence? | Long-tail retention | Endless Belt telemetry |
| How much story is enough? | Scope and tone | Vertical slice writing test |

---

## 6. Changelog

| Version | Date | Changes |
|---|---|---|
| 0.1 | 2026-11-24 | Research plan, market landscape, teardowns, wiki tooling/benchmarks, synthesis, full spec chapters 00–10, references |
| 0.1.1 | 2026-11-24 | Review pass: corrected furnace/arc-furnace ratios, power/heat totals, anchor load, shaped-charge radius, muncher stats, pump rates, machine count, and orbital pacing; added numbers audit and docs checker |
| 0.2.0 | 2026-11-25 | Post-Vertical-Slice alignment & juice pass: aligned all chapters (00–11, 99) with the completed Godot 4.7.2 + Rust (`gdext`) vertical slice (parallel-transported radial local gravity, surface-normal building with auto-extruded plinths, sub-surface scanner shader & O(1) composition HUD, hardness-timed drilling Mk I–III, remote demolition charges, physical drops & 7-slot Suit Cargo Manifest with rock jettison, direct ice-flux steel & fabricator beam chain, pull-based material-filtering belts, de-overlapped 3D machine telemetry, itemised SpinBox Assay Terminal, 6-beam Charter Contract, state-driven onboarding, Save v2); added Sensory North Star and Tactile VFX/Audio Juice Matrix |
| 0.2.1 | 2026-11-25 | Alpha Phase 1 (Cold Forge) content: data-driven `ContentDB`/`recipes.json`, 4 shared-runtime processors (Crusher, Arc Furnace, Assembler, Sinter Press), concentrate/frame/brick materials, furnace concentrate recipes, 10-machine build list (`1–9/0`), 10-slot Suit Cargo Manifest, 6-row Assay Terminal, and the Cold Forge contract (4 frames + 6 beams → 900 cr); added `tools/content_check.py` |
| 0.2.2 | 2026-11-25 | Alpha Phase 2 (persistent claims): `ClaimManager`, 3 claim profiles (balanced/iron-rich/ice-rich), Claim Board (`M`), unlock/travel, per-claim voxel edit log and carved-hole persistence, machine/belt/terminal/return-point snapshots, save v3 with v2 migration, and first-visit landing beacons |
| 0.2.3 | 2026-11-25 | Alpha Phase 3 (co-op foundation): `NetworkManager` ENet host/join (`C`), remote player proxies, 20 Hz transforms, 10 Hz host-authoritative voxel edit batches, net-id machine placement/removal, 4 Hz machine-state snapshots, client deposit/collect requests, join claim snapshot, client simulation freeze/unfreeze, and online travel/save guards |
| 0.2.4 | 2026-11-25 | Alpha Phase 3.2: host-authoritative shared pickups (spawn/collect), shared demolition charge beacons and host detonation, and 4 Hz belt item-position replication for client visuals |
| 0.2.5 | 2026-11-25 | Alpha Phase 4 art/audio/onboarding: reusable machine kit (bases/bolts/stripes/status lights/pipes/vents/hoppers/electrodes/arms/rams/fins/rails), 11-file procedural audio set + `AudioManager` machine loops and one-shots, primitive blast/drill/scan VFX, deploy welcome overlay, and `STEP n/9` tutorial progress |
| 0.2.6 | 2026-11-25 | Alpha Phase 3.3 co-op depth: shared host-owned crew bank and contract state, client contract/build requests, basic edit/build/dismantle validation, and client-side machine rotor/glow/drill animation |
| 0.2.7 | 2026-11-25 | Alpha Phase 5 electronics scale: copper/silicon ores and claim thresholds/compositions, Rust v4 mesher colors, copper/silicon furnace recipes, Wire Mill/Circuit Assembler/Control Assembler, 7 data recipes, 13-machine Tab pages, 17-slot manifest, 11-row terminal, and Electronics contract |
| 0.2.8 | 2026-11-25 | Alpha hardening: host-authoritative crew buys/upgrades/charge placement/sells, range/rate validation across co-op requests, atomic save temp→backup→main with load fallback, and `--host`/`--join` headless CLI |

---

## 7. Attribution

All game names, trademarks, and wiki content belong to their respective owners. This repository contains original analysis, derived statistics, and design fiction. It does not redistribute game assets or wholesale wiki text. Market data is from public Steam/SteamSpy endpoints; wiki data is derived under the licenses noted above.

If you reuse this specification, please attribute **Industeroids design research** and retain the license notes for derived data.

---

## 8. Index

| Document | Purpose |
|---|---|
| `docs/research/00-research-plan.md` | Questions, method, stages |
| `docs/research/01-market-landscape.md` | Market, comparables, positioning |
| `docs/research/02-teardowns.md` | 10 deep teardowns + cluster notes |
| `docs/research/03-design-synthesis.md` | Pillars, originality, non-goals |
| `docs/research/04-data-benchmarks.md` | Wiki-derived content/recipe benchmarks |
| `docs/spec/00-vision.md` | High concept, setting, pillars, success |
| `docs/spec/01-core-loop.md` | Loops, pacing, failure, onboarding |
| `docs/spec/02-world-and-asteroids.md` | Belt, generation, representation, hazards |
| `docs/spec/03-mining-and-construction.md` | Tools, mass, structure, build grammar |
| `docs/spec/04-industry.md` | Recipes, machines, power, heat, fluids |
| `docs/spec/05-logistics.md` | Belts, drones, ships, stations, windows |
| `docs/spec/06-progression-and-economy.md` | Tech, licenses, contracts, market, charters |
| `docs/spec/07-experience.md` | UI/UX, accessibility, art, audio, co-op, modding |
| `docs/spec/08-content-plan.md` | Launch content matrix, post-launch |
| `docs/spec/09-technology.md` | Godot architecture, data, save, multiplayer, perf |
| `docs/spec/10-production.md` | Team, schedule, budget, pipelines, risks |
| `docs/spec/11-numbers-audit.md` | Constants, formulas, corrections, tunables |
| `docs/spec/99-references.md` | This document |
| `tools/` | Wiki/market/data/asset tooling |
| `data/` | Derived datasets |
