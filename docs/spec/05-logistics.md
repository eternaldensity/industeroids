# 05 — Logistics

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `04-industry.md`
**Feeds into:** `06-progression-and-economy.md`, `09-technology.md`

---

## 1. Design intent

Logistics is how the factory escapes the room. It has three scales, each with a distinct fantasy and cost curve:

1. **Local (belts, pipes, lifts):** visible, deterministic, high-throughput, layout-constrained. You can walk along it.
2. **Tactical (drones):** flexible, low-to-medium throughput, physical, loss-prone. You can watch the swarm.
3. **Strategic (ships, mass drivers, stations):** inter-asteroid, high-capacity, schedule-constrained. You can see it in the sky.

The player should always be able to answer: **what is moving, where, why, and what is it costing me?**

---

## 2. Local logistics: belts and pipes

### 2.1 Belts
| Tier | Rate | Speed | Item density | Power | Mass/m | Unlock |
|---|---:|---:|---:|---:|---:|---|
| Mk I | 240 u/min | 2.0 m/s | 2 u/m | 0.5 kW/100 m | 0.05 t/m | Charter 1 |
| Mk II | 720 u/min | 4.0 m/s | 3 u/m | 0.8 kW/100 m | 0.08 t/m | Charter 2 |
| Mk III | 1,800 u/min | 6.0 m/s | 5 u/m | 1.2 kW/100 m | 0.12 t/m | Charter 4 |
| Mk IV | 3,600 u/min | 8.0 m/s | 7.5 u/m | 1.8 kW/100 m | 0.18 t/m | Charter 6 |

- **Form & directional readability:** Open or enclosed magnetic track (`0.6 × 0.2 × 4.0 m` module in the vertical slice) topped with a **glowing yellow directional cone arrow** (`Arrow` at `+Z` delivery head, visible both on the green/amber build hologram and the placed belt) so flow orientation (`start_pos = (0, 0, -2) → end_pos = (0, 0, +2)`) is unmistakable before and after placement.
- **Pull-based, material-preserving transfer (`belt.gd` — proven in vertical slice):**
  - Every `spawn_interval = 0.25 s` (`240 u/min`), the belt scans candidate machines in the `machine` group within `3.5 m` of its tail (`belt_start_world`), sorted by distance, and calls `pull_one()`.
  - If a source machine yields a material ID (`mat >= 0`), the belt spawns a `0.3 m` 3D item cube tinted with the material's canonical color (`Materials.color_of(mat)` — rust-red iron, cyan ice, silver ingot, blue-grey steel, slate beam) and advances it along the track at `2.0 m/s`.
  - When an item reaches `end_pos` (`length = 4.0 m`), `_deposit_into_machine(mat)` searches machines within `3.0 m` of `belt_end_world` that implement `add_input(mat, 1)` **and return `true` from `accepts(mat)`** (preventing iron ore from jamming a steel-only Fabricator!). If no machine accepts it, the belt chains the item into the nearest downstream belt (`receive_item(mat)` within `2.0 m`).
- **Segments:** 1–64 m (4 m standard segments in starter slice; spline/zoop in Alpha); corners with 2 m minimum radius; vertical lifts; no per-item rigidbody physics.
- **Capacity:** `length × density`; a full belt backs up and stops machines, creating visible bottlenecks.
- **Devices:** splitter (round-robin/priority/filter), merger, overflow gate, counter, monitor, stacker (late game doubles/triples density).
- **Damage:** debris/pirates can breach a tube; items spill; repair with plates. No random belt failures.
- **Throughput overlay:** actual vs. rated u/min, backlog, source/destination.

### 2.2 Pipes and fluids
| Tier | Rate | Pressure | Power | Notes |
|---|---:|---:|---:|---|
| Pipe Mk I | 120 m³/min | 1 MPa | — | Basic |
| Pipe Mk II | 360 m³/min | 2 MPa | — | High flow |
| Pump Mk I/II | 120/360 m³/min | +1/2 MPa | 5/10 kW | Head lift |
| Valve | — | — | — | Flow control |
| Tank | 5,000 m³ | — | — | Buffer |
| Vent | — | — | — | Emergency dump |

- **Fluids:** water, oxygen, hydrogen, methane, ammonia, coolant. Six at launch; no oil-refinery spreadsheet.
- **Behavior:** simplified pressure/flow graph; pumps add head; tanks buffer; valves isolate; leaks vent to vacuum; enclosed spaces can fill with gas.
- **Hazards:** freezing (water/ammonia), boil-off (liquid gases), explosive mixtures (H₂/O₂, methane), coolant loss.
- **Visuals:** colored pipes, flow arrows, frost/condensation, leak plumes, gauges.
- **No pipe-slosh simulation:** the graph is deterministic and legible; players should not need a fluid dynamics degree.

### 2.3 Lifts, stairs, and access
- Vertical belt lifts (up to 30 m), pipe risers, ladders, stairs, catwalks, airlocks.
- Player access is part of the factory: maintenance panels, walkways, handrails, lighting.
- **Safety:** moving belts can carry the player; no instant death; emergency stop.

---

## 3. Tactical logistics: drones

### 3.1 Drone classes
| Class | Capacity | Speed | Range | Power | Cost | Use |
|---|---:|---:|---:|---:|---|---|
| **Light drone** | 20 u | 30 m/s | 500 m | Battery 10 min | Cheap | Components, spares |
| **Heavy drone** | 100 u | 20 m/s | 1 km | Battery 20 min | Moderate | Ore, modules |
| **Constructor drone** | 50 u | 25 m/s | 500 m | Battery 15 min | Moderate | Build/repair |
| **Survey drone** | — | 40 m/s | 2 km | Battery 30 min | Moderate | Scan, map |
| **Defense drone** | — | 50 m/s | 300 m | Battery 5 min | Expensive | Intercept |

- Drones are **physical agents**: they undock, fly, dock, recharge. They can collide, be shot, or be lost to debris.
- **Routes:** supply/demand, priority, min/max, reserve; automatic matching. Player can pin/forbid.
- **Charging:** hub pads; queue; power draw; priority.
- **Loss:** insurance payout; replacement cost; logs.
- **Visual:** swarm lights, docking animation, cargo pods; readable from a distance.

### 3.2 Drone hubs
| Tier | Drones | Power | Footprint | Mass | Notes |
|---|---:|---:|---|---:|---|
| Mk I | 10 | 10 kW | 3×3×3 m | 5 t | Local |
| Mk II | 20 | 25 kW | 4×4×4 m | 8 t | Local/remote |
| Mk III | 40 | 60 kW | 6×6×5 m | 15 t | Heavy |
| Orbital | 20 | 40 kW | 6×6×4 m | 12 t | Ship transfer |

- Hubs have 2–4 cargo ports, a charging rack, and a route console.
- Hubs can be anchored to rock, structure, or station.
- **No teleportation:** drones always traverse space; route time is real.

### 3.3 Drone routing
- Every 2 s:
  1. Build supply/demand lists by item, priority, and station.
  2. Match nearest/priority; reserve cargo.
  3. Assign drone; compute path (straight/avoid obstacles).
  4. Update ETA; on arrival, transfer; return/recharge.
- Deterministic tie-break by drone ID.
- **Obstacles:** asteroid geometry, structures, no-fly zones; pathfinding on a sparse 3D grid.
- **Player controls:** priority, min/max, reserve, forbid item, pin route, set home hub.
- **Failure:** lost drone triggers a log and insurance; no silent loss.

---

## 4. Strategic logistics: ships and stations

### 4.1 Ship classes
| Class | Cargo | Delta-v | Crew | Fuel | Role |
|---|---:|---:|---:|---|---|
| **Shuttle** | 2,000 u | 2 km/s | 1–2 | H₂/O₂ | Crew/cargo |
| **Hauler** | 20,000 u | 1.5 km/s | 2 | H₂/O₂ | Bulk ore |
| **Tug** | 50,000 u (tow) | 0.5 km/s | 2 | Methane | Move asteroids |
| **Prospector** | 5,000 u | 3 km/s | 2 | H₂/O₂ | Survey/explore |
| **Crew ship** | 500 u | 2.5 km/s | 6 | H₂/O₂ | Story/contracts |
| **Carrier** | 100,000 u | 1 km/s | 8 | Fusion | Endgame |

- Ships are **modular**: engine, fuel tank, cargo, radiator, hab, defense, sensors. Blueprint and customize.
- **Fuel:** delta-v budget; mass affects consumption; refuel at depots.
- **Docking:** approach within 50 m, match velocity, latch; autopilot assist.
- **Cargo transfer:** 5 min for a full hauler; can be automated.
- **Risk:** pirates, debris, missed windows; insurance; escape pod.
- **Visual:** ships are visible from the surface; arrivals/departures are events.

### 4.2 Orbital transfers
- Simplified Keplerian/Hohmann transfer: departure burn, coast, arrival burn.
- **Transfer planner:** shows departure window, delta-v, duration, fuel cost; auto-pilot or manual.
- **Windows:** every 2–40 game-min depending on orbits; time acceleration.
- **Missed window:** wait for the next; no fail, but contracts may expire.
- **Asteroid drift:** orbits change slowly; stationkeeping thrusters; route recalculated.
- **Claim window:** travel time affects how long the player can stay; not a hard timer.

### 4.3 Logistics stations
| Tier | Slots | Capacity/slot | Drones | Ships | Power | Mass |
|---|---:|---:|---:|---:|---:|---:|
| **Local station** | 4 | 5,000 u | 10 | — | 60 kW | 20 t |
| **Remote station** | 6 | 10,000 u | 20 | 4 | 120 kW | 40 t |
| **Orbital depot** | 12 | 50,000 u | 40 | 12 | 500 kW | 200 t |
| **Mass driver terminal** | 4 | 20,000 u | — | — | 5 MW | 500 t |

- **Modes per slot:** Supply, Demand, Storage, Reserve.
- **Local vs. remote:** local uses drones; remote uses ships; can be combined.
- **Route table:** item, mode, priority, min/max, reserve, destination.
- **Power:** idle + charging; batteries smooth.
- **Physical:** anchored; mass/heat; docking ports; cargo pods.
- **UI:** station panel shows slots, routes, drones, ships, throughput, backlog, alarms.

### 4.4 Mass drivers
| Property | Value |
|---|---|
| Package | 1,000 u (50 t) |
| Cycle | 5 min |
| Power | 5 MW peak |
| Range | Orbital; fixed trajectory |
| Accuracy | 99% nominal; 95% in debris |
| Receiver | Catch net/depot; requires alignment |
| Loss | Package destroyed; insurance partial |
| Use | Bulk ore to orbit; cheap per tonne |

Mass drivers are the **high-volume, low-flexibility** option. They make orbital industry possible without a fleet of haulers, but require a receiver and a clear trajectory. They are visually spectacular: a rail launch, a glowing package, a catch.

---

## 5. Logistics network model

### 5.1 Network graph
- Nodes: stations, hubs, machines with ports, storage, shipyards.
- Edges: belts, pipes, drone routes, ship routes, mass-driver lanes.
- Each edge has capacity, latency, cost, risk, and current load.
- The network is **physical**: an edge can be cut by damage, drift, or blockade.

### 5.2 Supply/demand matching
- Every station publishes supply/demand per item with priority and min/max.
- Matcher runs every 2 s; assigns the cheapest/fastest feasible transport.
- Reservations prevent double-booking; timeouts release cargo.
- Player can override: pin, forbid, prioritize, set manual routes.
- **Determinism:** same state + same tick → same plan (important for co-op/replays).

### 5.3 Throughput planning
- The UI shows a **flow graph** per item: sources, sinks, routes, backlog.
- Bottleneck detection: route at >90% capacity, station slot full, drone queue, ship wait.
- Suggested fixes: add belt, add drone, upgrade ship, split route, refine locally.
- No external calculator needed for basic planning.

### 5.4 Risk and loss
- Pirates can intercept ships/drones; debris can damage belts/pipes; storms can ground drones.
- Insurance, escorts, turrets, route avoidance, stealth.
- Loss is logged and recoverable; no silent cargo deletion.
- **War risk:** during faction conflicts, routes may be blockaded; contracts may pay hazard bonuses.

---

## 6. Claim logistics: the make-or-buy decision

The central logistical decision evolves across the campaign:

1. **Starter Claims (Charter 1 / Vertical Slice — The Processed-Only Gate):**
   On a Class-D starter claim without an orbital hauler dock, the local **Belt Assay Terminal refuses raw ore and waste rock outright**. You cannot strip-mine raw hematite for quick cash: you *must* smelt ore into **Iron Ingots (`5 cr/u`)**, flux it with ice into **Steel (`12 cr/u`)**, or fabricate **Steel Beams (`30 cr/u`, plus `400 cr` for the 6-beam Charter Contract)**. Notice the value amplification:
   - `10 iron ore` → `10 ingots` = **50 cr** (`5.0 cr` per iron ore).
   - `10 iron ore + 5 ice` → `8 steel` = **96 cr** (`6.4 cr` per raw unit).
   - `8 steel` (from `10 iron + 5 ice`) → `4 steel beams` = **120 cr** spot value, or **266 cr** effective value toward the 6-beam Charter Contract (`17.7 cr` per raw unit — more than **3.5×** basic ingot value!).

2. **Mid/Late-Game Claims (Charter 2+ — Bulk Ship Export vs. On-Site Refining):**
   Once orbital haulers and mass drivers unlock, the player faces the macro make-or-buy puzzle:

> **Do I export raw concentrate in bulk, or build a full refinery on this rock?**

| Option | Mass | Value | Infrastructure | Risk |
|---|---|---|---|---|
| Raw ore | High (1 u = 50 kg) | Low (20–200 cr/u) | Mining + storage + ship | Piracy, low margin |
| Concentrate | Medium | Medium | Crusher/separator | Tailings |
| Refined metal | Lower | High (200–2,000 cr/u) | Smelter + power/heat | Power/heat, mass |
| Components | Lowest | Highest (1,000–10,000 cr/u) | Full factory | Complexity, contracts |
| Local industry | — | — | Massive | Mass/heat/structure, but permanent |

The player chooses based on:
- Ore value vs. transport cost (mass × distance × fuel).
- Local power/heat capacity.
- Contract requirements (some buyers want refined goods).
- Time (refining takes time; ships wait).
- Mass change (removing ore changes the asteroid; refining on-site leaves tailings/ballast).

This is the **economic heart** of the game: every claim is a miniature make-or-buy puzzle.

---

## 7. Co-op logistics

- Shared network; all players see routes and can request.
- **Permissions:** owner/operator can edit routes, delete stations, lock storage; guests can request/deliver.
- **Roles:** Operator (routes/power), Quartermaster (contracts/storage), Rigger (build/repair), Prospector (scan/mine).
- **Ping system:** mark a bottleneck, request an item, call a ship.
- **Voice/text:** built-in text chat; optional voice via platform.
- **Authority:** host/server owns route state; clients predict visuals; conflicts resolved by server tick.
- **Drop-in/out:** cargo/routes persist; player leaves a "crew log."

---

## 8. UI and feedback

### 8.1 Map
- 3D orrery: asteroids, orbits, stations, ships, routes, claim boundaries, hazards.
- Filters: resources, contracts, faction, route load, threats.
- Click a station/ship for details; plan a transfer; set a waypoint.

### 8.2 Station panel
- Slots, modes, capacity, routes, drones/ships, power, heat, alarms.
- Throughput graph (last 1 h/24 h); backlog; ETA.
- "Why is this not moving?" diagnostics.

### 8.3 Belt/pipe overlay
- Flow arrows, actual vs. rated, backlog color, source/destination.
- Hover for item, rate, and downstream demand.
- Cut/repair mode.

### 8.4 Alerts
- No power, overheat, full storage, route blocked, ship lost, contract deadline, pirate inbound.
- Priority levels; audio/visual; co-op ping.

---

## 9. Performance budgets

| Metric | Budget |
|---|---|
| Belt segments | 500 per detailed asteroid |
| Items on belts | 10,000 visible/simulated |
| Pipes | 200 segments |
| Drone hubs | 20 per asteroid |
| Active drones | 100 per asteroid |
| Stations | 50 per sector |
| Active ship routes | 20 |
| Route solve | ≤2 ms per tick |
| Pathfinding | ≤1 ms per drone |
| Network UI update | 4 Hz |

If exceeded: aggregate far belts, reduce drone visual count, simplify routes, or cap active ships. Never let logistics tank the frame rate.

---

## 10. Worked example: first export

**Situation:** A C-class claim with 12,000 u of iron-rich ore; a local station 8 km away; a hauler with 20,000 u capacity.

1. **Mine:** mining rig 600 u/min → belt Mk II → crusher 600 → 480 concentrate/min.
2. **Store:** two silos (5,000 u each) buffer 10,000 u.
3. **Ship:** hauler docks at the claim's remote station; loads 10,000 u in 5 min; transfers to the local market.
4. **Economics:** concentrate sells for 60 cr/u; 10,000 u = 600k cr; fuel/lease/crew = 150k; net 450k.
5. **Alternative:** build a smelter on-site (5 furnaces) → 500 ingot/min → sell at 80 cr/u; net higher per tonne, but requires 300 kW power, 200 kW heat, 20 t modules, and 3 h of building.
6. **Decision:** the player chooses based on time, power, and contract deadlines. This is the game.

---

## 11. Acceptance criteria

- [ ] Belts/pipes move items/fluids at the stated rates and show visible bottlenecks.
- [ ] Drones physically fly, dock, recharge, and can be lost; routes are deterministic.
- [ ] Ships transfer between asteroids with correct fuel/time/window calculations.
- [ ] Mass drivers launch packages to orbital receivers with risk/insurance.
- [ ] Logistics stations support supply/demand/storage, priorities, min/max, and reservations.
- [ ] The UI explains why a route is blocked and suggests a fix.
- [ ] A player can complete the first export without an external calculator.
- [ ] Co-op permissions prevent griefing while allowing collaboration.
- [ ] 50 stations/200 routes/100 drones hold 60 fps and 10 Hz simulation.
- [ ] No cargo is silently lost; losses are logged and recoverable/insured.

*Next: `06-progression-and-economy.md`.*
