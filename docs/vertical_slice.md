# Vertical Slice — Status & Backlog

**Status:** Playable prototype complete (single-player)
**Goal:** Prove H1 (carve + build), H2 (mass legibility), H4 (place a 20-machine line) with a real, running build.
**Engine:** Godot 4.7.2 (Steam build) + Rust GDExtension (`godot-rust` 0.5.6)
**Last updated:** 2026-11-24

---

## 1. What is implemented and verified

### Automation (added after the progression pass)
- **Mining rig**: scans downward for the nearest solid voxel, drills it (2.2 m), and exposes only iron/ice as output. Requires a **generator within 16 m**.
- **Belt** pulls from an adjacent machine's `pull_one()` at 240 u/min, carries visible material-coloured items, and deposits into the next machine or belt.
- **Generator**: 120 kW, powers machines within 16 m (no cable network yet).
- **Storage**: belt sink; shows item count.
- **Build mode**: 5 machines (furnace 40 cr, rig 80, belt 10, storage 20, generator 100), keys 1–5 select, R rotates, LMB places, costs deducted from credits.
- Verified chain: rig → belt → furnace delivered 19 ore, furnace cycled (10 ore → 10 ingot), and the second belt can pull ingots into storage.

### Scanner
- **Hold Q** to pulse a 30 m scan; iron glows rust-red and ice glows blue through the rock via a custom `asteroid.gdshader`.
- Faint permanent ore tint so veins are readable without scanning.
- Live composition readout in the HUD: iron / ice / basalt / regolith percentages from incremental material counts (O(1) updates on every edit).

### Gameplay friction & progression (added after the interaction test)
- **Timed drill**: hold LMB to break a voxel; time depends on material hardness (regolith 0.6, basalt 1.0, iron 1.6, ice 0.9). Progress bar under the crosshair.
- **Limited drill range**: 3.5 m at Mk I, +1.5 m per upgrade; out-of-range targets cannot be drilled.
- **Drill upgrades**: Mk I–III, power 1.0 → 2.0 → 4.0, range 3.5 → 5.0 → 6.5 m (50 cr each).
- **Physical drops**: breaking a voxel spawns a pickup; pickups float, magnet toward the player at 4.5 m, and are only collected if cargo has space. Cargo-full drops stay on the ground.
- **Demolition charges**: limited inventory (start 2), place with **G** on a surface within 8 m, remote detonate with **H** (4 m blast). Charges are bought at the terminal for 10 cr.
- **Terminal economy**: sell ingots (5 cr each), buy charges (10 cr), upgrade the drill (50 cr). Press **T** near the terminal.
- **Ore loop**: hold-drill iron → collect drops → deposit at furnace (E) → smelt 10 ore/6 s → collect ingots (E) → sell at terminal (T) → buy charges/upgrades.
- **World setup** places the starting furnace and terminal on a flat shelf near the spawn, so the loop is reachable on foot.

### World and mining
- **Voxel asteroid** at 1 m resolution, 16³ bricks, 18 m radius, ~10.8k triangles.
- **Rust greedy mesher** (`VoxelMesher.build_mesh`): air-only face culling, per-vertex material colours.
  - Full rebuild ~11 ms; 5 m drill ~40 ms end-to-end.
- **Exact voxel raycast** (DDA with last-axis normal tracking) — the reticle picks the voxel you are looking at.
- **Drilling**: LMB/E removes the target voxel (0.5 m radius), RMB/F 5 m charge, MMB/G 10 m charge.
- **Mass and spin**: 18 m asteroid = 61,013 t. 5 m charge removes ~745 t (1.2 %) and changes spin by ~+2 %; 10 m charge ~+13 %.
- **Visible ore veins**: coherent wavy vein fields rendered as rust-red iron and blue ice patches (~3.3 % of the view).
- **Concave trimesh collision** rebuilt from the live mesh — drilled holes are walkable and you can fall into them.
- **Save/load** (F5/F9): seed, radius, voxel edits, machines, player position; JSON round-trip verified.

### Player
- First-person controller with **local-gravity orientation**: the body basis is parallel-transported across the sphere, so there is no pole snap (2° max step across the pole vs 178° with a fixed reference).
- WASD moves in the local tangent plane; mouse look yaw around the local up, pitch on the camera.
- **Jetpack**: Space = away from the asteroid centre, Ctrl = toward it (thrust 26 m/s² vs gravity 9.8).
- Camera rides along the local up, so it never clips through the underside.
- Suit HUD: mass, mass bar, spin (+% vs start), removed mass, cargo.

### Factory
- **Furnace**: 10 ore → 10 ingot every 6 s, 10 Hz tick, auto-deposits output to a nearby belt.
- **Belt Mk I**: 240 u/min, visual items, deposits into machines and chains to other belts.
- **Storage container**: receives items, shows count.
- **Ore loop**: drill iron → cargo (200 capacity) → press E near furnace to deposit → smelt → output.
- **Build mode** (B): DDA-targeted 2×2 hologram, surface-normal orientation, green/red validity, R rotates around the surface normal, foundation plinth on uneven ground.
  - Footprint placer validated on **168/168 flat** and **444/444 uneven** sampled spots.
- **In-world machine panel**: look-at shows input/output/recipe/power/heat.
- **Contextual prompt**: near a furnace, `[E] Deposit N iron ore` or a hint to mine red veins.

### UI
- Panelised HUD: stats VBox (top-left), tutorial panel (top-centre), interaction prompt (lower-centre), hint bar (bottom), mass flash, crosshair.
- Tutorial manager with 7 objective steps tied to the real loop.
- Audio beep on drilling.

### Verified metrics
| Metric | Result |
|---|---|
| Voxel mesh rebuild | ~11 ms (10,808 tris) |
| 5 m drill end-to-end | ~40 ms |
| 20-machine line | 146 fps headless |
| GPU render (base scene) | ~0.2 ms |
| Flat placement validity | 168/168 |
| Uneven placement validity | 444/444 |
| Pole-walk forward step | 2° max (was 178°) |
| Jetpack lift | +10.2 m in 1.5 s |
| Underside camera | 20.6 m from centre (surface 18 m) |

---

## 2. Remaining vertical-slice work

### P0 — required to meet the H1/H2/H4 gate
- [ ] **Scanner** (passive + active pulse) with composition, confidence, structure overlay.
- [ ] **Onboarding playtest**: 5–10 external players through the 30-minute beat sheet.
- [ ] **Mass legibility survey**: H2 question after a 5 m and 10 m charge.
- [ ] **20-machine placement test**: time a first-time player placing 20 machines.
- [ ] **Min-spec performance pass** on target hardware (60 fps).

### P1 — core-loop completeness
- [ ] Carve modes: bore, slice, sphere, precision, fracture.
- [ ] Hand drill / cutter / thermal lance rates and heat.
- [ ] Power network: RTG, solar, battery, cable, satisfaction.
- [ ] Heat network: radiator, heat pipe, throttling.
- [ ] Structural graph: anchors, stress gauge, local collapse.
- [ ] Mining rig (automated extraction) + belt feed.
- [ ] Assembler + 10–20 more recipes (steel, components).
- [ ] Blueprints (save/stamp 32³), undo/dismantle.
- [ ] Factory overview panel (production/power/heat/logistics).

### P2 — polish
- [ ] 2-player co-op (player sync, voxel edits, machine state).
- [ ] Art pass: machine LODs, asteroid material set (basalt/hematite/ice/regolith/precursor), one vug kit.
- [ ] Audio pass: drill, furnace, belt, ambience, radio.
- [ ] Tutorial scripting and contextual teaching.
- [ ] Save autosave at boundaries + corruption recovery.

---

## 3. How to run

1. Close the Godot editor if a previous build is running (it locks the Rust DLL).
2. Open `C:\Users\Admin\dev\industeroids\project.godot` in **Godot 4.7**.
3. Press **Play**.

**Controls:** WASD move · mouse look · Space jetpack out · Ctrl jetpack in · **hold Q** scan · **hold LMB** drill · **G** place charge · **H** detonate · **E** deposit/collect at furnace · **T** terminal · B build · R rotate · F5/F9 save/load · Esc free mouse.

**First loop:** find red iron → hold LMB to drill → walk over the drops → E at the furnace to deposit → E again to collect ingots → T at the terminal to sell → buy a charge or a drill upgrade.

---

## 4. Engineering notes

- **Rust extension**: `rust/src/lib.rs` builds to `rust/bin/industeroids_native_v3.dll`; `industeroids.gdextension` points at it. Rebuild with `cargo build --release --target-dir target2` (the default target path may be locked by a running editor), then copy the DLL.
- **Voxel convention**: voxel `v` spans `[v, v+1)` at 1 m; the generator tests corner coordinates, so the visual surface sits at radius+1. Cosmetic only.
- **Player orientation**: basis is parallel-transported; do not reintroduce a fixed reference vector for the player frame.
- **Machine orientation**: `_surface_basis(normal)` aligns local Y with the placement face; top faces upright, walls rotated, underside inverted.
- **Validation**: `python3 tools/check_docs.py`, `python3 tools/balance_check.py`, `python3 -m unittest discover -s tests -v`.

---

## 5. Next milestone after the slice

Move to **Alpha** per `docs/spec/10-production.md`: 3 sectors, 50 machines, 120 recipes, 4-player co-op, mod API v1. The slice proves the risky systems (voxel meshing, destruction, mass, placement, ore loop); Alpha is content and network scale.
