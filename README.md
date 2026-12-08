# Industeroids

Design research and specification for an ambitious **3D first-person asteroid mining, factory-building, and space-logistics game** built with **Godot 4.7**, **Blender**, and **ComfyUI** (native code via Rust GDExtension).

> Working thesis: *the asteroid is the factory.* Carve finite, rotating, physically simulated asteroids; anchor machines into the rock; automate refining and fabrication; then decide whether to consume, keep, or abandon each claim while a diegetic charter system turns depleted belts into permanent industrial power.

## Start here

- **Game specification (v0.2 — post-vertical-slice alignment):** [`docs/spec/README.md`](docs/spec/README.md)
- **Research plan:** [`docs/research/00-research-plan.md`](docs/research/00-research-plan.md)
- **Market landscape:** [`docs/research/01-market-landscape.md`](docs/research/01-market-landscape.md)
- **Teardowns:** [`docs/research/02-teardowns.md`](docs/research/02-teardowns.md)
- **Design synthesis:** [`docs/research/03-design-synthesis.md`](docs/research/03-design-synthesis.md)
- **Data benchmarks:** [`docs/research/04-data-benchmarks.md`](docs/research/04-data-benchmarks.md)
- **Numbers audit:** [`docs/spec/11-numbers-audit.md`](docs/spec/11-numbers-audit.md)
- **Vertical slice (complete & verified):** [`docs/vertical_slice.md`](docs/vertical_slice.md) — frozen slice baseline
- **Alpha Phase 1:** [`docs/alpha.md`](docs/alpha.md) — Cold Forge content tier, data-driven processors, new contracts
- **Alpha Phase 2:** [`docs/alpha_a2.md`](docs/alpha_a2.md) — persistent claims, claim board (`M`), travel, save v3 (5 claims)
- **Alpha Phase 3:** [`docs/alpha_a3.md`](docs/alpha_a3.md) — host/join co-op (`C`), shared world edits/machines, remote players
- **Alpha Phase 4:** [`docs/alpha_a4.md`](docs/alpha_a4.md) — machine art kit, procedural audio, VFX, welcome/onboarding polish
- **Alpha Phase 5:** [`docs/alpha_a5.md`](docs/alpha_a5.md) — copper/silicon electronics chain, new claims, build pagination, electronics contract
- **Alpha hardening:** [`docs/alpha_hardening.md`](docs/alpha_hardening.md) — authoritative crew economy, request validation, atomic saves, headless host
- **Recipe book (R):** filterable catalog of every recipe by machine and search
- **Beta systems:** [`docs/beta_systems.md`](docs/beta_systems.md) — tech tree, achievements, localization, UI extraction
- **Logistics machines:** [`docs/logistics_machines.md`](docs/logistics_machines.md) — splitter, merger, filter, port-aware belt routing
- **Sector licenses and holdings:** [`docs/sector_licenses_and_holdings.md`](docs/sector_licenses_and_holdings.md) — D→A license ladder, charter marks, AI Holdings with upkeep
- **QoL pass:** [`docs/qol_pass.md`](docs/qol_pass.md) — label readability, recipe book, belt backpressure, mining telemetry, controls overlay
- **Menu and saves:** [`docs/menu_and_saves.md`](docs/menu_and_saves.md) — title menu, three save slots, legacy migration, boot flow
- **Code quality audit (current):** [`docs/code_audit.md`](docs/code_audit.md) — fixed defects, structure review, repository hygiene, remaining refactors

## Repository map

| Path | Contents |
|---|---|
| `game/` | Playable Godot 4.7.2 Alpha (player, voxel world, shader scanner, 92 machines, manifest, terminal, claim board, co-op, save v3) |
| `rust/` | Native Rust GDExtension (`VoxelMesher` air-only greedy mesher via `godot-rust` / `gdext`) |
| `docs/research/` | Market landscape, teardowns, synthesis, data benchmarks |
| `docs/spec/` | The game specification (chapters 00–11, references; v0.2 aligned with vertical slice) |
| `tools/wiki/` | Python MediaWiki extraction and analysis tools |
| `tools/market/` | Steam/SteamSpy market snapshot tool |
| `tests/` | Wikitext/recipe parser tests, GDScript smoke tests, co-op/soak harnesses |
| `data/` | Derived, attributed datasets (raw caches gitignored) |

## Status

- [x] Stage 0 — repository, research plan
- [x] Stage 1 — market landscape and comparables
- [x] Stage 2 — mechanics teardowns
- [x] Stage 3 — wiki tooling and datasets
- [x] Stage 4 — design synthesis
- [x] Stage 5 — spec: vision and game design
- [x] Stage 6 — spec: industry and progression
- [x] Stage 7 — spec: experience and content
- [x] Stage 8 — spec: technology and production
- [x] Stage 9 — review and release
- [x] Stage 10 — playable Godot + Rust vertical slice & v0.2 spec alignment
- [x] Stage 11 — Alpha Phase 1: Cold Forge industry tier (Crusher / Arc Furnace / Assembler / Sinter Press)
- [x] Stage 12 — Alpha Phase 2: persistent claims, claim board and travel, voxel edit-log save fix
- [x] Stage 13 — Alpha Phase 3: host-authoritative co-op foundation (ENet, shared edits/machines, remote players)
- [x] Stage 14 — Alpha Phase 3.2: shared pickups/charges, host detonation, belt visual replication
- [x] Stage 15 — Alpha Phase 4: machine art kit, procedural audio/VFX, welcome onboarding
- [x] Stage 16 — Alpha Phase 3.3: shared crew bank/contracts, client visuals, co-op validation
- [x] Stage 17 — Alpha Phase 5: copper/silicon electronics chain, new claim profiles, build pages, electronics contract
- [x] Stage 18 — Alpha hardening: host-authoritative crew economy, request validation/rate limits, atomic saves/backups, dedicated host CLI
- [x] Stage 19 — Code quality and structure audit: contract/pickup/cargo fixes, reconnect state machine, claim ownership cleanup, registry deduplication, repo hygiene
- [x] Stage 20 — Recommendations 1–3: cargo validation extraction, smoke harness, movement/cargo authority
- [x] Stage 21 — Content production: 51 materials, 39 machines, 59 recipes, 7 claim sectors
- [x] Stage 22 — Content expansion: 63 materials, 57 machines, 77 recipes, 5 contracts
- [x] Stage 23 — Beta systems: tech tree, achievements, localization pipeline, claim/co-op panel extraction, 75 machines / 310 recipes
- [x] Stage 24 — Logistics verbs: splitter, merger, filter, port-aware belt routing, distance-culled machine labels
- [x] Stage 25 — Logistics depth: splitter ratio modes, Belt Mk II, interest-helper extraction, build palette
- [x] Stage 26 — Drone Carrier machine (mechanic tech), complete machine pricing, registry integrity test
- [x] Stage 27 — Sector license ladder (D→A) with charter marks; AI Holdings with upkeep, condition, and shipments
- [x] Stage 28 — QoL pass: label readability/fading, recipe book filters and sorting, belt backpressure, mining rig telemetry, contextual hints and F1 controls
- [x] Stage 29 — Follow-up audit: implemented 12 missing machine scripts, tech-unlocked them, fixed belt intake backpressure, `grind_copper`, holding iteration, flash guard
- [x] Stage 30 — Title menu with three save slots, legacy save migration, menu-driven boot flow; removed the welcome overlay

## Quick start for tools

```bash
python3 tools/wiki/mediawiki.py sites
python3 tools/wiki/factorio_dataset.py
python3 tools/wiki/satisfactory_dataset.py
python3 tools/wiki/dsp_dataset.py
python3 tools/wiki/benchmark.py
python3 tools/check_docs.py
python3 tools/balance_check.py
python3 tools/content_check.py
python3 tools/gen_audio.py
python3 -m unittest discover -s tests -v
```

See `docs/research/00-research-plan.md` for the full plan and commit protocol.
