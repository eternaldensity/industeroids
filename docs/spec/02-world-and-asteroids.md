# 02 — World and Asteroids

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `00-vision.md`, `01-core-loop.md`
**Feeds into:** `03-mining-and-construction.md`, `04-industry.md`, `09-technology.md`

---

## 1. World overview

The game takes place in the **Vesper Reach**, a debris belt orbiting the gas giant **Erebus**. The belt is the remains of the moon **Nyx**, shattered approximately 200 years before the game begins. It is rich in exposed core material, volatile ices, and precursor alloys.

### 1.1 Scale
| Unit | Value | Notes |
|---|---|---|
| Player height | 1.8 m | Standard human |
| Playable asteroid radius | 20–150 m | 25–120 m typical; 300–600 m planetoids as set pieces |
| Asteroid mass | 160k–35M t (typical 25–120 m: 160k–18M t) | Density 1.8–4.5 t/m³ |
| Claim sector | 5–20 km | Local navigation space |
| Belt sector | 180k–750k km radius | Orbital band around Erebus |
| Resource unit (u) | 50 kg | 1 belt item = 1 u; 20 u = 1 t |
| Ore fraction | 0.2–3% by mass | High-grade small rocks; low-grade large rocks |
| Claim ore budget | 2,000–200,000 u | 100–10,000 t; scales with claim class |
| Day/night cycle | 40–70 min | Erebus shadow; depends on orbit |

The numbers are tuned so that a **standard claim** is 3–6 hours of active industry, not a real-life mining operation. Realism is a texture, not a spreadsheet.

### 1.2 Coordinate and physics model
- **World units:** 1 unit = 1 meter.
- **No "World Down" (Radial Local Gravity):** Inside an asteroid's gravity well (`dist < radius_m + 15 m`), local "up" is strictly radial (`up = (player_pos - asteroid_center).normalized()`). There is no privileged `+Y` world floor: the northern hemisphere, equator, and southern underside are equally walkable and buildable.
- **Parallel-transported reference frame:** To prevent gimbal lock or 180° yaw snaps at the poles, the player's body basis is parallel-transported frame-to-frame via the shortest-arc quaternion `Quaternion(old_up, new_up)` and orthonormalized. Machines and build holograms construct their local basis directly from the targeted voxel face normal (`_surface_basis(normal, yaw_offset)`).
- **Floating origin:** the render origin rebases near the player at sector scale; physics uses the asteroid's local frame.
- **Gravity & mag-boots:** microgravity outside the capture envelope; radial surface attraction (`9.8 m/s²` effective mag-boot/local pull on the asteroid shell) keeps movement crisp while jetpack thrust (`26 m/s²` along `+up` via `Space` or `-up` via `Ctrl`) lets the player lift off or drop onto any face.
- **Asteroid motion:** Keplerian rails around Erebus; no n-body simulation. Player ships use impulse burns with autopilot.
- **Time:** real-time 1×; 10×/60× acceleration when safe (see `01-core-loop.md`).
- **Determinism:** fixed-seed generation, fixed-tick factory (`10 Hz`), deterministic orbital rails; physics is client-side for the player, server-authoritative for edits/objects in co-op.

---

## 2. The Vesper Reach

### 2.1 Erebus and Nyx
- **Erebus:** a gas giant, 11.2 Earth masses, radius 58,000 km, 9.6-hour rotation. It dominates the sky; its rings are faint and icy.
- **Nyx:** a shattered moon, originally ~1,200 km diameter, now a debris belt. The largest remnant is **Nyx Core**, a 40 km nickel-iron fragment with precursor structures.
- **The Cinder Event:** the official cause is tidal disruption. The truth (revealed through play) is that Nyx was an engine designed to move the moon; it failed and tore itself apart.

### 2.2 Sectors
| # | Sector | Radius | Primary geology | Hazard | Charter | Signature |
|---|---|---|---:|---|---|---|
| 1 | **Cinder Shoal** | 180k km | C-type, S-type, ice | Low | 1–2 | Tutorial; gentle spin; rich surface seams |
| 2 | **Rustline** | 240k km | M-type, metallic, slag | Medium | 2–3 | Pirates, radiation, abandoned rigs |
| 3 | **Glass Belt** | 320k km | Silicates, ice, volatiles | Medium | 3–4 | Crystal vugs, electrostatic dust storms |
| 4 | **Nyx Debris** | 420k km | Mixed, precursor | High | 5–6 | Derelicts, anomalous alloys, claim war |
| 5 | **The Dark Ring** | 560k km | Icy, carbonaceous, He-3 | High | 7 | Low light, long transfers, volatile riches |
| 6 | **Nyx Core** | 750k km | Exotic, metallic, precursor | Extreme | 8 | Endgame; Foundry Ring; Nyx Engine |

Sectors unlock through charters/licenses. The player can revisit old sectors; higher sectors have richer ore, harsher hazards, and better contracts.

### 2.3 Orbital mechanics (game abstraction)
- Each asteroid has a Keplerian orbit: semi-major axis, eccentricity, inclination, phase, period.
- Periods range 2–40 game-hours; time acceleration makes windows observable.
- **Transfer planner:** computes a suggested burn window and delta-v; player can auto-pilot or fly manually.
- **Docking:** approach within 50 m, match velocity, latch; assisted by a docking computer.
- **Claim window:** the asteroid's position relative to the player's station/market affects travel time and contract deadlines. It is a **logistics cost**, not a hard timer.
- **Orbit change:** thrusters can nudge an asteroid's orbit; delta-v cost scales with mass. Large changes require late-game tugs.
- **Towing:** a tug can move a small asteroid (≤50 m) to a yard; fuel/time cost; not available for planetoids.

### 2.4 Sky and navigation
- The sky is a real 3D orrery: Erebus, its rings, Nyx Core, other asteroids, stations, and ships are visible and move.
- A **belt map** (M) shows orbits, claims, routes, factions, and contracts. It is a planning tool, not a fast-travel menu.
- **Beacons** mark stations, hazards, and points of interest; player-placed beacons aid navigation.
- **Radio chatter** and **traffic control** make the belt feel inhabited.

---

## 3. Asteroid generation

### 3.1 Generation pipeline
```
seed
 → macro shape (ellipsoid + noise + tidal shear)
 → layer stratigraphy (crust/mantle/core)
 → impact craters + fracture networks
 → ore deposition (veins, pods, disseminated)
 → volatile pockets + thermal zones
 → vug placement (authored templates, graph rules)
 → surface features (boulders, dust, ice, derelicts)
 → hazards + POIs + claim data
 → validation (navigability, ore budget, performance)
```

Generation is deterministic from a 64-bit seed. The same seed + version produces the same asteroid; edits are stored separately.

### 3.2 Macro shape
- Base ellipsoid with axes 0.7–1.3× radius.
- 3–5 octaves of 3D noise for irregularity.
- Tidal shear: elongate along the orbital axis; fracture planes perpendicular.
- Crater field: 5–30 craters, radius 2–40 m, depth 0.2–0.5× radius; ejecta blankets.
- Fracture network: 3–8 major planes, branching; controls cave connectivity and structural weak points.
- **Readability rule:** the silhouette must be recognizable from 200 m; no feature smaller than 2 m at that distance.

### 3.3 Layers and materials
| Layer | Thickness | Materials | Notes |
|---|---|---|---|
| Regolith | 0.2–3 m | Dust, gravel, breccia | Loose; easy to dig; unstable slopes |
| Crust | 3–20 m | Basalt, chondrite, ice | Main mining zone; ore veins |
| Mantle | 20–60 m | Dense silicates, metal | Harder; higher-value ores |
| Core | 10–40 m | Nickel-iron, exotic | Rare; precursor structures |
| Vugs | 2–30 m | Cavities, crystals, gas | Authored; high risk/reward |

Material palette (gameplay IDs):
- **Rock:** basalt, chondrite, regolith, breccia, ice-rock, carbonaceous, slag, precursor.
- **Ore:** hematite (Fe), pentlandite (Ni), chalcopyrite (Cu), bauxite (Al), rutile (Ti), quartz (Si), graphite (C), ice (H₂O), ammonia (NH₃), methane clathrate (CH₄), monazite (REE), uraninite (U), placer gold/platinum (Au/Pt), helium-3 (He³), vesperite (X).
- **Fluids/gases:** water, brine, liquid methane, ammonia, hydrogen, helium, nitrogen, CO₂.
- **Hazards:** volatile pocket, radioactive, thermal, unstable, electrostatic.

Each material has:
| Property | Range | Use |
|---|---|---|
| Hardness | 1–10 | Drill speed, tool wear |
| Toughness | 1–10 | Fracture/collapse behavior |
| Density | 0.9–8.0 t/m³ | Mass, inertia, transport cost |
| Heat capacity | 0.5–2.0 kJ/kg·K | Thermal simulation |
| Conductivity | 0.1–50 W/m·K | Heat flow |
| Ore yield | 0–100% | Units per m³ |
| Volatility | 0–1 | Gas/explosion risk |
| Radiation | 0–1 | Suit/health hazard |
| Value | 1–1000 cr/u | Economy |

### 3.4.1 Playable Alpha Phase 2 claims (implemented)
| Claim | Sector | Radius | Density | Iron threshold | Ice threshold | Regolith | Composition | Unlock |
|---|---|---:|---:|---:|---:|---:|---|---:|
| Cinder Shelf 7 | Cinder Shoal | 18 m | 2.5 | 1.00 | 1.50 | 1.5 m | ~16% Fe · ~10% ice | free |
| Rustline Vein | Rustline | 22 m | 3.2 | 0.45 | 2.05 | 0.9 m | ~33% Fe · ~4% ice | 150 cr |
| Glass Cryo Pocket | Glass Belt | 20 m | 1.8 | 1.75 | 0.65 | 2.2 m | ~6% Fe · ~27% ice | 250 cr |

The generator uses the same coherent wave-vein fields with per-claim thresholds, so each claim has a distinct resource identity and mass profile while sharing one deterministic generator. Claims persist independently through `ClaimManager`.

### 3.4 Ore deposition
- **Coherent wave-plane veins (proven in vertical slice):** Rather than high-frequency random noise (which scatters isolated single-voxel speckles that are frustrating to mine and ugly when meshed), veins are generated from **intersections of low-frequency 3D phase-shifted wave fields** (e.g., `sin(0.35 x) + sin(0.35 y + φ₁) + sin(0.35 z + φ₂) > threshold`, gated by depth below the regolith skin). This creates continuous, snaking mineral seams that breach the regolith as readable surface outcrops and plunge into the crust so a player or mining rig can follow a rich seam inward.
- **Veins:** 3D ribbons along wave/fracture planes; thickness 0.5–8 m; grade 0.5–8%.
- **Pods:** ellipsoidal clusters; 2–15 m; high grade.
- **Disseminated:** low-grade spread through a layer; bulk mining.
- **Placers:** surface/near-surface concentrations from impact/tidal sorting.
- **Core:** rare, deep, high-value; requires deep bore or demolition shaft.
- **Vugs:** crystal-lined cavities with exotic minerals; require precision mining to avoid destroying value.

Ore budget is validated against claim class:
| Claim class | Radius | Ore budget | Duration | Example |
|---|---|---:|---:|---|
| VS (vertical slice) | 18 m | ~6,500 voxels (4,006 Fe + 2,527 Ice; 61,013 t total mass) | 30–60 min | Starter shelf & charter |
| D (starter) | 20–30 m | 2,000–4,000 u | 45–90 min | Tutorial |
| C | 30–50 m | 8,000–20,000 u | 2–4 h | Standard |
| B | 50–80 m | 30,000–80,000 u | 4–8 h | Rich |
| A | 80–120 m | 100,000–200,000 u | 8–15 h | Endgame |
| Planetoid | 300–600 m | 1M+ u | 20–40 h | Set piece |

### 3.5 Vugs (authored interiors)
Vugs are the "dungeon rooms" of the asteroid: handcrafted spaces that reward exploration and break up procedural sameness. Each is a 3D template with connectors, spawn rules, and a signature hazard/reward.

| Vug | Description | Hazard | Reward | Frequency |
|---|---|---|---|---|
| **Crystal cavern** | Geode-lined chamber with giant crystals | Sharp terrain, dust | Rare crystals, REE | Common |
| **Fossil bed** | Ancient organic remains in ice | Methane pockets | Organics, science data | Medium |
| **Collapsed shaft** | Old mining tunnel, unstable | Collapse, debris | Salvage, blueprints | Common |
| **Gas pocket** | Pressurized methane/ammonia | Explosion, suffocation | Fuel, volatiles | Common |
| **Magma chamber** | Residual heat, molten rock | Heat, lava | Geothermal power, metals | Medium |
| **Precursor vault** | Alien structure, sealed door | Security drones, radiation | Exotic tech, story | Rare |
| **Derelict rig** | Abandoned seed rig | Structural, electrical | Tools, logs, salvage | Medium |
| **Ice cavern** | Frozen lake/chasm | Slippery, collapse | Water, organics | Common |
| **Ore cathedral** | Giant crystal/metal formation | Structural | Huge ore concentration | Rare |
| **The Choir** | Resonating precursor chamber | Psychological/audio | Story, exotic | Story |
| **Boneyard** | Ship graveyard embedded in rock | Radiation, explosives | Ship parts, contracts | Medium |
| **The Anvil** | Precursor forge | Defense systems | Endgame tech | Story |

Vugs are placed by graph rules: at least one per claim, connected to the surface by a fracture or tunnel, never isolated. They are optional but rewarding.

#### Vug breach juice (the discovery moment)
Breaking the final 0.5–1.0 m rock septum into an unbreached vug triggers a **Vug Breach Event**:
- **Pressure & particle burst:** A radial plume of crystalline dust or frozen vapor vents outward through the player's drill hole into vacuum, frosting the helmet visor edge for 1.5 s.
- **Acoustic shift:** The suit's contact-conduction audio filter drops into a resonant, cathedral-like low-frequency echo as the scanner beam suddenly bounces across an open 10–30 m interior cavity.
- **Visual payoff:** Headlamp rays catch high-albedo crystal spires, glowing magma fractures, or geometric precursor ribs inside total darkness before a single machine is placed.

### 3.6 Surface features
- Boulders (0.5–5 m), dust drifts, ice patches, anchor-friendly outcrops.
- Derelicts, beacons, claim markers, pirate camps, survey stakes.
- Landing pads (natural or built), ladders, cables, footprints from previous miners.
- **Landmarks:** a distinctive spire, crater, or color band gives each asteroid a mental map.

### 3.7 Validation
Every generated asteroid must pass:
- **Connectivity:** every vug reachable; no isolated ore pockets.
- **Navigability:** slopes ≤45° walkable; shafts have ledges/anchors; no 0.5 m dead-end mazes.
- **Stability:** initial structure stable; no spontaneous collapse.
- **Ore budget:** within class range; at least 3 resource types; no single-resource claims.
- **Performance:** brick count and mesh complexity within budget.
- **Distinctness:** silhouette + palette + vug combination differs from recent seeds.

Automated generation runs 100 seeds in CI; 80% must pass all checks, and a human reviews 10 per content drop.

---

## 4. Asteroid representation

### 4.1 Voxel brick map & O(1) composition accounting
- **Gameplay voxel:** 1.0 m cube in the starter vertical slice; 0.5 m near-field LOD in full production. One material ID + flags per voxel.
- **Voxel coordinate convention:** Voxel `(vx, vy, vz)` occupies `[vx, vx+1) × [vy, vy+1) × [vz, vz+1)` in local meters, with its center at `(vx + 0.5, vy + 0.5, vz + 0.5)`.
- **Brick:** 16×16×16 voxels (16 m cube at 1 m scale; 8 m cube at 0.5 m scale). Sparse dictionary allocation (`bricks[Vector3i] -> PackedByteArray`); only bricks containing non-air voxels are allocated.
- **O(1) incremental material accounting (proven in vertical slice):** Every mutation through `set_voxel(vx, vy, vz, mat)` compares `old` vs `new` material IDs and updates `material_counts[mat]` and `solid_voxels` in `O(1)` time. This guarantees that `get_composition()` (live HUD percentages for iron, ice, basalt, regolith, etc.) and `get_mass_t()` never iterate the voxel grid during gameplay frames.
- **Compression:** homogeneous interior bricks are RLE-compressed to a single material; empty bricks are not stored.
- **Material flags:** ore type, grade, volatile, radioactive, anchorable, edited, damaged.
- **Max asteroid:** 150 m radius → 300 m diameter → 600 voxels → 38×38×38 bricks ≈ 55k bricks worst case; sparse surface + edits typically 5–15k bricks (an 18 m radius asteroid uses 32 bricks / 24,405 solid voxels).
- **Memory budget:** 512 MB for 8 detailed asteroids; 2 GB total world budget.

### 4.2 Meshing, rendering, and the sub-surface scanner shader
- **Rust GDExtension greedy mesher (`VoxelMesher.build_mesh`):**
  - Runs in native Rust (`godot-rust` / `gdext`), merging coplanar adjacent voxel faces of the same material along all 6 cardinal normals (`±X, ±Y, ±Z`).
  - **Air-only face culling:** interior faces between two different solid materials (e.g., basalt touching iron) are culled so only faces bordering `MAT_AIR` generate triangles.
  - Emits packed `vertices`, `normals`, `indices`, and per-vertex `colors`. Rebuilds an entire 18 m asteroid (~11,000 vertices, 5,500 triangles) in **~10.3 ms**.
- **Ore-highlighting spatial shader (`asteroid.gdshader`):**
  - Classifies vertex colors in the fragment shader into mineral signatures (e.g., rust-red iron `r > 0.55 && r > 1.5 g`, cyan-blue ice `b > 0.60 && b > 1.2 r`).
  - Applies a **permanent `0.12×` emissive mineral tint** so surface veins are legible in shadow without scanning.
  - When the player holds `Q`, `scan_strength` ramps toward `1.0` (`3.0/s` attack, `1.5/s` decay), driving a spherical distance falloff (`1.0 - smoothstep(0.45 R, R, distance(wpos, scan_origin))`) that boosts ore emission by `+1.8×` within `30 m`.
- **LOD scaling (Alpha/Beta):**
  - **Near field (<30 m):** 0.5–1.0 m voxels, greedy meshing with per-face material and triplanar rock detail.
  - **Mid field (30–100 m):** 1–2 m voxels; simplified mesh; no small props.
  - **Far field (>100 m):** 2–4 m voxels; impostor/billboard for <2 px features.
- **Culling:** per-brick frustum + occlusion; GPU instancing for props; mesh updates only on dirty bricks.
- **Mesh budget:** ≤250k triangles per detailed asteroid; ≤2M triangles visible at once.

### 4.3 Collision and exact DDA raycasting
- **Live concave trimesh collision:** Near-field collision is rebuilt directly from the greedy mesher's triangle soup (`ConcavePolygonShape3D.set_faces`), ensuring that carved tunnels, blast craters, and shafts are immediately walkable.
- **Exact voxel DDA raycast (`raycast_voxel`):**
  - Rather than relying on physics-engine raycasts (which can suffer from floating-point margin drift on face boundaries), tool targeting and machine placement use a fast 3D **Digital Differential Analyzer (DDA)** stepping directly through the voxel grid (`t_max`, `t_delta`, `step`).
  - **Last-stepped-axis surface normal:** The exact face normal (`±X`, `±Y`, or `±Z`) is recovered from `last_axis` (the axis of the final grid boundary crossed before entering a solid voxel), guaranteeing deterministic, jitter-free surface normals for machine alignment on every face of the asteroid.
- **Physical ore pickups (`pickup.gd`):** Detached voxel drops spawn as 0.35 m emissive 3D cubes that rotate, hover, magnetize toward the player within `4.5 m` at `9 m/s`, and enter suit cargo within `1.4 m` only if `cargo_units + units <= CARGO_CAP`.

### 4.4 Structural graph
- Structural simulation is **not** per voxel. It uses a graph of **structural cells** (2–4 m clusters) derived from voxel occupancy and material strength.
- Nodes: rock cells, anchors, modules, beams.
- Edges: adjacency, anchors, reinforcement.
- Load: mass × acceleration (spin, gravity, thrust) + external forces (impacts, pressure).
- Stress ratio = load / capacity; warnings at 0.8; failure at 1.0; progressive collapse.
- Recomputed on edits and every 1 s when loads change; cached otherwise.
- **Telegraphing:** creaks, dust, cracks, HUD strain gauge, 10–30 s warning before failure.

### 4.5 Mass and inertia
- Mass = Σ voxel volume × density + module masses.
- Center of mass and inertia tensor approximated from brick masses; recomputed on edits.
- Spin: angular momentum `L = Iω`; removing mass changes `I`, so `ω` changes if no torque. Player can mount thrusters to control.
- **Visible consequences:** items drift differently, tethers pull differently, routes take longer, structures strain, the horizon spins faster/slower.
- **Mass budget UI:** total mass, ore remaining, module load, spin rate, delta-v to stop spin.

### 4.6 Persistence
- Save stores: seed, version, edited bricks (material deltas), module graph, factory state, orbit, contracts.
- Edits are compressed per brick (RLE + zstd).
- Unedited bricks are regenerated from seed on load.
- Version migrations preserve edits; a "rebake" tool regenerates meshes/colliders.

---

## 5. Hazards and environment

### 5.1 Hazard taxonomy
| Hazard | Tell | Effect | Counter |
|---|---|---|---|
| **Structural instability** | Creaks, dust, cracks, strain gauge | Collapse, damage, buried ore | Reinforce, leave pillars, reduce load |
| **Volatile pocket** | Hissing, gas shimmer, scanner flag | Explosion, fire, suffocation | Vent, drill remotely, use charges |
| **Radiation** | Geiger clicks, HUD dose | Suit damage, health drain | Shielding, distance, medication |
| **Thermal** | Heat shimmer, glowing rock | Suit damage, machine throttle | Coolant, radiators, timing |
| **Spin** | Visual rotation, loose objects drift | Falls, tether strain, nausea | Thrusters, anchor, mag-boots |
| **Debris** | Radar, dust trail | Impact damage | Point defense, shelter, route planning |
| **Electrostatic dust** | Sparks, static cling | Sensor glitches, shock | Grounding, filters |
| **Pirates** | Radar, comms | Theft, combat, claim dispute | Turrets, negotiation, faction rep |
| **Precursor defense** | Hum, lights, drones | Damage, locked doors | Hack, bypass, fight |
| **Vacuum** | Silence, suit alarm | Oxygen/power drain | Suit, tether, airlock |

Hazards scale 0–5 with sector and claim class. They are **legible systems** with counters, not random punishment.

### 5.2 Environment simulation
- **Light:** Erebus sunlight, shadow, ship/rig lights, bioluminescence in vugs.
- **Heat:** machines, drilling, geothermal; radiators; heat shimmer.
- **Gas:** pockets vent into vacuum; enclosed spaces can fill with gas; explosions.
- **Dust:** kicks up during drilling; settles; affects sensors and radiators.
- **Radiation:** belts, reactors, precursor vaults; dose accumulates but is treatable.
- **Microgravity:** loose items drift; tethers; magnetic boots; spin habitats.
- **Sound:** vacuum silence, structure-borne sound, radio; audio is a gameplay cue.

---

## 6. Points of interest and content

### 6.1 POI types
- **Derelicts:** abandoned rigs, ships, stations; salvage, logs, hazards.
- **Precursor ruins:** vaults, forges, the Choir; exotic tech, story.
- **Survey beacons:** contracts, maps, faction intel.
- **Pirate camps:** combat/negotiation, stolen cargo.
- **Anomalies:** physics/geology puzzles; research data.
- **Natural wonders:** crystal cathedrals, ice arches, metal geysers; photo mode.
- **Claim markers:** previous miners' notes, blueprints, warnings.

### 6.2 Content targets
| Content | Launch target |
|---|---|
| Sectors | 6 |
| Asteroid archetypes | 6 (C, S, M, ice, cinder, hollow) |
| Vug templates | 12 |
| Raw resources | 15 (8 families) |
| POI types | 10 |
| Derelict layouts | 12 |
| Anomaly types | 20 |
| Hazard types | 10 |
| Handcrafted set pieces | 30 |

### 6.3 Asteroid archetypes
| Type | Composition | Look | Gameplay |
|---|---|---|---|
| **C-type** | Carbonaceous, water, organics | Dark, dusty, crumbly | Volatiles, fuel, easy digging |
| **S-type** | Silicates, iron/nickel | Grey-brown, rocky | General metals, moderate hardness |
| **M-type** | Metallic, dense | Shiny, heavy, jagged | High-value metals, hard, high mass |
| **Ice** | Water/ammonia/methane | Blue-white, reflective | Fuel/water, sublimation hazards |
| **Cinder** | Processed slag, anomalous | Black/red, glassy | Exotic alloys, radiation, unstable |
| **Hollow** | Precursor structure | Geometric, artificial | Story, exotic tech, defenses |

---

## 7. Technical constraints and budgets

| Constraint | Budget |
|---|---|
| Detailed asteroids loaded | 8–12 |
| Voxel size near/mid/far | 0.5 m / 1 m / 2–4 m |
| Triangles per asteroid | ≤250k |
| Visible triangles | ≤2M |
| Brick memory | ≤512 MB for 8 asteroids |
| Mesh rebuild per edit | ≤50 ms for a 1 m radius edit |
| Collision update | ≤10 ms |
| Structural solve | ≤5 ms per asteroid |
| Generation time | ≤2 s per asteroid (async) |
| Save size | ≤50 MB for 100 h (compressed edits) |
| Load time | ≤5 s for a detailed asteroid |

If a budget is exceeded, the response is: reduce voxel resolution at distance, defer mesh updates, cap props, or reduce asteroid detail — not ship and hope.

---

## 8. Acceptance criteria

- [ ] A generated asteroid is navigable, has at least one vug, and meets its ore budget.
- [ ] The same seed produces the same asteroid across save/load and co-op clients.
- [ ] Carving a 3×3×3 m room updates mesh, collision, mass, and structure within 100 ms.
- [ ] Removing 25% of a small asteroid produces a measurable, visible change in spin/inertia.
- [ ] Structural warnings appear at 80% stress and collapse is telegraphed by at least 10 s.
- [ ] The scanner accurately reports composition within its stated confidence.
- [ ] All hazards have a tell, a counter, and a difficulty setting.
- [ ] 8 detailed asteroids + 150 machines hold 60 fps on the target mid-range GPU.
- [ ] Orbits, transfer windows, and claim windows are correct under 1×/10×/60× time.
- [ ] A save/load round-trip preserves edits, modules, factory state, and orbit.
- [ ] 100 generated seeds pass validation with ≥80% distinctness and ≥95% navigability.

*Next: `03-mining-and-construction.md`.*
