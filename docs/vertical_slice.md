# Vertical Slice — Status & Backlog

> **Post-slice update:** Alpha Phase 1 (Cold Forge comminution/component tier) is implemented on top of this baseline. See [`alpha.md`](alpha.md) and [`alpha_a2.md`](alpha_a2.md). The numbers below describe the frozen vertical-slice baseline.

**Status:** Feature-complete single-player slice — playable start-to-finish with a charter win condition
**Goal:** Prove H1 (carve + build), H2 (mass legibility), H4 (place a production line) with a real, running build.
**Engine:** Godot 4.7.2 (Steam build) + Rust GDExtension (`godot-rust` 0.5.6)
**Last updated:** 2026-11-25

---

## 1. What is implemented and verified

### The loop (what a player does)
1. **Scan** with **Q** to find iron (red) and ice (blue).
2. **Drill** with **hold LMB**; hardness sets the time and drill Mk sets the range.
3. **Collect** physical drops by walking over them.
4. **Smelt** at the furnace (**E**): iron alone makes ingots; iron + ice makes steel.
5. **Sell** processed goods at the terminal (**T**) and buy charges / drill upgrades / machines.
6. **Automate** with a mining rig, generator, belts, storage, and fabricator.
7. **Deliver 6 steel beams** to complete the charter contract (400 cr reward).

### Production chain
| Stage | Machine | Recipe | Rate |
|---|---|---|---|
| Extraction | Mining rig | drills downward 2.2 m, outputs iron/ice only | 1 voxel/s |
| Logging | Belt Mk I | pulls from adjacent machine, preserves material id | 240 u/min |
| Smelting | Furnace | 10 iron + 5 ice → 8 steel; 10 iron → 10 ingot | 6 s/cycle |
| Fabrication | Fabricator | 4 steel → 2 steel beams | 4 s/cycle |
| Storage | Container | generic sink/buffer, holds any material | instant |
| Power | Generator | 120 kW to machines within 16 m | — |

- **Starter equipment:** the world places a furnace (with 10 iron), a terminal, and a starter generator on a flat shelf near spawn.
- **Mining rig:** scans 6 m down for the nearest solid voxel, drills a 2.2 m pocket, and exposes only iron/ice. Stops with `NO POWER` outside generator range.
- **Belts:** material-aware. They pull one unit from the nearest machine with output, carry a visible colour-coded item, and deposit into a machine that `accepts(mat)` (or chain into the next belt).
- **Fabricator:** has a spinning rotor while processing; accepts only steel.
- **Power:** no cable network yet; proximity to a generator is the whole rule. Furnace, fabricator, and rig all check power.
- **Verified chain:** rig → belt → furnace delivered ore; furnace produced 8 steel/cycle; belt → fabricator produced 8 beams from 16 steel; storage received the correct material id through a belt.

### Scanner
- **Hold Q** to pulse a 30 m scan; iron glows rust-red and ice glows blue through the rock via `game/world/asteroid.gdshader`.
- Faint permanent ore tint so veins are readable without scanning.
- Live composition readout in the HUD: iron / ice / basalt / regolith percentages from incremental material counts (O(1) updates on every edit).
- Scan beep on activation and a filled/empty scan indicator.

### Economy, progression and the charter
- **Terminal prices:** iron ingot 5 cr, steel 12 cr, steel beam 30 cr. Raw ore is not sellable — the charter pays for processed goods.
- **Itemised selling:** each processed material has its own row with a quantity field, **Sell**, and **All**, so you can sell one unit, a partial stack, or one material type without touching the rest.
- **Rock handling:** basalt and regolith picked up while drilling are real cargo. They appear in the suit manifest and can be jettisoned one at a time, by stack, or all at once with **Vent all rock**.
- **Charges:** start with 2; buy for 10 cr; **G** places on a surface within 8 m; **H** detonates all placed charges (4 m blast).
- **Drill upgrades:** Mk I–III, power 1.0 → 2.0 → 4.0, range 3.5 → 5.0 → 6.5 m (50 cr each).
- **Charter contract:** deliver 6 steel beams at the terminal for **400 cr**. Progress is shown in the HUD (`Charter: deliver 2/6`) and on the terminal panel.
- **Starting capital:** 60 cr charter advance, so the first sell/buy decision happens quickly.

### World and mining
- **Voxel asteroid** at 1 m resolution, 16³ bricks, 18 m radius, ~10.8k triangles.
- **Rust greedy mesher** (`VoxelMesher.build_mesh`): air-only face culling, per-vertex material colours.
  - Full rebuild ~11 ms; 5 m drill ~40 ms end-to-end.
- **Exact voxel raycast** (DDA with last-axis normal tracking) — the reticle picks the voxel you are looking at.
- **Timed drilling**: hold LMB; time depends on material hardness (regolith 0.6, basalt 1.0, iron 1.6, ice 0.9), with a progress bar under the crosshair.
- **Physical drops**: breaking a voxel spawns a pickup; pickups magnet toward the player at 4.5 m and are only collected if cargo has space. Cargo-full drops stay on the ground.
- **Mass and spin**: 18 m asteroid = 61,013 t. A 4 m charge removes ~263 t and scatters ~14 drops.
- **Visible ore veins**: coherent wavy vein fields rendered as rust-red iron and blue ice patches.
- **Concave trimesh collision** rebuilt from the live mesh — drilled holes are walkable and you can fall into them.
- **Save/load** (F5/F9): seed, radius, voxel edits, every machine/belt transform and inventory, player position/progression, and contract state. JSON round-trip verified.

### Player
- First-person controller with **local-gravity orientation**: the body basis is parallel-transported across the sphere, so there is no pole snap (2° max step across the pole vs 178° with a fixed reference).
- WASD moves in the local tangent plane; mouse look yaw around the local up, pitch on the camera.
- **Jetpack**: Space = away from the asteroid centre, Ctrl = toward it (thrust 26 m/s² vs gravity 9.8).
- Camera rides along the local up, so it never clips through the underside.
- Suit HUD: mass, mass bar, spin (+% vs start), removed mass, cargo breakdown, charge/drill status, scanner composition, charter progress.

### Factory and build mode
- **Build mode** (**B**): DDA-targeted hologram, surface-normal orientation, green/red/amber validity (red = blocked, amber = unaffordable), **R** rotates around the surface normal, LMB places.
- Belts show a yellow flow arrow (both in the hologram and after placement); flow runs from the start end to the arrow.
- **Dismantle** (**X**): aim at a machine and press X for a 50% refund. Misplaced belts and fabricators are recoverable.
- **Six machines**, selected with **1–6**:

  | Key | Machine | Cost |
  |---|---|---|
  | 1 | Furnace | 40 cr |
  | 2 | Mining rig | 70 cr |
  | 3 | Belt | 10 cr |
  | 4 | Storage | 20 cr |
  | 5 | Generator | 80 cr |
  | 6 | Fabricator | 90 cr |

- Hologram and foundation adapt to machine size (2×2×2, 1×1, 0.6×0.2×4 belt, 2×1.6×2 fabricator); plinths fill uneven ground.
- Footprint placer validated on **168/168 flat** and **444/444 uneven** sampled spots; all six machine sizes remain valid.
- **Look-at machine panel** shows live input/output, power state, and recipe for whichever machine you aim at.
- **Contextual prompt**: `[E] Deposit 5 iron + 2 ice into Furnace`, `[E] Collect 8 from Fabricator`, or `[T] Trade / upgrade` near the terminal.

### UI and onboarding
- **Suit cargo inventory** (**I**): centered manifest with a capacity bar, seven live material slots (iron ingot, steel, beam, iron ore, ice, basalt, regolith), manifest value in credits, item-type count, and a FULL warning. Slots show a colour chip, name, unit count, and either a sell price or `inert · jettison`; tooltips describe each material. Click a slot to select it, then **Jettison 1**, **Jettison stack**, or **Vent all rock**. Empty slots dim. Close with I, Esc, or the ✕ button. Opening it releases the mouse, stops the player, closes build/terminal UI, and blocks drilling/movement while visible.
- The side HUD now keeps only a compact cargo summary (`46/200 u · 222 cr · [I] inventory`) instead of listing every item.
- Panelised HUD: stats VBox (top-left), tutorial panel (top-centre), interaction prompt (lower-centre), hint bar (bottom), drill bar, mass flash, crosshair.
- Tutorial manager with **8 objective steps tied to real state**: scan, drill, collect, deposit, sell, automate, refine steel, deliver the charter.
- Contract progress in the stats panel and terminal; completion changes the tutorial to a charter-complete message.

---

## 2. Verified metrics

| Metric | Result |
|---|---|
| Voxel mesh rebuild | ~11 ms (10,800 tris) |
| 5 m drill end-to-end | ~40 ms |
| Furnace cycle | 8 steel from 10 iron + 5 ice in 6 s |
| Fabricator cycle | 2 beams from 4 steel in 4 s |
| Belt throughput | 240 u/min, material id preserved |
| Full chain | rig → belt → furnace → belt → fabricator produced 8 beams |
| Contract | 6 beams → 400 cr, HUD + terminal updated |
| Inventory UI | 7 material slots, selection + jettison, live counts/value, capacity + FULL states verified |
| Terminal selling | partial quantity, per-material Sell/All, other stock untouched |
| Save/load | machines, belts, inventories, cargo, contract restored |
| Build placement | all six types spend the right credits and place validly |
| Flat placement validity | 168/168 |
| Uneven placement validity | 444/444 |
| Pole-walk forward step | 2° max (was 178°) |
| Jetpack lift | +10.2 m in 1.5 s |
| Underside camera | 20.6 m from centre (surface 18 m) |

---

## 3. Remaining vertical-slice work

### P0 — required to meet the H1/H2/H4 gate
- [x] **Scanner** (active pulse, composition HUD, ore glow).
- [x] **Automation**: mining rig, belts, generator, storage, fabricator, steel/beam chain.
- [x] **Charter contract** with a clear win state.
- [ ] **Onboarding playtest**: 5–10 external players through the 30-minute beat sheet.
- [ ] **Mass legibility survey**: H2 question after a 4 m charge.
- [ ] **20-machine placement test**: time a first-time player placing 20 machines.
- [ ] **Min-spec performance pass** on target hardware (60 fps).

### P1 — core-loop completeness
- [ ] Carve modes: bore, slice, sphere, precision, fracture.
- [ ] Hand drill / cutter / thermal lance rates and heat.
- [ ] Power network: RTG, solar, battery, cable, satisfaction.
- [ ] Heat network: radiator, heat pipe, throttling.
- [ ] Structural graph: anchors, stress gauge, local collapse.
- [ ] More recipes: components, plates, fuel, life support.
- [x] Dismantle machines (X, 50% refund).
- [ ] Blueprints (save/stamp 32³) and construction undo history.
- [ ] Factory overview panel (production/power/heat/logistics).

### P2 — polish
- [ ] 2-player co-op (player sync, voxel edits, machine state).
- [ ] Art pass: machine LODs, asteroid material set, one vug kit.
- [ ] Audio pass: drill, furnace, belt, ambience, radio.
- [ ] Save autosave at boundaries + corruption recovery.

---

## 4. How to run

1. Close the Godot editor if a previous build is running (it locks the Rust DLL).
2. Open `C:\Users\Admin\dev\industeroids\project.godot` in **Godot 4.7**.
3. Press **Play**.

**Controls:** WASD move · mouse look · Space jetpack out · Ctrl jetpack in · **hold Q** scan · **hold LMB** drill · **E** machine interact · **T** terminal · **I** cargo inventory · **G** place charge · **H** detonate · **B** build · **1–6** select machine · **R** rotate · **X** dismantle · F5/F9 save/load · Esc free mouse / close UI.

**First loop:** sell the starter ingots → buy a charge or drill upgrade → scan for iron and ice → drill both → smelt steel → build a generator/rig/belt line → build a fabricator → deliver 6 beams to complete the charter.

---

## 5. Engineering notes

- **Rust extension**: `rust/src/lib.rs` builds to `rust/bin/industeroids_native_v3.dll`; `industeroids.gdextension` points at it. Rebuild with `cargo build --release --target-dir target2` (the default target path may be locked by a running editor), then copy the DLL.
- **Voxel convention**: voxel `v` spans `[v, v+1)` at 1 m; the generator tests corner coordinates, so the visual surface sits at radius+1. Cosmetic only.
- **Player orientation**: basis is parallel-transported; do not reintroduce a fixed reference vector for the player frame.
- **Machine orientation**: `_surface_basis(normal)` aligns local Y with the placement face; top faces upright, walls rotated, underside inverted.
- **Machine interface**: every machine exposes `machine_type`, `accepts(mat)`, `add_input(mat, n)`, `pull_one() -> int`, `get_output()`, `serialize()`, `restore(data)`. Belts and the player use this common contract.
- **Power**: temporary proximity rule (`MachinePower.has_power` within 16 m of a generator); real cables are Alpha work.
- **Save version 2** stores every machine/belt transform, machine inventories, and contract state. Bump the version when the shape changes.
- **Validation**: `python3 tools/check_docs.py`, `python3 tools/balance_check.py`, `python3 -m unittest discover -s tests -v`.

---

## 6. Next milestone after the slice

Move to **Alpha** per `docs/spec/10-production.md`: 3 sectors, 50 machines, 120 recipes, 4-player co-op, mod API v1. The slice proves the risky systems (voxel meshing, destruction, mass, placement, ore loop, automated production, charter completion); Alpha is content and network scale.
