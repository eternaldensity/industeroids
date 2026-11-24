# 03 — Mining and Construction

**Status:** Draft
**Version:** 0.1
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

### 2.1 Movement modes
| Mode | Speed | Use | Constraints |
|---|---:|---|---|
| Walk (mag-boots) | 3.2 m/s | Ferrous surfaces, asteroid exterior | Requires magnetic surface; no sprint on steep slopes |
| Sprint | 5.5 m/s | Traversing known areas | Suit power; not in heavy cargo |
| Jetpack | 0–8 m/s | EVA, gaps, vertical shafts | Fuel; heat; limited by cargo mass |
| Grapple/tether | 30 m | Crossing voids, hauling, safety | Anchor required; line-of-sight |
| Ladder/climb | 2.0 m/s | Shafts, rigs | Stamina-free; cargo slows |
| Spin habitat walk | 2.5 m/s | Rotating habitats | Coriolis; loose objects drift |

### 2.2 Suit
| System | Standard | Upgraded | Notes |
|---|---:|---:|---|
| Oxygen | 20 min | 45 min | Warning at 5 min; auto-refill at rig/airlock |
| Power | 30 min | 60 min | Tools drain; recharge at rig |
| Cargo capacity | 100 u (5 t) | 200 u (10 t) | Movement penalty scales with load |
| Armor | 100 | 200 | Radiation/impact protection |
| Battery recharge | 5 min | 2 min | At rig/charging station |

Oxygen and power are **environmental constraints**, not survival meters. They create trip planning and tether discipline; they do not require food, water, or sleep.

### 2.3 Cargo and mass
- 1 u = 50 kg. A full standard cargo is 5 t.
- Movement speed multiplier: `1.0 - 0.3 × (cargo / capacity)`; jetpack thrust `1.0 - 0.5 × (cargo / capacity)`.
- Heavy cargo disables jetpack above 80% load; the player must walk, use a tether, or use a hauler.
- Dropping cargo is instant; it becomes a physical item that can be picked up or hauled.
- **Feedback:** footstep weight, suit servo whine, tether tension, HUD mass bar.

---

## 3. Mining tools

### 3.1 Tool table
| Tool | Unlock | Removal | Rate | Power | Heat | Use |
|---|---|---|---:|---:|---:|---|
| **Hand drill** | Start | 0.5 m bite | 120 u/min | 2 kW | 1 kW | Starter; precision; soft rock |
| **Cutter** | Charter 1 | 0.3 m beam | 240 u/min | 4 kW | 3 kW | Clean cuts, salvage, trimming |
| **Thermal lance** | Charter 3 | 0.8 m bore | 720 u/min | 12 kW | 20 kW | Hard rock, deep holes |
| **Shaped charge** | Charter 3 | 2 m radius | 2,000 u instant | — | blast | Bulk removal, fracture, controlled collapse |
| **Mining rig** | Charter 2 | 2 m bore | 600 u/min | 25 kW | 15 kW | First automated extraction |
| **Bore rig** | Charter 5 | 4 m bore | 1,800 u/min | 120 kW | 80 kW | Industrial extraction |
| **Nano cutter** | Charter 7 | 0.2 m beam | 1,200 u/min | 8 kW | 2 kW | Exotic materials, precision |
| **Asteroid muncher** | Charter 8 | 10 m intake | 12,000 u/min | 2 MW | 1.2 MW | Endgame bulk consumption |

Rates assume 100% tool efficiency and average rock hardness (5/10). Harder rock reduces rate; softer rock increases it. Tool wear is a maintenance cost, not a per-swing annoyance.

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

### 6.2 Build grammar
- **Hologram preview:** green/red validity, clearance, anchor points, power/heat/fluid ports.
- **Snapping:** grid, surface normal, port-to-port, belt/pipe spline.
- **Nudging:** 0.25 m increments; fine alignment.
- **Rotation:** 15° increments; free rotation for pipes/belts.
- **Zoop:** drag to repeat modules/belts/walls.
- **Undo:** last 20 build actions; refunds materials.
- **Dismantle:** hold to deconstruct; 50–75% refund; mass handled.
- **Copy/paste:** modules with settings; not a full blueprint.
- **Blueprint:** volume stamp; see §6.5.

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

## 9. Controls (default)

| Action | Key | Notes |
|---|---|---|
| Move | WASD | |
| Jump/jetpack | Space | Hold to thrust |
| Crouch | Ctrl | |
| Interact | E | |
| Primary tool | LMB | Drill/cut/build |
| Secondary tool | RMB | Mode/alt |
| Tool wheel | Q (hold) | Or number keys |
| Scanner | F | Hold to scan |
| Flashlight | L | |
| Build mode | B | |
| Rotate | R | |
| Nudge | Arrow keys | |
| Blueprint | T | |
| Inventory | Tab | |
| Map | M | |
| Contracts | J | |
| Codex | H | |
| Ping (co-op) | Middle mouse | |
| Push-to-talk | V | |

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
