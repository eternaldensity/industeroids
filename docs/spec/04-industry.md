# 04 — Industry

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `02-world-and-asteroids.md`, `03-mining-and-construction.md`
**Feeds into:** `05-logistics.md`, `06-progression-and-economy.md`, `08-content-plan.md`

---

## 1. Design intent

Industry in Industeroids is **physical, legible, and finite**. Every machine has a body, a power draw, a heat output, and a visible input/output. Every recipe is a real transformation of material you mined. Every bottleneck can be seen, measured, and fixed without a spreadsheet.

The target is Factorio/DSP depth with Satisfactory's embodiment, constrained by the asteroid: limited space, limited mass, limited heat rejection, and finite ore.

### 1.1 Content envelope

| Metric | Target | Benchmark |
|---|---:|---|
| Items/resources | 120–170 | Factorio ~135 item-like; DSP 173; Satisfactory 196 |
| Machines/buildings | 60–90 | Enough families and tiers without cosmetic bloat |
| Recipes | 200–280 | Between DSP 160 and Factorio 309 |
| Technologies | 90–130 | 8 eras × 12–16 nodes + side branches |
| Raw resources | 15 (8 families) | Learnable; biome identity |
| Backbone intermediates | 5 | Shared demand engine |
| Max chain depth | 8–12 | Deep enough to plan |
| Median ingredients | 3 | Legible per machine |

### 1.2 Units and formulas
- **Resource unit (u):** 50 kg of solid, or 1 m³ of fluid/gas (approximation; fluids use volume units).
- **Machine rate:** `output_per_min = output_qty × machine_speed × 60 / recipe_time_s`.
- **Belt rate:** items/min, where 1 item = 1 u.
- **Power:** kW; **heat:** kW; **fluid:** m³/min.
- **Overclock:** `output × clock`; `power = P100 × clock^1.35`; heat scales with power.
- **Underclock:** same formula; below 100% saves power per item.
- **Condition:** 0–100%; efficiency = `0.7 + 0.3 × condition/100`; maintenance restores.

---

## 2. Resource families

### 2.1 Raw resources (15)
| Family | Raw resources | Source | Primary use |
|---|---|---|---|
| **Ferrous** | Iron, nickel | S/M-type, core | Steel, stainless, magnets |
| **Base metals** | Copper, aluminum | S/M-type, crust | Wire, conductors, alloys |
| **Refractory** | Titanium, silicon | M-type, silicates | Superalloys, glass, electronics |
| **Carbon** | Carbon/graphite | C-type, volatiles | Steel, polymers, electrodes |
| **Volatiles** | Water/ice, ammonia, methane | Ice/C-type, vugs | Life support, fuel, chemicals |
| **Rare** | Rare earths, uranium, gold/platinum | M-type, deep veins | Electronics, power, catalysts |
| **Exotic** | Helium-3, vesperite | Dark Ring, Nyx Core | Fusion, precursor tech |
| **Bulk** | Rock/regolith, slag | Everywhere | Construction, shielding, ballast |

Ore is not a single "iron ore" item; it is a **material with grade and traits**. A hematite vein yields iron-rich concentrate with a refractory trait; a pentlandite vein yields nickel + iron + sulfur. This is the deterministic quality model.

### 2.2 Ore grade and traits
| Grade | Yield multiplier | Frequency | Use |
|---|---:|---|---|
| Trace | 0.5× | 30% | Bulk, low-value |
| Standard | 1.0× | 50% | Normal |
| Rich | 1.5× | 18% | Efficient |
| Exotic | 2.0× | 2% | Endgame, special recipes |

Traits (0–2 per vein):
- **Refractory:** harder to smelt; better heat resistance.
- **Volatile:** releases gas when processed; explosion risk; fuel bonus.
- **Radioactive:** requires shielding; power/medical use.
- **Conductive:** better wire/electronics yield.
- **Fibrous:** better structural fiber/composite.
- **Contaminated:** extra refining step; cheap.
- **Crystalline:** precision mining bonus; electronics/catalysts.

Traits create **deterministic alternates**: the same recipe can accept a trait and produce a better/worse output, or unlock a special recipe. No RNG quality treadmill.

### 2.3 Backbone intermediates
These five items appear in dozens of recipes and create shared demand:

1. **Structural Alloy** — steel/titanium beams, frames, machine chassis.
2. **Conductive Metal** — copper/aluminum wire, cable, circuits.
3. **Polymer Feedstock** — plastics, seals, insulation, explosives.
4. **Refractory Ceramic** — glass, ceramics, heat shields, electronics substrates.
5. **Exotic Lattice** — vesperite metamaterial; late-game machines, ring segments.

Every production branch should consume at least two backbones. This is the "industrial spine" the player sees in their base.

---

## 3. Item tiers

| Tier | Examples | Unlock | Role |
|---|---|---|---|
| **T0 Raw** | Ore, ice, rock, gas | Start | Extraction |
| **T1 Basic** | Ingot, plate, brick, water, oxygen, fuel | Charter 1 | First processing |
| **T2 Structural** | Beam, rod, wire, pipe, plastic, glass | Charter 2 | Building |
| **T3 Components** | Circuit, motor, pump, sensor, battery, servo | Charter 3–4 | Machines |
| **T4 Systems** | Frame, reactor core, drone, ship module, hab module | Charter 5–6 | Advanced industry |
| **T5 Exotic** | Fusion core, vesperite lattice, ring segment, precursor interface | Charter 7–8 | Endgame |

Target item count:
- 15 raw + 35 T1 + 30 T2 + 30 T3 + 25 T4 + 5–15 T5 = 140–150. Variants/traits add 20 → 170 max.
- Machines: 15 families × 4 tiers = 60, plus 15 logistics/power/command/decor = 75.
- Recipes: 60 refining/smelting + 70 fabrication + 40 chemistry + 30 construction + 20 power + 20 alternates = 240.

---

## 4. Machine families

### 4.1 Extraction
| Machine | Tier | Power | Heat | Rate | Footprint | Mass | Notes |
|---|---|---:|---:|---:|---|---:|---|
| Hand drill | 0 | 2 kW | 1 kW | 120 u/min | — | — | Player tool |
| Mining rig | 1 | 25 kW | 15 kW | 600 u/min | 2×2×4 m | 8 t | First automation |
| Bore rig | 3 | 120 kW | 80 kW | 1,800 u/min | 4×4×8 m | 40 t | Deep shafts |
| Muncher | 7 | 500 kW | 300 kW | 4,800 u/min | 10×10×12 m | 300 t | Consumes rock/chunks |
| Asteroid muncher | 8 | 2 MW | 1.2 MW | 12,000 u/min | 20×20×20 m | 1,000 t | Endgame |

Extraction machines require a **vein anchor**: placed on an ore-bearing rock face, consume the vein, and output chunks/ore. They cannot be placed on arbitrary rock; the scanner shows valid sites.

### 4.2 Comminution and separation
| Machine | Tier | Power | Heat | Rate | Footprint | Mass | Function |
|---|---|---:|---:|---:|---|---:|---|
| Crusher | 1 | 15 kW | 10 kW | 600 u/min | 2×2×2 m | 4 t | Ore → crushed |
| Grinder | 2 | 40 kW | 30 kW | 1,200 u/min | 3×3×3 m | 10 t | Fine grind |
| Magnetic separator | 2 | 25 kW | 15 kW | 300 u/min | 2×2×4 m | 6 t | Ferrous separation |
| Centrifuge | 3 | 60 kW | 40 kW | 400 u/min | 3×3×4 m | 12 t | Density separation |
| Leach unit | 4 | 90 kW | 50 kW | 200 u/min | 3×3×5 m | 15 t | Chemical extraction |
| Sorter | 2 | 10 kW | 5 kW | 600 u/min | 2×2×2 m | 3 t | Filter/sort |
| Sinter press | 1 | 20 kW | 20 kW | 120 u/min | 2×2×2 m | 5 t | Waste rock → bricks |

### 4.3 Smelting and refining
| Machine | Tier | Power | Heat | Rate | Footprint | Mass | Function |
|---|---|---:|---:|---:|---|---:|---|
| Furnace | 1 | 60 kW | 40 kW | 100 u/min | 3×3×5 m | 12 t | Basic smelting |
| Arc furnace | 3 | 150 kW | 100 kW | 300 u/min | 4×4×6 m | 30 t | Alloys, hard ore |
| Induction furnace | 4 | 300 kW | 180 kW | 600 u/min | 4×4×6 m | 35 t | Efficient, precise |
| Refinery | 3 | 150 kW | 90 kW | 300 u/min | 4×4×8 m | 25 t | Chemical refining |
| Chemical reactor | 4 | 250 kW | 150 kW | 200 u/min | 4×4×6 m | 30 t | Polymers, acids |
| Electrolyzer | 3 | 200 kW | 100 kW | 300 m³/min | 3×3×4 m | 15 t | Water → H₂/O₂ |
| Fractionator | 4 | 180 kW | 120 kW | 250 m³/min | 3×3×6 m | 20 t | Gas separation |

### 4.4 Fabrication
| Machine | Tier | Power | Heat | Rate | Footprint | Mass | Function |
|---|---|---:|---:|---:|---|---:|---|
| Assembler | 1 | 40 kW | 25 kW | 120 u/min | 2×2×3 m | 5 t | Basic components |
| Fabricator | 3 | 250 kW | 150 kW | 60 u/min | 4×4×4 m | 20 t | Complex systems |
| Printer | 4 | 400 kW | 200 kW | 40 u/min | 4×4×5 m | 25 t | Precision parts |
| Foundry | 5 | 800 kW | 500 kW | 120 u/min | 8×8×10 m | 80 t | Large structures |
| Shipyard | 6 | 2 MW | 1 MW | 1 ship/8 h | 20×20×20 m | 300 t | Ships/modules |

### 4.5 Power
| Generator | Tier | Output | Heat | Fuel | Footprint | Mass | Notes |
|---|---|---:|---:|---|---|---:|---|
| Solar panel | 1 | 5 kW | — | Sunlight | 4×2 m | 0.2 t | Shadow/ dust sensitive |
| RTG | 1 | 2 kW | 2 kW | Isotope (10 y) | 1×1×2 m | 1 t | Seed rig; reliable |
| Fuel cell | 2 | 20 kW | 10 kW | H₂/O₂ | 2×2×2 m | 3 t | Portable |
| Fission reactor | 3 | 500 kW | 600 kW | Uranium | 4×4×6 m | 40 t | Workhorse |
| Fusion reactor | 6 | 50 MW | 55 MW | He-3/deuterium | 10×10×12 m | 200 t | Endgame |
| Beamed power | 7 | 5 MW | — | Orbital array | 6×6 m receiver | 20 t | Line-of-sight |
| Battery | 2 | 100 kWh | 5 kW | — | 2×2×3 m | 3 t | Buffer |
| Flywheel | 4 | 500 kWh | 10 kW | — | 4×4×4 m | 20 t | Spikes |

Power scaling:
- `P = P100 × (clock/100)^1.35` for production/extraction.
- Generators scale linearly with clock; fuel consumption scales linearly.
- Idle draw: 2% of P100.
- Priority: life support > defense > critical production > comfort > luxury.
- Batteries smooth spikes; fusion/fission baseline; solar intermittent.

### 4.6 Heat and fluids
| Machine | Tier | Power | Heat | Rate | Notes |
|---|---|---:|---:|---|---|
| Radiator | 2 | — | −5 kW/m² at 400 K | — | Facing space; dust reduces |
| Heat pipe | 2 | — | transfers 50 kW | — | Short runs |
| Coolant pump | 3 | 5 kW | — | 300 m³/min | Loop |
| Heat pump | 4 | 50 kW | moves 200 kW | — | Upgrade heat |
| Water pump | 1 | 3 kW | 1 kW | 120 m³/min | |
| Pipe | 1 | — | — | 120/360 m³/min | Mk I/II |
| Tank | 1 | — | — | 5,000 m³ | |
| Valve | 1 | — | — | — | Flow control |
| Vent | 1 | — | — | — | Emergency dump |

Radiator formula: `Q = 5 kW/m² × (T/400)^4 × cleanliness`. At 400 K, 5 kW/m²; at 600 K, 25.3; at 800 K, 80. This makes high-temperature reactors need large radiators or heat pumps.

### 4.7 Logistics, storage, habitation, research, defense
| Category | Examples | Notes |
|---|---|---|
| Belts | Mk I–IV, splitter, merger, lift | 240/720/1,800/3,600 u/min |
| Drones | Hub, drone, charging pad | Short-range, flexible |
| Ships | Shuttle, hauler, tug, crew ship | Inter-asteroid |
| Mass driver | Fixed launcher, catch net | Bulk orbit delivery |
| Storage | Container, silo, orbital depot | 100/5,000/100,000 u |
| Habitation | Hab module, galley, medbay, gym, rec | Crew morale, respawn |
| Research | Lab, scanner, observatory | Data, anomalies |
| Defense | Turret, point defense, shield | Pirates, debris |
| Command | Claim console, charter office, comms | Progression, contracts |
| Decor | Lights, paint, windows, furniture | Ownership, photo mode |

---

## 5. Recipes and ratios

### 5.1 Recipe schema
```json
{
  "id": "iron_ingot",
  "name": "Iron Ingot",
  "tier": 1,
  "time_s": 12,
  "inputs": [{"item": "iron_concentrate", "qty": 20}, {"item": "carbon", "qty": 2}],
  "outputs": [{"item": "iron_ingot", "qty": 20}],
  "byproducts": [{"item": "slag", "qty": 4}],
  "machine": "furnace",
  "power_kw": 60,
  "heat_kw": 40,
  "unlock": "tech_metallurgy_1"
}
```
All content is data-driven; the schema is validated at build time.

### 5.1.1 Starter claim chain: Direct-Flux Metallurgy (Era 0–1 — proven in vertical slice)
On a Class-D starter claim (`Claimfall`), the player begins with a compact, zero-menu-friction metallurgical chain before unlocking multi-building comminution (Crushers, Separators, Arc Furnaces):

| Stage | Machine | Cost | Cycle | Recipe / Behavior | Throughput | Power Gate |
|---|---|---:|---:|---|---:|---|
| 1. Extraction | **Mining Rig** | 70 cr | 1.0 s | Scans 6 m downward for solid rock, drills a 2.2 m pocket, and **auto-filters waste rock**, outputting only Iron Ore (`mat 2`) and Ice (`mat 3`) | ~60–180 u/min (vein-dependent; 600 u/min industrial Mk II) | Generator within 16 m (25 kW) |
| 2. Transport | **Belt Mk I** | 10 cr | 0.25 s pull | Pulls 1 u from nearest source machine (`pull_one()`), carries color-coded 3D item at `2.0 m/s`, deposits only if target `accepts(mat)` | 240 u/min | Passive |
| 3a. Basic Smelt | **Furnace** | 40 cr | 6.0 s | `10 iron ore → 10 iron ingot` (when ice buffer `< 5`) | 100 u/min ingot | Generator within 16 m (60 kW) |
| 3b. Fluxed Steel | **Furnace** | 40 cr | 6.0 s | `10 iron ore + 5 ice → 8 steel` (auto-upgrades reaction when volatile ice flux `>= 5` is present!) | 80 u/min steel | Generator within 16 m (60 kW) |
| 4. Fabrication | **Fabricator** | 90 cr | 4.0 s | `4 steel → 2 steel beams` (charter contract deliverable) | 30 u/min beam | Generator within 16 m (250 kW peak / starter grid) |
| 5. Buffer | **Storage** | 20 cr | Instant | Generic material-preserving sink & source (`items[mat]`) | Belt-rate limited | Passive |
| 6. Power Hub | **Generator** | 80 cr | Continuous | Supplies `120 kW` wireless/bus field to all machines within `16.0 m` (Starter Generator pre-placed on shelf) | 120 kW | Self-powered |

**Why two smelting tiers?**
- **Era 0–1 (Direct-Flux):** Letting the starter furnace smelt raw iron directly into ingots—or combine iron + volatile ice into steel without opening a recipe picker—gets the player from their first drilled rock to an automated `Rig → Belt → Furnace → Belt → Fabricator` beam line in under 25 minutes.
- **Era 2+ (Comminution & Carbon-Alloy Scale-Up):** Direct smelting consumes raw ore at a 10:8 ratio with volatile loss. As claims scale to 20,000+ u in Charter 2 (`Cold Forge`), the player unlocks the **Crusher**, **Carbon Reductant**, and **Arc Furnace** (§5.2 below) to achieve 300–500 u/min bulk throughput and byproduct recovery.

### 5.1.2 Alpha Phase 1 — Cold Forge comminution & components (implemented)
The first Alpha content tier adds a compact, power-gated intermediate industry directly on the starter shelf:

| Machine | Build cost | Power | Cycle | Inputs | Outputs | Role |
|---|---:|---:|---:|---|---|---|
| **Crusher** | 60 cr | 15 kW | 2.0 s | 10 iron ore | 8 iron concentrate | First comminution step; loses 20% mass but raises downstream yield |
| **Arc Furnace** | 150 cr | 150 kW | 4.0 s | 10 concentrate + 5 ice | 12 steel | Fast fluxed-steel path (180 steel/min) |
| **Assembler** | 120 cr | 40 kW | 3.0 s | 4 steel + 2 ingot | 1 machine frame | First component commodity; feeds Cold Forge contract |
| **Sinter Press** | 50 cr | 20 kW | 2.0 s | 4 basalt + 4 regolith | 2 regolith bricks | Turns waste rock into low-value construction/ballast stock |

- **Furnace upgrade:** accepts concentrate in addition to ore. `10 concentrate + 5 ice → 10 steel`, or `10 concentrate → 14 ingot` (vs `10 iron → 10 ingot`). Concentrate is prioritised when buffered.
- **New materials:** iron concentrate (`3 cr/u`), machine frame (`80 cr/u`), regolith brick (`2 cr/u`).
- **Cold Forge contract:** after the 6-beam charter, deliver `4 machine frames + 6 steel beams` for `+900 cr`.
- **Implementation:** the four processors share `processor.gd` and load recipes from `res://data/content/recipes.json` through the `ContentDB` autoload; `tools/content_check.py` validates the data independently.
- **Why it matters:** this is the first rung where ore loss, multi-input recipes, component fabrication, build-key expansion (`1–9/0`), and a second contract all coexist—proving the data-driven Alpha content pipeline.

### 5.1.3 Alpha Phase 5 — copper/silicon electronics chain (implemented)
| Stage | Machine | Recipe | Rate |
|---|---|---|---:|
| Copper smelt | Furnace | 10 copper ore → 10 copper ingot (6 s) | 100/min |
| Silicon smelt | Furnace | 10 silicon ore → 8 wafer (6 s) | 80/min |
| Wire | Wire Mill (70 cr, 40 kW) | 10 copper ingot → 10 wire (2 s) | 300/min |
| Circuit | Circuit Assembler (110 cr, 80 kW) | 8 wire + 4 wafer → 4 circuits (3 s) | 80/min |
| Control | Control Assembler (160 cr, 120 kW) | 4 circuits + 2 steel → 1 unit (4 s) | 15/min |

- Copper is concentrated in Rustline; silicon in the Glass Belt.
- Mining rigs output all four ore types; furnace priority is copper → silicon → concentrate → iron.
- **Electronics contract:** 2 control units + 6 circuits → `+1200 cr` after Cold Forge.
- Build mode now pages: 13 machines, Tab cycles page, 1–9/0 selects within page.

### 5.2 Reference chain: iron to structural alloy (Era 2+ industrial scale)
| Step | Recipe | Machine | Rate | Inputs/min | Outputs/min |
|---|---|---|---:|---|---|
| 1 | Mine iron ore | Mining rig | 600 u | — | 600 ore |
| 2 | Crush | Crusher | 600 u | 600 ore | 480 concentrate + 120 tailings |
| 3 | Smelt | Furnace ×5 | 500 u | 500 concentrate + 50 carbon | 500 ingot + 100 slag |
| 4 | Alloy | Arc furnace ×2 | 300 u | 300 ingot + 60 carbon + 30 nickel | 300 structural alloy + 60 slag |
| 5 | Beam | Fabricator ×1 | 120 u | 120 alloy + 12 carbon | 120 beam |

Ratio math:
- `600 ore → 480 concentrate` (80% yield).
- `480 concentrate / 100 per furnace = 4.8 → 5 furnaces`.
- `500 ingot → 300 alloy` needs 300 ingot; 1 arc furnace at 300 u/min output.
- `300 alloy → 120 beam` at 120/min; 1 fabricator.
- Belts: Mk II (720 u/min) handles ore/concentrate; Mk I (240) handles alloy/beam.
- Power: 25 + 15 + 5×60 + 150 + 250 = 740 kW; one fission reactor (500 kW) plus battery/fuel-cell buffer for peaks, or two reactors for headroom.
- Heat: 15 + 10 + 5×40 + 100 + 150 = 475 kW; radiators ~95 m² at 400 K (or fewer at higher temperature).

This is the **first industrial chain**; it should be buildable in 2–4 hours and visibly satisfying.

### 5.3 Reference chain: volatiles to fuel
| Step | Recipe | Machine | Rate | Inputs/min | Outputs/min |
|---|---|---|---:|---|---|
| 1 | Mine ice | Mining rig | 300 u | — | 300 ice |
| 2 | Melt/filter | Refinery | 300 u | 300 ice | 240 water + 60 sludge |
| 3 | Electrolyze | Electrolyzer | 240 m³ | 240 water + 200 kW | 160 H₂ + 80 O₂ |
| 4 | Liquefy | Refinery | 160 m³ | 160 H₂ + power | 120 liquid H₂ |
| 5 | Fuel cell | Assembler | 60 u | 60 H₂ + 30 O₂ + 10 alloy | 30 fuel cells |

Byproducts: sludge (tailings), heat; oxygen is life support or sold. This chain introduces fluids, gases, storage, and life support—deliberately after the solid chain.

### 5.4 Reference chain: electronics
| Step | Recipe | Machine | Rate | Inputs/min | Outputs/min |
|---|---|---|---:|---|---|
| 1 | Copper wire | Assembler | 300 u | 300 copper ingot | 600 wire |
| 2 | Silicon wafer | Furnace | 120 u | 120 silicon + 12 carbon | 100 wafer |
| 3 | Circuit | Assembler | 120 u | 60 wire + 30 wafer + 10 gold | 60 circuit |
| 4 | Sensor | Fabricator | 40 u | 40 circuit + 20 rare earth + 10 ceramic | 20 sensor |
| 5 | Control unit | Fabricator | 20 u | 20 sensor + 20 circuit + 10 alloy | 10 control unit |

Electronics are the **throughput multiplier**: control units increase machine speed/efficiency, unlock drones and automation. They are also the first chain that needs rare earths and gold, forcing exploration.

### 5.5 Alternate recipes (20–30)
Examples:
- **Direct smelting:** ore + more carbon → ingot, skips concentrate; lower yield, fewer machines.
- **Wet refining:** water + ore → higher yield, requires refinery and waste treatment.
- **Scrap remelt:** salvage + alloy → alloy; lower quality, cheap.
- **Ceramic composite:** ceramic + polymer → structural panel; lighter, weaker.
- **Precision alloy:** rare earth + alloy → high-precision alloy; better machines, expensive.
- **Void casting:** zero-g casting → lighter frames; requires orbital facility.

Alternates are unlocked by research, contracts, or faction reputation. They create **build diversity** without RNG.

---

## 6. Power and heat design

### 6.1 Power budget
- A starting outpost: seed rig RTG 2 kW + solar 5 kW + battery 100 kWh; enough for lights, hand tools, a furnace (60 kW) only with battery buffering.
- First fission reactor (500 kW) unlocks the first real factory: 5 furnaces (300 kW) + crusher (15) + fabricator (250) = 565 kW nameplate; battery buffering or underclocking is required, which encourages efficiency.
- Fusion (50 MW) unlocks megafactory and orbital industry.
- Beamed power (5 MW) enables remote outposts and orbital rings.

### 6.2 Heat budget
- A fission reactor produces 600 kW heat; radiators at 400 K need 120 m²; at 600 K need 24 m². High-temp radiators are compact but require heat pumps/materials.
- A furnace row (5 × 40 kW = 200 kW) needs 40 m² at 400 K.
- Heat is a **space and mass** cost: radiators are large, fragile, and dust-sensitive; they compete with solar panels for surface area.
- Thermal storage (water/rock) can buffer peaks; venting coolant is an emergency.

### 6.3 Design consequences
- Players place industry near radiators and heat sinks; this shapes base layout.
- Spin habitats and enclosed rooms need heat management; vacuum is an insulator, so interior heat builds up.
- High-temperature processes (arc furnace, fusion) need advanced radiators or heat pumps; this gates tiers.
- Heat can be used: geothermal power, habitat heating, thermal lances (heat as a tool).

---

## 7. Factory simulation

### 7.1 Tick model
| System | Tick | Notes |
|---|---:|---|
| Machines/recipes | 10 Hz | Fixed; deterministic |
| Belts | 10 Hz | Segment queues; visual interpolation |
| Power/heat | 2 Hz | Network solve; smoothing |
| Fluids | 2 Hz | Node graph; pressure/flow |
| Logistics/drones | 2 Hz | Route planning; discrete agents |
| Structure | 1 Hz + edits | Graph solve |
| Economy/market | 1 Hz | Price drift; contracts |
| Orbits | 10 Hz | Keplerian rails |

### 7.2 Unified machine I/O contract and state (proven in vertical slice)
Every factory node in the `machine` group implements a uniform duck-typed contract so belts, player `E` interactions, the look-at `MachinePanel`, and `SaveManager` v2 operate without per-machine special cases:

- `machine_type: String` — canonical identifier (`"furnace"`, `"fabricator"`, `"mining_rig"`, `"storage"`, `"generator"`, `"belt"`).
- `accepts(mat: int) -> bool` & `accepted_materials() -> Array` — filters incoming belt items and player `E` deposits (e.g., Furnace accepts `[IRON, ICE]`; Fabricator accepts `[STEEL]`; Storage accepts any `mat > 0`).
- `add_input(mat: int, amount: int = 1) -> bool` — inserts material into `input_items[mat]`.
- `pull_one() -> int` — removes and returns `1` unit of available output material ID from `output_items` (or `-1` if empty), called by downstream belts every `0.25 s` and by player `E` collection.
- `get_input_items() -> Dictionary` & `get_output_items() -> Dictionary` — exposes full multi-material inventories for the look-at `MachinePanel`.
- `serialize() -> Dictionary` & `restore(data: Dictionary)` — saves and restores exact integer-keyed inventories, recipe progress, and processing state across F5/F9 save/load.

#### Visual & acoustic machine choreography ("Read the room without UI")
| State | Physical / Visual Tell | Emissive / Light Tell | Audio Tell |
|---|---|---|---|
| **Idle (Waiting for Input)** | Rotor creeps at `0.2 rad/s`; jaws open; no belt ejection | Furnace grate at baseline `0.5×` warm ember; status lamp steady cyan | Low 60 Hz transformer hum |
| **Processing (0 → 100%)** | Fabricator rotor spins at `2.4 rad/s`; rig bit reciprocates into rock | Furnace grate ramps linearly `0.5 + 1.4 × progress` (`0.5× → 1.9×` bright orange-white) | Rhythmic mechanical cadence + rising harmonic pitch toward cycle completion |
| **Cycle Complete / Output** | Item cube spawns onto output belt tail at `start_pos` | Brief 100 ms emissive flash on output port | Crisp pneumatic clunk-hiss |
| **No Power (`powered == false`)** | Rotor/drill bit halts immediately; nameplate switches to `[NO POWER]` | Working lights extinguish; dim amber warning beacon pulses at 1 Hz | Descending capacitor spin-down groan |
| **Overheating (>80% heat)** | Heat shimmer distortion above exhaust vents; radiator fins glow cherry red | Pulsing crimson status strobe | Metallic pinging and high-pressure vent whistle |

### 7.3 Belt model
- Belts are **segment queues** with capacity `length × density`.
- Items are IDs with quantity; no per-item physics.
- Splitters/mergers/filters/priority; throughput stats.
- Belts can be **stacked** late game (2–4 items per slot) to raise throughput without new tiers.
- Visual items are interpolated; performance independent of item count up to a budget.

### 7.4 Bottleneck detection
- The factory overview highlights machines at <90% utilization and their blocked reason.
- A **throughput overlay** shows actual vs. rated items/min on belts/pipes.
- Alarms: no power, overheat, full storage, no input, structural stress, contract deadline.
- The player can fix bottlenecks without external calculators.

### 7.5 Condition and maintenance
- Machines wear with use; condition drops 1% per hour of operation (tunable).
- At <50%, efficiency drops; at 0%, stops.
- Repair with spare parts (3D printer) or maintenance drone; no lubrication minigame.
- Maintenance is a **logistics** task: spare parts, access, priority; it can be automated late game.

---

## 8. Quality and material properties

### 8.1 Deterministic quality
There is no random "uncommon/rare" item roll. Quality comes from:
- **Ore grade/traits** (see §2.2).
- **Process precision** (machine tier, recipe, condition).
- **Fabrication tolerance** (printer/fabricator tier, calibration).
- **Design choices** (alternate recipes, additives, heat treatment).

### 8.2 Item grades
| Grade | How obtained | Effect |
|---|---|---|
| **Standard** | Default recipe | Baseline |
| **Refined** | Better ore/process | +10% durability/efficiency |
| **Precision** | High-tier machine + calibration | +25% efficiency; tighter tolerances |
| **Exotic** | Vesperite/precursor tech | Unique properties; endgame |

Grades are visible on the item and in machine panels; they are **predictable** from inputs. A player can deliberately build a precision production line.

### 8.3 Machine quality
- Machine condition and calibration affect speed, power, heat, and output grade.
- Calibration is a short minigame-free action (use a calibration kit); no RNG.
- High-grade machines are needed for endgame recipes; this is a vertical progression axis without gambling.

---

## 9. Byproducts, waste rock, and the basalt/regolith loop

| Byproduct / Waste | Source | Early-Game Handling (Era 0–1) | Mid/Late-Game Productive Use (Era 2+) |
|---|---|---|---|
| **Basalt & Regolith** | Hand drilling, demolition charges (`G`/`H`) | Fills suit cargo (`200 u` cap); inspect in Suit Manifest (`I`) and purge via **Jettison 1**, **Jettison stack**, or **Vent all rock** (Mining Rigs auto-filter rock at the drill head) | Sinter into **Regolith Concrete Plinths**, **Radiation Shielding Bricks**, **Thermal Mass Blocks**, or pack into **Ballast Canisters** to trim asteroid spin & center of mass |
| **Tailings** | Crushing/separation | Storage, backfill, sell (`5 cr/u`) | Ballast, shielding, concrete aggregate |
| **Slag** | Smelting | Storage, sell | Construction aggregate, thermal mass |
| **CO₂** | Smelting/refining | Vent, sequester, convert | Greenhouse, coolant, sale |
| **Wastewater** | Refining | Treat, vent (hazard), recycle | Coolant, processing |
| **Heat** | Everything | Radiators, heat pumps, storage | Habitat heating, geothermal |
| **Radiation** | Uranium/precursor | Shielding, distance, storage | Power, research |
| **Volatiles** | Ore processing | Capture, vent, flare | Fuel, chemicals |

Byproducts and waste rock create **tactile and logistical puzzles** across the entire campaign:
1. **In the first 10 minutes:** Demolition blasts scatter basalt and regolith chunks right alongside iron and ice. Because the magnetic suit collector vacuums up everything within `4.5 m` and the Assay Terminal refuses raw rock, your cargo bar hits `FULL` unless you open your Suit Manifest (`I`) and vent the rock—making the Mining Rig's built-in ore separator feel like a major technological step up.
2. **In the mid-game factory:** A smelter that fills with slag stops; a refinery that vents CO₂ in an enclosed room is dangerous; and waste basalt/tailings become a valuable bulk feedstock for radiation shielding and spin-control ballast. This is a core differentiator from Satisfactory's clean outputs.

---

## 10. Content plan for industry

### 10.1 Machine count
| Category | Families | Tiers | Count |
|---|---|---:|---:|
| Extraction | 4 | 1–4 | 8 |
| Comminution/separation | 5 | 1–3 | 10 |
| Smelting/refining | 6 | 1–4 | 16 |
| Fabrication | 4 | 1–4 | 12 |
| Power | 6 | 1–5 | 14 |
| Heat/fluids | 6 | 1–4 | 10 |
| Logistics/storage | 8 | 1–3 | 14 |
| Habitation/research/defense/command | 8 | 1–3 | 12 |
| **Total** | | | **~96** |

Target 60–90 shipping; cut variants before cutting families.

### 10.2 Recipe count
| Category | Recipes |
|---|---:|
| Smelting/refining | 60 |
| Fabrication/components | 70 |
| Chemistry/fluids | 40 |
| Construction/building | 30 |
| Power/fuel | 20 |
| Alternates | 25 |
| **Total** | **245** |

### 10.3 Tech tree
- 8 eras × 12–16 nodes = 96–128.
- Nodes unlock machines, recipes, tiers, licenses, and abilities.
- Research data from scanning, sampling, anomalies, and contracts.
- Key nodes require physical samples (e.g., vesperite) to prevent pure menu progression.

---

## 11. Acceptance criteria

- [ ] A complete iron → structural alloy chain can be built and run at 300 u/min.
- [ ] Belt rates, machine rates, power, and heat ratios are visible in-game and correct.
- [ ] A player can identify and fix a bottleneck using only in-game UI.
- [ ] Power/heat failures are telegraphed, recoverable, and explained.
- [ ] At least 5 backbone intermediates are used across 20+ recipes each.
- [ ] Byproducts have handling, storage, and at least one productive use.
- [ ] No recipe requires an external calculator to plan at a basic level.
- [ ] The factory simulation holds 10 Hz with 150 machines, 500 belt segments, and 10k items.
- [ ] Quality grades are deterministic and explained; no RNG item rolls.
- [ ] 200–280 recipes are data-driven, validated, and localizable.

*Next: `05-logistics.md`.*
