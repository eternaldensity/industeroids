# Alpha Phase 2 — Persistent Claims & Travel

**Status:** Implemented and verified (single-player)
**Goal:** Turn the single starter asteroid into a persistent multi-claim campaign layer: claims keep their voxel edits, machines, terminal, and player return point across travel and save/load.
**Build:** Godot 4.7.2 + Rust GDExtension (`godot-rust` / `gdext`)

---

## 1. What was added

### Three persistent claims
| Claim | Sector | Radius | Mass | Composition | Unlock |
|---|---|---:|---:|---|---:|
| **Cinder Shelf 7** | Cinder Shoal | 18 m | ~61k t | ~16% iron · ~10% ice | Free (starter) |
| **Rustline Vein** | Rustline | 22 m | ~142k t | ~33% iron · ~4% ice | 150 cr |
| **Glass Cryo Pocket** | Glass Belt | 20 m | ~60k t | ~6% iron · ~27% ice | 250 cr |

Composition comes from per-claim ore thresholds in `game/world/claims.gd`:
- Lower `iron_threshold` → more iron veins.
- Lower `ice_threshold` → more ice veins.
- `regolith_depth` controls the soft surface skin.
- Radius, density, and seed are per claim.

### Claim Board (`M`)
- Opens a centered modal listing every claim with sector, tag, description, composition, mass, and status.
- Locked claims show **Unlock N cr**; unlocked claims show **Travel**; the current claim is disabled.
- Opening the board releases the mouse, stops movement, closes build/inventory/terminal UI, and blocks world input.
- `M` / `Esc` close; travel is instant in Alpha Phase 2.

### Persistent claim state
`ClaimManager` snapshots on travel/save and restores on arrival:
- **Voxel edits** (including carved holes and placed/removed material).
- **All machines and belts** with full `Transform3D` and serialized input/output/progress state.
- **Terminal transform** for the landing beacon.
- **Player return position** per claim.
- **Composition and mass** snapshot for the claim board.
- **Unlock status** per campaign.

### Edit-log fix (important)
The old save wrote only all non-air voxels, which meant drilled holes could reappear after load. `VoxelWorld` now maintains an incremental `edit_log` (position → material, including air) populated only after generation. Saves use that delta log, so:
- A carved tunnel stays carved across travel and F5/F9.
- Restored claims regenerate the base rock and replay only the actual edits.

### Landing beacon for new claims
On first arrival at a new claim, a small charter beacon is placed on a flat shelf:
- **Furnace** (basic processing),
- **Starter generator** (120 kW, 16 m),
- **Assay Terminal** (trade + contracts).

The player arrives on the shelf with their suit, tools, cargo, and credits; machines from the previous claim stay behind.

### Save v3
- `version: 3` stores `claims`, `unlocked_claims`, `current_claim`, nested player progression, and tutorial step.
- F5/F9 round-trips every visited claim.
- Old v2 single-claim saves migrate into the starter claim on load.

### HUD/UI
- `M claims` added to the hint bar.
- Claim Board shows live iron/ice percentages and mass for visited claims.
- Existing Suit Cargo Manifest and Assay Terminal remain per-player; claim state is independent.

---

## 2. Verified

| Check | Result |
|---|---|
| Starter claim | 18 m, ~61k t, ~16% iron / ~10% ice |
| Rustline | 22 m, ~142k t, ~33% iron / ~4% ice |
| Glass Cryo | 20 m, ~60k t, ~6% iron / ~27% ice |
| Locked travel | refused until license purchased |
| Unlock cost | Rustline −150 cr; Glass Cryo −250 cr |
| Travel | despawns old claim, loads new asteroid/beacon/player |
| Return travel | original claim edits, machines, and player return point restored |
| Machine persistence | crusher placed on Rustline survives a round trip |
| Edit persistence | carved hole survives travel and save/load |
| Claim Board | `M` opens, 3 rows, current disabled, locked claim shows Unlock |
| Save v3 | current claim, unlocked claims, edits, machines, cargo, credits, contracts restored |
| v2 migration | old single-claim save maps into Cinder Shelf; edits, cargo, credits, terminal restored |

All existing checks remain green (`check_docs.py`, `content_check.py`, `balance_check.py`, unit tests).

---

## 3. Controls

WASD move · mouse look · Space/Ctrl jetpack · hold LMB drill · Q scan · E machine · T terminal · I cargo · **M claim board** · B build · 1–9/0 select machine · R rotate · X dismantle · G/H charges · F5/F9 save/load · Esc close UI.

---

## 4. Next Alpha phases

- **A3 — Co-op:** 2–4 player host-authoritative voxel edits, machine state, and cargo sync.
- **A4 — Art/audio:** machine kits, drill/furnace/belt audio, onboarding polish.
- **A5 — Content scale:** electronics/copper/silicon chain, more contracts and blueprints.
