# Content Pipeline: Hardcoded vs. Data-Driven Machines

## Hardcoded machines (code-defined, not in `recipes.json`)

These machines have bespoke logic and are not registered in `ContentDB`. They cannot be added via `data/content/recipes.json`.

| Machine | Script | Why hardcoded |
|---|---|---|
| Furnace | `furnace.gd` | Multi-material smelting with ice-flux branching; concentrate recipes; power/heat model |
| Fabricator | `fabricator.gd` | Fixed 4 steel → 2 beams recipe; charter item |
| Mining Rig | `mining_rig.gd` | Autonomous voxel drilling; output from asteroid materials |
| Belt Mk I | `belt.gd` | Physical item transport; no recipe |
| Storage | `storage.gd` | Generic item buffer; no recipe |
| Generator | `generator.gd` | Power supply; no recipe |

These 6 are the **core infrastructure** machines. They are always available and never gated by tech or recipes.

## Data-driven machines (processor pipeline)

All other 69 machines extend `processor.gd` and are defined by:
1. A thin script in `game/factory/<name>.gd` setting `machine_type`, `recipe_id`/`recipe_ids`, `power_kw`, `accent_color`, `body_size`.
2. An entry in `game/factory/machine_registry.gd` (COSTS, SCENES, SIZES, ORDER).
3. One or more recipes in `data/content/recipes.json` with `machine` matching the type.
4. A tech in `data/content/techs.json` whose `unlocks` includes the type (optional; starter machines are auto-unlocked).

To add a new data-driven machine:
1. Create `game/factory/<name>.gd` (copy any processor script).
2. Add the machine to `machine_registry.gd` (cost, scene path, size, order).
3. Add recipes to `recipes.json` with `"machine": "<name>"`.
4. Add a tech entry (or add to `starter` unlocks).
5. Run `python3 tools/content_check.py` to validate.

## Validation tools

- `tools/content_check.py` — validates recipe schema, material keys, machine IDs, uniqueness.
- `tools/balance_check.py` — validates cross-chapter constants and formulas.
- `tools/check_docs.py` — validates documentation links and structure.
- `tools/locale_check.py` — validates localization key parity across 9 languages.
EOF
python3 tools/check_docs.py | tail -2