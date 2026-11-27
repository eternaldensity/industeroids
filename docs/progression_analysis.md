# Progression Analysis

**Date:** 2026-11-27
**Scope:** Full progression route through materials, machines, recipes, techs, contracts, and sectors. Identifies pain points, deadlocks, palette-swap chains, and balance outliers.

---

## 1. Progression ladder (as implemented)

| Stage | Gate | Key unlock | Reward |
|---|---|---|---|
| 0 | Spawn | Drill Mk I, 60 cr, 2 charges | Tutorial 1–4 |
| 1 | First ore mined + sold | Drill Mk II (50 cr), 7-slot cargo | Tutorial 5–6 |
| 2 | 6 steel beams delivered | Charter complete | +400 cr, tutorial 7–8 |
| 3 | Build Crusher + Arc Furnace + Assembler | Cold Forge contract | +900 cr |
| 4 | 4 frames + 6 beams | Cold Forge complete | unlocks Electronics tier |
| 5 | Build Wire Mill + Circuit/Control Assemblers | Electronics contract | +1200 cr |
| 6 | 2 control units + 6 circuits | Electronics complete | unlocks Alloy tier |
| 7 | Nickel/aluminum smelting + plate rolling | Alloy contract | +1600 cr |
| 8 | 4 nickel + 4 aluminum + 4 plate | Alloy complete | unlocks Systems tier |
| 9 | Computer/sensor/servo assembly | Systems contract | +2400 cr |
| 10 | 2 computers + 2 sensors + 2 servos | Systems complete | unlocks Research tier |
| 11 | Research Lab + data/science | Research contract | +3200 cr |
| 12 | 2 research data + 2 science packs | Research complete | unlocks Energy tier |
| 13 | Solar arrays + fusion cores | Energy contract | +4000 cr |
| 14 | 2 solar arrays + 2 fusion cores | Energy complete | end of current content |

Claim licenses (Rustline 150 cr, Glass Belt 250 cr, Storm 400 cr, Abyssal 600 cr, Nickel Belt 500 cr, Carbon Deep 550 cr, Hollow 700 cr) gate sectors 2–8.

---

## 2. Production time estimates

Times are per single machine cycle (no parallelism). Real factories parallelize.

| Product | Recipe | Time | Per unit | Chain (from ore) |
|---|---|---:|---:|---|
| Iron ingot | Furnace | 6.0 s | 0.60 s | mine → smelt |
| Steel (fluxed) | Furnace | 6.0 s | 0.75 s | mine iron+ice → smelt |
| Concentrate | Crusher | 2.0 s | 0.25 s | mine → crush |
| Arc steel | Arc Furnace | 4.0 s | 0.33 s | crush → arc smelt |
| Beam | Fabricator | 4.0 s | 2.00 s | steel → fabricate |
| Frame | Assembler | 3.0 s | 3.00 s | steel+ingot → assemble |
| Copper ingot | Furnace | 6.0 s | 0.60 s | mine copper → smelt |
| Wafer | Furnace | 6.0 s | 0.75 s | mine silicon → smelt |
| Wire | Wire Mill | 2.0 s | 0.20 s | copper ingot → draw |
| Circuit | Circuit Assembler | 3.0 s | 0.75 s | wire+wafer → print |
| Control unit | Control Assembler | 4.0 s | 4.00 s | circuit+steel → assemble |
| Nickel ingot | Arc Furnace | 3.0 s | 0.38 s | mine nickel → smelt |
| Aluminum ingot | Arc Furnace | 3.0 s | 0.38 s | mine bauxite → smelt |
| Glass | Glass Kiln | 2.5 s | 0.42 s | mine quartz → melt |
| Polymer | Polymerizer | 2.5 s | 0.63 s | carbon+ice → polymerize |
| Plate | Plate Roller | 2.0 s | 1.00 s | steel → roll |
| Motor | Motor Assembler | 3.0 s | 3.00 s | gear+bearing+wire → assemble |
| Computer | Computer Assembler | 4.0 s | 4.00 s | circuit+sensor+servo → assemble |
| Control unit (heavy) | Control Fabricator | 5.0 s | 2.50 s | circuit+steel+sensor → assemble |
| AI core | AI Core Assembler | 6.0 s | 6.00 s | computer+sensor+control → assemble |
| Reactor core | Reactor Assembler | 7.0 s | 7.00 s | AI+battery+heat pipe → assemble |
| Ship engine | Ship Engine Assembler | 6.0 s | 6.00 s | reactor+motor+tank → assemble |
| Antimatter cell | Antimatter Assembler | 8.0 s | 8.00 s | fusion+quantum+tank → assemble |

**Charter contract (6 beams):** ~15 iron + 7.5 ice → 12 steel → 6 beams. Minimum ~10 s of machine time (plus mining). Achievable in the first 2–3 minutes. Reasonable.

**Cold Forge contract (4 frames + 6 beams):** needs a Crusher (8 concentrate) + Arc Furnace (10 steel) + Assembler (4 frames). ~30 s machine time. Reasonable.

**Electronics contract (2 control + 6 circuits):** needs Wire Mill + Circuit Assembler + Control Assembler. ~25 s machine time. Reasonable.

**Alloy contract (4 nickel + 4 aluminum + 4 plate):** needs Refinery + Alloy Forge + Plate Roller. ~20 s machine time. Reasonable.

**Systems contract (2 computers + 2 sensors + 2 servos):** needs Motor + Sensor + Servo + Computer Assemblers. ~40 s machine time. Reasonable.

**Research contract (2 data + 2 science):** needs Research Lab + upstream. ~30 s. Reasonable.

**Energy contract (2 solar + 2 fusion):** needs Solar Array + Reactor + Fusion Assembler. ~40 s. Reasonable.

---

## 3. Machine cost / throughput analysis

| Machine | Cost (cr) | Power (kW) | Recipes | Time range (s) | Throughput (u/min) |
|---|---:|---:|---:|---:|---:|
| Furnace | 40 | varies | 0 (hardcoded) | 6.0 | 100 ingot/min |
| Mining Rig | 70 | 25 | 0 | 1.0 | 600 ore/min |
| Belt Mk I | 10 | — | 0 | — | 240 u/min |
| Storage | 20 | — | 0 | — | buffer |
| Generator | 80 | 120 kW | 0 | — | powers 16 m radius |
| Fabricator | 90 | 60 | 0 (hardcoded) | 4.0 | 30 beam/min |
| Crusher | 60 | 15 | 7 | 2.0–3.0 | 240–360 u/min |
| Arc Furnace | 150 | 150 | 9 | 3.0–5.0 | 120–200 u/min |
| Assembler | 120 | 40 | 4 | 3.0–4.0 | 15–20 u/min |
| Sinter Press | 50 | 20 | 6 | 2.0–3.0 | 40–60 u/min |
| Wire Mill | 70 | 40 | 4 | 2.0–2.5 | 240–300 u/min |
| Circuit Assembler | 110 | 80 | 8 | 3.0–4.0 | 60–80 u/min |
| Control Assembler | 160 | 120 | 6 | 4.0–5.0 | 12–15 u/min |
| Refinery | 180 | 90 | 9 | 3.0 | 200 u/min |
| Electrorefinery | 200 | 100 | 10 | 2.5–3.0 | 120–144 u/min |
| Alloy Forge | 220 | 120 | 13 | 3.5–5.0 | 72–103 u/min |
| Ceramic Kiln | 150 | 60 | 10 | 2.5–3.5 | 48–72 u/min |
| Glassblower | 160 | 60 | 8 | 2.0–2.5 | 96–120 u/min |
| Wire Drawer | 140 | 55 | 7 | 2.0–2.5 | 120–144 u/min |
| Circuit Etcher | 190 | 90 | 8 | 2.5–4.0 | 30–48 u/min |
| Control Fabricator | 220 | 110 | 7 | 4.0–5.0 | 12–18 u/min |

**Pain points:**
- **Fabricator** (90 cr) is the only beam source; 4 steel → 2 beams at 2s/unit is slow relative to its cost. Early game bottleneck.
- **Control Assembler** (160 cr) is the most expensive early machine and produces only 1 control unit per 4 s. Reasonable for late game but the price gate is steep for new players.
- **Generator** (80 cr) powers only 16 m. With 75 machine types across a claim, players need many generators. Power scaling may be a pain point at 50+ machines.
- **Belt Mk I** (10 cr, 240 u/min) is cheap and adequate for Alpha. Belt Mk II/III/IV are referenced in docs but not implemented as separate machines — single belt type. This is a documentation gap.

---

## 4. Tech tree analysis

- **110 techs**, max depth 12. Distribution: 12 at depth 1, 13 at depth 2, then 8–11 per depth.
- **38 unlock techs** (machine gates), **72 bonus tiers** (stacking).
- All 75 machines are covered; no orphans.
- **Starter** is the only auto-unlocked tech. Every other tech requires research data or science packs.
- **Pain points:**
  - The first 3 tiers (depth 1–3) are all research-data gated. There is no "free" early tech beyond starter. Players must mine and craft research data before unlocking anything new. This is fine for Alpha but may feel gated.
  - The bonus tiers are purely incremental (+5% drill, +4% machine speed, etc.). They are "more of the same" rather than novel unlocks. This is the "palette swap" risk: 72 techs that just make numbers bigger.
  - No tech unlocks new sectors, vugs, or mechanics — only machines and passive bonuses. The tech tree is wide (110 nodes) but shallow in novelty.
  - `contract_reward` bonus (+3% per tier) stacks to +24% over 8 tiers. Reasonable.

**Recommendation:** Add 5–10 "mechanic unlock" techs that gate new systems (e.g., "Multi-claim co-op", "Automated claiming", "Blueprint saving", "Drone survey") rather than just machines and numbers. This addresses the "entirely linear without unlocking anything novel" pain point.

---

## 5. Contract economy

- **42 contracts** (7 story + 35 template).
- Story chain: Charter 400 → Cold Forge 900 → Electronics 1200 → Alloy 1600 → Systems 2400 → Research 3200 → Energy 4000.
- Total story reward: 14,700 cr.
- Template contracts: 150–600 cr each, repeatable.

**Pain points:**
- **Reward scaling is steep.** Energy contract (4000 cr) requires 2 solar arrays + 2 fusion cores. Each fusion core needs a reactor core + AI core + battery. The material cost is enormous relative to the reward. A player spending 20 minutes building the fusion chain for 4000 cr may feel underpaid.
- **Template contract rewards are flat.** A 20-ingot delivery (200 cr) and a 1-reactor-core delivery (450 cr) are both single actions. The reward doesn't scale with the production cost of the delivered material.
- **No contract prerequisites beyond the story chain.** Template contracts are all available from the start. This is fine for Alpha but may trivialize the early game.

**Recommendation:** Scale template contract rewards by material value (e.g., reward = 2× material sell price × quantity). Add 5–10 "tiered" template contracts that require specific tech unlocks.

---

## 6. Parallel chains / palette swaps

**Identified palette-swap groups:**

| Group | Machines | Structure | Assessment |
|---|---|---|---|
| Metal smelting | Furnace, Arc Furnace, Refinery, Electrorefinery | ore → ingot, time 3–6 s | **Legitimate** — different speed/efficiency tradeoffs |
| Crushing | Crusher, Sorter, Magnetic Separator, Centrifuge | ore → concentrate, time 2 s | **Moderate swap** — all produce concentrate; differentiation is output ratio |
| Wire drawing | Wire Mill, Wire Drawer | ingot → wire, time 2 s | **Swap** — same function, different throughput |
| Circuit printing | Circuit Assembler, Circuit Etcher | wire+wafer → circuit, time 3 s | **Swap** — same function |
| Control assembly | Control Assembler, Control Fabricator | circuit+steel → control unit, time 4–5 s | **Swap** — same function |
| Assembly | Assembler, Fabricator, all `*_assembler` machines | inputs → component, time 3–8 s | **Structural swap** — every machine is "inputs → output" with different times |
| Rolling | Plate Roller, Pipe Drawer, Rod Mill, Sheet Roller, Foundry | steel/aluminum → component, time 2–4 s | **Moderate swap** — same verb, different materials |
| Drilling | Drill Head Fabricator, Mining Head Fabricator, Fabricator Head Fabricator | steel+components → head, time 4–5 s | **Swap** — same verb, escalating inputs |
| Assembler chain | Motor → Servo → Computer → AI Core → Reactor → Fusion → Quantum → Antimatter | each adds 2–3 inputs, time +1 s | **Legitimate** — clear escalation, each tier unlocks a new system |

**Assessment:** The core problem is that ~60 of the 75 machines follow the identical pattern: "N inputs → M outputs, T seconds, P kW." The only differentiation is the material set and the time/power numbers. This is inherent to a recipe-based factory game, but the *visual* differentiation is also minimal (all use the same `processor.gd` base with a box + glow strip + optional rotor). The Blender `.glb` toppers add variety, but the gameplay loop is identical for every machine.

**Recommendation:** Differentiate machines by:
1. **Unique verbs:** Some machines should transform, filter, or split rather than just "inputs → outputs." (e.g., a Sorter that separates mixed ore into two outputs, a Splitter that divides a belt, a Merger that combines belts.)
2. **Side effects:** Machines that produce waste, heat, or require specific power conditions.
3. **Non-linear recipes:** Machines with multiple outputs, probabilistic yields, or state-dependent behavior.
4. **Visual identity:** Each machine family should have a distinct silhouette (the `.glb` toppers help, but the base box is the same).

---

## 7. Deadlocks

| Scenario | Risk | Mitigation |
|---|---|---|
| Player sells all ore before smelting | Low | Ore is not sellable raw (by design) |
| Player dismantles the starter generator | Medium | 50% refund; player can rebuild with 80 cr if they have iron |
| Player runs out of cargo space mid-factory | Medium | Jettison (I) and vent rock are always available |
| Player locks themselves out of a tech by spending research data on the wrong tech | Low | Tech costs are small; research data is renewable |
| Player travels to a claim with no starter equipment | Low | First-visit beacon places furnace+generator+terminal |
| Host disconnects mid-delivery | Low | Reconnect + migration preserve state |
| Client collects a pickup that the host has already removed | Low | Host validates and sends correction |
| Player places a machine on a claim, travels away, returns | Low | Machines persist in claim snapshots |

**No hard deadlocks found.** The most likely soft-lock is running out of power (dismantling the starter generator without a replacement), but the 50% refund and affordable generator cost make recovery possible.

---

## 8. Novelty gaps

| Tier | What's new | Assessment |
|---|---|---|
| 0 → 1 (starter) | Drill, furnace, fabricator, belt, terminal | Good — teaches the core loop |
| 1 → 2 (Cold Forge) | Crusher, Arc Furnace, Assembler, Sinter Press | Good — comminution + fast steel + frames |
| 2 → 3 (Electronics) | Wire Mill, Circuit Assembler, Control Assembler | Moderate — new materials but same verb |
| 3 → 4 (Alloy) | Refinery, Electrorefinery, Alloy Forge, Foundry | **Swap** — same smelt/roll verbs, new materials |
| 4 → 5 (Systems) | Motor/Sensor/Servo/Computer Assemblers | **Swap** — same assemble verb, new materials |
| 5 → 6 (Research) | Research Lab, Quantum Lab | **Moderate** — new mechanics (research data, science packs) |
| 6 → 7 (Energy) | Solar Foundry, Reactor Foundry | **Swap** — same assemble verb, new materials |
| 7 → 8 (Ship) | Shipyard, Drone Assembler, etc. | **Swap** — same assemble verb, new materials |

**The progression is wide (75 machines) but the verbs are narrow (mine, smelt, crush, assemble, deliver).** After tier 2, every new tier adds materials and machines but rarely a new *mechanic*. The tech tree (110 nodes) is similarly wide-but-shallow in novelty.

**Recommendation:** Add 3–5 machines with genuinely new verbs:
1. **Splitter** — divides a belt into two outputs (logistics verb).
2. **Merger** — combines two belts into one (logistics verb).
3. **Filter** — separates mixed ore on a belt by material (logistics verb).
4. **Sorter** (already exists) — could be upgraded to a multi-output sorter.
5. **Drone** — autonomous pickup carrier (logistics verb).
6. **Blueprint Saver** — saves a machine layout for reuse (meta verb).
7. **Claim Scanner** — reveals claim composition from orbit (exploration verb).

---

## 9. Summary of pain points

1. **Parallel chains are palette swaps.** ~60 machines follow "N inputs → M outputs, T seconds, P kW." Differentiation is only material set and numbers.
2. **Tech tree is wide but shallow.** 110 nodes, but 72 are incremental bonuses. No mechanic unlocks beyond machines.
3. **Contract rewards don't scale with production cost.** Template rewards are flat (150–600 cr) regardless of material value.
4. **Machine cost vs throughput is inconsistent.** Control Assembler (160 cr, 1 unit/4s) vs Crusher (60 cr, 8 units/2s). The assembler is 2.7× more expensive for 1/16th the throughput.
5. **Power scaling.** 120 kW generators at 16 m radius. 50+ machines need 3–4 generators. Not a blocker but a recurring cost.
6. **No deadlocks found.** Recovery paths exist for all soft-lock scenarios.
7. **Novelty drops after tier 2.** Tiers 3–8 add materials and machines but rarely new mechanics.

---

## 10. Recommendations

1. **Add 3–5 logistics machines** (splitter, merger, filter, drone carrier) with genuinely new verbs.
2. **Add 5–10 mechanic-unlock techs** (multi-claim co-op, blueprint saving, drone survey, automated claiming) instead of only incremental bonuses.
3. **Scale contract rewards by material value** (reward = 2× sell price × quantity).
4. **Differentiate machine silhouettes** — the `.glb` toppers help, but the base box is identical. Add family-specific base shapes (cylindrical smelters, conical crushers, flat assemblers).
5. **Add a "Tier 0.5" onboarding** — the starter claim has 6 machines; a guided 5-minute build (mining rig + belt + furnace + fabricator) would teach the loop before the charter contract.
6. **Document the hardcoded vs. data-driven machine split.** Furnace, Fabricator, Mining Rig, Belt, Storage, and Generator are code-defined, not data-driven. This is a legitimate architecture choice but should be documented so content authors know which machines can be added via `recipes.json`.
7. **Add a "machine count" HUD** — show how many machines are on the current claim. Helps players track toward the 50-machine Alpha gate.
EOF
python3 tools/check_docs.py | tail -2