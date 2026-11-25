# 06 — Progression and Economy

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `01-core-loop.md`, `04-industry.md`, `05-logistics.md`
**Feeds into:** `07-experience.md`, `08-content-plan.md`, `09-technology.md`

---

## 1. Design intent

Progression in Industeroids is **industrial accumulation**, not a number go-up. The player advances by:

1. **Learning** a system (mining, building, logistics, heat).
2. **Unlocking** a capability (machine, recipe, license, sector).
3. **Accumulating** infrastructure (claims, holdings, blueprints, reputation).
4. **Choosing** what to leave behind (charter legacy).

There is no forced reset. The campaign can be completed without prestige; charters are an optional long-tail layer that converts depleted claims into permanent capability.

### 1.1 Currencies
| Currency | Source | Spend | Persistence |
|---|---|---|---|
| **Credits (cr)** | Sales, contracts, holdings | Machines, licenses, fuel, wages, blueprints | Per campaign; not reset |
| **Charter Marks (CM)** | Charters, story milestones, endless contracts | Permanent doctrines, start bonuses, cosmetics | Permanent |
| **Reputation (rep)** | Contracts, faction choices | Prices, licenses, contract access, story | Per faction, −100..+100 |
| **Research Data** | Scanning, sampling, anomalies, contracts | Tech tree | Per campaign |
| **Blueprints** | Research, contracts, player creation | Stamping, sharing | Permanent library |

No premium currency, no loot boxes, no time-gated energy.

---

## 2. Progression structure and the 5-axis ladder

### 2.0 The 5-axis progression ladder (micro-to-macro continuity)
A strong progression ladder does not merely inflate numbers (`+10% speed`); it advances the player simultaneously across **five interlocking axes**—**Extraction**, **Metallurgy**, **Logistics**, **Spatial/Power Control**, and **Economic Authority**—where the first 35 minutes on a starter shelf (Rungs 0–2, proven in the vertical slice) use the exact same ladder grammar as the 60-hour campaign (Rungs 3–6):

| Rung & Timeframe | 1. Extraction & Tools (Breaking Rock) | 2. Metallurgy & Processing (Transforming Matter) | 3. Logistics & Handling (Moving Matter) | 4. Power, Heat & Spatial Control (Mastering the Body) | 5. Economic & Charter Authority (Status in the Reach) |
|---|---|---|---|---|---|
| **Rung 0: Scratch**<br>*(0–8 min · Starter Shelf)* | **Hand Drill Mk I** (`3.5 m` reach, `1.0` power against `0.6–1.6` hardness) + 2 starter Demolition Charges | **Direct Iron Smelt:** pre-placed Furnace (`10 iron → 10 ingot`, `6 s`); raw ore/rock unsellable (`0 cr`) | **Suit Magnetic Pickup** (`4.5 m`, `200 u` cap) + **Suit Manifest (`I`)** manual `Jettison` / `Vent all rock` | **Starter Generator** (`120 kW`, `16 m` wireless proximity field) on flat surface shelf; radial local gravity | Debt-encumbered **Class-D Prospector** with `60 cr` advance; first partial SpinBox ingot sale (`5 cr/u`) |
| **Rung 1: Blaster & Fluxer**<br>*(8–18 min · Outcrop Scale)* | **Hand Drill Mk II** (`50 cr`, `5.0 m`, `2.0` power) + restocked **Demolition Charges** (`10 cr`, `G`/`H` `4 m` craters, ~263 t/blast) | **Cryo-Flux Steel:** feeding volatile **Ice (`>= 5`) + Iron (`>= 10`)** into Furnace auto-upgrades reaction to `8 steel` (`12 cr/u`) | **First Pull-Belt Mk I** (`10 cr`, `240 u/min`, `accepts(mat)` filter) + **Storage Buffer** (`20 cr`) | Surface-normal build mode (`B`), **auto-extruded foundation plinths** on stepped rock, `X` dismantle (`50%` refund) | Spot-market trader balancing ingot liquidity vs. steel/charge reinvestment |
| **Rung 2: First Automator**<br>*(18–35 min · Shelf Factory)* | **Hand Drill Mk III** (`50 cr`, `6.5 m`, `4.0` power) + **Autonomous Mining Rig** (`70 cr`, `6 m` depth scan, `2.2 m` pocket, **auto-filters waste rock**) | **Structural Fabrication:** **Fabricator** (`90 cr`, `4 steel → 2 steel beams` in `4 s`, `30 cr/u`, spinning rotor telemetry) | Chained multi-stage belt line (`Rig → Belt → Furnace → Belt → Fabricator`) with glowing yellow direction arrows | Outpost **Generators** (`80 cr`, `120 kW`, `16 m` field) extending power relays across curved asteroid hemispheres | Completes **Charter 1 Contract** (`6 steel beams → +400 cr`); transitions from manual laborer to outpost supervisor |
| **Rung 3: Subterranean Builder**<br>*(1–4 h · Era 1–2 · Cold Forge)* | **Precision Cutter** (`240 u/min` clean walls & intact vug crystals) + **Multi-Rig Vein Arrays** | **Comminution & Waste Inversion:** **Crusher** (`600 u/min` concentrate) + **Arc Furnace** (`300 u/min` alloy) + **Rock Sintering** (waste basalt → concrete plinths & ballast) | **Belt Mk II** (`720 u/min`), Splitters, Mergers, Overflow Gates, and **Fluid Pipes Mk I** (`120 m³/min`) | Carved interior rooms (`3×3×3 m+`), steel ceiling ribs, `4–8` rock anchors, **Fission Reactor** (`500 kW`) + **Surface Radiators** (`5 kW/m²`) | Unlocks **Class-C License** (`50k cr`, 3 claims, up to `50 m` rocks in Rustline); first **32³ Blueprint Mk I** |
| **Rung 4: Industrialist**<br>*(4–15 h · Era 3–4 · Grid & Volatiles)* | **Thermal Lance** (`720 u/min` hard mantle bore) + **Directional Shaped Charges** (`2 m` structural cleave) | **Volatile Chemistry & Electronics:** Refinery, Electrolyzer (`H₂/O₂` fuel cells, polymers), Silicon Wafers, Circuits, Sensors, Control Units | **Belt Mk III** (`1,800 u/min`), Pipe Mk II (`360 m³/min`), and **Physical Drone Swarms** (Light `20 u` / Heavy `100 u` hubs) | **Attitude Thrusters & Anchor Brakes** to control spin (`ω' = Iω/I'`); Heat Pumps (`600–800 K`); `48³` Blueprint Mk II | Files first depleted asteroid as an **AI-run Holding** (`5–10%` passive output); chooses Faction Patron; **Class-B License** |
| **Rung 5: Orbital Magnate**<br>*(15–40 h · Era 5–6 · Heavy & Orbital)* | **Industrial Bore Rig** (`1,800 u/min` deep core shafts) + **Muncher** (`4,800 u/min` bulk rock intake) | **Heavy Foundry & Superalloys:** Titanium/Nickel superalloys, zero-g void casting, modular ship hulls & reactor cores | **Belt Mk IV** (`3,600 u/min` + stackers), **Modular Ships** (Shuttle `2,000 u`, Hauler `20,000 u`, **Tug `50,000 u`**), and **5 MW Mass Drivers** | **Spin Habitats** (`0.1–0.8 g` artificial gravity), **Fusion Reactors** (`50 MW`), Beamed Power (`5 MW`), Orbital Depots, `64³` Blueprint Mk III | Commands multi-asteroid supply chains across Keplerian windows; **Class-A / Charter License**; `3` active Holdings |
| **Rung 6: Architect of the Reach**<br>*(40–80 h+ · Era 7 · Foundry Ring)* | **Nano Cutter** (`1,200 u/min` precursor vaults) + **Asteroid Muncher** (`12,000 u/min`, `2 MW` planetoid eater) | **Exotic Metamaterials:** He-3 fusion pellets, **Vesperite Lattice**, Precursor Interfaces, and **Foundry Ring Segments** | Belt-wide mass-driver lanes, 100,000 u Carriers, and multi-sector orbital depot networks feeding Nyx Core | Belt-scale megastructure engineering, precursor defense bypass, and planetary-remnant stabilization | Completes the **Foundry Ring** (**Ignite / Seal / Sell**); carries **Charter Marks, Doctrines & Blueprint Library** into Endless Belt |

### 2.0.1 Four design laws of the progression ladder
1. **Qualitative Rung Shifts (New Verb or Relief per Rung):** Every rung on the ladder must either **relieve a physical chore** from the previous rung (e.g., Rung 2 Mining Rig auto-filtering basalt so you stop manually venting rock in the Suit Manifest; Rung 4 Drones crossing chasms where belt routing is awkward) or **unlock a new spatial scale** (Outcrop → Carved Room → Whole Asteroid → Multi-Asteroid Orbit → Belt Megastructure).
2. **Smooth Intra-Claim Ladder vs. Stepwise Inter-Claim Ladder:**
   - *Within a single claim (Rungs 0 → 2):* Progression is continuous and credit-driven (`10 cr` charges/belts → `40–90 cr` machines → `50 cr` drill upgrades), funded immediately by partial SpinBox sales at the Assay Terminal (`T`) and refunded at `50%` via `X`-dismantle so experimentation is never punished.
   - *Across claims (Rungs 3 → 6):* Progression is milestone-driven via **Tech Eras**, **BAA Licenses (`D → A`)**, and **Charter Contracts**, requiring both Research Data and physical mineral samples (such as Vesperite or Precursor cores) recovered from deep vugs.
3. **Carry-Forward Momentum Without Trivializing New Rocks:**
   - When the player moves to a new asteroid claim, they **keep** their personal tool upgrades (Drill Mk, suit capacity, scanner modes), credit balance, unlocked technologies, saved blueprints (`32³–64³`), faction reputation, Charter Marks/Doctrines, and passive shipments from up to `3` previous **AI Holdings**.
   - They **build fresh** on the new asteroid's unique geometry, vein layout, spin rate, and local hazards—meaning every new claim starts with the tactile joy of prospecting and carving, but skips the Rung 0 poverty grind.
4. **No Dead-End Purchases:** Early investments never become useless trash. Starter furnaces and Mk I belts can either be dismantled with `X` for a `50%` credit/material recovery or left in place as part of a functional **Holding** whose peak throughput determines the holding's `5–10%` permanent passive yield.

### 2.1 Eras and charters (campaign macro table)
| Era | Charter | Tech focus | Player capability | Target playtime |
|---|---|---|---|---|
| 0 | **Claimfall** | Hand tools, seed rig, basic smelting | Survive, build first outpost | 0–1 h |
| 1 | **Cold Forge** | Belts, crusher, steel, anchors | Automate a basic chain | 1–4 h |
| 2 | **The Grid** | Fission, radiators, automation | Run a claim unattended | 4–8 h |
| 3 | **Volatiles** | Refinery, electrolysis, polymers, fuel | Chemistry, life support, fuel | 8–12 h |
| 4 | **Precision** | Electronics, sensors, drones | Automation/logistics multiplier | 12–18 h |
| 5 | **Heavy Industry** | Titanium, foundry, shipyard, mass driver | Ships, orbital export | 18–28 h |
| 6 | **Orbital** | Station modules, fusion, tug | Orbital industry, tow rocks | 28–40 h |
| 7 | **The Foundry Ring** | Exotic tech, ring segments | Megastructure, ending | 40–80 h |

Each era has:
- 12–16 core tech nodes + 4–8 optional.
- 1–2 new machine families.
- 1–2 new resource families.
- 1–2 new hazards/logistics modes.
- 3–5 story contracts.
- 1 legacy decision.

### 2.2 Tech tree
- **Size:** 96–128 nodes (target 110).
- **Costs:** T1 100 data; T2 500; T3 2,000; T4 10,000; T5 50,000; T6 200,000; T7 1M.
- **Prerequisites:** tree edges; some nodes require physical samples (e.g., vesperite, precursor core).
- **Branches:** Industry, Logistics, Power/Heat, Chemistry, Structure, Exploration, Command.
- **Respec:** free before first charter; thereafter cost credits; no permanent traps.

Example nodes:
| Node | Era | Cost | Unlocks |
|---|---|---:|---|
| Basic Metallurgy | 0 | 100 | Furnace, iron ingot, plates |
| Structural Anchors | 1 | 500 | Anchor types, steel ribs |
| Belt Logistics I | 1 | 500 | Belt Mk I, splitter |
| Fission Power | 2 | 2,000 | Fission reactor, radiation shielding |
| Thermal Management I | 2 | 1,500 | Radiators, heat pipes |
| Automation I | 2 | 2,000 | Machine panels, alarms, statistics |
| Volatile Chemistry | 3 | 4,000 | Refinery, electrolyzer, fuel cell |
| Drone Logistics | 4 | 10,000 | Drone hub, light drone |
| Precision Fabrication | 4 | 12,000 | Fabricator, sensors, control units |
| Mass Driver | 5 | 30,000 | Mass driver, orbital receiver |
| Shipyard | 5 | 40,000 | Shuttle, hauler, ship modules |
| Fusion Power | 6 | 150,000 | Fusion reactor, heat pumps |
| Towing | 6 | 200,000 | Tug, orbital yard |
| Vesperite Metallurgy | 7 | 500,000 | Exotic lattice, ring segments |
| Nyx Interface | 7 | 1,000,000 | Foundry Ring control |

### 2.3.1 Claim travel & unlock economics (Alpha Phase 2)
- The **Claim Board (`M`)** lists all known claims with composition, mass, status, and license cost.
- **Unlock fees:** Cinder Shelf free; Rustline Vein `150 cr`; Glass Cryo Pocket `250 cr`. Fees are one-time campaign unlocks, not per-trip costs.
- **Travel is instant** in Alpha Phase 2 (orbit/travel time remains the long-term model). Each claim keeps its own voxel edits, machines, terminal, and player return point.
- **New claim beacon:** first arrival places a furnace, starter generator, and Assay Terminal on a flat shelf, so a new claim is playable without hauling the whole starter base.
- **Progression intent:** unlock fees are priced against the charter (`400 cr`) and Cold Forge (`900 cr`) payouts, making the first new claim a deliberate post-industrial purchase rather than a menu freebie.

### 2.3 Licenses
| License | Claims | Max asteroid | Sector access | Cost | Rep |
|---|---|---:|---|---:|---:|
| **D** | 1 | 30 m | Cinder Shoal | 10k | 0 |
| **C** | 3 | 50 m | + Rustline | 50k | 10 |
| **B** | 6 | 80 m | + Glass Belt | 200k | 25 |
| **A** | 10 | 120 m | + Nyx Debris | 1M | 50 |
| **Charter** | 15 | 150 m | + Dark Ring/Core | 5M | 75 |

- Licenses are bought from the BAA or earned through charters/factions.
- Sector permits can be temporary (contract-based) or permanent.
- Illegal mining is possible (Rustworks), with fines/bounty risk; not a separate game.

---

## 3. Charters

A **charter** is a campaign chapter and a legal claim package. It is not a prestige reset. Each charter has:
- A claim (or choice of claims).
- 3–5 story contracts.
- A production/delivery goal.
- A signature hazard/anomaly.
- A legacy decision.

### 3.1 Charter table
| # | Charter | Goal | Reward | Legacy choice |
|---|---|---|---|---|
| 1 | Claimfall | Establish outpost; deliver 500 plates | 20k cr, license C, blueprint | Keep or sell first claim |
| 2 | Cold Forge | 300 u/min structural alloy; 5,000 u export | 100k cr, belt Mk II, 3 CM | Hold as foundry or sell |
| 3 | The Grid | 1 h unattended; 100 kW continuous | 250k cr, fission, 5 CM | Hold power hub or sell |
| 4 | Volatiles | 10,000 u fuel/chemicals | 500k cr, refinery, 8 CM | Hold refinery or tow |
| 5 | Precision | 1,000 control units; drone network | 1M cr, drone hub, 12 CM | Hold electronics fab |
| 6 | Heavy Industry | Build and launch a crewed ship | 3M cr, shipyard, 20 CM | Keep shipyard or sell |
| 7 | Orbital | Build orbital depot; tow a rock | 10M cr, fusion, 30 CM | Hold orbital yard |
| 8 | The Foundry Ring | Complete ring; choose ending | 50M cr, ending, 50 CM | Ignite/Seal/Sell |

### 3.2 Charter Marks
`CM = floor(exported_value / 100,000) + 2 × claims_completed + story_bonus`

- Story bonus 0–10 per charter.
- Repeatable in Endless Belt; diminishing after 10 repeats per sector.
- CM are permanent and spent on doctrines.

### 3.3 Doctrines (permanent upgrades)
| Doctrine | Cost | Effect |
|---|---:|---|
| **Salvage Rights** | 5 | +10% ore yield from hand mining |
| **Rig Efficiency** | 5 | −10% seed rig power draw |
| **Blueprint Library I** | 8 | +1 blueprint slot; +16 m blueprint size |
| **Market Access** | 10 | +5% sell prices; unlock remote market |
| **Crew Training** | 10 | +1 crew slot; +10% crew efficiency |
| **Drone Autonomy** | 12 | Drones +20% range; auto-repair |
| **Structural Insight** | 12 | Stress warnings 10 s earlier; +10% anchor strength |
| **Thermal Recovery** | 12 | +15% radiator efficiency |
| **Charter Network** | 20 | Holdings produce +25%; one free holding |
| **Nyx Affinity** | 30 | Exotic recipes −20% cost; unique dialogue |

Doctrines are **horizontal/sidegrade** upgrades, not raw power creep. They change how you play, not just numbers.

### 3.4 Legacy holdings
- At charter completion, the player chooses **hold**, **sell**, **keep**, **tow**, or **hollow** (see `01-core-loop.md`).
- A holding:
  - Produces 5–10% of the claim's peak output (capped by storage/contracts).
  - Requires upkeep (credits, spare parts, defense).
  - Can be visited, expanded, or used as a waypoint.
  - Appears on the belt map with the player's company name.
- Holdings are **not** a passive idle game; they are a legacy and a logistics node. If neglected, they degrade or are raided.
- Max holdings: 3 at launch (expandable via doctrines/upgrades); more would trivialize the economy.

### 3.5 Prestige cadence
- The campaign offers 8 charters; each is a natural prestige-like milestone.
- Optional **Endless Charters** after the campaign: procedural claims with modifiers, earning CM.
- Prestige is never forced; the player can continue a claim indefinitely.
- The "optimal" prestige time is when the next goal requires more infrastructure than a new charter would provide; the UI shows a **Charter Advisor** estimate, not a demand.

### 3.6 Charter completion & filing ceremony ("The Payoff Juice")
Completing a charter contract or filing a claim legacy choice must feel like **christening a ship**, not clicking an "OK" button:
- **Tranche turn-in feedback:** At the Assay Terminal (`T`), delivering steel beams (partial or full `6/6` tranches) advances the live HUD objective (`Charter: deliver 2/6 steel beams` → `Charter: COMPLETE · +400 cr paid` in emerald green), fires an acoustic confirmation chime, and preserves any surplus beams in suit cargo for spot sale.
- **Diegetic stamp & radio callout:** When the final contract unit lands, the terminal screen flashes the BAA seal, credits roll into the account (`+400 cr` on the vertical-slice starter contract; `20k–50M cr` across the 8 campaign charters), and Mags comes over the radio to remark on how much mass you carved out of the rock.
- **Cold Forge follow-up:** Once the charter completes, the terminal offers the **Cold Forge contract** (`4 machine frames + 6 steel beams → 900 cr`). It deliberately requires building the Crusher → Arc Furnace → Assembler tier, turning the charter payout into a reason to industrialize rather than simply sell beams.
- **No forced ejection:** Completing the charter immediately unlocks open-ended expansion on the current rock as well as the next charter license—players can stay to hollow out every last vein or file their legacy choice whenever they choose.

---

## 4. Contracts

### 4.1 Contract types
| Type | Example | Reward | Risk |
|---|---|---|---|
| **Delivery** | Deliver 5,000 u steel beams to Rustline station in 3 days | Credits, rep | Deadline, piracy |
| **Survey** | Scan 3 asteroids in Glass Belt; return data | Data, rep | Hazard, travel |
| **Rescue** | Recover a stranded prospector from a collapsing rock | Credits, rep, blueprint | Structural, time |
| **Infrastructure** | Build a relay/beacon at a specified orbit | Credits, license | Logistics, defense |
| **Bounty** | Destroy/disable a pirate leader | Credits, rep, salvage | Combat |
| **Research** | Retrieve a sample from a vug | Data, exotic tech | Hazard, precision |
| **Story** | Faction narrative mission | Unique rewards, branching | Scripted hazards |
| **Supply** | Keep a station stocked for N days | Passive credits, rep | Logistics reliability |

### 4.2 Contract structure
- **Issuer:** faction, corporation, independent.
- **Objective:** deliver, scan, build, rescue, bounty, research.
- **Constraints:** deadline, quantity, quality, route, hazard.
- **Reward:** credits, rep, data, blueprint, license, unique item.
- **Penalty:** rep loss, credits, contract access; no instant fail.
- **Visibility:** some contracts are public; others require rep/level.

### 4.3 Contract generation
- 12 authored story contracts.
- 40 procedural templates with authored frames, characters, and twists.
- Procedural parameters: location, quantity, deadline, hazard, faction, reward.
- **No generic fetch-quest text:** every contract has a speaker, a reason, and a consequence.
- Contracts refresh daily/weekly; player can hold 5 active (expandable).

### 4.4 Examples
| Contract | Issuer | Objective | Reward | Twist |
|---|---|---|---|---|
| "First Light" | Freehold | Deliver 500 steel plates to a rookie outpost | 25k cr, 5 rep | Outpost is built on an unstable rock; help reinforce |
| "The Silent Claim" | Lyceum | Scan a derelict in Nyx Debris | 80k cr, anomaly data | Derelict is a precursor trap; choice to salvage or seal |
| "Belt Run" | Meridian | Haul 20,000 u ore in 24 h | 150k cr, 10 rep | Pirate interdiction; convoy or stealth |
| "Cold Comfort" | Freehold | Rescue a miner from a flooding ice cavern | 60k cr, blueprint | The miner is hiding something |
| "The Anvil" | Lyceum | Retrieve a precursor core from Nyx Core | 2M cr, exotic tech | Faction choice; multiple endings |

---

## 5. Market and economy

### 5.0 Starter claim & Assay Terminal micro-economy (proven in vertical slice)
On a Class-D starter shelf (`Claimfall` vertical slice), the economy is tightly tuned so every credit, charge, and machine purchase is felt within a 20–40 minute arc:

| Item / Action | Price / Cost | Role in Starter Loop |
|---|---:|---|
| **Starting Charter Advance** | `60 cr` (+10 iron pre-loaded in starter furnace, 2 demolition charges) | Enables immediate first purchase (a charge, belts, or saving 40 cr after first ingot sale for a rig/drill upgrade) |
| **Raw Ore & Rock** (`iron ore`, `ice`, `basalt`, `regolith`) | **Not sellable (`0 cr`)** | Forces on-site smelting and fabrication; inert rock must be vented via Suit Manifest (`I`) or sintered |
| **Iron Ingot** (`mat 5`) | `5 cr / u` (`50 cr` per 10-ore furnace batch) | Fast liquidity for charges (`10 cr`), belts (`10 cr`), or Drill Mk II (`50 cr`) |
| **Steel** (`mat 6`) | `12 cr / u` (`96 cr` per `10 iron + 5 ice` batch) | High-margin mid-step; feedstock for Fabricator |
| **Steel Beam** (`mat 7`) | `30 cr / u` (`60 cr` per 4-steel Fabricator cycle) | Highest spot price + required for Charter Contract |
| **Charter Contract** (`6 steel beams`) | **`+400 cr` reward** | Primary slice win condition (`66.7 cr/beam` effective payout) |
| **Cold Forge Contract** (`4 machine frames + 6 steel beams`) | **`+900 cr` reward** | Alpha Phase 1 follow-up: requires Crusher → Arc Furnace → Assembler tier |
| **Iron Concentrate** (`mat 8`) | `3 cr / u` | Crusher output; smelts to 14 ingot per 10, or 10 steel with ice |
| **Machine Frame** (`mat 9`) | `80 cr / u` | Assembler output (`4 steel + 2 ingot`); Cold Forge cargo |
| **Regolith Brick** (`mat 10`) | `2 cr / u` | Sinter Press output (`4 basalt + 4 regolith`); waste-rock sink |
| **Copper Ingot** (`mat 13`) | `8 cr / u` | Furnace output from copper ore; wire feedstock |
| **Silicon Wafer** (`mat 14`) | `10 cr / u` | Furnace output from silicon ore; circuit feedstock |
| **Copper Wire** (`mat 15`) | `6 cr / u` | Wire Mill output |
| **Circuit** (`mat 16`) | `25 cr / u` | Circuit Assembler output |
| **Control Unit** (`mat 17`) | `120 cr / u` | Control Assembler output |
| **Electronics Contract** | **`+1200 cr`** | 2 control units + 6 circuits after Cold Forge |
| **Demolition Charge** (`G` place / `H` detonate) | `10 cr` | 4 m blast sphere (~263 t removed); pays for itself 5–15× over if placed on an iron/ice vein |
| **Drill Upgrade** (Mk I → Mk II → Mk III) | `50 cr` per tier | Doubles drill power (`1.0 → 2.0 → 4.0`) and extends reach (`3.5 → 5.0 → 6.5 m`) |
| **Buildable Machines** (`1–6` in Build Mode) | Belt `10 cr` · Storage `20 cr` · Furnace `40 cr` · Mining Rig `70 cr` · Generator `80 cr` · Fabricator `90 cr` | Directly purchased from credits on placement; `X` dismantle refunds **50%** (`+5` to `+45 cr`) |

**Itemised terminal trading (no all-or-nothing dumps):**
- The Assay Terminal (`T`) presents each processed commodity (`Iron Ingot`, `Steel`, `Steel Beam`) on its own row with current suit stock (`12 u`), unit price (`5 cr/u`), a **quantity SpinBox (`1..stock`)**, **Sell** (sells exact SpinBox quantity), and **All** (sells all units of that single commodity without touching other cargo).
- This lets a player sell `4 ingots` for `20 cr` to afford a Mining Rig while keeping their Steel and Steel Beams reserved for fabrication and the Charter Contract.

### 5.1 Sector commodities (Charter 2+ macro economy)
| Commodity | Base price (cr/u) | Volatility | Notes |
|---|---:|---:|---|
| Iron | 20 | Low | Bulk |
| Nickel | 40 | Low | Alloys |
| Copper | 60 | Medium | Wire |
| Aluminum | 50 | Medium | Light structures |
| Titanium | 120 | Medium | Superalloy |
| Silicon | 30 | Low | Electronics/glass |
| Carbon | 15 | Low | Steel/polymers |
| Water | 10 | Low | Life support/fuel |
| Ammonia | 25 | Medium | Chemicals |
| Methane | 30 | Medium | Fuel |
| Rare earths | 300 | High | Electronics |
| Uranium | 500 | High | Fission |
| Gold/platinum | 800 | High | Electronics/catalysts |
| Helium-3 | 2,000 | Very high | Fusion |
| Vesperite | 5,000 | Extreme | Endgame |

Refined goods multiply value: ingots 2–4×, alloys 5–10×, components 20–50×, machines 100–500×. This drives local industry.

### 5.2 Price model
- Each market has a local price index for each commodity (0.5–2.0× base).
- Player sales move the index: `−0.5% per 1,000 u sold` (diminishing); recovers 1%/day.
- Remote markets pay more but cost transport; contracts lock prices.
- Events: strikes, blockades, discoveries, faction wars; temporary modifiers.
- **No arbitrage exploit:** buy/sell spread 10–20%; transport/fuel costs; cargo limits.

### 5.3 Operating costs
| Cost | Amount | Notes |
|---|---:|---|
| Claim lease | 2,000 cr/day | Per claim; waived for holdings? No, holdings pay upkeep |
| Fuel | 80 cr/u | H₂/O₂; varies |
| Crew wages | 500 cr/day | Per crew; morale/benefits |
| Maintenance | 1% asset value/day | Machines, structures |
| Insurance | 2% cargo value | Optional; covers piracy/accidents |
| License fees | 0–5M | One-time |
| Fines | 10k–1M | Illegal mining/blockade |

### 5.4 Debt and liens
- Starting lien: 50,000 cr at 1%/week.
- Payments can be deferred; interest accrues.
- If unpaid for 4 weeks, Meridian offers a **work contract** (a story mission) or refinance; no foreclosure death spiral.
- The lien is a narrative pressure, not a fail state.

### 5.5 Economy tuning targets
| Milestone | Net worth | Income/day | Notes |
|---|---:|---:|---|
| First claim | 200k–600k | 30k–100k | Manual/automated |
| First charter | 1M–3M | 100k–300k | Holding + contracts |
| Mid-game | 5M–20M | 500k–2M | Multiple claims |
| Orbital | 50M–200M | 5M–20M | Ships, mass drivers |
| Endgame | 500M+ | 50M+ | Megastructure |

Difficulty multipliers: Lenient ×0.75 costs / ×1.25 rewards; Tight ×1.25 costs / ×0.8 rewards.

---

## 6. Factions and reputation

### 6.1 Reputation scale
- −100 (hostile) to +100 (allied); neutral 0.
- Rep changes from contracts, choices, piracy, trade.
- Rep effects:
  - Prices: ±10% at ±50.
  - Contract access: higher-tier contracts at +25.
  - Licenses: some require rep.
  - Story branches and endings.
  - Defense/escort availability.

### 6.2 Faction identities
| Faction | Likes | Dislikes | Perk |
|---|---|---|---|
| **Meridian** | Efficiency, large deliveries, exclusivity | Aid to Freehold, illegal mining | Bulk contracts, equipment discounts |
| **Freehold** | Mutual aid, rescue, fair trade | Meridian monopolies, piracy | Shared blueprints, safe harbors |
| **Lyceum** | Research, preservation, anomalies | Reckless destruction, selling relics | Exotic tech, anomaly data |
| **Rustworks** | Risk, salvage, contraband | BAA inspections, Lyceum seizures | Cheap gear, black market |

Reputation is not a morality meter; all factions have valid perspectives and useful rewards. The player can stay neutral, but some endgame choices require alignment.

---

## 7. Offline progression

### 7.1 Rules
- Offline simulation runs at 1× for up to **8 hours**.
- Capped by input buffers, storage, power, heat, and contract deadlines.
- No combat, structural collapse, or random disasters offline.
- Market drift and wear continue.
- Return summary: produced, consumed, earned, warnings, expired contracts.
- Optional 10× catch-up for 10 min after return.

### 7.2 Anti-abuse
- Server time / monotonic clock in co-op.
- Single-player local clock; no competitive leaderboards for offline.
- Holdings produce only while the player has logged in within 7 days; otherwise degrade to 50%.
- No offline combat losses; holdings can be raided only while online (or flagged as "undefended" with a recoverable event).

### 7.3 Design intent
Offline progress is a **convenience**, not a monetization lever. It respects the player's time without turning the game into an idle clicker. The factory should be better when the player returns, but not trivially so.

---

## 8. Progression pacing and gates

### 8.1 Gates
- **Tech:** research data + physical samples.
- **License:** credits + rep + charter.
- **Sector:** charter + license + story.
- **Claim class:** license + credits.
- **Endgame:** Foundry Ring segments + faction choice.

### 8.2 Anti-grind rules
- No resource requires more than 3 consecutive production steps without a new decision.
- No tier requires more than 2× the previous tier's infrastructure.
- No contract requires waiting more than 20 min real-time without a time-acceleration option.
- No tech requires more than 3 activities of the same type.
- The player can always progress via contracts, trade, or exploration if a production chain stalls.

### 8.3 Catch-up mechanics
- If the player is short on a resource, contracts/faction markets offer it at a premium.
- If a claim is depleted, the charter advisor suggests a new claim.
- If a machine chain is broken, the UI suggests the missing input/machine.
- No "you must restart" walls.

---

## 9. Worked example: first charter economics

**Claim:** C-class, 12,000 u iron-rich ore, 3 km from a Freehold station.
**Plan:** mine, crush, smelt, sell ingots; keep 2,000 u for building.

| Item | Quantity | Price | Revenue/Cost |
|---|---:|---:|---:|
| Iron ingot sold | 8,000 u | 80 cr/u | 640,000 |
| Tailings sold | 2,000 u | 5 cr/u | 10,000 |
| Claim lease (3 days) | — | 2,000/day | −6,000 |
| Fuel (shuttle) | 400 u | 80 cr/u | −32,000 |
| Maintenance | — | 1% | −20,000 |
| **Net** | | | **592,000** |

With a smelter on-site and a hauler, the player can refine more and sell at 80 cr/u instead of 20 cr/u raw, but needs 300 kW power and 5 furnaces (~150k cr). The payback is ~1 claim. This is the intended decision.

---

## 10. Acceptance criteria

- [ ] 8 charters are completable in 40–80 hours with a coherent tech/license gate.
- [ ] 96–128 tech nodes are data-driven, with at least 20 optional side branches.
- [ ] Licenses gate claims/sectors and are purchasable/earnable.
- [ ] 12 authored + 40 procedural contracts work, with consequences and no generic text.
- [ ] Market prices respond to player sales, recover over time, and vary by location.
- [ ] Operating costs create meaningful decisions without a death spiral.
- [ ] Reputation affects prices, contracts, licenses, and story.
- [ ] Charter Marks/doctrines are optional, permanent, and not power-creep.
- [ ] Holdings persist, produce bounded output, and can be visited.
- [ ] Offline simulation is capped, explainable, and non-destructive.
- [ ] A player can complete the campaign without prestige; prestige is attractive but optional.

*Next: `07-experience.md`.*
