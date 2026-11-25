# 03 — Mining and Construction

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `02-world-and-asteroids.md`
**Feeds into:** `04-industry.md`, `05-logistics.md`, `09-technology.md`

---

## 1. Design intent

Mining and construction are one continuous act. The player carves a hole, and that hole is immediately a room, a shaft, a foundation, or a machine mount. There is no "mining mode" and "building mode" beyond the tool in hand. The fantasy is **direct physical authorship**: you cut the rock, you place the machine, you feel the mass move.

Two rules govern every interaction:

1. **Nothing is free.** Removing rock changes mass, structure, heat, and value. Adding a machine changes load, power, heat, and logistics.
2. **Nothing is hidden.** Stress, mass, heat, power, and depletion are visible or instrumented before they become a problem.

---

## 2. Player movement and suit

### 2.1 Movement modes and parallel-transported local gravity
| Mode | Speed / Thrust | Input | Use | Constraints |
|---|---:|---|---|---|
| Walk (mag-boots) | 3.6 m/s (3.2–3.6 m/s) | WASD | Any asteroid surface (top, walls, underside) | Tangential to local radial gravity; load-scaled |
| Sprint | 5.5 m/s | Shift + WASD | Traversing known areas | Disabled above 80% cargo load |
| Jetpack Out (Radial Up) | 26.0 m/s² thrust | Space | Lift off surface, climb shafts, hop craters | Drains jetpack fuel (`10/s`, regens `6/s`); velocity capped at 20 m/s |
| Jetpack In (Radial Down) | 26.0 m/s² thrust | Ctrl | Drop rapidly onto low-g rock, stick landings | Pulls toward asteroid center against microgravity drift |
| Grapple/tether | 30 m | Middle mouse / Alt | Crossing voids, hauling, safety | Anchor required; line-of-sight |
| Ladder/climb | 2.0 m/s | W/S on ladder | Shafts, rigs | Stamina-free; cargo slows |
| Spin habitat walk | 2.5 m/s | WASD | Rotating habitats | Coriolis; loose objects drift |

#### Radial local-gravity & parallel transport (proven in vertical slice)
- **No "World Down":** At every physics frame, the player's local `up` vector is computed radially away from the asteroid center: `up = -(asteroid.global_position - global_position).normalized()`.
- **Parallel-transported body basis:** Using a fixed world reference vector (like `Vector3.FORWARD`) to construct the player basis causes a 178° camera snap when walking over the poles. Instead, the player's `body_basis` is incrementally rotated from the previous frame's `old_up = body_basis.y` to the new `up` via the shortest-arc quaternion:
  `body_basis = (Basis(Quaternion(old_up, up)) * body_basis).orthonormalized()`
  Mouse yaw rotates `body_basis` around `up`; mouse pitch rotates the child `Camera3D` (positioned at `Vector3(0, 1.6, 0)` in local space, clamped to `±1.35 rad`). Verified pole-walk step is **≤2° max** with zero underside camera clipping.
- **Tangential steering:** Movement wish-vectors are projected onto the local tangent plane (`wish = wish - up * wish.dot(up)`), accelerating tangential velocity (`30 m/s²`) without wiping out vertical jetpack or gravity velocity along `up`.

### 2.2 Suit
| System | Standard | Upgraded | Notes |
|---|---:|---:|---|
| Oxygen | 20 min (1,200 s) | 45 min | Warning at 5 min; auto-refill at rig/airlock |
| Power | 30 min (1,800 s) | 60 min | Tools drain (`0.5×` baseline); recharge at rig |
| Cargo capacity | 100 u (5 t) standard; **200 u** starter/upgraded | 200 u (10 t) | Movement penalty scales with load |
| Armor | 100 | 200 | Radiation/impact protection |
| Battery recharge | 5 min | 2 min | At rig/charging station |

Oxygen and power are **environmental constraints**, not survival meters. They create trip planning and tether discipline; they do not require food, water, or sleep.

### 2.3 Cargo, physical pickups, and waste-rock jettison
- **Industrial vs. suit unit scale:** In belt/ship logistics, `1 u = 50 kg` (`20 u = 1 t`). Suit compression frames scale personal handling (`10–50 kg/u` effective encumbrance) so a 200 u backpack is haulable while still imposing a tangible movement penalty:
  - Movement speed multiplier: `1.0 - 0.3 × (cargo_mass / cargo_capacity)`.
  - Heavy cargo disables sprinting above 80% load.
- **Physical 3D pickups (`pickup.gd`):** Breaking rock never teleports items straight into an invisible counter. Every broken voxel or blast spawns physical, spinning, mineral-colored 3D chunks (`0.35 m` emissive cubes, `120 s` lifetime):
  - **Magnetic vacuum:** Within `4.5 m`, pickups accelerate toward the player at `9.0 m/s` and are collected within `1.4 m`.
  - **Hard capacity gate:** If `cargo_units + units > CARGO_CAP`, `try_collect()` rejects the pickup, flashes `Cargo full — sell at terminal (T)`, and the physical chunk remains on the ground until capacity is freed.
- **Waste rock friction & Suit Cargo Manifest (`I`):**
  - Non-selective mining and demolition blasts spawn **inert rock pickups (basalt, regolith)** alongside iron ore and ice.
  - Because inert rock occupies real suit capacity and has no buyer at the Assay Terminal, players must manage their manifest (`I`): click any of the **7 material slots** (`iron ingot`, `steel`, `steel beam`, `iron ore`, `ice`, `basalt`, `regolith`) to inspect it, and click **Jettison 1**, **Jettison stack**, or **Vent all rock** to purge worthless stone into space (or feed it into a mid-game crusher/concrete mixer for plinths and ballast).

---

## 3. Mining tools

### 3.1 Tool table
| Tool | Unlock | Removal | Rate / Timing | Range | Power | Heat | Use |
|---|---|---|---|---:|---:|---:|---|
| **Hand drill Mk I** | Start | 0.6 m sphere (1 voxel) | `power 1.0 / hardness` (~0.6–1.6 s/voxel; 120 u/min nominal) | 3.5 m | 2 kW | 1 kW | Starter; precision; soft rock |
| **Hand drill Mk II** | Terminal (50 cr) | 0.6 m sphere | `power 2.0 / hardness` (2× break speed) | 5.0 m | 3 kW | 1.5 kW | High walls, faster iron extraction |
| **Hand drill Mk III** | Terminal (50 cr) | 0.6 m sphere | `power 4.0 / hardness` (4× break speed) | 6.5 m | 4 kW | 2 kW | Rapid room carving, deep seams |
| **Demolition charge** | Start (2) / Terminal (10 cr) | 4.0 m blast sphere | Instant on remote detonate (`H`) (~100–265 t removed) | 8.0 m placement (`G`) | — | blast | Bulk cratering, vein exposure, multi-charge daisy chain |
| **Cutter** | Charter 1 | 0.3 m beam | 240 u/min | 4.5 m | 4 kW | 3 kW | Clean cuts, salvage, trimming |
| **Thermal lance** | Charter 3 | 0.8 m bore | 720 u/min | 6.0 m | 12 kW | 20 kW | Hard rock, deep holes |
| **Shaped charge** | Charter 3 | 2 m radius | 2,000 u instant | 8.0 m | — | blast | Directional fracture, controlled collapse |
| **Mining rig** | Charter 1–2 (70 cr) | 2.2 m downward pocket | 1 bore/s (filters ore/ice; 600 u/min industrial) | 6.0 m depth scan | 25 kW | 15 kW | First automated extraction; requires generator within 16 m |
| **Bore rig** | Charter 5 | 4 m bore | 1,800 u/min | 24.0 m | 120 kW | 80 kW | Industrial extraction |
| **Nano cutter** | Charter 7 | 0.2 m beam | 1,200 u/min | 8.0 m | 8 kW | 2 kW | Exotic materials, precision |
| **Asteroid muncher** | Charter 8 | 10 m intake | 12,000 u/min | — | 2 MW | 1.2 MW | Endgame bulk consumption |

### 3.1.1 Hardness-timed drilling & remote demolition (proven in vertical slice)
- **Timed hold-to-drill (`_update_drill`):**
  - Aiming at a solid voxel within `drill_range` switches the reticle from `+` to a crimson target lock `◉`.
  - Holding **LMB** accumulates `drill_progress += (drill_power / hardness_of(mat)) * delta`, displayed on a dedicated progress bar (`DrillBar`) directly beneath the crosshair. Switching target voxels resets `drill_progress` to `0.0`.
  - Material hardness ladder (starter slice): **Regolith `0.6`** (~650 ms at Mk I) → **Ice `0.9`** (~900 ms) → **Basalt `1.0`** (~1.0 s) → **Iron Ore `1.6`** (~1.6 s). Mantle and core alloys scale up to `10.0`.
  - At `drill_progress >= 1.0`, the voxel breaks (`drill_sphere(center, 0.6)`), spawns a physical 3D pickup (`_spawn_pickup(center, mat, 1)`), recomputes asteroid mass and angular momentum, and flashes the mass/spin delta (`-2.5 t (0.00%) · spin +0.01% · 10 ms`).
- **Placeable & remote-detonated demolition charges (`G` / `H`):**
  - Pressing **G** raycasts up to `8.0 m` and plants a physical charge node (`charge.gd` — metallic housing with an emissive red beacon orb) offset `0.3 m` along the surface normal, consuming `1` charge from inventory.
  - Players can plant multiple charges along a vein or ceiling, back away to safety, and press **H** to detonate all planted charges simultaneously.
  - Each detonation carves a `4.0 m` radius sphere (`~263 t` removed), updates `last_removed_materials`, and scatters clustered 3D pickups (`clampi(ceil(count / 8.0), 1, 8)` pickups per material) across the crater.

### 3.2 Mining modes
- **Bore:** remove a cylindrical volume; good for tunnels and shafts.
- **Slice:** remove a planar cut; good for rooms, salvage, and clean walls.
- **Sphere:** remove a spherical volume; good for caverns and ore pods.
- **Precision:** remove a single voxel/small cluster; good for crystals and delicate structures.
- **Fracture:** apply stress to a region; if it exceeds toughness, a chunk separates; good for bulk and for controlled collapse.

The player switches modes with the tool wheel or a modifier key. Each mode has a distinct reticle, sound, and debris pattern.

### 3.3 Feedback
- **Visual:** dust plume, sparks, glowing hot rock, chip color matching material, crack decals, debris chunks.
- **Audio:** drill pitch by material, structural creaks, gas hiss, ore chime, suit warnings.
- **Haptic (controller):** rumble by hardness; not required.
- **HUD:** ore type, yield, hardness, heat, structural stress, tool wear.
- **Number pop:** ore units collected, value estimate, contamination warning.

### 3.4 Mining rules
- **Ore is in the rock, not in a menu.** The player sees the vein; the scanner confirms; the drill extracts.
- **Hardness matters.** Hard rock slows drilling, heats the tool, and wears bits; thermal lance/shaped charges are alternatives.
- **Volatiles matter.** Drilling a methane pocket can ignite; the scanner warns; vent first or drill remotely.
- **Structure matters.** Removing support can collapse the roof; leave pillars, arch ceilings, or reinforce.
- **Value matters.** A crystal vug may be worth more intact than pulverized; precision mining preserves value.
- **Depletion is visible.** The scanner shows remaining ore and confidence; mined-out zones change color/texture.

---

## 4. Mass, inertia, and spin

### 4.1 Why mass matters
The asteroid is not a static level. It is a body with mass, spin, and structural load. Extraction changes all three. This is the core differentiator; it must be felt in the first hour.

### 4.2 Model
- **Mass:** `M = Σ (voxel volume × density) + Σ module mass`.
- **Center of mass:** weighted average of voxel/module positions.
- **Inertia tensor:** approximated from a coarse grid of mass points (brick centers); recomputed on significant edits.
- **Spin:** angular momentum `L = I ω`. With no external torque, removing mass changes `I`, so `ω` changes:
  `ω' = (I ω) / I'`.
- **Torque:** thrusters, impacts, tether pulls, and machine vibration apply torque; the player can mount **attitude control thrusters** to stabilize or spin up.
- **Gravity:** `a = ω² r` at radius `r`; at 2 rpm and 30 m, `a ≈ 1.32 m/s²` (0.13 g); at 5 rpm, `a ≈ 8.2 m/s²` (0.84 g). High spin is useful for habitation but stresses structures.
- **Delta-v:** `Δv = F × t / M`; moving a 200k t asteroid with a 1 MN thruster gives 0.005 m/s²; a 1 m/s change takes 200 s.

### 4.3 Visible consequences
- Loose items drift toward the new "down" or away from the surface.
- The horizon spins faster/slower; the player's mag-boots compensate but visuals shift.
- Tethers and cargo feel different; a heavy module is harder to maneuver.
- Structural load changes; warnings may appear after a big extraction.
- Orbital transfer windows and route times change if the asteroid is nudged.
- The scanner's mass budget shows `mass remaining`, `spin`, `delta-v to stop`, and `center of mass`.

### 4.4 Player tools for mass
- **Attitude thrusters:** small, fuel-fed; torque control; unlocked charter 3.
- **Anchor Brake:** a tether/anchor that resists spin; converts angular momentum to heat over time.
- **Ballast:** waste rock can be re-anchored or ejected to adjust mass distribution.
- **Tug:** late-game ship that can move small asteroids; huge fuel cost.
- **Spin habitat:** intentionally spin a hollowed asteroid for gravity; requires structural reinforcement.

### 4.5 Worked example
A 25 m radius asteroid, density 2.5 t/m³, mass ≈ 163,600 t. Radius of gyration ≈ 16 m; inertia ≈ 0.4 M r² ≈ 1.67×10¹⁰ kg·m². Initial spin 0.5 rpm (ω = 0.0524 rad/s). Removing 20% of mass from the outer shell (uniformly) reduces inertia by roughly 36%, so spin increases to ~0.78 rpm if angular momentum is conserved. The player sees the horizon speed up, loose rocks drift, and a structural warning on a heavy module. They can fire thrusters to slow it, or use the spin for a habitat. This is a **decision**, not a nuisance.

---

## 5. Structural integrity

### 5.1 Structural graph
- **Cells:** 2–4 m clusters of voxels, grouped by material and connectivity.
- **Nodes:** rock cells, anchors, modules, beams, reinforcement.
- **Edges:** adjacency, anchors, beams.
- **Loads:** mass × acceleration (spin, gravity, thrust) + external forces (impacts, pressure, tether tension).
- **Capacity:** material strength × cross-section × reinforcement factor.
- **Stress ratio:** `load / capacity`; warnings at 0.8, failure at 1.0.
- **Recompute:** on edits, module changes, thrust, and every 1 s when loads change; cached otherwise.

### 5.2 Failure behavior
- **Telegraph:** creaks, dust, cracks, HUD strain gauge, 10–30 s warning (scales with size).
- **Progressive collapse:** local cells fail, dropping chunks; the failure propagates along load paths, not the whole asteroid at once.
- **Damage:** modules in the failure zone take damage; ore may be buried; player can be crushed.
- **Recovery:** clear debris, reinforce, rebuild; no permanent loss unless the player abandons.
- **No spontaneous collapse:** a stable asteroid stays stable until disturbed.

### 5.3 Reinforcement
| Method | Strength | Mass | Cost | Use |
|---|---:|---:|---|---|
| Rock bolt | +20% local | Low | Cheap | Quick support |
| Steel rib | +100% local | Medium | Moderate | Tunnels, rooms |
| Sprayed regolith concrete | +50% surface | Medium | Cheap | Sealing, dust control |
| Structural beam | +200% span | High | Expensive | Large rooms, modules |
| Anchor cluster | +300% module | Medium | Moderate | Heavy machines |
| Active support | +150% dynamic | High | Power | Spin habitats, large shafts |

### 5.4 Design rules
- **Mining should create architecture, not just holes.** A good miner leaves pillars and arches; a careless one causes collapses.
- **Warnings must be legible.** The HUD shows the stress ratio and the failing member; the audio/visual tells are unmistakable.
- **Collapse must be survivable.** The player can escape, repair, or rebuild; it is a setback, not a wipe.
- **Structure should not be a spreadsheet.** The player uses visual cues and a simple strain gauge, not a finite-element solver.

---

## 6. Construction

### 6.1 Build modes
| Mode | Anchor | Grid | Use |
|---|---|---|---|
| **Surface** | Rock surface | 2 m | Outpost modules, solar, radiators |
| **Interior** | Rock wall/floor/ceiling | 1 m | Factory inside a carved room |
| **Structure** | Player-built frame | 1 m | Large rooms, stations, shipyard |
| **Free** | Station/ship frame | 0.5 m | Orbital modules, vehicles |
| **Blueprint** | Any valid anchor | Blueprint grid | Stamping saved designs |

### 6.2 Build grammar, surface-normal orientation, and automatic foundation plinths
- **Surface-normal orientation (`_surface_basis(normal, yaw_offset)`):**
  - Machines are never locked to world `+Y`. The targeted voxel face normal `n` (recovered from the DDA raycast's last-stepped axis) defines the machine's local `+Y` axis.
  - A tangent reference vector (`Vector3.FORWARD` projected onto the plane perpendicular to `n`, falling back to `Vector3.RIGHT` when `|n · FORWARD| ≈ 1`) is rotated around `n` by `hologram_rotation` (`R` key, 90°/15° steps) to construct an orthonormal `Basis(right, up, -fwd)`. Top placements sit upright, wall placements mount horizontally, and underside placements invert cleanly.
- **Multi-column footprint scanner & automatic foundation plinths (`_compute_placement`):**
  - For a machine of size `(size.x, size.y, size.z)`, the placer scans an `fw × fd` column footprint (`ceil(size.x) × ceil(size.z)`), marching downward through each column `(x0 + dx, z0 + dz)` to find both the lowest surface voxel `min_top` and highest surface voxel `max_top`.
  - The machine sits flush on top of the highest column (`base_y = max_top + 1`), verified clear of solid rock via `asteroid.is_area_clear(candidate, half_extents)`.
  - Whenever `foundation_depth = base_y - (min_top + 1) > 0.05 m` (uneven or stepped asteroid rock), placement **automatically extrudes a structural foundation plinth** (`BoxMesh` of size `(size.x, foundation_depth, size.z)`) underneath the machine down to `min_top + 1`. Validated on **168/168 flat** and **444/444 uneven** asteroid surface spots with zero floating machines.
- **Three-state hologram preview:**
  - **Emerald Green (`Color(0.2, 0.9, 0.3, 0.45)`):** Footprint is geometrically valid and player has sufficient credits/materials.
  - **Amber (`Color(1.0, 0.55, 0.15, 0.45)`):** Footprint is geometrically valid, but player lacks credits/materials (HUD prompt turns amber and states `need N more cr`).
  - **Crimson (`Color(0.9, 0.2, 0.2, 0.45)`):** Blocked by existing rock or invalid clearance.
- **Directional belt flow arrow:** Selecting the Belt (`3`) attaches a glowing forward cone arrow (`Arrow`) to both the build hologram and the placed belt mesh, showing the exact `-Z → +Z` pull-to-deposit flow direction before and after placement.
- **Dismantle (`X`):** Aiming at any placed machine within `9.0 m` and pressing **X** immediately deconstructs it, removes it from the scene tree, and refunds **50% of its credit/material cost** (`Dismantled Furnace (+20 cr)`).
- **Snapping, nudging, zoop, undo, and blueprint stamping:** Grid/port snapping, 0.25 m nudging, drag-to-zoop belts/walls, 20-step undo history, and volume blueprint stamping (`32³` to `64³`).

### 6.3 Anchors and load
- Every surface/interior module requires **N anchors** (1–8) drilled into rock or structure.
- Anchor strength 50–500 kN; anchor depth 0.5–3 m; rock strength matters.
- Module mass 0.5–50 t (some 200 t).
- Load at anchor = module mass × acceleration / anchor count + dynamic loads.
- If stress > capacity, anchors pull out, module shifts/damages; warning first.
- **Anchor placement is a mini-game:** find solid rock, avoid fractures, distribute load.

### 6.4 Modules and ports
- Modules have:
  - **Footprint** (m²) and **height** (m).
  - **Mass** (t), **power** (kW), **heat** (kW), **fluid ports**, **item ports**, **data ports**.
  - **Anchors** and **access panels**.
  - **Recipes** (if production), **storage** (if container), **range** (if logistics).
- Ports auto-connect within 1 m; visible cables/pipes/belts.
- **No wireless power** at launch (except late-game beamed power); physical connections are part of the fantasy.
- **Maintenance access:** machines have a panel the player can open; repairs use spare parts; no lubrication minigame.

### 6.5 Blueprints
| Tier | Volume | Unlock | Limits |
|---|---:|---|---|
| Mk I | 32×32×32 m | Charter 2 | 200 modules; no exotic |
| Mk II | 48×48×48 m | Charter 5 | 500 modules; includes pipes |
| Mk III | 64×64×64 m | Charter 7 | 1,000 modules; includes logic |
- Blueprints store modules, belts, pipes, cables, settings, paint, and labels.
- Stamping requires materials and valid anchors; ghost shows missing resources.
- Blueprints can be shared (file/Workshop); co-op shares the team library.
- **No free stamps:** the game never gives resources for a blueprint; it only saves time.
- **Blueprint limits** exist to protect performance and embodiment; the UI explains why.

### 6.6 Power, heat, and fluids
- **Power:** cables/bus; generators; batteries; priority; breakers. See `04-industry.md` for numbers.
- **Heat:** machines produce heat; radiators dissipate; heat pipes/coolant loops; thermal throttling.
- **Fluids:** pipes with pressure/flow; tanks; pumps; valves; vents. 4–6 fluids at launch.
- **Connections:** visible and physical; a disconnected cable is obvious; no hidden magic.

### 6.7 Paint, labels, and ownership
- Paint colors/materials for modules and structures; decals; labels/signs.
- Name modules, rooms, and claims; a "claim plate" shows the player's company.
- Photo mode: free camera, filters, depth of field, hide HUD; shareable screenshots.
- These are **retention features**: ownership is emotional, not cosmetic microtransactions.

---

## 7. Heat and thermal management

### 7.1 Model (launch)
- Each machine has `heat_output` (kW), `max_temp` (K), `thermal_mass` (kJ/K), and `heat_factor`.
- Heat network: graph of machines, heat pipes, coolant loops, radiators, and rock thermal zones.
- Radiator dissipation (simplified):
  `Q_rad = 5 kW/m² × (T_rad / 400 K)^4 × cleanliness`
  At 400 K: 5 kW/m²; at 600 K: 25.3 kW/m²; at 800 K: 80 kW/m².
- Coolant loop: carries heat from machines to radiators; pump power; coolant temp.
- Rock conduction: drilling and smelting heat nearby rock; can cause thermal stress/fracture; can be used for geothermal power.
- If heat > 80% of capacity: warning, efficiency drop; >100%: throttle, damage, fire/explosion risk.

### 7.2 Design intent
Heat is the **vacuum-specific factory puzzle**. Unlike Satisfactory's fluids, heat is invisible but has clear physical tells (glow, shimmer, radiators). It forces players to think about surface area, shade, dust, and placement. It is simplified to a network budget, not a full 3D thermodynamic simulation.

### 7.3 Counters
- Radiators (deployable, fragile, dust-sensitive).
- Heat pumps (move heat against gradient; power cost).
- Coolant loops (higher capacity; complexity).
- Thermal mass (sink heat into rock/water for peak shaving).
- Underclocking (less heat per item).
- Shade/reflectors (reduce solar gain).
- Venting (dump heat with coolant loss; emergency).

---

## 8. Worked construction example

**Goal:** carve a 3×3×3 m room, anchor a smelter, power it, and start a belt.

1. **Scan:** room site is basalt (hardness 6), no fractures; 12 m from the seed rig.
2. **Carve:** hand drill 1,350 u of rock (27 m³ × 2.5 t/m³ = 67.5 t = 1,350 u) in ~11 min; or mining rig in ~2.25 min. Mass removed: 67.5 t.
3. **Reinforce:** two steel ribs on the ceiling (+100% local); 0.4 t each; 20 min? No, build time 30 s.
4. **Anchor smelter:** 6 t module, 4 anchors × 100 kN; at 0.5 rpm and 12 m radius, load ≈ 0.2 kN total, ~0.05 kN per anchor; ample margin.
5. **Power:** cable from rig (5 kW) to smelter (60 kW); need a generator upgrade or battery; the rig's RTG is insufficient. Player builds a solar panel (5 kW) + battery, or a fission generator later.
6. **Heat:** smelter 40 kW heat; one 8 m² radiator at 400 K dissipates 40 kW; place on surface, clear of dust.
7. **Belt:** mining rig 600 u/min → belt Mk II 720 u/min → furnace row (6 × 100 = 600 u/min). Start with 3 furnaces (300 u/min) and a buffer, or underclock the rig; the furnace row is the bottleneck until it is balanced.
8. **Result:** a lit, working room with a visible bottleneck; the player learns ratios by looking.

This example is the **vertical slice acceptance test**.

---

## 9. Controls (default — aligned with vertical slice)

| Action | Key | Notes |
|---|---|---|
| Move (local tangent plane) | WASD | Relative to parallel-transported local gravity |
| Sprint | Shift | Disabled above 80% cargo load |
| Jetpack Out (away from center) | Space | Hold to thrust along radial `+up` |
| Jetpack In (toward center) | Ctrl | Hold to thrust along radial `-up` |
| Primary tool / Drill / Place | Hold LMB | Timed hardness drill (normal); place machine (build mode) |
| Exit build mode / Alt mode | RMB | Cancels build hologram or switches tool cut mode |
| Sub-surface Scanner Pulse | Hold Q | 30 m emissive ore-highlighting wave + live HUD composition |
| Machine Interact (Deposit / Collect) | E | Context-aware: deposits accepted cargo or pulls finished output |
| Assay Terminal | T | Itemised SpinBox selling, charter delivery, charges & drill upgrades |
| Suit Cargo Manifest | I (or Tab) | 7-material visual slots, capacity bar, select & jettison/vent rock |
| Place Demolition Charge | G | Plants blinking charge beacon on surface within 8 m |
| Detonate Charges | H | Remote-detonates all planted charges (4 m blast sphere) |
| Build Mode Toggle | B | Opens surface-normal hologram placer |
| Select Machine (Build Mode) | 1–9 and 0 | Per page; **Tab** cycles pages (13 machines) |
| Build Page | Tab | Page 1 core machines; page 2 electronics (Wire/Circuit/Control) |
| Rotate Hologram | R | Rotates around local surface normal |
| Dismantle Aimed Machine | X | Deconstructs machine within 9 m for 50% credit refund |
| Quick Save / Quick Load | F5 / F9 | Versioned JSON/binary save (voxels, machines, belts, cargo, charter) |
| Claim Board / Contracts / Codex | M / J / K | Claim travel and reference screens |
| Co-op session panel | C | Host / join / leave ENet session |
| Ping (co-op) / Push-to-talk | Middle mouse / V | Multiplayer coordination |
| Close UI / Pause / Free Mouse | Esc | Closes open inventory or terminal first; otherwise toggles mouse capture |

All controls remappable; controller support at launch; Steam Deck verified.

---

## 10. Acceptance criteria

- [ ] A new player can drill, collect, and place a machine in a carved room within 30 minutes.
- [ ] Carving updates mesh, collision, mass, and structure within 100 ms for a 1 m radius edit.
- [ ] The scanner reports ore type, grade, hardness, and structural risk before mining.
- [ ] Removing 20–25% of a small asteroid visibly changes spin/inertia and triggers a decision.
- [ ] Structural warnings appear at 80% stress; collapse is telegraphed and local, not a full wipe.
- [ ] Anchors distribute load; a heavy module on weak rock warns and fails visibly.
- [ ] Build grammar supports placement, snapping, rotation, nudging, zoop, undo, dismantle, and blueprint stamping.
- [ ] Heat network supports at least 20 machines and 10 radiators without UI confusion.
- [ ] Power/heat/fluid connections are visible and physically plausible.
- [ ] Blueprints respect material costs and anchor validity; no free stamps.
- [ ] Controls are fully remappable; controller and Steam Deck are playable.
- [ ] The worked example (carve room → smelter → power → belt) is completable in 20–30 min by a first-time player.

*Next: `04-industry.md`.*
