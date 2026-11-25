# 08 — Content Plan

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `04-industry.md`, `06-progression-and-economy.md`, `07-experience.md`
**Feeds into:** `09-technology.md`, `10-production.md`

---

## 1. Content strategy

Industeroids is content-dense but not content-bloated. The target is **150 items, 75 machines, 245 recipes, 110 technologies, 40 contracts, 12 vugs, 6 sectors, and 8 charters** at 1.0. This is deliberately between DSP's lean graph and Factorio's sprawl (see `04-data-benchmarks.md`).

Three rules:
1. **Every item has a use.** No vendor trash, no recipe that exists only to fill a tier.
2. **Every machine has a silhouette and a verb.** If it cannot be recognized in a screenshot, it is not ready.
3. **Every sector has a signature.** A resource, hazard, faction, and visual identity that changes how you build.

---

## 2. Launch content matrix

| Category | Launch target | Stretch | Notes |
|---|---:|---:|---|
| Sectors | 6 | 7 | Each with 12–20 asteroids |
| Charters | 8 | 9 | 4 acts |
| Asteroid archetypes | 6 | 8 | C, S, M, ice, cinder, hollow |
| Vug templates | 12 | 16 | Authored interiors |
| Raw resources | 15 | 18 | 8 families |
| Items | 150 | 170 | T0–T5 |
| Machines/buildings | 75 | 90 | 15 families |
| Recipes | 245 | 280 | 25 alternates |
| Technologies | 110 | 130 | 8 eras |
| Contracts | 12 story + 40 templates | 60 templates | Authored frames |
| Derelict layouts | 12 | 16 | Modular kitbash |
| Anomalies | 20 | 25 | Research/story |
| Factions | 4 | 4 | Meridian, Freehold, Lyceum, Rustworks |
| Ships | 6 classes + modules | 8 | Shuttle, hauler, tug, prospector, crew, carrier |
| Blueprints | 30 developer + player | 50 | Starter/library |
| Achievements | 50 | 60 | No grind |
| Music tracks | 20 (60–90 min) | 25 | Dynamic stems |
| VO lines | 3,000 | 4,000 | EN at launch |
| Languages | 9 | 12 | UI/subtitles |

### 2.1 Vertical Slice content kernel (implemented & verified in code)
Before scaling to the full 150-item / 75-machine launch matrix, the playable vertical slice (`game/`) establishes the canonical content kernel and shared data definitions (`game/factory/materials.gd`):

| Kernel Category | Shipped in Vertical Slice | Implementation Path | Role in Full Content Matrix |
|---|---|---|---|
| **Materials (7 + Air)** | `1` Basalt, `2` Iron Ore, `3` Ice, `4` Regolith, `5` Iron Ingot (`5 cr`), `6` Steel (`12 cr`), `7` Steel Beam (`30 cr`) | `game/factory/materials.gd` | Canonical IDs, color swatches, descriptions, and terminal prices for T0–T2 ferrous/volatile spine |
| **Buildable Machines (6)** | `1` Furnace (`40 cr`), `2` Mining Rig (`70 cr`), `3` Belt Mk I (`10 cr`), `4` Storage (`20 cr`), `5` Generator (`80 cr`), `6` Fabricator (`90 cr`) | `game/factory/*.gd` | Proves all 6 core machine archetypes (extraction, transport, smelting, fabrication, storage, power) + `X` dismantle (50% refund) |
| **World Props & Tools** | Assay Terminal (`T`), Demolition Charge (`G`/`H`, `10 cr`), Hand Drill Mk I–III (`50 cr`/tier), Sub-Surface Scanner (`Q`), Physical Pickups | `terminal.gd`, `charge.gd`, `pickup.gd`, `player.gd` | Proves physical drops, hardness-timed drilling, remote blasting, itemised SpinBox trading, and 7-slot Suit Cargo Manifest (`I`) |
| **Recipes (3 core)** | Direct Iron (`10 iron → 10 ingot`, 6 s), Ice-Flux Steel (`10 iron + 5 ice → 8 steel`, 6 s), Structural Beam (`4 steel → 2 beams`, 4 s) | `furnace.gd`, `fabricator.gd` | Era 0–1 direct-flux metallurgy that bridges into Era 2 comminution (`Crusher` + `Arc Furnace`) |
| **Onboarding & Charter** | 8-step state-driven tutorial + 6-Steel-Beam Charter Contract (`+400 cr` reward) | `tutorial.gd`, `player.gd` | Proves end-to-end claim loop from first scan to automated beam delivery |

### 2.2 Alpha Phase 1 content kernel (Cold Forge, implemented)
The first post-slice tier adds 4 processors, 3 materials, and a second contract while keeping the vertical-slice data model intact:

| Category | Added in Alpha Phase 1 | Data / Code | Role |
|---|---|---|---|
| Materials | `8` Iron Concentrate (`3 cr`), `9` Machine Frame (`80 cr`), `10` Regolith Brick (`2 cr`) | `materials.gd` | Intermediate, component, and waste-rock product |
| Machines | **Crusher** (60 cr, 15 kW, 2 s), **Arc Furnace** (150 cr, 4 s), **Assembler** (120 cr, 40 kW, 3 s), **Sinter Press** (50 cr, 20 kW, 2 s) | `crusher.gd`, `arc_furnace.gd`, `assembler.gd`, `sinter_press.gd` + shared `processor.gd` | Comminution, fast steel, component fabrication, waste-rock sink |
| Recipes | `crush_iron`, `arc_steel`, `assemble_frame`, `sinter_brick` | `data/content/recipes.json` via `ContentDB` | First fully data-driven recipe set |
| Furnace tier | Concentrate recipes: `10 conc + 5 ice → 10 steel`, `10 conc → 14 ingot` | `furnace.gd` | Rewards building a crusher |
| Contract | **Cold Forge**: 4 frames + 6 beams → `900 cr` | `player.gd` | Follow-up goal after the 6-beam charter |
| Validation | Recipe schema/reference checker | `tools/content_check.py` | Guards the Alpha content pipeline |

### 2.3 Alpha Phase 5 electronics kernel
| Category | Added | Notes |
|---|---|---|
| Materials | Copper ore/ingot, silicon ore/wafer, wire, circuit, control unit | Copper in Rustline; silicon in Glass Belt |
| Machines | Wire Mill, Circuit Assembler, Control Assembler | Page 2 of Build Mode (Tab) |
| Recipes | `wire_copper`, `print_circuit`, `assemble_control`; furnace copper/silicon smelts | Data-driven via ContentDB |
| Contract | Electronics: 2 control units + 6 circuits → 1200 cr | After Cold Forge |
| Claims | Copper/silicon thresholds + compositions | Persist in claim snapshots |
| UI | 17-slot manifest, 11-row terminal, 13-machine build pages | Expanded Alpha envelope |

The 10-machine build list (`1–9/0`), 10-slot Suit Cargo Manifest, and 6-row terminal are now the canonical Alpha UI envelope; later content adds rows/machines within the same data contract rather than bespoke code.

---

## 3. Items

### 3.1 T0 — Raw (18)
Iron ore, nickel ore, copper ore, bauxite, ilmenite, quartz, carbon, ice, ammonia, methane clathrate, monazite, uraninite, gold/platinum ore, helium-3, vesperite, rock, regolith, slag.

### 3.2 T1 — Basic processed (35)
Iron ingot, nickel ingot, copper ingot, aluminum ingot, titanium ingot, silicon, carbon powder, water, oxygen, hydrogen, ammonia, methane fuel, uranium fuel, rare earth concentrate, gold, platinum, helium-3 canister, vesperite crystal, stone brick, ceramic, glass, concrete, steel ingot, stainless steel, titanium alloy, aluminum alloy, superalloy, polymer, plastic, rubber, acid, coolant, lubricant, explosive, propellant.

### 3.3 T2 — Structural/components (30)
Beam, rod, wire, pipe, plate, sheet, frame, truss, gear, bearing, seal, valve, pump, motor, battery, circuit, sensor, servo, radiator panel, solar cell, heat pipe, tank, belt segment, drone frame, ship hull, hab panel, window, insulation, cable, junction box.

### 3.4 T3 — Systems (32)
Control unit, computer, AI core, reactor core, fusion core, drill head, laser emitter, mining head, fabricator head, ship engine, thruster, RCS block, life support unit, medbay module, galley module, gym module, research lab, scanner array, comms array, defense turret, shield emitter, mass driver coil, catch net, blueprint module, claim console, charter office, drone brain, navigation computer, heat exchanger, cryo unit, radiation shield, pressure door.

### 3.5 T4 — Advanced systems (30)
Ship kit, hauler kit, tug kit, orbital station kit, habitat ring, foundry module, shipyard module, fusion reactor, beamed power receiver, ring segment, precursor interface, exotic lattice, metamaterial panel, quantum processor, antimatter containment, magnetic sail, mass-driver barrel, orbital tether, hab centrifuge, hydroponics bay, water recycler, fusion fuel pellet, He-3 injector, deep-core sampler, nano-assembler, swarm controller, anomaly scanner, precursor key, charter beacon, ending artifact.

### 3.6 T5 — Exotic (5–10)
Vesperite lattice, Nyx engine core, precinct AI shard, collapsed-matter sample, Foundry Ring control rod.

**Total:** ~150.

### 3.7 Item design rules
- Every item appears in at least one recipe as input or output.
- Every T2+ item has a tooltip with 2–3 uses and a "where to make" hint.
- No item is a pure color variant.
- Grades/traits are data, not separate items (except where visually distinct).

---

## 4. Machines

### 4.1 Extraction (4)
Mining rig, bore rig, muncher, asteroid muncher.

### 4.2 Comminution and separation (6)
Crusher, grinder, sorter, magnetic separator, centrifuge, leach unit.

### 4.3 Smelting and refining (8)
Furnace, arc furnace, induction furnace, solar furnace, refinery, chemical reactor, electrolyzer, fractionator.

### 4.4 Fabrication (5)
Assembler, fabricator, printer, foundry, shipyard.

### 4.5 Power (8)
Solar panel, RTG, fuel cell, fission reactor, fusion reactor, beamed receiver, battery, flywheel.

### 4.6 Heat and fluids (8)
Radiator, heat pipe, coolant pump, heat pump, water pump, tank, valve, vent.

### 4.7 Logistics and storage (16)
Belt Mk I–IV, splitter, merger, lift, drone hub Mk I–III, ship dock, mass driver, catch net, container, silo, orbital depot.

### 4.8 Habitation, research, defense, command (14)
Hab module, galley, medbay, gym, rec room, research lab, scanner array, observatory, turret, point defense, shield emitter, claim console, charter office, comms array.

### 4.9 Decor (5)
Lights, paint, windows, furniture, signage.

**Total:** ~74 base (75 with variants).

### 4.10 Machine design rules
- Each family shares a visual language (color, shape, ports) but each tier is distinct.
- Every machine has at least one animated part and one audio loop.
- Every machine has a maintenance panel and a status light.
- No machine is a pure stat upgrade; tiers change footprint, heat, power, or recipes.

---

## 5. Recipes

### 5.1 Counts
| Category | Recipes |
|---|---:|
| Smelting/refining | 60 |
| Fabrication/components | 70 |
| Chemistry/fluids | 40 |
| Construction/building | 30 |
| Power/fuel | 20 |
| Alternates | 25 |
| **Total** | **245** |

### 5.2 Sample recipes
| Recipe | Machine | Time | Inputs | Outputs | Byproducts |
|---|---|---:|---|---|---|
| Iron ingot | Furnace | 12 s | 20 iron concentrate + 2 carbon | 20 iron ingot | 4 slag |
| Steel ingot | Arc furnace | 16 s | 20 iron ingot + 4 carbon | 20 steel | 5 slag |
| Structural beam | Fabricator | 10 s | 4 steel + 1 carbon | 2 beam | — |
| Copper wire | Assembler | 6 s | 4 copper ingot | 8 wire | — |
| Circuit | Assembler | 12 s | 6 wire + 3 wafer + 1 gold | 6 circuit | — |
| Control unit | Fabricator | 20 s | 4 circuit + 2 sensor + 1 alloy | 2 control unit | — |
| Water electrolysis | Electrolyzer | 8 s | 10 water | 6 H₂ + 4 O₂ | — |
| Methane fuel | Refinery | 10 s | 8 methane + 2 oxygen | 6 fuel | 1 CO₂ |
| Steel beam | Fabricator | 10 s | 4 steel + 1 carbon | 2 beam | — |
| Habitat panel | Printer | 15 s | 4 alloy + 2 ceramic + 1 polymer | 2 panel | — |

### 5.3 Alternates (25)
- Direct smelting (skip concentrate; lower yield).
- Wet refining (higher yield; water/waste).
- Scrap remelt (salvage; lower grade).
- Ceramic composite (lighter; weaker).
- Precision alloy (better machines; rare earths).
- Void casting (zero-g; lighter frames).
- Cold welding (no heat; slower).
- Biopolymer (organic; renewable).
- Printed habitat (fast; low strength).
- Exotic lattice (vesperite; endgame).

### 5.4 Recipe design rules
- No recipe requires more than 4 inputs (target median 3).
- No chain exceeds 12 steps.
- Every byproduct has a use or safe disposal.
- Every alternate has a clear tradeoff, not a strict upgrade.
- Recipes are data-driven and validated for cycles/unreachable items.

---

## 6. Technologies

### 6.1 Era nodes (110 total)
| Era | Core nodes | Optional |
|---|---|---|
| 0 Claimfall | Basic Mining, Metallurgy, Fabrication, Power, Storage, Suit, Survey | Salvage, Prospecting |
| 1 Cold Forge | Belts I, Crusher, Steel, Anchors, Blueprints I, Structural Analysis | Alternates, Concrete |
| 2 The Grid | Fission, Radiators, Automation I, Drone Hub, Advanced Mining, Power Grid | Thermal Storage, Solar Tracking |
| 3 Volatiles | Refinery, Electrolysis, Polymers, Fuel Cells, Life Support, Fluid Logistics | Cryogenics, Explosives |
| 4 Precision | Electronics, Sensors, Control Units, Heavy Drone, Mass Driver, Calibration | AI Assist, Quantum Lab |
| 5 Heavy Industry | Titanium, Foundry, Shipyard, Orbital Station, Tug, Mass Driver II | Superalloys, Rail Logistics |
| 6 Orbital | Fusion, Beamed Power, Heat Pumps, Orbital Depot, Megastructure I | Antimatter, Solar Sail |
| 7 Foundry Ring | Vesperite, Exotic Lattice, Ring Segments, Nyx Interface, Endings | Precursor Weapons, AI Core |

### 6.2 Tech design rules
- Every era introduces at least one **new verb or constraint**, not just a bigger number.
- Optional nodes enable sidegrades/alternates; core nodes gate the charter.
- No node requires more than 3 activities of the same type.
- Physical samples gate exotic nodes; no pure menu progression.

---

## 7. Contracts

### 7.1 Story contracts (12)
| # | Contract | Faction | Act | Summary |
|---|---|---|---|---|
| 1 | First Light | Freehold | I | Help a rookie outpost survive; learn reinforcement |
| 2 | The Silent Claim | Lyceum | I | Scan a derelict; discover a precursor fragment |
| 3 | Company Man | Meridian | I | Deliver a sealed sample; choose to open it |
| 4 | Cold Comfort | Freehold | II | Rescue a miner from a flooding ice cavern |
| 5 | The Assay | BAA | II | Pass a claim inspection; hide or declare anomalies |
| 6 | Belt Run | Meridian | II | Haul cargo through a pirate blockade |
| 7 | The Choir | Lyceum | III | Investigate a resonating precursor chamber |
| 8 | Claim War | Freehold/Meridian | III | Defend or seize a contested claim |
| 9 | The Anvil | Lyceum | III | Retrieve a precursor core from Nyx Core |
| 10 | Orbital | BAA | IV | Build a depot; tow a rock; unlock the Ring |
| 11 | The Custodian | Precursor | IV | Communicate with the Nyx AI; learn the truth |
| 12 | The Foundry Ring | All | IV | Complete the ring; choose an ending |

### 7.2 Procedural contract templates (40)
Delivery, survey, rescue, infrastructure, bounty, research, supply, escort, salvage, exploration. Each has:
- Authored speaker/frame.
- 3–5 parameters (location, quantity, deadline, hazard, faction).
- 1 twist (weather, pirate, structural, ethical).
- Consequences (rep, follow-up, market).

### 7.3 Contract design rules
- No contract is a pure fetch quest without a decision or a place.
- Deadlines are generous enough for the target session length.
- Failure is a setback (rep/credits), not a game over.
- Contracts can be declined without penalty (except story).

---

## 8. Vugs and points of interest

### 8.1 Vugs (12)
Crystal cavern, fossil bed, collapsed shaft, gas pocket, magma chamber, precursor vault, derelict rig, ice cavern, ore cathedral, the Choir, boneyard, the Anvil.

Each vug has:
- A 3D template with connectors and spawn rules.
- A signature hazard and reward.
- A visual identity (lighting, materials, props).
- A codex entry and, for story vugs, a contract.

### 8.2 Derelicts (12 layouts)
- Seed rig, shuttle, hauler, station module, mining outpost, pirate camp, BAA patrol, Lyceum survey, Meridian lab, precursor node, fuel depot, habitat ring.
- Modular kitbash; salvage, logs, hazards, blueprints.

### 8.3 Anomalies (20)
- Gravity lens, time dilation pocket, resonant crystal, magnetic storm, ghost signal, frozen creature, self-repairing alloy, quantum echo, etc.
- Each has a scan/research interaction and a reward (data, tech, blueprint, story).

---

## 9. Sectors and charters

### 9.1 Sectors
| Sector | Asteroids | Resources | Hazards | Faction | Signature |
|---|---:|---|---|---|---|
| Cinder Shoal | 16 | Fe, Ni, ice, C | Low spin, soft rock | Freehold | Tutorial; gentle |
| Rustline | 18 | Fe, Ni, Cu, Au, U | Pirates, radiation | Meridian/Rustworks | Derelicts |
| Glass Belt | 20 | Si, Ti, ice, REE | Dust storms, crystal | Lyceum | Crystal vugs |
| Nyx Debris | 18 | Mixed, vesperite | Precursor defenses | All | Anomalies |
| The Dark Ring | 14 | Ice, He-3, C | Low light, long transfers | Freehold | Volatile riches |
| Nyx Core | 10 | Exotic, metal | Extreme | Precursor | Endgame |

### 9.2 Charters
See `06-progression-and-economy.md` §3. Each charter has 3–5 story contracts, a goal, a legacy choice, and a signature hazard.

---

## 10. Narrative content

| Content | Target |
|---|---:|
| Main characters | 4 + AI |
| Story contracts | 12 |
| Radio conversations | 80 |
| Audio logs | 30 |
| Codex entries | 120 |
| Endings | 3 + faction epilogues |
| Barks | 1,500 |
| VO lines total | 3,000 |

### 10.1 Endings
- **Ignite:** restart the Nyx engine; the belt moves; new resources/dangers; "the Reach lives."
- **Seal:** shut it down; preserve the belt; "the Reach endures."
- **Sell:** hand control to Meridian; wealth/power; "the Reach belongs to someone."
- Each ending has faction epilogues and unlocks Endless Belt.

---

## 11. Art content

| Category | Count | Notes |
|---|---:|---|
| Machine models | 75 | 3 LODs, 1–3 variants |
| Module kits | 30 | Hab, industrial, orbital, decor |
| Props | 150 | Tools, crates, pipes, furniture |
| Vug kits | 12 | Modular cave/vug pieces |
| Asteroid material sets | 6 | C, S, M, ice, cinder, hollow |
| Item icons | 150 | 2D, consistent style |
| UI screens | 50 | HUD, panels, map, codex |
| Decals | 100 | Labels, hazard, graffiti, wear |
| VFX | 80 | Drill, heat, gas, explosions, UI |
| Animations | 200 | Machines, doors, tools, characters |
| Character models | 8 | Player + 4 mains + crew variants |
| Ship models | 6 | Classes + modules |

### 11.1 Art production rules
- Modular kitbash first; unique hero assets for vugs/story.
- Trim sheets and shared materials to hit performance/memory.
- Every asset has a collision, LOD, and socket spec.
- No asset ships without an in-engine beauty shot and a readability check at 1080p.

---

## 12. Audio content

| Category | Count | Notes |
|---|---:|---|
| Music tracks | 20 | 60–90 min; dynamic stems |
| Machine loops | 75 | Start/stop/load variants |
| Tools | 20 | Drill, cutter, lance, build, scan |
| Ambience | 30 | Vacuum, cave, station, storm |
| UI | 50 | Clicks, alerts, confirms |
| VFX | 100 | Explosions, debris, gas, heat |
| VO lines | 3,000 | EN; localized later |
| Radio conversations | 80 | 2–5 min each |

### 12.1 Audio production rules
- Every machine has a distinct loop and a warning sound.
- Vacuum is quiet; structure-borne sound carries.
- Alerts are prioritized and never masked by music.
- No audio-only critical information.

---

## 13. Blueprints and achievements

### 13.1 Developer blueprints (30)
- Starter outpost, smelter row, belt bus, power room, heat exchanger, drone hub, habitat, ship dock, mass driver, etc.
- Unlocked by tech/contracts; available in creative.
- Player blueprints unlimited in library; 3 slots for quick-stamp (expandable).

### 13.2 Achievements (50)
- First carve, first machine, first automation, first charter, first holding, first ship, first ring segment.
- Mass change, collapse survivor, precision miner, heat manager, logistics magnate.
- Co-op milestones, faction endings, blueprint master, photo mode.
- No "mine 1M ore" grind; milestones tied to systems.

---

## 14. Post-launch roadmap

| Update | Timing | Content | Price |
|---|---|---|---|
| **1.1 Deep Belt** | +3 months | New sector (The Trench), 2 vugs, 8 machines, 20 recipes, co-op QoL | Free |
| **1.2 Orbital** | +6 months | Station building, 2 ship classes, mass driver II, orbital contracts | Free |
| **1.3 Workshop** | +9 months | Mod API 2.0, challenge contracts, creative tools, photo mode upgrades | Free |
| **Expansion: The Choir** | +12–18 months | New story act, precursor tech, 2 sectors, 15 machines, 30 recipes | Paid |
| **Cosmetic packs** | Post-launch | Suits, paint, habitat decor | Paid, optional |

No season pass, no loot boxes, no pay-to-win. Free updates include QoL and mod support.

---

## 15. Priority and cut list

### P0 — must ship
Core loop, 6 sectors, 8 charters, 120 items, 60 machines, 200 recipes, 90 techs, 30 contracts, 8 vugs, 4-player co-op, mod API (data/script), 9 languages (UI/subtitles), 50 achievements, 60 min music, 2,000 VO lines.

### P1 — target
150 items, 75 machines, 245 recipes, 110 techs, 40 contracts, 12 vugs, 30 blueprints, 3,000 VO lines, photo mode, challenge contracts.

### P2 — stretch
170 items, 90 machines, 280 recipes, 130 techs, 60 contracts, 16 vugs, 8-player co-op, VR experiment, cosmetic DLC.

### Cut first if schedule slips
- Exotic T5 tier (fold into T4).
- One sector (Nyx Core) → expansion.
- Story branch depth (keep 3 endings, fewer epilogues).
- 8-player co-op (keep 4).
- VR.
- Cosmetic DLC.
Never cut: core carve/build/mass loop, co-op 4, mod API, accessibility, onboarding.

---

## 16. Acceptance criteria

- [ ] All P0 content is playable end-to-end in the campaign.
- [ ] Every item, machine, recipe, tech, contract, vug, and sector is data-driven and validated.
- [ ] 150 items / 75 machines / 245 recipes / 110 techs are reachable and useful.
- [ ] 6 sectors are visually and mechanically distinct.
- [ ] 8 charters have goals, story contracts, and legacy choices.
- [ ] 12 vugs and 12 derelicts are handcrafted and integrated.
- [ ] 3 endings + faction epilogues work and unlock Endless Belt.
- [ ] 4-player co-op is stable across all sectors.
- [ ] 9 languages have UI/subtitles with no baked text.
- [ ] Post-launch roadmap is scoped and resourced; no promised date without a milestone.

*Next: `09-technology.md`.*
