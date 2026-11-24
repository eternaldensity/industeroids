# 11 — Numbers Audit

**Status:** Review artifact for v0.1
**Purpose:** Single source of truth for cross-chapter constants, formulas, and corrections after the first full draft.

> This is not a balance spreadsheet. It is a consistency audit: the numbers here are the ones the spec promises, and any change must be propagated to the referenced chapters.

---

## 1. Core constants

| Constant | Value | Used in | Notes |
|---|---|---|---|
| Resource unit (u) | **50 kg** solid; 1 m³ fluid | 02, 03, 04, 05, 06, 99 | 20 u = 1 t |
| Player cargo | 100 u (5 t); 200 u upgraded | 03 | Movement penalty at load |
| Hand drill | 120 u/min; 2 kW; 1 kW heat | 03, 04 | 6 t/min |
| Cutter | 240 u/min | 03 | Precision |
| Thermal lance | 720 u/min | 03 | Hard rock |
| Shaped charge | 2,000 u instant; 2 m radius | 03 | Controlled collapse |
| Mining rig | 600 u/min; 25 kW; 15 kW heat | 03, 04 | First automation |
| Bore rig | 1,800 u/min; 120 kW; 80 kW heat | 03, 04 | Deep shafts |
| Muncher | 4,800 u/min; 500 kW; 300 kW heat | 04 | Deployable bulk |
| Asteroid muncher | 12,000 u/min; 2 MW; 1.2 MW heat | 03, 04 | Endgame |
| Belt Mk I | 240 u/min; 2 m/s; 2 u/m | 04, 05 | 15 t/min |
| Belt Mk II | 720 u/min; 4 m/s; 3 u/m | 04, 05 | 36 t/min |
| Belt Mk III | 1,800 u/min; 6 m/s; 5 u/m | 04, 05 | 90 t/min |
| Belt Mk IV | 3,600 u/min; 8 m/s; 7.5 u/m | 04, 05 | 180 t/min |
| Pipe Mk I / II | 120 / 360 m³/min | 04, 05 | Six fluids |
| Furnace | 100 u/min; 60 kW; 40 kW heat | 03, 04 | 20 ingot/12 s |
| Arc furnace | 300 u/min; 150 kW; 100 kW heat | 04 | Alloys |
| Crusher | 600 u/min; 15 kW; 10 kW heat | 04 | Ore → concentrate |
| Assembler | 120 u/min; 40 kW; 25 kW heat | 04 | Components |
| Fabricator | 60 u/min; 250 kW; 150 kW heat | 04 | Systems |
| Fission reactor | 500 kW; 600 kW heat | 04 | Workhorse |
| Fusion reactor | 50 MW; 55 MW heat | 04 | Endgame |
| Radiator | 5 kW/m² at 400 K | 03, 04 | `Q = 5 × (T/400)^4` |
| Drone (light) | 20 u; 30 m/s; 500 m | 05 | Physical agent |
| Hauler | 20,000 u; 1.5 km/s | 05 | Inter-asteroid |
| Mass driver | 1,000 u/shot; 5 min; 5 MW | 05 | Bulk orbit |
| Local station | 4 slots; 5,000 u/slot; 60 kW | 05 | Supply/demand |
| Orbital depot | 12 slots; 50,000 u/slot; 500 kW | 05 | Endgame |
| Claim classes | D 2k–4k u; C 8k–20k; B 30k–80k; A 100k–200k | 02, 06 | Finite |
| Campaign | 40–80 h; 8 charters; 6 sectors | 00, 01, 06, 08 | 3 endings |
| Content | 150 items; 75 machines; 245 recipes; 110 techs | 04, 08 | Envelope |
| Co-op | 1–4 players | 00, 07, 09 | Host authority |
| Engine | Godot 4.5+ with C++ GDExtension | 09, 10 | Forward+ |
| Perf | 1080p60 min; 1440p60 rec; 800p40–60 Deck | 09, 10 | Budgets |

---

## 2. Formulas

### 2.1 Throughput
```
machine_output_per_min = output_qty × machine_speed × 60 / recipe_time_s
belt_throughput_per_min = speed_m_s × density_u_per_m × 60
```
Examples:
- Furnace: 20 × 1.0 × 60 / 12 = **100 u/min**.
- Belt Mk I: 2.0 × 2 × 60 = **240 u/min**.
- Belt Mk IV: 8.0 × 7.5 × 60 = **3,600 u/min**.

### 2.2 Power and overclock
```
P(clock) = P100 × (clock/100)^1.35
heat ≈ P × heat_factor (0.8–1.0)
idle = 2% of P100
```
At 50% clock: power ≈ 0.392 × P100; output 0.5× → 0.784 power per item.
At 250%: power ≈ 3.36 × P100; output 2.5× → 1.34 power per item.

### 2.3 Heat
```
Q_rad = 5 kW/m² × (T_rad/400 K)^4 × cleanliness
```
- 400 K: 5 kW/m².
- 600 K: 25.3 kW/m².
- 800 K: 80 kW/m².

### 2.4 Mass and spin
```
M = Σ(voxel_volume × density) + Σ(module mass)
L = Iω
ω' = Iω / I'          (no external torque)
a = ω²r              (spin "gravity")
Δv = F × t / M
```
- 2 rpm at 30 m → 1.32 m/s² (0.13 g).
- 5 rpm at 30 m → 8.22 m/s² (0.84 g).

### 2.5 Economy
```
net = revenue − (lease + fuel + wages + maintenance + insurance + fines)
CM = floor(exported_value / 100,000) + 2 × claims_completed + story_bonus
price_index' = price_index − 0.005 × (units_sold / 1,000), recovering 1%/day
```
- Starting lien: 50,000 cr at 1%/week.
- Claim lease: 2,000 cr/day.
- Fuel: 80 cr/u.
- Crew: 500 cr/day each.
- Maintenance: 1% asset value/day.
- Insurance: 2% cargo value.

---

## 3. Cross-chapter checks

| Check | Result | Notes |
|---|---|---|
| 1 u = 50 kg everywhere | Pass | 02, 03, 04, 05, 06, 99 |
| 20 u = 1 t | Pass | 02 |
| Belts 240/720/1,800/3,600 | Pass | 04, 05, README |
| Hand drill 120 u/min | Pass | 03, 04 |
| Mining rig 600 u/min | Pass | 03, 04, 05 |
| Furnace 100 u/min | Pass | 04; example uses 6 furnaces |
| Arc furnace 300 u/min | Pass | 04; example uses 1 |
| Reference chain power 740 kW | Pass | 04 |
| Reference chain heat 475 kW / 95 m² | Pass | 04 |
| Anchor load 0.2 kN total | Pass | 03 |
| Shaped charge 2 m radius / 2,000 u | Pass | 03 |
| Asteroid muncher 12,000 u / 2 MW | Pass | 03, 04 |
| Pump Mk I/II 120/360 m³/min | Pass | 05 |
| Machine count 74 base / 75 variants | Pass | 08 |
| First orbital infrastructure 18–28 h | Pass | 01, 06, research synthesis |
| Campaign 40–80 h | Pass | 00, 01, 06, 08 |
| Content 150/75/245/110 | Pass | 04, 08 |
| Co-op 1–4 | Pass | 00, 07, 09 |

---

## 4. Corrections made during review

1. **Furnace row in the construction example** — clarified that one furnace is 100 u/min and a 600 u/min line needs six, not one "300 u/min smelter."
2. **Anchor load example** — corrected from 0.4 kN/anchor to ~0.05 kN/anchor (0.2 kN total) at 0.5 rpm/12 m.
3. **Arc furnace count** — corrected from 2 × 150 u/min to 1 × 300 u/min, matching the machine table.
4. **Reference-chain power/heat** — corrected from 840 kW/425 kW to 740 kW/475 kW; radiator area 95 m².
5. **Asteroid muncher** — corrected from 4,800 u/min/500 kW to 12,000 u/min/2 MW to match the industry table.
6. **Shaped charge radius** — corrected from 4 m to 2 m to match 2,000 u removal.
7. **Pump throughput** — changed to Mk I/II 120/360 m³/min to match pipes.
8. **Machine count** — logistics/storage is 16, total 74 base / 75 with variants.
9. **First orbital infrastructure pacing** — moved from 8–15 h to 18–28 h to match the charter table.
10. **"60 u/min" HUD example** — changed to 120 u/min to match the hand drill.

---

## 5. Tunable knobs (not locked)

These are expected to change in playtesting; they are not design identity:

- Ore budget per claim class.
- Recipe times and output quantities.
- Power/heat per machine.
- Belt/pipe rates.
- Market base prices and elasticity.
- Operating costs and rewards.
- Tech costs and research data rates.
- Structural stress thresholds and warning times.
- Offline cap (8 h) and holding output (5–10%).
- Charter Mark formula and doctrine costs.
- Content counts within the envelope.

Changes to these require updating the relevant chapter and this audit.

---

## 6. Validation plan

- **Data validation:** Python tool checks IDs, recipe references, cycles, localization keys, and cost/rate sanity.
- **Simulation tests:** build the reference chain, assert 300 u/min alloy, 740 kW, 475 kW heat.
- **Golden seeds:** 100 asteroid seeds; assert ore budget, navigability, vugs, performance.
- **Playtests:** first-hour rates, build times, economy; adjust tunables.
- **Telemetry (opt-in):** actual production, bottlenecks, deaths, charter choices, drop-off.

---

## 7. Acceptance criteria

- [ ] Every constant in §1 matches its referenced chapter.
- [ ] Reference chains produce the stated output within ±5% in simulation.
- [ ] A player can compute a basic chain from in-game numbers.
- [ ] No chapter uses a conflicting unit or belt rate.
- [ ] Tunable changes are documented in the changelog.
- [ ] `tools/check_docs.py` passes.

*This audit is intentionally dry. The game should not be.*
