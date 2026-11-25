# Alpha Phase 5 — Copper/Silicon Electronics Scale

**Status:** Implemented and verified
**Goal:** Scale the resource/factory graph beyond the iron–ice–steel spine with copper, silicon, and a three-stage electronics chain.
**Build:** Godot 4.7.2 + Rust GDExtension v4

---

## 1. New resources & claims

| Material | ID | Source | Sell |
|---|---:|---|---:|
| Copper ore | 11 | Rustline-rich veins, some everywhere | raw |
| Silicon ore | 12 | Glass Belt-rich veins, some everywhere | raw |
| Copper ingot | 13 | Furnace: 10 copper ore | 8 cr |
| Silicon wafer | 14 | Furnace: 10 silicon ore → 8 wafer | 10 cr |
| Copper wire | 15 | Wire Mill: 10 copper ingot → 10 wire | 6 cr |
| Circuit | 16 | Circuit Assembler: 8 wire + 4 wafer → 4 circuits | 25 cr |
| Control unit | 17 | Control Assembler: 4 circuits + 2 steel → 1 unit | 120 cr |

Claim compositions now differ across all four ores:

| Claim | Iron | Ice | Copper | Silicon |
|---|---:|---:|---:|---:|
| Cinder Shelf 7 | ~13% | ~8% | ~7.5% | ~6.7% |
| Rustline Vein | ~20% | ~3.6% | ~28% | ~3.6% |
| Glass Cryo Pocket | ~4% | ~14% | ~3.6% | ~25% |

- Per-claim `copper_threshold` / `silicon_threshold` feed the coherent wave-vein generator.
- Values persist in claim snapshots/save v3.
- Mining rigs now output all four ore types; pickups/inventory/scan HUD include them.
- Scanner shader highlights copper (green) and silicon (gold).
- Rust greedy mesher has copper/silicon vertex colors (`industeroids_native_v4.dll`).

## 2. Furnace expansion

- Accepts copper ore and silicon ore alongside iron/concentrate/ice.
- `10 copper ore → 10 copper ingot` (6 s).
- `10 silicon ore → 8 silicon wafer` (6 s).
- Priority: copper → silicon → concentrate → iron when multiple inputs are buffered.

## 3. New machines (3)

| Key/page | Machine | Cost | Power | Cycle | Recipe |
|---|---|---:|---:|---:|---|
| 1 / page 2 | Wire Mill | 70 cr | 40 kW | 2 s | 10 copper ingot → 10 copper wire |
| 2 / page 2 | Circuit Assembler | 110 cr | 80 kW | 3 s | 8 wire + 4 wafer → 4 circuits |
| 3 / page 2 | Control Assembler | 160 cr | 120 kW | 4 s | 4 circuits + 2 steel → 1 control unit |

All use the shared `processor.gd`/`ContentDB` pipeline and MachineKit art/audio.

### Build pagination
- 13 machines now exceed the 1–9/0 bar.
- **Tab** cycles `PAGE 1/2` / `PAGE 2/2`; 1–9/0 select within the current page.
- Page 2 has Wire Mill, Circuit Assembler, Control Assembler.

## 4. Electronics contract

- Unlocks after the Cold Forge contract.
- Deliver **2 control units + 6 circuits** → **+1200 cr**.
- HUD `Electronics` tracker, terminal button, and 10th state-driven tutorial step.
- Host-authoritative in co-op; client deliveries go through crew requests and shared crew state.

## 5. UI expansion

- Suit Cargo Manifest: **17 material slots** (3 columns × 6 rows), copper/silicon/electronics included.
- Assay Terminal: **11 sell rows**, including copper ingot, wafer, wire, circuit, and control unit.
- HUD scanner: `Fe · Ice · Cu · Si · Rock`.
- Larger stats/terminal/inventory panels to fit the expanded content.

## 6. Verified

| Check | Result |
|---|---|
| ContentDB | 7 recipes |
| Furnace | 10 copper → 10 ingot; 10 silicon → 8 wafer |
| Wire Mill | 10 copper ingot → 10 wire |
| Circuit Assembler | 8 wire + 4 wafer → 4 circuits |
| Control Assembler | 4 circuits + 2 steel → 1 unit |
| Build list | all 13 machines place with correct costs |
| Build pages | Tab/page 2 selects Wire Mill; key 2 selects Circuit Assembler |
| Inventory | 17 slots; control unit visible |
| Terminal | 11 sell rows; control unit sellable |
| Electronics contract | 2 units + 6 circuits → +1200 cr, cargo consumed |
| Save/load | electronics state and credits restored |
| Claim profiles | copper/silicon compositions distinct; thresholds persist |
| Rust mesher | v4 DLL loads copper/silicon vertex colors |

All existing checks remain green.

---

## 7. Next

- More electronics breadth (sensors, batteries, motors) and blueprint stamps.
- Additional contracts/recipes and machine tiers.
- A3.4 co-op hardening (terminal purchase authority, rollback, dedicated server).
- Alpha gate content sweep toward 3 sectors / 50 machines / 120 recipes.
