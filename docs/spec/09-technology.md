# 09 — Technology

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `02-world-and-asteroids.md`, `03-mining-and-construction.md`, `04-industry.md`, `05-logistics.md`
**Feeds into:** `10-production.md`

---

## 1. Technology strategy

Industeroids is a **data-oriented simulation** wrapped in a first-person game. The hard problems are:

1. **Destructible, persistent asteroids** at interactive speed.
2. **A factory simulation** that scales to hundreds of machines and thousands of items without frame drops.
3. **Physical mass/structure** that responds to edits without a full physics solver.
4. **Co-op** that keeps voxel edits, factory state, and logistics consistent.
5. **Modding** that is powerful but safe.

The strategy:
- **Godot 4.7+** for rendering, input, audio, UI, scene management, and gameplay glue.
- **Rust GDExtension (godot-rust / `gdext` crate) preferred**, with **C++ (`godot-cpp`) as fallback**, for voxel meshing, structural graph, factory tick, logistics pathfinding, and orbital math.
- **Data-driven content** (JSON/TOML + binary cache) for items, recipes, machines, techs, contracts, biomes, and vugs.
- **Server-authoritative simulation** for co-op; client prediction only for player movement/tools.
- **Budgets and benchmarks from day one**; performance is a gate, not a polish task.

> Pin the exact Godot minor version in `project.godot` and CI. Do not chase upstream during production unless a blocking fix requires it.

---

## 2. High-level architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│ Godot (GDScript/C++)                                                │
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────────┐  │
│  │ Presentation │  │ Gameplay     │  │ UI / Audio / Input       │  │
│  │ - Rendering  │  │ - Player     │  │ - HUD, panels, map       │  │
│  │ - VFX        │  │ - Tools      │  │ - Codex, contracts       │  │
│  │ - Animation  │  │ - Build      │  │ - Accessibility          │  │
│  └──────┬───────┘  └──────┬───────┘  └────────────┬─────────────┘  │
│         │                 │                       │                │
│  ┌──────▼─────────────────▼───────────────────────▼─────────────┐  │
│  │ Simulation Core (GDExtension: Rust preferred, C++ fallback)                            │  │
│  │  Voxel world │ Structure │ Mass/inertia │ Factory │ Logistics│  │
│  │  Orbit       │ Economy   │ Save         │ Replication         │  │
│  └──────────────────────────┬───────────────────────────────────┘  │
│                             │                                       │
│  ┌──────────────────────────▼───────────────────────────────────┐  │
│  │ Data layer: JSON/TOML → validated cache → runtime tables     │  │
│  └──────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

### 2.0 Why Rust (preferred) over C++

- **`godot-rust` / `gdext`** provides safe, idiomatic Rust bindings to Godot 4.x and compiles to a native GDExtension library that Godot loads like any other.
- **Benefits:** memory safety, no use-after-free in voxel/factory hot paths, strong concurrency, excellent tooling (cargo, clippy, rustfmt), and a growing ecosystem.
- **Tradeoffs:** binding maturity vs. `godot-cpp`, longer compile times, and some Godot APIs arrive in Rust slightly later. Keep C++ (`godot-cpp`) as a fallback for any subsystem where the Rust bindings lag.
- **Decision:** prefer Rust for all new native subsystems; port C++ only if a blocker appears. Record the choice in the decision log (D13).

### 2.1 Why GDExtension
- Voxel meshing and factory tick are CPU-bound and benefit from native code.
- Godot's scene tree is excellent for presentation but too heavy for per-item/per-voxel state.
- C++ allows data-oriented arrays, custom allocators, and deterministic integer math.
- GDScript remains the default for UI, quests, and glue; C# is not used (avoid a third language). Rust is the preferred native language; C++ is retained as a fallback for any subsystem where the Rust bindings lag.

### 2.3 Native toolchain (Rust preferred — proven in vertical slice)

- **Rust:** stable toolchain + `godot-rust` (`gdext` 0.5.6, API 4.6 / runtime 4.7.2); `cargo` builds a `cdylib` (`rust/src/lib.rs` → `rust/bin/industeroids_native_v4.dll`) loaded via `industeroids.gdextension`.
- **Windows DLL locking workflow:** when the Godot editor is open on Windows, it locks the loaded `.dll`. Builds use `cargo build --release --target-dir target2` and copy to a versioned binary path in `rust/bin/` if hot-reloading while the editor is active.
- **Fallback:** `godot-cpp` + SCons/CMake (plus a GDScript `SurfaceTool` fallback mesher in `voxel_world.gd`) so the project can still boot even without a compiled native binary.
- **CI:** `cargo fmt`, `clippy`, `cargo test`, cross-compile (Windows/Linux), artifact to Godot's `rust/bin/`.
- **Performance:** compile with `opt-level=3`, LTO for release; profile with `perf`/`flamegraph`.

### 2.2 Threading model
- Main thread: input, presentation, UI, audio triggers.
- Worker pool: voxel meshing, generation, structural solve, pathfinding.
- Simulation thread? Avoid a separate sim thread at launch; run fixed ticks on the main thread with a time budget, and offload heavy jobs. If profiling demands, move factory tick to a dedicated thread with double-buffered state (post-launch option).
- All cross-thread data uses immutable snapshots or command queues; no Godot scene access from workers.

---

## 3. Voxel world

### 3.1 Data structure
- **Voxel:** 0.5 m; `uint16_t material` + `uint8_t flags` + `uint8_t grade` (4 bytes).
- **Brick:** 16³ = 4,096 voxels; 16 KB uncompressed.
- **Chunk:** 2×2×2 bricks = 32³ voxels = 16 m cube; used for streaming/collision.
- **Sparse storage:** `unordered_map<BrickCoord, Brick>`; only surface/edited bricks allocated; homogeneous bricks RLE-compressed.
- **Material table:** density, hardness, toughness, heat capacity, conductivity, ore type, yield, volatility, radiation, value, color index.
- **Flags:** ore, volatile, radioactive, anchorable, edited, damaged, vug, precursor.

### 3.2 Generation
- CPU generation in C++ using seeded noise (FastNoiseLite or custom).
- Pipeline: shape → layers → craters → fractures → ore → vugs → surface → validation.
- Async per asteroid; progress UI; cancelable.
- Cache generated base asteroid by seed + version; edits applied on top.

### 3.3 Meshing and sub-surface scanner shader
- **Greedy meshing in Rust (`VoxelMesher.build_mesh`):**
  - Iterates all 6 face directions (`±X, ±Y, ±Z`), building a 2D mask of exposed faces where the neighbor is `MAT_AIR` (air-only face culling—interior boundaries between two solid materials like basalt and iron are suppressed).
  - Greedily expands each mask cell into the maximal `w × h` quad of identical material ID, emitting 4 vertices, face normals, 2 triangles (`indices`), and per-vertex mineral colors (`PackedColorArray`).
  - Rebuilds the full 18 m vertical-slice asteroid (32 bricks, 24,405 solid voxels → 11,000 vertices, 5,500 triangles) in **~10.3 ms**.
- **Incremental O(1) composition accounting:**
  - `set_voxel(vx, vy, vz, mat)` updates `material_counts[mat]` and `solid_voxels` on every edit so `get_composition()` returns exact material percentages in `O(1)` time.
- **Sub-surface scanner spatial shader (`game/world/asteroid.gdshader`):**
  - Reads per-vertex `COLOR.rgb` and world-space fragment position `wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz`.
  - Isolates iron (`step(0.55, vcolor.r) * step(vcolor.g * 1.5, vcolor.r)`) and ice (`step(0.60, vcolor.b) * step(vcolor.r * 1.2, vcolor.b)`), applying a `0.12×` baseline emissive tint plus a `+1.8×` dynamic pulse within `scan_radius = 30.0 m` of `scan_origin` scaled by `scan_strength`.
- **Dirty brick queue & LOD (Alpha scale-up):** edits mark bricks dirty; rebuild only affected bricks + neighbors in worker threads; 0.5 m near (<30 m), 1 m mid (30–100 m), 2–4 m far.

### 3.4 Collision and exact voxel DDA raycast
- **Near-field concave trimesh:** `ConcavePolygonShape3D` rebuilt from the greedy mesh triangles on edit so carved holes and craters are immediately walkable.
- **Exact 3D DDA voxel raycast (`raycast_voxel`):**
  - Steps through voxel coordinates `(vx, vy, vz)` along the ray from `from` to `to` using standard Amanatides-Woo `t_max` / `t_delta` stepping.
  - Tracks `last_axis` (`0, 1, 2`) on every grid boundary crossing; the hit normal is `Vector3(-step_x, 0, 0)`, `Vector3(0, -step_y, 0)`, or `Vector3(0, 0, -step_z)` for the last crossed axis. This eliminates physics-collider normal jitter and drives both timed drilling and surface-normal machine placement.
- **Physical pickups (`pickup.gd`):** Detached drops use lightweight distance/magnetic queries (`MAGNET_RANGE = 4.5 m`, `COLLECT_RANGE = 1.4 m`) against the player node rather than heavy rigidbody collision.

### 3.5 Persistence
- Save only **edits** relative to generated base: brick coordinate + RLE deltas.
- Compress with zstd; chunked files.
- On load: generate base, apply edits, rebuild dirty meshes.
- Versioned; migration for material ID changes; "rebake" command.

### 3.6 Performance budget
| Operation | Budget |
|---|---:|
| Drill edit (1 m radius) | ≤16 ms total; ≤4 ms main thread |
| Mesh rebuild per brick | ≤2 ms |
| Chunk mesh upload | ≤2 ms/frame |
| Collision rebuild | ≤4 ms |
| Generation per asteroid | ≤2 s async |
| Memory per detailed asteroid | ≤64 MB |
| Visible triangles | ≤2M |

---

## 4. Structural simulation

- **Cells:** 2–4 m clusters; built from voxel occupancy + material; cached.
- **Graph:** nodes = cells/anchors/modules; edges = adjacency/anchors/beams.
- **Solve:** iterative load propagation (3–5 iterations) with capacity checks; not a full FEM.
- **Triggers:** edits, module changes, thrust, impacts, spin changes; 1 Hz refresh when loaded.
- **Output:** stress ratio per node, failing edges, collapse candidates.
- **Collapse:** convert failing cells to chunks; propagate; apply damage; update meshes.
- **Determinism:** integer/float with fixed iteration count; server-authoritative in co-op.
- **Budget:** ≤5 ms per asteroid; ≤2 asteroids solved per frame.

---

## 5. Mass and inertia

- Per-brick mass = volume × density; aggregate to cell/brick.
- Center of mass and inertia tensor approximated from a coarse 8³/16³ mass grid; recompute on significant edits (throttled).
- Spin update: `ω' = I⁻¹ (L - ΔL)`; thrusters apply torque.
- Expose to gameplay: `get_mass()`, `get_inertia()`, `get_spin()`, `get_com()`, `get_delta_v()`.
- Co-op: server computes; clients interpolate.
- Budget: ≤1 ms per asteroid per significant edit.

---

## 6. Factory simulation

### 6.1 Data-oriented model
- Machines stored in arrays (struct of arrays) keyed by ID; no Godot nodes per machine for simulation.
- Machine state: recipe, progress, buffers, power satisfaction, heat, condition, blocked reason.
- Belts: segment ring buffers; item IDs + counts; no per-item nodes.
- Pipes: node graph with pressure/flow; simplified.
- Power/heat: graph solve at 2 Hz; priority; batteries.
- Statistics: ring buffers per item (1 min/1 h/24 h).

### 6.2 Tick
- Fixed 10 Hz; accumulator; catch-up capped (e.g., 5 ticks) to avoid spiral.
- Order: power → heat → machines → belts → fluids → logistics → statistics.
- Determinism: fixed-point or double with deterministic order; no `rand()` in sim; seeded RNG.
- Commands from gameplay (place/remove/configure) queued and applied at tick boundary.

### 6.3 Performance
| Scene | Target |
|---|---|
| Machines | 150 per asteroid, 500 total |
| Belt segments | 500 per asteroid |
| Items on belts | 10,000 |
| Pipes | 200 segments |
| Drones | 100 per asteroid |
| Ships | 20 active |
| Sim tick | ≤4 ms |
| Power/heat solve | ≤1 ms |
| UI stats update | 4 Hz |

### 6.4 Scaling strategy
- Aggregate far belts (throughput only, no items) beyond 200 m.
- Sleep idle machines (no inputs/outputs) with wake events.
- Batch statistics; LOD logistics.
- Cap active drones/ships per sector; queue the rest.

### 6.5 Data-driven processors (Alpha Phase 1)
- `data/content/recipes.json` authors recipe id, name, time, power, machine, inputs, and outputs using stable string material keys.
- `ContentDB` autoload (`game/autoload/content_db.gd`) parses/validates the file at boot, maps string keys to runtime integer material IDs, and exposes `get_recipe(id)` / `recipe_summary(id)`.
- `processor.gd` is a shared runtime for data-driven machines: multi-input/multi-output buffers, power proximity gating, 10 Hz tick, visual/emissive progress telemetry, `accepts`/`add_input`/`pull_one`, and `serialize`/`restore`.
- `crusher.gd`, `arc_furnace.gd`, `assembler.gd`, and `sinter_press.gd` are thin configuration subclasses (machine id, recipe id, power, color, footprint), not duplicated simulation code.
- `tools/content_check.py` independently validates the JSON (known materials/machines, positive quantities/times, input/output shape) and runs alongside `check_docs.py` and `balance_check.py`.

---

## 7. Logistics and pathfinding

- **Belts/pipes:** graph edges with capacity; O(1) per segment tick.
- **Drones:** 3D grid pathfinding (A* or flow field) on a sparse navigation grid; cached per hub; dynamic obstacles.
- **Ships:** orbital transfer planner; no continuous physics; state machine (dock → burn → coast → arrival → dock).
- **Routes:** supply/demand matcher every 2 s; reservations; deterministic tie-break.
- **Budget:** ≤2 ms route solve; ≤1 ms per drone path; ≤0.5 ms per ship.

---

## 8. Orbital simulation

- Keplerian rails: `position = f(orbit, time)`; no n-body.
- Orbits stored as `{a, e, i, Ω, ω, M0, period}`.
- Transfers: Hohmann/lambert approximation; delta-v/fuel/time; UI planner.
- Floating origin: render positions relative to player; orbital positions in double precision in C++.
- Time acceleration: advance `time`; recompute positions; factory sim unaffected except ticks.
- Budget: ≤1 ms for 100 asteroids.

---

## 9. Player, tools, and building

- **Parallel-transported radial controller (`player.gd`):**
  - `CharacterBody3D` with capsule; local `up = -(asteroid.global_position - global_position).normalized()`.
  - Incremental frame transport: `body_basis = (Basis(Quaternion(old_up, up)) * body_basis).orthonormalized()`, avoiding pole singularities (`≤2°` max step across poles).
  - Tangential WASD velocity steering + radial gravity (`9.8 m/s²`) + bidirectional radial jetpack (`Space` `+up`, `Ctrl` `-up` at `26 m/s²`) + short ground raycast (`0.45..0.95 m` along `-up`) to cancel inward normal velocity on contact.
- **Tool & interaction state:**
  - Hardness-timed drilling (`drill_progress += (drill_power / hardness) * delta` within `drill_range` 3.5–6.5 m), remote-detonated demolition charges (`G` plant up to 8 m, `H` detonate 4 m blast sphere), sub-surface scanner (`Hold Q`), machine deposit/collect (`E`), itemised Assay Terminal (`T`), Suit Cargo Manifest (`I`), and machine dismantle (`X`, 50% refund).
- **Surface-normal build system (`_compute_placement`, `_surface_basis`):**
  - Aligns hologram and placed machine local `+Y` to the DDA hit normal (`_surface_basis(normal, yaw)`).
  - Scans `ceil(size.x) × ceil(size.z)` voxel columns to find `min_top` and `max_top`, seats the machine at `max_top + 1`, checks `asteroid.is_area_clear(candidate, half_extents)`, and extrudes a structural foundation plinth of height `foundation_depth = (max_top + 1) - (min_top + 1)` on uneven terrain.
  - Three-state hologram color feedback (Emerald Green valid & affordable, Amber valid but insufficient credits, Crimson blocked) + directional flow arrow on belts.
- **Co-op (Alpha):** client sends intent; server validates (range, resources, permissions) and applies.

---

## 10. Data layer

### 10.1 Schema
All content is data-driven. JSON for authoring, binary cache for runtime.

**Item**
```json
{
  "id": "iron_ingot",
  "name_key": "item.iron_ingot.name",
  "desc_key": "item.iron_ingot.desc",
  "tier": 1,
  "mass_kg": 50,
  "stack": 100,
  "value_cr": 80,
  "tags": ["metal", "ferrous"],
  "icon": "res://art/icons/iron_ingot.png"
}
```

**Recipe**
```json
{
  "id": "iron_ingot",
  "machine": "furnace",
  "time_s": 12,
  "inputs": [{"item": "iron_concentrate", "qty": 20}, {"item": "carbon", "qty": 2}],
  "outputs": [{"item": "iron_ingot", "qty": 20}],
  "byproducts": [{"item": "slag", "qty": 4}],
  "power_kw": 60,
  "heat_kw": 40,
  "unlock": "tech_metallurgy_1",
  "tags": ["smelting"]
}
```

**Machine**
```json
{
  "id": "furnace",
  "name_key": "machine.furnace.name",
  "tier": 1,
  "footprint": [3, 3, 5],
  "mass_t": 12,
  "power_kw": 60,
  "heat_kw": 40,
  "anchors": 4,
  "ports": {"in": 2, "out": 1, "power": 1, "heat": 1},
  "recipes": ["iron_ingot", "copper_ingot"],
  "model": "res://art/machines/furnace.glb"
}
```

**Tech**
```json
{
  "id": "tech_fission",
  "era": 2,
  "cost": 2000,
  "prereqs": ["tech_power_grid"],
  "unlocks": ["machine.fission_reactor", "recipe.fuel_rod"],
  "sample_required": null,
  "branch": "power"
}
```

**Contract**
```json
{
  "id": "story_first_light",
  "type": "delivery",
  "issuer": "freehold",
  "act": 1,
  "objective": {"item": "steel_plate", "qty": 500, "destination": "station_freehold_1"},
  "deadline_days": 3,
  "rewards": {"credits": 25000, "rep": {"freehold": 5}, "data": 100},
  "twist": "unstable_rock",
  "dialogue": "dlg_first_light"
}
```

**Vug**
```json
{
  "id": "vug_crystal_cavern",
  "template": "res://content/vugs/crystal_cavern.tscn",
  "min_radius": 8,
  "max_radius": 30,
  "hazards": ["sharp", "dust"],
  "rewards": ["rare_earth", "crystal"],
  "frequency": 0.2,
  "connectors": ["tunnel", "fracture"]
}
```

### 10.2 Validation
- Python tool validates IDs, references, cycles, unreachable recipes, missing localization, duplicate IDs, schema.
- Runtime validation in debug builds.
- Binary cache generated at build time; hot reload in editor.

### 10.3 Localization
- CSV/PO files keyed by ID; no baked text.
- Plural/gender rules; font fallbacks; CJK/RTL support (RTL not at launch).
- Translation context notes in data.

---

## 11. Save system

### 11.0 Vertical Slice Save v2 baseline (`game/autoload/save_manager.gd`)
The vertical slice implements a complete, verified **Save v2 (`user://vs_save.json`)** round-trip (`F5` save / `F9` load):
- **World state:** `version: 2`, `seed`, `radius`, and non-air `voxel_edits` (`[vx, vy, vz, mat]`). On load, `bricks`, `material_counts`, and `solid_voxels` are cleared, the base asteroid is regenerated, edits are applied via `set_voxel` (restoring exact O(1) material counts), and mass/mesh/collision are rebuilt.
- **Machines & belts:** Serializes every node in the `machine` and `belt` groups with its canonical `type` (`furnace`, `fabricator`, `mining_rig`, `storage`, `generator`, `belt`), full 12-float `Transform3D` (`_xform_to_array` preserving surface-normal orientation and rotation), and per-machine `serialize()` inventory/recipe state (`input_items`, `output_items`, `progress`, `processing`). On load, existing machines are detached (`remove_child` + `queue_free`) and reconstructed from `MACHINE_SCENES` with integer-keyed dictionaries normalized via `_int_keys()`.
- **Player & progression:** Persists `player_pos`, integer-keyed `cargo`, `cargo_units`, `credits`, cumulative `credits_earned`, `charges`, `drill_level`, `drill_power`, `drill_range`, `contract_delivered`, `contract_complete`, `ores_deposited`, and `tutorial_step`.

### 11.0.1 Alpha Phase 2 save v3 & edit log
- `VoxelWorld.edit_log` records every post-generation voxel change (including `MAT_AIR` for carved holes); generation suppresses logging.
- `ClaimManager` snapshots per claim: `edit_log` entries, machine/belt transforms and serialized inventories, terminal transform, player return position, composition, mass, seed/radius/density/profile.
- Save v3 stores `claims`, `unlocked_claims`, `current_claim`, nested player progression, and tutorial step. V2 saves migrate into the starter claim.
- This fixes a v2 gap where drilled holes could reappear after load (only non-air voxels were stored).

### 11.1 Alpha/1.0 chunked binary format
```
save_<id>/
  manifest.json          # version, seed, timestamps, player, claims, settings
  world.bin              # asteroid orbits, generated seeds, edits index
  chunks/<asteroid>/<chunk>.bin  # zstd voxel edits
  factory.bin            # machines, belts, pipes, power/heat
  logistics.bin          # stations, routes, drones/ships
  economy.bin            # credits, market, contracts, rep
  story.bin              # flags, codex, endings
  blueprints/            # player blueprints
  screenshot.png
```
- Binary chunks are versioned; header includes magic, version, seed, checksum.
- Atomic write: `user://vs_save.tmp.json` → flush → backup previous main → rename; load falls back to `user://vs_save.bak.json` on parse failure.
- Autosave at boundaries; manual save anywhere in single-player; co-op host save.
- Cloud saves via Steam Auto-Cloud; conflict resolution by timestamp + hash.

### 11.2 Migration
- `SaveVersion` integer; migration functions per version.
- Unknown fields preserved where possible; fail soft with a clear error and backup.
- "Repair save" tool: rebuild caches/meshes from seed + edits.

### 11.3 Budget
- 100-hour save ≤50 MB compressed.
- Load ≤5 s per detailed asteroid; full save ≤30 s.
- Save ≤5 s; no main-thread stall >100 ms (async write).

---

## 12. Multiplayer

### 12.1 Topology
- **Host-authoritative** at launch; listen server + clients.
- **Dedicated server** post-launch (headless Godot + GDExtension).
- 1–4 players; 8-player experiment post-launch.

### 12.1.1 Alpha Phase 3 implementation (ENet foundation)
- `NetworkManager` autoload owns host/client mode, peer registry, remote proxies, net-id machine registry, edit batches, and machine-state snapshots.
- Host-authoritative world/factory: clients send voxel edit batches (`voxel_changed`) and machine placement/removal/interaction requests; host applies, validates where practical, and relays.
- RPC rates: player transforms 20 Hz, voxel edit batches 10 Hz, machine states 4 Hz, reliable join snapshot/placement/removal.
- Join snapshot uses the per-claim save state (edits, machines with net ids, terminal, profile) and spawns the client near the host.
- Clients freeze machine/belt `_process` while connected; `disconnect_network()` re-enables local simulation.
- Save/load and claim travel are disabled during sessions to avoid divergent claim state.
- A3.2 adds host-authoritative shared pickups (spawn/collect RPCs) and charge beacons (host placement/detonation), plus 4 Hz belt item-position replication for client visuals.
- A3.3 adds host-owned crew bank/contract state sync, host-validated machine cost/range for client builds, client visual animation (`VisualAnimator`), and 16 m/512-edit validation for client voxel batches.
- Alpha Phase 5 adds copper/silicon ore thresholds/compositions and Rust vertex colors (`industeroids_native_v4.dll`), three data-driven electronics processors, and build-page selection.
- Hardening adds host-authoritative crew buys/upgrades/charges/sells and jettison, a host cargo mirror for deposits/collects/pickups/contracts, range/rate limits for edits/builds/interactions, client edit rollback, automatic reconnect/resume, atomic save+backup recovery, and `--host`/`--join` CLI bootstrapping.
- `ClaimManager` now owns initial-claim creation; `WorldSetup` was removed.
- Remaining: full server-side inventory/movement, interest management at sector scale, host migration/save transfer, 4-client soak.

### 12.2 Replication
| Data | Rate | Method |
|---|---|---|
| Player transform | 20 Hz | Unreliable, interpolation |
| Tool/actions | 10 Hz | Reliable, server validation |
| Voxel edits | Batched 10 Hz | Reliable RPC, chunk version |
| Machines/factory | 2 Hz delta | Reliable snapshot |
| Belts/items | 1 Hz aggregate | Visual approximation |
| Drones/ships | 5 Hz | Interpolated state |
| Contracts/economy | 0.2 Hz | Reliable |
| Chat/pings | Event | Reliable |

- **Interest management:** only nearby asteroids replicated in detail; far asteroids aggregate (orbit, ore %, key machines).
- **Voxel edits:** client sends edit batch + chunk version; server validates (range, tool, permission), applies, increments version; conflicts resolved server-side.
- **Prediction:** player movement/tools predicted; factory/edits server-authoritative; client shows pending ghost until ack.
- **Rollback:** not full lockstep; server correction for player position; edits rejected if invalid.

### 12.3 Permissions and security
- Server validates build/mine rates, resource costs, ranges, permissions.
- No client-trusted inventory/credits.
- Rate limits; kick/ban; password; Steam lobbies.
- Save owned by host; host migration via save transfer.

### 12.4 Performance
- 4 players, 4-hour soak, 8 asteroids, 150 machines, 100 drones.
- Bandwidth target: ≤100 KB/s per client average; spikes ≤500 KB/s.
- Server CPU: ≤8 ms tick for 4 players.

---

## 13. Rendering and performance

### 13.1 Renderer
- Godot Forward+ (Vulkan); Windows/Linux; Steam Deck.
- Features: SSAO, SSIL, volumetric fog, bloom, TAA/FSR2, shadow atlas.
- LOD: asteroid chunks, props, machines; occlusion culling; instancing.
- Materials: triplanar rock, PBR metal, decals, vertex AO.
- Lighting: directional sun, local lights, emissive; baked GI for static interiors + dynamic.

### 13.2 Budgets
| Target | Min | Recommended |
|---|---|---|
| GPU | GTX 1060 6 GB / RX 580 8 GB | RTX 3060 / RX 6600 XT |
| CPU | Ryzen 5 2600 / i5-8400 | Ryzen 5 5600 / i5-12400 |
| RAM | 16 GB | 16 GB |
| Resolution | 1080p 60 | 1440p 60 |
| Steam Deck | 800p 40–60 | — |

| Frame budget (16.6 ms) | ms |
|---|---:|
| Simulation | 4.0 |
| Voxel meshing/upload | 2.0 |
| Physics | 2.0 |
| Rendering | 7.0 |
| UI/audio/other | 1.6 |

- Draw calls ≤1,500; visible triangles ≤2M; shadow casters ≤500.
- Memory ≤8 GB; VRAM ≤6 GB at 1080p.
- Load ≤5 s per asteroid; streaming ±2 asteroids.

### 13.3 Optimization levers
- Voxel LOD, occlusion, greedy meshing, instancing, texture atlases, trim sheets.
- Sleep idle machines, aggregate far belts, cap particles/debris, reduce shadow distance.
- Dynamic resolution/FSR; quality presets; Steam Deck preset.

### 13.4 Alpha Phase 4 audio/VFX notes
- `AudioManager` autoload loads 11 synthesized WAVs, loops ambience/drill/machine beds, attaches positional loops by machine type, and plays positional blast/break/charge/pickup one-shots.
- Machine loops follow powered/processing/item state at runtime; no bespoke audio nodes are required in machine scripts.
- `vfx.gd` uses primitive meshes and tweens for blast flash, drill chips, and the scan ring; co-op clients run the same cosmetic effects.
- Keep audio assets imported by Godot (`--headless --editor --quit` generates `.import` files); regenerate with `python3 tools/gen_audio.py`.

### 13.5 Empirical Vertical Slice benchmarks (Godot 4.7.2 + Rust `gdext` 0.5.6)
| Benchmark | Target Budget | Measured in Vertical Slice | Status |
|---|---:|---:|---|
| Full 18 m asteroid Rust greedy mesh rebuild (11,000 verts, 5,500 tris) | ≤50 ms | **10.0–11.3 ms** | Pass (4.5× margin) |
| 4–5 m spherical blast edit end-to-end (voxel + mass + mesh + trimesh collider) | ≤50 ms | **~11–40 ms** | Pass |
| GPU frame render time (Forward+ with `asteroid.gdshader` active scan) | ≤7.0 ms | **0.2–1.03 ms/frame** | Pass |
| O(1) composition query (`get_composition()`) | ≤0.1 ms | **<0.01 ms** (4-key dict divide) | Pass |
| 20-machine factory tick & belt simulation | 60 fps | **146 fps** | Pass |
| Surface-normal footprint placement validity | ≥95% | **168/168 flat, 444/444 uneven (100%)** | Pass |
| Parallel-transport pole traversal max step | <15° | **2.0° max** (vs 178° fixed-ref) | Pass |

---

## 14. Testing and QA

### 14.1 Automated
- Unit tests: recipe math, power/heat, economy, save/load, data validation.
- Golden seeds: hash generated asteroid for 100 seeds; catch regressions.
- Simulation tests: 1,000 machines, 10k items, 1 h sim; assert throughput/state.
- Performance benchmarks: scenes for asteroid, factory, co-op; thresholds in CI.
- Fuzz: save/load, mod data, malformed contracts.
- Multiplayer soak: 4 clients, 4 h, packet loss/latency simulation.

### 14.2 Manual
- Weekly playtests from vertical slice onward; 5–10 external players.
- Onboarding test: first 30 min, no help.
- Co-op test: roles, permissions, griefing.
- Accessibility test: colorblind, motion sickness, controller-only.
- Localization test: pseudo-localization, text expansion.

### 14.3 Telemetry (opt-in)
- FPS, load times, crash logs, progression milestones, drop-off points.
- No personal data; opt-in; GDPR/CCPA compliant.
- Used for balance and performance, not monetization.

---

## 15. Build and CI

- **Version control:** Git + Git LFS for large assets; branch policy; PR reviews.
- **CI:** GitHub Actions or self-hosted; Windows/Linux builds; headless Godot tests; Python data validation; asset validation; export templates.
- **Nightly:** build + smoke test + performance benchmark; artifact to Steam branch.
- **Release:** versioned; changelog; crash reporting (Sentry/Backtrace); symbol upload.
- **Mod validation:** CI job for example mods; API compatibility check.

---

## 16. Modding architecture

- **Data overlay:** mods can add/replace JSON entries; load order; dependency resolution.
- **Script API:** GDScript sandbox with restricted globals; event hooks; custom machines/UI.
- **Assets:** glTF/PNG/OGG; asset bundles; no arbitrary executables.
- **Workshop:** Steam Workshop API; in-game browser; subscribe/enable; server mod list.
- **Versioning:** API semver; mod manifest with min/max game version; graceful disable.
- **Security:** no filesystem/network access by default; validate data; warn on performance-heavy mods.
- **Docs:** API reference, examples, template mod, video tutorial.

---

## 17. Technical risks and mitigations

| Risk | Probability | Impact | Mitigation |
|---|---|---|---|
| Voxel meshing/edits too slow | High | High | Brick LOD, worker threads, budgeted upload, prototype early |
| Structural sim too complex/opaque | Medium | High | Coarse graph, telegraphing, difficulty toggle |
| Co-op voxel/factory sync | High | High | Server authority, interest management, edit versioning, early prototype |
| Factory sim CPU at scale | Medium | High | Data-oriented arrays, sleep/aggregate, budgets |
| Godot limitations (large worlds) | Medium | Medium | Floating origin, GDExtension, streaming, test early |
| Content volume | High | Medium | Cut list, modular kits, data-driven, reuse |
| Onboarding complexity | High | High | Tutorial claim, contextual teaching, playtests |
| Art production | Medium | High | Kitbash, trim sheets, ComfyUI assist, contractor pool |
| Mod security/performance | Medium | Medium | Sandbox, validation, budgets, docs |
| Save corruption | Low | High | Atomic writes, backups, repair tool, fuzz tests |

**Kill criteria:** if the vertical slice cannot hold 60 fps on min spec with 8 asteroids/150 machines after two optimization passes, cut asteroid count/detail or pivot to smaller claims. If H1/H2/H4 fail after two playtest iterations, revisit the core loop before content.

---

## 18. Acceptance criteria

- [ ] Godot + GDExtension builds on Windows/Linux; CI green.
- [ ] Voxel edits, meshing, collision, and persistence meet budgets.
- [ ] Structural/mass simulation is stable, deterministic, and telegraphed.
- [ ] Factory sim holds 10 Hz with 150 machines/10k items.
- [ ] Logistics/orbit sim meets budgets.
- [ ] Save/load is atomic, versioned, and ≤50 MB for 100 h.
- [ ] 4-player co-op is stable, server-authoritative, and secure.
- [ ] 1080p60 on min spec and 1440p60 on recommended in benchmark scenes.
- [ ] Mod API supports data/script/asset mods with validation.
- [ ] Automated tests cover content, sim, save, perf, and multiplayer.
- [ ] Telemetry is opt-in and compliant.

*Next: `10-production.md`.*
