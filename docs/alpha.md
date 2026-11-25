# Alpha Phase 1 — Cold Forge

**Status:** Implemented and verified (single-player)
**Goal:** Extend the vertical-slice factory from direct smelting into the first comminution and component tier, with data-driven recipes ready for Alpha content scale.
**Build:** Godot 4.7.2 + Rust GDExtension (`godot-rust` / `gdext`)
**Last updated:** 2026-11-25

---

## 1. What was added

### Data-driven recipe foundation
- `data/content/recipes.json` authors the new processor recipes.
- `ContentDB` autoload loads and converts string material keys to runtime integer IDs, validates references, and prints `ContentDB: loaded N recipes`.
- `tools/content_check.py` validates the JSON independently (known materials/machines, positive times, quantities, input/output shape).

### New machines (4)
| Key | Machine | Cost | Power | Cycle | Recipe | Visual |
|---|---|---:|---:|---:|---|---|
| 7 | **Crusher** | 60 cr | 15 kW | 2 s | 10 iron ore → 8 iron concentrate | brown body, spinning crusher rotor |
| 8 | **Arc Furnace** | 150 cr | 150 kW | 4 s | 10 concentrate + 5 ice → 12 steel | orange body, intense glow strip |
| 9 | **Assembler** | 120 cr | 40 kW | 3 s | 4 steel + 2 ingot → 1 machine frame | teal body, fast rotor |
| 0 | **Sinter Press** | 50 cr | 20 kW | 2 s | 4 basalt + 4 regolith → 2 regolith bricks | tan body, glow strip |

All four use the shared `processor.gd` runtime: recipe lookup, multi-input/multi-output inventories, power proximity gating, visual progress telemetry, `accepts`/`add_input`/`pull_one`, and `serialize`/`restore`.

### Furnace upgrade
- Now accepts **iron concentrate** in addition to iron ore and ice.
- `10 concentrate + 5 ice → 10 steel` (6 s).
- `10 concentrate → 14 ingot` (6 s).
- Concentrate is prioritised over raw iron when both are buffered.
- Existing direct recipes remain: `10 iron + 5 ice → 8 steel`, `10 iron → 10 ingot`.

### New materials (3)
| ID | Material | Sell price | Role |
|---:|---|---:|---|
| 8 | Iron concentrate | 3 cr/u | Crusher output; furnace/arc-furnace feed |
| 9 | Machine frame | 80 cr/u | Assembler output; Cold Forge contract cargo |
| 10 | Regolith brick | 2 cr/u | Sinter Press output; low-value waste-rock product |

`basalt` and `regolith` now have a productive sink instead of only being vented.

### Cold Forge contract
- Unlocks after the 6-beam charter contract.
- Requires **4 machine frames + 6 steel beams**.
- Pays **900 cr**.
- Terminal button shows `Cold Forge: 2/4 frames · 4/6 beams (+900 cr)` and enables only when both requirements are met.
- HUD `ForgeLabel` tracks progress from normal cargo changes.
- Completion persists in save v2 (`forge_complete`).

### UI and controls
- Build mode now supports **10 machines**: keys `1–9` and `0`.
- Suit Cargo Manifest expands to **10 material slots** (4 rows × 3 columns), including concentrate, frames, and bricks.
- Assay Terminal expands to **6 sell rows** with the same per-material SpinBox + Sell/All controls.
- Tutorial adds a **9th state-driven step** for the Cold Forge chain.
- In-world look-at panel displays each processor's data-driven recipe summary.

---

## 2. Verified

| Check | Result |
|---|---|
| ContentDB load | 4 recipes loaded; content checker OK |
| Crusher | 10 iron → 8 concentrate in 2 s |
| Furnace + concentrate + ice | 10 concentrate + 5 ice → 10 steel |
| Furnace + concentrate, no ice | 10 concentrate → 14 ingot |
| Arc Furnace | 10 concentrate + 5 ice → 12 steel in 4 s |
| Assembler | 4 steel + 2 ingot → 1 frame in 3 s |
| Sinter Press | 4 basalt + 4 regolith → 2 bricks in 2 s |
| Build mode | all 10 machines place, spend correct credits, valid on flat/uneven rock |
| Cold Forge | locked before charter; 4 frames + 6 beams → +900 cr and consumes cargo |
| Inventory | 10 slots, frame/brick counts visible |
| Terminal | 6 sell rows, frame/brick/concentrate sellable |
| Save/load | processor inventories, progress, and forge completion restored |
| UI render | inventory and terminal fit at 1920×1080 with all rows/slots |

Existing checks also pass: `tools/check_docs.py` (22 files), `tools/balance_check.py` (38/38, including the Cold Forge rates), `tools/content_check.py` (4 recipes), 8/8 unit tests.

---

## 3. Current loop

```text
Scan / drill iron + ice
    ↓
Furnace: direct ingots/steel  ── or ──  Crusher → concentrate → Furnace / Arc Furnace
    ↓
Fabricator: steel → beams         Assembler: steel + ingot → frames
    ↓
Charter contract: 6 beams → +400 cr
    ↓
Cold Forge contract: 4 frames + 6 beams → +900 cr
    ↓
Sinter Press: basalt + regolith → bricks (waste-rock sink)
```

## 4. Controls

WASD move · mouse look · Space/Ctrl jetpack · hold LMB drill · Q scan · E machine interact · T terminal · I cargo · B build · **1–9/0 select machine** · R rotate · X dismantle · G/H charges · F5/F9 save/load · Esc close UI.

---

## 5. Next Alpha phases

- **A2 — Claims & sectors:** multiple persistent claim asteroids, claim board/travel, per-claim save state, new ore profiles.
- **A3 — Co-op:** 2–4 player host-authoritative voxel edits, machine state, and cargo sync.
- **A4 — Art/audio:** machine kits, drill/furnace/belt audio, onboarding polish.
- **A5 — Content scale:** crusher/arc-furnace/assembler variants, copper/silicon/electronics chain, more contracts and blueprints.
