# Vertical Slice Backlog — Industeroids

**Status:** In progress (scaffold created)
**Goal:** Prove H1, H2, H4 in 6–9 months with a 10–12 person team.
**Scope:** One 30 m asteroid, one vug, one faction, one claim, 15 machines, 35 recipes, 6 techs, 2 h of play, 2-player co-op, vertical-slice art/audio, save/load, 60 fps on min spec.

## Milestone 0 — Tech spikes (weeks 1–4)

- [ ] Godot 4.5 project opens on Windows and Linux; build runs.
- [x] Voxel spike: 0.5 m brick map, 25 m asteroid. Internal faces culled (604k->94k tris).
- [x] Drill fixed: asteroid ordered before player + lazy lookup; LMB/E drill, RMB/F 5m, MMB/G 10m.
- [x] Drill hitch reduced: 1m voxels + Rust greedy mesher (10k tris) -> 56ms per 5m drill.
- [x] Belt mesh axis fixed: box long axis is Z, aligned with item flow.
- [x] Y-face winding fixed in Rust mesher; asteroid material culls disabled (no see-through when drilling).
- [x] Voxel DDA raycast for exact drill targeting (hits the voxel under the reticle).
- [x] Drill targeting offset fixed (floor not round in drill_sphere); 1m drill uses 0.5m radius = exactly one voxel.
- [x] Concave trimesh collision replaces sphere proxy; player can walk/fall into drilled holes.
- [x] Tuning: 18 m asteroid; 5 m charge = +2% spin, 10 m = +13%; 1-2% mass change visible on HUD.
- [x] Ore loop: visible iron veins -> drill -> cargo -> E deposit -> 10 ore/6 s smelt.
- [x] Player controller: mouse look, WASD, jetpack, spherical gravity, spawn on surface (WASD verified 2.6m/s).
- [x] Voxel edit: remove 1 m radius (33 voxels, mesh rebuild OK).
- [x] Mass/inertia readout: mass, spin, removed-mass HUD.
- [x] Player controller: walk/sprint/jetpack/mag-boots in microgravity.
- [x] First machine: furnace with recipe, 10 Hz tick, power/heat (simplified).
- [x] Belt segment: items move at 240 u/min; visible cubes.
- [x] Save/load round-trip for voxel edits + machines (F5/F9). JSON format, 520k edits saved/loaded.

**Exit:** a player can carve a 2×2×2 m room, place a furnace, and see mass/spin change. 60 fps on min spec.

## Milestone 1 — Carve + build (weeks 5–12)

- [ ] Voxel material set: basalt, hematite, ice, regolith, precursor.
- [ ] Scanner (passive + active pulse) with composition/structure/confidence.
- [ ] Hand drill, cutter, thermal lance with rates and heat.
- [ ] Carve modes: bore, slice, sphere, precision, fracture.
- [ ] Build mode: hologram, snap, rotate, nudge, zoop, undo, dismantle.
- [ ] Anchors and structural graph (coarse) with strain gauge and warnings.
- [ ] Power: RTG, solar, battery, cable; power satisfaction.
- [ ] Heat: radiator, heat pipe; thermal throttling.
- [ ] Machine panel: recipe, rate, blocked reason, overclock.
- [ ] HUD, reticle, alerts, suit (O2/power/cargo).
- [ ] 15 machines: mining rig, crusher, furnace, assembler, storage, belt, splitter, radiator, solar, battery, container, light, anchor, claim console, hand drill.
- [ ] 35 recipes: iron/copper/steel chain + one volatile chain.
- [ ] 6 techs: basic mining, metallurgy, fabrication, power, belts, automation.
- [ ] 1 story contract: "First Light" (deliver 500 steel plates).
- [ ] 2-player co-op: player sync, voxel edits, machine state.
- [ ] Save/load + autosave at boundaries.
- [ ] Art: machine LODs, asteroid materials, vug kit (1), UI.
- [ ] Audio: drill, furnace, belt, ambient, radio (Mags).

**Exit (H1/H2/H4):** 10 first-time players build a working machine in a carved room within 30 min; 70% report "I can feel the mass change"; 20-machine line in <5 min.

## Milestone 2 — Polish and validate (weeks 13–24)

- [ ] Onboarding beat sheet (30 min) with contextual teaching.
- [ ] Blueprint Mk I; copy/paste; undo 20.
- [ ] Factory overview (production/power/heat/logistics).
- [ ] Map (3D orrery, claim, routes).
- [ ] Codex (materials, machines, recipes).
- [ ] Difficulty options and no-fail mode.
- [ ] Accessibility: colorblind, subtitles, remap, controller, Steam Deck.
- [ ] Performance: 60 fps min spec; 4-player soak.
- [ ] External playtest (10+); iterate H3/H6/H7.
- [ ] Demo build (60–90 min, save-compatible).

**Exit:** vertical slice gate. If H1/H2/H4 pass, proceed to Phase 2 (alpha). If not, pivot.

## Acceptance (H1/H2/H4)

- [ ] **H1:** ≥60% of first-time players build a machine in a carved room within 30 min without help.
- [ ] **H2:** ≥70% of players report mass change is legible/interesting; ≥50% make a decision because of it.
- [ ] **H4:** first-time players place a 20-machine line in <5 min with <3 confusion events.
- [ ] **Performance:** 60 fps on min spec with 1 detailed asteroid + 20 machines + 2,000 belt items.
- [ ] **Co-op:** 2-player stable for 90 min, voxel edits sync.
- [ ] **Save:** round-trip preserves edits, machines, factory state.
- [ ] **No P0 bugs** in the slice.

## What is explicitly out of the vertical slice

- Multiple sectors, 4-player, full content, localization, mod API, ships, stations, orbital mechanics, charters/prestige, factions, story beyond "First Light," photo mode, achievements.
- Those land in Phase 2 (alpha) and Phase 3 (beta).

## Rust GDExtension status

The Rust toolchain is proven working:
- `rust/Cargo.toml` + `rust/src/lib.rs` build a `cdylib` via `godot-rust` (`gdext`).
- `industeroids.gdextension` registers the extension in Godot 4.7.
- `VoxelMesher` class instantiates and methods work (`hello()`, `add()`).
- Next: port the voxel mesher (greedy face culling) to Rust for performance.

## How to run (once Godot is available)

1. Install Godot 4.5+ (Windows/Linux) from https://godotengine.org.
2. Open `project.godot` in this repo.
3. Press Play; the main scene spawns a 25 m sphere asteroid and the player.
4. Use WASD + Space (jetpack) + Shift (sprint); LMB drills (stub), F scans (stub), B builds (stub).
5. Console prints mass/spin readout.

## Owner map (suggested)

| Area | Owner |
|---|---|
| Voxel world | Graphics/voxel engineer |
| Player/tools | Gameplay engineer A |
| Factory sim | Gameplay engineer B + tech lead |
| Build UI | Tech artist + designer |
| Art/audio | Art team + audio contractor |
| Playtests | Producer/QA |

## Notes

- The scaffold is intentionally minimal: a sphere mesh stands in for the voxel asteroid until the voxel spike lands. Do not polish the sphere; replace it.
- Keep the vertical slice data in `res://data/vs/` so it can be discarded without touching production data.
- Re-run `tools/check_docs.py` and `tools/balance_check.py` after any design change.
