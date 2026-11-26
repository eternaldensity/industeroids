# 11 — Numbers Audit

**Status:** Review & Vertical Slice Alignment artifact for v0.2
**Purpose:** Single source of truth for cross-chapter constants, formulas, vertical-slice proven metrics, and corrections.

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
| Content | 150 items; 75 machines; 310 recipes; 110 techs | 04, 08 | Envelope |
| Co-op | 1–4 players | 00, 07, 09 | Host authority |
| Engine | Godot 4.5+ (validated on Godot 4.7.2) with Rust GDExtension (`gdext` 0.5.6; C++ fallback) | 09, 10 | Forward+ |
| Perf | 1080p60 min; 1440p60 rec; 800p40–60 Deck | 09, 10 | Budgets |

### 1.1 Vertical Slice starter-claim constants (implemented in `game/`)

| Constant | Value | Script / Resource | Notes |
|---|---|---|---|
| Starter asteroid | `18.0 m` radius; `1.0 m` voxel; `32` bricks; `24,405` voxels; **`61,013 t`** | `voxel_world.gd` | Composition: 54.4% basalt, 18.9% regolith, 16.4% iron, 10.4% ice |
| Material hardness | Regolith `0.6` · Ice `0.9` · Basalt `1.0` · Iron `1.6` | `voxel_world.gd` | `drill_progress += (drill_power / hardness) * delta` |
| Hand drill tiers | Mk I: `3.5 m`, power `1.0` · Mk II: `5.0 m`, power `2.0` · Mk III: `6.5 m`, power `4.0` | `player.gd` | `50 cr` per upgrade at Assay Terminal |
| Demolition charge | `4.0 m` blast radius; `8.0 m` plant range (`G`); remote detonate (`H`); `10 cr` | `player.gd`, `charge.gd` | Start with 2; removes ~263 t and scatters 10–15 pickups |
| Sub-surface scanner | `30.0 m` radius (`Hold Q`); `0.12×` passive tint; `+1.8×` active ore glow | `asteroid.gdshader`, `player.gd` | Attack `3.0/s`, decay `1.5/s`; O(1) incremental material counts |
| Physical pickup | `0.35 m` cube; `4.5 m` magnet range (`9 m/s`); `1.4 m` collect range; `120 s` life | `pickup.gd` | Stays on ground when suit cargo (`200 u`) is full |
| Suit cargo & manifest | `200 u` cap; 7 material slots (`I`); `Jettison 1`, `Jettison stack`, `Vent all rock` | `player.gd`, `materials.gd` | Tracks ingot, steel, beam, iron, ice, basalt, regolith |
| Starter furnace | `6.0 s` cycle (`10 Hz` tick); `10 iron → 10 ingot` OR `10 iron + 5 ice → 8 steel` | `furnace.gd` | Pre-loaded with 10 iron; requires generator within `16.0 m` |
| Fabricator | `4.0 s` cycle (`10 Hz` tick); `4 steel → 2 steel beams` | `fabricator.gd` | Rotor spins `0.2 → 2.4 rad/s`; requires generator within `16.0 m` |
| Mining rig | `1.0 s` cycle; scans `6.0 m` down; drills `2.2 m` pocket; outputs only iron/ice | `mining_rig.gd` | Auto-filters basalt/regolith; requires generator within `16.0 m` |
| Starter generator | `120 kW` output; `16.0 m` proximity power field | `generator.gd`, `machine_power.gd` | One starter generator pre-placed on shelf |
| Belt Mk I | `240 u/min` (`0.25 s` pull, `2.0 m/s`, `4.0 m` length); preserves `mat` ID | `belt.gd` | Pulls via `pull_one()`, deposits only if `accepts(mat)` |
| Buildable costs | Furnace `40` · Rig `70` · Belt `10` · Storage `20` · Generator `80` · Fabricator `90 cr` | `player.gd` | Keys `1–6` in Build Mode (`B`); `X` dismantle refunds **50%** |
| Terminal prices | Iron Ingot `5 cr/u` · Steel `12 cr/u` · Steel Beam `30 cr/u` · Raw ore/rock `0 cr` | `materials.gd`, `player.gd` | Per-row quantity `SpinBox` + `Sell` + `All` |
| Charter contract | Deliver `6` steel beams → **`+400 cr`** reward | `player.gd`, `tutorial.gd` | Accepts partial or full deliveries; surplus beams kept |
| Crusher | `60 cr`; `15 kW`; `2.0 s`; `10 iron ore → 8 concentrate` | `crusher.gd`, `recipes.json` | Power-gated proximity; data-driven processor |
| Arc Furnace | `150 cr`; `4.0 s`; `10 concentrate + 5 ice → 12 steel` | `arc_furnace.gd`, `recipes.json` | Fast fluxed-steel tier |
| Assembler | `120 cr`; `40 kW`; `3.0 s`; `4 steel + 2 ingot → 1 frame` | `assembler.gd`, `recipes.json` | Component commodity for Cold Forge |
| Sinter Press | `50 cr`; `20 kW`; `2.0 s`; `4 basalt + 4 regolith → 2 bricks` | `sinter_press.gd`, `recipes.json` | Waste-rock sink |
| Furnace concentrate | `10 conc + 5 ice → 10 steel`; `10 conc → 14 ingot` | `furnace.gd` | Concentrate prioritised over raw ore |
| New material prices | concentrate `3`; frame `80`; brick `2 cr/u` | `materials.gd` | Frame is highest-value component |
| Cold Forge contract | `4 frames + 6 beams → +900 cr` | `player.gd` | Unlocks after 6-beam charter |
| Persistent claims | Cinder 18 m/61k t; Rustline 22 m/142k t; Glass 20 m/60k t | `claims.gd`, `claim_manager.gd` | 3 live claim profiles with distinct ore thresholds |
| Claim unlock fees | Cinder free; Rustline `150 cr`; Glass `250 cr` | `claims.gd` | One-time campaign unlock |
| Claim save | v3: per-claim edits, machines, terminal, player return point | `claim_manager.gd`, `save_manager.gd` | V2 saves migrate to starter claim |
| Co-op session | Host/join on `7777`; up to 4 peers | `network_manager.gd` | ENet, host-authoritative |
| Co-op transforms | 20 Hz | `network_manager.gd` | Remote proxies interpolate |
| Voxel edit batches | 10 Hz | `network_manager.gd` | Host applies/relays; includes air |
| Machine state snapshots | 4 Hz | `network_manager.gd` | Host serializes input/output/progress/power |
| Shared pickups | Host-authoritative spawn/collect | `network_manager.gd`, `pickup.gd` | First valid collector wins |
| Shared charges | Host-authoritative place/detonate | `network_manager.gd`, `player.gd` | H on any peer detonates session charges |
| Belt visuals | 4 Hz item positions | `network_manager.gd`, `belt.gd` | Clients freeze simulation but render items |
| Audio set | 11 procedural WAVs, 22,050 Hz mono | `tools/gen_audio.py`, `audio_manager.gd` | Ambience + 3 loops + 7 one-shots |
| Audio loops | 1 s belt, 2 s drill, 3 s furnace, 12 s ambience | `audio_manager.gd` | Roughly; looped in-engine |
| Machine status lights | 1 per machine | `machine_kit.gd` | Accent-coded by family |
| Crew bank sync | 5 Hz / on change | `network_manager.gd` | Host-owned shared wallet |
| Contract sync | 5 Hz / on change | `network_manager.gd` | Shared charter/forge state |
| Client edit validation | ≤16 m, ≤512 edits/batch | `network_manager.gd` | Basic host-side range/size check |
| Client build validation | ≤14 m; shared-bank cost | `network_manager.gd` | Host checks cost/range |
| Electronics chain | Furnace Cu/Si; Wire 300/min; Circuits 80/min; Control 15/min | `furnace.gd`, `processor.gd`, `recipes.json` | 7 data recipes |
| Electronics contract | 2 control units + 6 circuits → 1200 cr | `player.gd` | After Cold Forge |
| Items / materials | 150 | `materials.gd` | incl. 4 ore types + 12 T3/T4 systems |
| Contracts | 42 (7 story + 35 templates) | `contract_manager.gd` | `L` board |
| Techs | 110 | `techs.json` | 38 unlocks + 72 bonus tiers |
| Achievements | 50 | `achievements.json` | base + advanced tiers |
| Archetypes | 6 (cinder, metallic, icy, stony, carbonaceous, hollow) | `claims.gd`, `voxel_world.gd` | hollow carves a void core |
| Vugs | per-claim 2–4 procedural ore pockets | `voxel_world.gd` | deterministic from seed |
| Tech bonuses | drill power/range, machine speed, sell price, cargo capacity | `tech_tree.gd`, `player.gd`, `processor.gd` | stacking tiers |
| Claim compositions | 7 sectors: Cinder, Rustline, Glass, Storm, Abyssal, Nickel Belt, Carbon Deep | `claims.gd`, `voxel_world.gd` | Fe/Ice/Cu/Si/Ni/Al/Quartz/C % |
| Recipes | 245 data-driven | `data/content/recipes.json` | content_check.py |
| Crew wallet authority | host-owned; requests for buy/upgrade/charge/sell | `network_manager.gd` | Sell clamps 1–200 |
| Peer cargo authority | clamped snapshots, sell/deposit/collect/jettison/contract validation | `network_manager.gd` | First snapshot is trusted; host updates after |
| Co-op errors | rejected edit → 3 s ack timeout → client rollback; connect timeout 8 s; 5 reconnect attempts | `network_manager.gd` | Reliable RPC channel |
| Pickup validation | 1–32 units, 25 m spawn, 6 m collect, ≤20/s | `network_manager.gd` | Material must exist in `Materials.NAMES` |
| Save recovery | temp → backup → main; backup fallback | `save_manager.gd` | Atomic rename |
| Co-op rate limits | edits 50/s; build 5/s; interactions 6–10/s; contracts 1–2/s | `network_manager.gd` | Basic token-bucket timing |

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
