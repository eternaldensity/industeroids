# Beta Systems Pass

**Status:** Implemented and verified

## Tech tree

- `data/content/techs.json` defines 110 techs with costs in research data / science packs, prerequisites, and machine unlocks.
- `TechTree` autoload gates the build list: only machines unlocked by researched techs are buildable.
- `J` opens the Research panel; research consumes cargo and persists through save/load.
- Research is single-player/offline for now; co-op uses the host's tech state in the session snapshot.

## Achievements UI

- `K` opens the achievement list (14 entries, unlocked marked).

## Achievements

- `data/content/achievements.json` defines 50 achievements (ore, sales, contracts, builders, bank, drill, cargo, claims, techs, machine types).
- `Achievements` autoload checks state twice per second, fires a HUD toast, and persists unlocks.
- Save/load carries the unlocked set.

## Contract board

- `data/content/contracts.json` defines 35 template contracts.
- `L` opens the contract board; delivery consumes cargo and awards credits; state persists.

## Art and viewmodels

- `tools/gen_models.py` generates 14 Blender 5.3 `.glb` assets: first-person multi-tool viewmodel, EVA prospector, and 12 modular machine mechanism toppers.
- `game/factory/model_loader.gd` caches and instantiates GLBs at runtime via `GLTFDocument` (no .import dependency).
- `MachineKit.decorate_processor` binds Blender mechanism sub-nodes (`Rotor`, `SecondaryRotor`, `Reciprocator`, `Oscillator`) to all 75 processors.
- `ToolViewmodel` adds idle breathing, stride bob, mouse sway, jetpack lag, drill spin/percussion, scanner fold-out, build projector, and cutting beam FX.
- `RemotePlayer` uses the EVA suit model with stride animation.

## Localization pipeline

- `data/localization/en.csv` plus 8 language CSVs (de, fr, es, pt, ru, zh, ja, ko) with key parity.
- `tools/locale_check.py` validates duplicate/missing/extra/empty keys across all 9 locales (41 keys).
- `Localization` autoload reads the CSVs at runtime, registers `Translation`s, and selects the OS language.
- Panel titles are wired with `tr()`; broader string coverage remains a follow-up.

## Recipe book

- `R` opens a scrollable, filterable catalog of all 310 recipes (by machine + search).

## UI extraction

- Claim board and crew session panels extracted to `game/ui/claim_board_panel.gd` and `game/ui/coop_panel.gd`.
- `player.gd` now composes: inventory, terminal, tech, claim board, and crew panels.

## Content

- Materials: **150** (launch target reached).
- Machines: **87** (Beta target 75 exceeded).
- Recipes: **310** (target 245).
- Sectors: **8** with 6 asteroid archetypes and procedural vug pockets.
- Contracts: **42** (7 story + 35 data-driven template contracts via the `L` board).

## Verified

- Godot headless boot: clean.
- Content check: 310 recipes OK.
- Locale check: 9 locales, 20 keys OK.
- Balance: 44/44; unit tests 8/8.
- Single-player `SINGLEPLAYER_OK`; co-op `COOP_SMOKE_OK`; soak `SOAK_OK`.
- Tech tree unlock and save/load verified.
- Contracts (Alloy/Systems) verified.
