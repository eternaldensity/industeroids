# 01 — Core Loop

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `00-vision.md`
**Feeds into:** `02-world-and-asteroids.md`, `03-mining-and-construction.md`, `06-progression-and-economy.md`

---

## 1. Nested loop architecture

```
┌──────────────────────────────────────────────────────────────────────────────┐
│ L6. CAMPAIGN & MEGASTRUCTURE LOOP (40–80 h)                                  │
│     8 charters → 6 sectors → 3+ Holdings → Foundry Ring → 3 endings         │
│                                                                              │
│  ┌────────────────────────────────────────────────────────────────────────┐  │
│  │ L5. CHARTER & SECTOR LOOP (4–10 h)                                     │  │
│  │     license → claim selection → orbital transfer windows → faction     │  │
│  │     contracts → legacy choice (Hold / Sell / Keep / Tow / Hollow)      │  │
│  │                                                                        │  │
│  │  ┌──────────────────────────────────────────────────────────────────┐  │  │
│  │  │ L4. CLAIM & MASS-DEPLETION LOOP (1–4 h)                          │  │  │
│  │  │     interior room carving → comminution & heat/power grid →      │  │  │
│  │  │     live O(1) vein depletion → spin shift (ω'=Iω/I') → charter   │  │  │
│  │  │                                                                  │  │  │
│  │  │  ┌────────────────────────────────────────────────────────────┐  │  │  │
│  │  │  │ L3. OUTPOST & AUTOMATION LOOP (15–45 min)                  │  │  │  │
│  │  │  │     SpinBox trade (T) → buy drill/charges/machines →       │  │  │  │
│  │  │  │     surface-normal build (B, 1–6) → rig+belt+furnace+      │  │  │  │
│  │  │  │     fabricator chain → X-dismantle & re-route as veins dip │  │  │  │
│  │  │  │                                                            │  │  │  │
│  │  │  │  ┌──────────────────────────────────────────────────────┐  │  │  │  │
│  │  │  │  │ L2. SORTIE & BACKPACK LOOP (1–5 min)                 │  │  │  │  │
│  │  │  │  │     fill 200 u suit pack → Manifest (I) vent rock →  │  │  │  │  │
│  │  │  │  │     traverse local gravity → E deposit ore/ice →     │  │  │  │  │
│  │  │  │  │     6 s smelt / 4 s fabricate → E collect products   │  │  │  │  │
│  │  │  │  │                                                      │  │  │  │  │
│  │  │  │  │  ┌────────────────────────────────────────────────┐  │  │  │  │  │
│  │  │  │  │  │ L1. MICRO TACTILE LOOP (3–15 s)                │  │  │  │  │  │
│  │  │  │  │  │     Q scan wave → ◉ reticle lock → LMB timed   │  │  │  │  │  │
│  │  │  │  │  │     hardness drill / G-H charge blast → voxel  │  │  │  │  │  │
│  │  │  │  │  │     fracture → 4.5 m magnetic pickup → ΔM flash│  │  │  │  │  │
│  │  │  │  │  └────────────────────────────────────────────────┘  │  │  │  │  │
│  │  │  │  └──────────────────────────────────────────────────────┘  │  │  │  │
│  │  │  └────────────────────────────────────────────────────────────┘  │  │  │
│  │  └──────────────────────────────────────────────────────────────────┘  │  │
│  └────────────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────────┘
```

The six loops are **concentric and bidirectionally coupled**, not a linear checklist. At any moment, the player's physical actions happen in **L1/L2**, their spatial engineering happens in **L3/L4**, and their economic/strategic purpose lives in **L5/L6**.

### 1.1 Cross-loop coupling Matrix (how inner and outer loops feed each other)

| Loop Level | Duration | Primary Friction / Bottleneck | Upward Feed (To Loop $N+1$) | Downward Transformation (From Loop $N+1$ back to $N$) |
|---|---:|---|---|---|
| **L1. Micro Tactile** | 3–15 s | Rock hardness (`0.6` regolith to `1.6+` iron), short drill reach (`3.5 m` Mk I), charge scarcity, mixed rock/ore debris | Fills suit cargo buffer (`0 → 200 u`) and carves physical space in the voxel grid | **Drill Mk II/III** (`5.0–6.5 m`, `2×–4×` power) and **Demolition Charges** (`10 cr`, 4 m craters) turn slow single-voxel picking into rapid cavern blasting |
| **L2. Sortie & Backpack** | 1–5 min | `200 u` suit cargo cap (`FULL` bounce), speed penalty (`1.0 - 0.3 × load`), waste basalt/regolith clogging slots, manual walk between vein and shelf | Feeds raw iron & ice into Furnace (`E`) and delivers ingots/steel/beams to Assay Terminal (`T`) | **Pull-Belts (`240 u/min`)** and **Storage Buffers** eliminate manual ore shuttling; **Manifest `Vent all rock` (`I`)** gives way to automatic rig filtration |
| **L3. Outpost & Automation** | 15–45 min | Machine credit costs (`10–90 cr`), `16 m` generator power radius on curved terrain, matching iron + ice feed ratios for steel (`10:5`) | Produces continuous unattended **Steel (`12 cr`)** and **Steel Beams (`30 cr`)** for Charter Contracts (`6 beams → +400 cr`) | **Mining Rigs** auto-filter waste rock at the drill head; **`X` Dismantle (50% refund)** lets the player Pick up and re-anchor lines as surface seams dip deeper |
| **L4. Claim & Mass Depletion** | 1–4 h | Finite ore veins (watched live on O(1) HUD scanner %), asteroid spin acceleration (`ω' = Iω/I'`), roof span stress, radiator heat area | Generates bulk refined exports (`5,000–20,000 u`), research samples from breached vugs, and a hollowed/stabilized asteroid ready for filing | **Crushers & Sintering** invert waste basalt/tailings into concrete plinths, shielding, and spin-control ballast; **Attitude Thrusters** tame high spin |
| **L5. Charter & Sector** | 4–10 h | Orbital transfer windows, claim lease/fuel upkeep, faction reputation trade-offs, multi-claim logistics routing | Converts depleted claims into permanent **AI Holdings (`5–10%` output)**, unlocks next **Tech Era & Sector License (`D → A`)**, earns **Charter Marks** | **Saved Blueprints (`32³–64³`)** and **Holding passive shipments** let the player bootstrap a new asteroid in 5 minutes instead of starting from scratch |
| **L6. Campaign & Foundry Ring** | 40–80 h | Megastructure payload scale (MW beamed power, 50 t mass-driver packets, exotic Vesperite), final faction/engine alignment | Assembles the **Foundry Ring** around Nyx Core and triggers the chosen ending (**Ignite / Seal / Sell**) | **Permanent Doctrines** (Salvage Rights, Drone Autonomy, Structural Insight, Nyx Affinity) reshape every micro verb in **Endless Belt** |

### 1.2 Four laws of loop interaction
1. **Promotion, Never Obsolescence:** Advancing to an outer loop never deletes the inner loop—it **promotes what you use the inner loop for**.
   - *Minute 1:* You hand-drill surface iron so you can afford your first belt and mining rig.
   - *Minute 25:* Your mining rig and belts feed the furnace automatically, so you take your upgraded Mk II drill and demolition charges to blast open a deep ice vein or breach a sealed crystal vug.
   - *Hour 20:* Industrial bore rigs strip-mine mantle seams while you personally cut into a radioactive Precursor Vault inside Nyx Debris.
2. **Friction Inversion (Today's Annoyance is Tomorrow's Unlock — and Next Week's Resource):**
   - In **L1/L2**, inert basalt and regolith are physical friction: demolition blasts scatter them everywhere, your `4.5 m` suit magnet vacuums them up, and you have to open your Suit Manifest (`I`) and hit **Vent all rock** when your pack hits `200/200 u FULL`.
   - In **L3**, building a powered **Mining Rig (`70 cr`)** solves that friction: the rig's downward bore head automatically discards basalt/regolith and outputs *only* pure iron ore and ice onto your belts.
   - In **L4**, unlocking **Comminution & Rock Sintering** *inverts* the waste: basalt, regolith, and smelter slag become essential feedstock for structural concrete plinths, radiation shielding walls, thermal mass blocks, and spin-trimming ballast canisters.
3. **Physical Downward Reflection:** Macro factory progress physically alters the 3-second micro experience. Removing 15–25% of an asteroid's outer shell measurably accelerates the sky's rotation (`Spin: 0.5000 rpm → 0.6800 rpm (+36%)`); furnace rows bathe dark caverns in pulsing `1.9×` orange light; and filing a charter brings automated cargo shuttles into your local skybox.
4. **Coprime Cycle & Stop-Point Cadence ("The Staggered Hook"):**
   - Machine and loop timers are deliberately staggered (`1.0 s` mining rig bore, `0.25 s` belt pull, `6.0 s` furnace smelt, `4.0 s` fabricator beam cycle — notice `6 s` and `4 s` share a `12 s` least common multiple rather than ticking in lockstep).
   - Because cycles interleave, the player rarely hits a "dead zero" where every buffer is empty at once: while you spend 90 seconds placing a fabricator and belt, the furnace has already banked `16 steel`, meaning the moment your belt snaps into place, steel blocks immediately stream out and the fabricator rotor spins up to `2.4 rad/s`.

---

## 2. The minute loop

### 2.1 Verbs and feedback

| Verb | Input | Immediate feedback | Systemic consequence |
|---|---|---|---|
| **Scan** | Hold Q |Sonar ping, 30 m sub-surface emissive shader wave (rust-red iron, cyan-blue ice), live O(1) HUD composition % (`iron · ice · basalt · regolith`), confidence & stress | Reveals hidden ore veins through solid rock and tracks real-time asteroid depletion |
| **Drill** | Hold LMB | Reticle lock (`◉`), hardness-scaled progress bar under crosshair, dust, sparks, bit pitch by hardness, mass flash (`-2.5 t · spin +0.02%`) | Breaks targeted voxel within drill range (3.5–6.5 m); spawns physical 3D pickup; reduces asteroid mass & moment of inertia |
| **Blast** | G place / H detonate | Blinking red beacon on rock face, capacitor arming whine, remote seismic thump, 4 m spherical crater, 10–15 scattered pickups | Rapid bulk excavation (−260+ t per charge); scatters both valuable ore and waste rock; consumes limited demolition charges |
| **Cut** | RMB / tool mode | Clean line, glowing edge, falling slab | Creates precise openings, salvage, and structural cuts |
| **Collect** | Walk within 4.5 m | Spinning emissive chunk curves along magnetic field lines into pack; rising chime; "+1 iron ore" flash | Fills suit cargo (200 u cap); excess chunks stay on ground when full; picks up waste basalt/regolith alongside ore |
| **Sort / Vent** | I (Suit Manifest) | 7-slot visual cargo manifest, capacity gauge (cyan → amber → red `FULL`), click slot → `Jettison 1` / `Jettison stack` / `Vent all rock` | Purges worthless basalt/regolith into vacuum to free suit capacity for high-grade ore and processed beams |
| **Haul** | Walk / Space-Ctrl jetpack | Radial local-gravity stride, parallel-transported horizon roll, load-scaled speed (`1.0 - 0.3 × load`) | Moves mass across curved 3D asteroid terrain to processing shelf |
| **Process** | E at machine | Context prompt (`[E] Deposit 18 iron, 7 ice into Furnace`), grate glow ramps with progress, rotor spin-up | Feeds accepted materials from suit cargo or pulls finished ingots/steel/beams into suit cargo |
| **Build** | B → 1–6 → R → LMB | Surface-normal aligned 3D hologram (Green valid / Amber unaffordable / Red blocked), directional flow arrow on belts, auto-extruded plinth on uneven rock | Deducts credits/materials, anchors machine to local surface normal, levels uneven footprint |
| **Dismantle** | X on aimed machine | Instant deconstruct flash, `+50% cr` refund notification | Recovers capital and clears misrouted belts or outgrown starter rigs |
| **Trade / Deliver** | T at Assay Terminal | Itemised sell table with per-material quantity SpinBox, `Sell`, `All`, charter contract progress button, drill/charge upgrades | Converts processed goods (ingots 5 cr, steel 12 cr, beams 30 cr) into capital and fulfills Charter Contracts (+400 cr) |

The minute loop must feel good with **no factory at all**. As proven in the vertical slice, the friction between **timed hardness drilling**, **limited drill range**, **waste rock clogging your 200 u suit pack**, and **remote-detonated charges** makes purchasing your first Drill Mk II upgrade or automating your first powered Mining Rig feel like a genuine relief and triumph.

### 2.2 Feedback and "Juice" rules
- **Every removal is permanent, physical, and measured.** No respawning ore, no cosmetic holes. Every broken voxel flashes the exact tonnes removed, percentage of original asteroid mass, spin delta (`%`), and mesh rebuild time (`ms`).
- **Every number has a physical referent.** `240 u/min` on a Mk I belt is a stream of color-coded 3D blocks riding toward a glowing yellow direction arrow at `2.0 m/s`.
- **Waste is tactile friction, not invisible math.** When you blast a vein with a demolition charge, you scoop up basalt and regolith along with iron and ice. Watching your Suit Cargo bar hit `200 / 200 u FULL` and hitting **Vent all rock** in the manifest (`I`) turns geological purity into a felt gameplay mechanic.
- **Zero overlapping 3D text.** Machines display an always-on summary nameplate (`Furnace [64%]`) from afar; the instant the player aims directly at a machine within 9 m, the nameplate hides and seamlessly yields to the full multi-line diagnostic card (`In / Out / Power / Recipe`).
- **Every warning has a physical tell.** Unpowered machines display `NO POWER` and stall their rotors/grates; structural stress creaks and dusts; heat glows; depletion shifts the live HUD scanner percentage downward.

### 2.3 Minute-loop targets
- **Time to first ore:** <60 s from spawn.
- **Time to first smelted plate:** <8 min.
- **Time to first placed machine:** <15 min.
- **Time to first automated chain:** 20–30 min.
- **Time to first "I built a room" moment:** <20 min.

---

## 3. The session loop

A session is a **claim visit** or a **project push**. The player should always have a clear next goal and the ability to stop at a natural boundary.

### 3.1 Session beats

| Beat | Duration | Player question | Systems |
|---|---|---|---|
| **Arrive / orient** | 2–5 min | Where am I? What is this rock? | Orbit map, scanner, claim console |
| **Prospect** | 5–10 min | What is valuable and safe? | Deep scan, composition, structure, hazards |
| **Establish** | 10–20 min | Where do I put the rig? | Landing, anchors, power, storage |
| **Extract** | 10–30 min | How do I get the ore out? | Drilling, hauling, crushing, smelting |
| **Automate** | 15–40 min | How do I make this run without me? | Belts, machines, power, heat, logic |
| **Export / contract** | 5–15 min | How do I get paid? | Storage, ships, mass driver, market |
| **Upgrade / expand** | 5–20 min | What do I unlock next? | Research, licenses, blueprints |
| **Leave / charter** | 2–10 min | What happens to this place? | Depletion, holding, towing, sale |

### 3.2 Session shapes
- **Builder session:** carve a new wing, route power, decorate. Low risk, high ownership.
- **Industrialist session:** fix bottlenecks, scale a chain, fulfill a bulk contract. High optimization.
- **Prospector session:** explore a new asteroid, find a vug, survive a hazard. High discovery.
- **Trader session:** move goods, arbitrage, negotiate contracts. Low physicality.
- **Co-op session:** split roles, build a big project, defend a claim. Social.

The game should support all five without forcing one.

### 3.3 Stop points
The player can stop at any time, but the game creates natural boundaries:
- A contract delivered.
- A machine chain self-running.
- A charter milestone.
- A day/night cycle (orbital light) ending.
- A ship departure window.

Autosave at each boundary; manual save anywhere in single-player. No "you must finish this shift" pressure.

---

## 4. The claim loop

A **claim** is a licensed asteroid (or small group) with a finite budget of ore and a set of local conditions. The claim loop is the heart of the campaign.

### 4.1 Stages

1. **Select:** choose a claim from the belt map based on scan data, contracts, faction offers, and orbit.
2. **Survey:** travel, dock, deep-scan; reveal composition, structure, hazards, and one hidden feature.
3. **Establish:** land the seed rig, anchor it, deploy power/storage, create a safe zone.
4. **Extract:** mine the highest-value ore first; decide what to leave as pillars/ballast.
5. **Process:** build the minimum chain to turn ore into sellable/usable products.
6. **Automate:** scale extraction and processing; add logistics; reduce player labor.
7. **Fulfill:** complete local contracts, export surplus, build reputation.
8. **Deplete / stabilize:** mine out, or convert the rock into a permanent facility.
9. **Legacy choice:** hold (AI-run), sell (credits), keep (visit/manual), tow (late game).
10. **Charter:** file the claim, earn Charter Marks, unlock the next sector/tech.

### 4.2 Claim duration
- **Tutorial claim:** 45–75 min, 2,000–4,000 u ore, one safe biome.
- **Standard claim:** 3–6 h, 20,000–80,000 u ore, 2–4 hazards.
- **Rich claim:** 6–12 h, 100,000–400,000 u, rare resources, high risk.
- **Planetoid:** 15–30 h, 1M+ u, multiple biomes, late-game megaproject.

The player can leave a claim early; the lease continues to cost money until filed/sold. This creates a soft pressure to finish or abandon deliberately.

### 4.3 Legacy choices
| Choice | Requirement | Benefit | Cost | Narrative |
|---|---|---|---|---|
| **Hold** | Claim console + 1 holding module | AI-run production (5–10% of peak), passive income, visitable | Upkeep; requires defense | "I built something that outlives me." |
| **Sell** | Clear title | Lump sum credits + faction rep | Lose access; may be strip-mined by buyer | "Someone else's problem." |
| **Keep** | None | Full access; manual/remote operation | No passive income; lease/upkeep | "This is mine." |
| **Tow** | Late-game tug | Move asteroid to a yard; permanent factory | Huge fuel/time cost | "I brought the rock with me." |
| **Hollow** | Structural tech | Convert to habitat/orbital station | No ore income; high build cost | "The rock becomes the home." |

This choice is the emotional core of the charter loop. It must be presented as a **project**, not a pop-up.

---

## 5. The charter loop (campaign)

A **charter** is a chapter of the campaign: a region, a goal, a set of contracts, and a tech era. Charters are not prestige resets; they are **phases of the same company**.

### 5.1 Charter structure
| Charter | Act | Sector | Theme | Key unlock | Goal |
|---|---|---|---|---|---|
| **1. Claimfall** | I | Cinder Shoal | First claim, survival | Seed rig, hand drill, smelter | Establish a self-sufficient outpost |
| **2. Cold Forge** | I | Cinder Shoal | Metals and structure | Belts, crusher, steel, anchors | Build a 3-stage production chain |
| **3. The Grid** | II | Rustline | Power and heat | Fission, radiators, automation | Run a claim with no manual feeding for 1 h |
| **4. Volatiles** | II | Rustline | Chemistry and fuel | Refinery, polymers, fuel | Export 10,000 u of fuel/chemicals |
| **5. Precision** | III | Glass Belt | Electronics and drones | Circuits, sensors, drone hubs | Automate a drone logistics network |
| **6. Heavy Industry** | III | Glass Belt | Titanium, shipyard | Foundry, ship modules, mass driver | Build and launch a crewed ship |
| **7. Orbital** | IV | Nyx Debris | Stations and megastructure | Station modules, fusion, tug | Build an orbital depot and tow a rock |
| **8. The Foundry Ring** | IV | Nyx Core | Endgame | Exotic tech, ring segments | Complete the Foundry Ring and choose an ending |

Each charter has:
- 3–5 story contracts.
- 5–10 procedural contracts.
- 1–3 claim options.
- 2–4 tech tree branches.
- 1 signature hazard/anomaly.
- 1 legacy decision.

### 5.2 Campaign pacing
| Playtime | Milestone | Player feeling |
|---|---|---|
| 0–30 min | First hole, first plate, first machine | "I can do this." |
| 30–90 min | First automated chain | "It runs without me." |
| 2–4 h | First claim depleted/chartered | "I built a place." |
| 4–8 h | Second claim, first drone | "I'm getting good." |
| 18–28 h | First orbital depot / mass driver | "This is big." |
| 15–30 h | Faction choice, claim war | "This matters." |
| 30–50 h | Foundry Ring construction | "I'm shaping the belt." |
| 50–80 h | Ending + endless | "I want to build more." |

### 5.3 Endgame
The **Foundry Ring** is a belt-scale megastructure assembled from 5–8 charter contributions:
- **Ring segments** built in orbit from processed asteroid mass.
- **Mass drivers** delivering payloads.
- **Power spine** (fusion/beamed).
- **Control core** (precursor interface).

The final choice:
- **Ignite:** restart the Nyx engine; the belt moves to a stable orbit; new resources, new dangers; sandbox continues.
- **Seal:** shut it down; preserve the Reach; factions react; sandbox continues with a "guardian" ending.
- **Sell:** hand control to Meridian; massive payout; corporate ending; sandbox continues under new management.

All endings unlock **Endless Belt** and keep the player's blueprints/charters.

---

## 6. Time model

### 6.1 Scales
| Context | Time scale | Notes |
|---|---|---|
| Flight, EVA, combat, building | 1× | Real-time |
| Machine/factory simulation | 1× | Always runs |
| Safe anchored management | 10× | Player can move but hazards still tick |
| Orbital planning / waiting | 60× | Player must be seated/anchored; no combat |
| Offline | 1× up to 8 h | Capped by storage, contracts, power; summary on return |

Time acceleration is a **tool**, not a cheat: it advances orbits, contracts, market, and factory, but also hazards, wear, and faction actions. It cannot be used during active combat or while a structure is failing.

### 6.2 Day/night and orbits
- Erebus's shadow creates 40–70 min light/dark cycles depending on orbit.
- Solar power varies; batteries/RTG/fission matter.
- Orbital positions change; transfer windows open/close.
- The player can plan around windows with a **transfer planner**.

### 6.3 Offline simulation
- Factory runs at 1× for up to 8 h.
- Capped by input buffers, storage, power, heat, and contract deadlines.
- No combat, no structural collapse, no random disasters offline (but wear and market drift occur).
- Return summary: produced, consumed, earned, warnings, contracts expired.
- Optional "catch-up" at 10× for the first 10 min after return.

---

## 7. Failure, recovery, and difficulty

### 7.1 Failure states
There is no game over. Failure is **costly and recoverable**:
- **Death:** respawn at the seed rig/medbay; lose carried items (recoverable via a death cache); pay a medical fee; suit/gear durability loss.
- **Structural collapse:** local damage; modules destroyed; ore buried; player can rebuild or abandon.
- **Power/heat failure:** machines throttle/stop; damage if ignored; no permanent loss unless fire/explosion.
- **Claim loss:** lease expires or faction seizes claim; player can buy it back or move on.
- **Debt:** lien comes due; Meridian offers a work contract/refinance; no foreclosure spiral.
- **Ship loss:** escape pod; insurance payout; cargo lost; recoverable.

### 7.2 Difficulty options
| Setting | Options | Default |
|---|---|---|
| **Economy** | Lenient / Standard / Tight | Standard |
| **Hazards** | Low / Standard / High | Standard |
| **Combat** | Off / Self-defense / Hostile belt | Self-defense |
| **Structure** | Off / Telegraph / Realistic | Telegraph |
| **Heat** | Simplified / Standard / Detailed | Standard |
| **Suit** | Generous / Standard / Hard | Standard |
| **Ore richness** | Rich / Standard / Scarce | Standard |
| **Time pressure** | None / Lease / Hard deadlines | Lease |

All difficulty options can be changed mid-game (except in challenge contracts) and are explained in plain language.

### 7.3 "No fail" mode
For players who want the building fantasy without pressure:
- No lease/debt deadlines.
- No combat.
- Structural collapse disabled (warnings only).
- Ore richness rich.
- Death respawns with all items.
- Achievements still earnable; separate save flag.

---

## 8. Onboarding: the first 30 minutes

### 8.1 State-driven onboarding chain (proven in vertical slice)
Rather than time-based popups that advance while the player is confused, onboarding uses an **8-step state-driven objective chain** that advances only when the underlying simulation state verifies completion:

| Step | HUD Objective Prompt | State Gate (Advancement Condition) | Teaching & Payoff |
|---:|---|---|---|
| **1** | *Hold Q to scan. Red patches are iron, blue are ice.* | `player.scan_strength > 0.5` | Sub-surface shader pulse, O(1) composition HUD (`iron / ice / basalt / regolith %`) |
| **2** | *Hold LMB to drill. Hardness sets the time; the bar under the crosshair fills.* | `asteroid.get_removed_mass_t() > 1.0` | Range limit (3.5 m Mk I), hardness resistance, permanent voxel carving, mass/spin flash |
| **3** | *Walk over drops to collect them. Press I to inspect cargo and vent unwanted rock.* | `player.cargo_units > 0` | 4.5 m magnetic pickup, 7-slot Suit Cargo Manifest (`I`), `Vent all rock` for basalt/regolith |
| **4** | *Take ore to the furnace and press E. Ice + iron smelts into steel.* | `player.ores_deposited > 0` | Generic machine deposit (`accepts(mat)`), starter direct-smelt vs cryo-flux steel recipe |
| **5** | *Press E again at the furnace to collect ingots, then T at the terminal to sell.* | `player.credits_earned > 0` | Cumulative `credits_earned` tracking (never stalls if player spends early capital!), itemised terminal SpinBox selling |
| **6** | *Build automation: B, then 2 = mining rig, 3 = belt. The starter generator powers them.* | `mining_rig.count > 0 and belt.count > 0` | Surface-normal build mode (`B`), directional belt arrow, 16 m generator power field, autonomous downward rig boring |
| **7** | *Build a fabricator (B, then 6). It turns 4 steel into 2 beams.* | `_has_steel() == true` | Multi-stage metallurgy (`10 iron + 5 ice → 8 steel → 4 steel beams`), rotor spin-up telemetry |
| **8** | *Deliver 6 steel beams at the terminal (T) to complete the charter.* | `player.contract_complete == true` | Partial/full charter tranche delivery, `+400 cr` charter payout, transition to open-ended expansion |

### 8.2 Extended 30-minute campaign beat sheet
| Time | Beat | Teaching | Player action |
|---|---|---|---|
| 0:00 | Wake on starter shelf by furnace, starter generator, and Assay Terminal; radio intro from Mags | Tone, local gravity, 60 cr charter advance | Look around, orient to curved horizon |
| 1:00 | Pulse scanner (`Q`); sub-surface veins flare rust-red and cyan-blue | Movement, low-g, sub-surface shader | Walk, jetpack (`Space`/`Ctrl`), hold `Q` |
| 3:00 | Hold-drill first iron seam (`LMB`); physical chunks pop and magnetize into pack | Hardness timing, range limit, magnetic pickups | Drill 10–20 u of ore |
| 5:00 | Inspect Suit Cargo (`I`); vent stray basalt/regolith; deposit ore at furnace (`E`) | Cargo cap (200 u), rock jettison, machine I/O | Vent rock, load smelter |
| 7:00 | Collect first batch of ingots (`E`) and sell a partial or full stack at Terminal (`T`) | Processed-only market, itemised SpinBox trade | Earn first credits; buy demolition charge (`10 cr`) or save for Drill Mk II (`50 cr`) |
| 10:00 | Place demolition charge (`G`) on hard iron/ice junction; back off and detonate (`H`) | High-yield excavation, mass/spin jump, drop scatter | Blast 4 m crater (−263 t), vacuum 14+ ore clusters |
| 14:00 | Smelt iron + ice together into **Steel** (`10 iron + 5 ice → 8 steel`) | Flux metallurgy without recipe menus | Deposit both ores, watch furnace grate flare |
| 18:00 | Enter Build Mode (`B`); place Mining Rig (`2`) over vein and Belt (`3`) into Furnace | Surface-normal placement, plinth extrusion, belt flow arrow, proximity power | Automate ore extraction → smelting |
| 23:00 | Place Fabricator (`6`) and chain a second Belt from Furnace to Fabricator | 2-stage automated line (`ore → steel → steel beams`), `X` dismantle if misaligned | Produce 6 steel beams |
| 28:00 | Deliver 6 steel beams to the Charter Contract at the Assay Terminal (`T`) | Contract tranche turn-in, `+400 cr` reward | Complete Charter 1 milestone; unlock next claim/upgrades |

### 8.3 Tutorial rules
- **State-driven, never timer-driven.** No step advances simply because 5 seconds elapsed; every step checks real simulation progress and persists in the save file (`tutorial_step`, `ores_deposited`, `credits_earned`).
- **Cumulative progress guards against soft-locks.** Tracking `credits_earned` rather than current wallet balance ensures a player who immediately spends credits on a charge or belt never stalls the tutorial.
- **No modal pop-ups longer than 2 sentences.**
- **Teach by doing, not reading;** optional codex entries for depth.
- **Failure in the starter claim is impossible** (starter generator provides 120 kW maintenance-free power; dismantle refunds 50%; charges and machines are affordable from starter ingots).

### 8.3 First-hour checklist (design QA)
- [ ] Player has drilled, collected, smelted, fabricated, built, and automated.
- [ ] Player has seen the scanner, the build hologram, and a machine panel.
- [ ] Player has earned and spent credits.
- [ ] Player has a named base/claim.
- [ ] Player has seen one faction character and one narrative hook.
- [ ] Player has a reason to log in tomorrow (next tech/contract).

---

## 9. Retention and long-tail

### 9.1 Session hooks
- **Short-term:** "finish this chain," "fill this contract," "scan that anomaly."
- **Mid-term:** "unlock the next tier," "charter this claim," "build the ship."
- **Long-term:** "complete the Foundry Ring," "collect all blueprints," "reach max reputation," "build the perfect base."

### 9.2 Retention without dark patterns
- No daily login rewards, energy timers, or loot boxes.
- Offline progress is a convenience, not a monetization lever.
- Blueprints and cosmetics are earned, not sold (DLC expansions may add content).
- Challenge contracts are optional and rotating, not a chore.
- The game respects the player's time: time acceleration, blueprints, remote management, and save-anywhere.

### 9.3 Replayability
- Procedural asteroids + authored vugs.
- Multiple build strategies (belts vs. drones vs. mass drivers; central vs. distributed).
- Faction alignments and endings.
- Co-op roles and shared blueprints.
- Mods and custom scenarios.
- Endless Belt with escalating modifiers.

---

## 10. Pacing budgets

| Activity | Target share of playtime | Notes |
|---|---:|---|
| Mining/carving | 20% | Strong verb; not the whole game |
| Building/construction | 25% | Ownership; blueprint-assisted later |
| Factory tuning/logistics | 20% | Optimization; statistics |
| Exploration/anomalies | 10% | Discovery; authored vugs |
| Economy/contracts | 10% | Decisions; market |
| Travel/orbits | 5% | Should feel meaningful, not tedious |
| Combat/hazards | 5% | Self-defense and environmental |
| Story/characters | 5% | Framing; skippable |

If any activity exceeds its budget by 2× in playtesting, it needs a QoL or content fix.

---

## 11. Acceptance criteria

- [ ] A new player can complete the first 30-minute beat sheet without external help.
- [ ] A session can end at any of the defined stop points with a saved, coherent state.
- [ ] The claim loop supports all five legacy choices, and each is reachable in the campaign.
- [ ] Time acceleration advances factory/orbit/economy correctly and cannot be exploited in combat.
- [ ] Offline simulation produces a bounded, explainable summary and never destroys the base.
- [ ] All difficulty options are functional, explained, and change the stated systems.
- [ ] Death/claim loss/debt are recoverable without save-scumming.
- [ ] The first hour contains at least one "wow" moment and one meaningful choice.
- [ ] The charter loop can be completed without engaging with prestige, and prestige is optional.

*Next: `02-world-and-asteroids.md`.*
