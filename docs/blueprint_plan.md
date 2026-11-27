# Blueprint System Plan

**Status:** Plan (not yet implemented)
**Goal:** Reduce build tedium and enable large-scale factory evolution through three progressively unlocked blueprint capabilities.

---

## 1. The three problems

| Problem | Pain | When it appears | Unlock stage |
|---|---|---|---|
| **A. Repeating common builds** | The player hand-builds the same 4-machine ore line 10 times | Early (after Cold Forge) | Stage 1 |
| **B. Homogeneous repeated sections** | The player places 50 identical lines one by one | Mid (after Electronics) | Stage 2 |
| **C. Upgrading base sections** | The player must manually replace a machine in 20 identical lines | Late (after Research) | Stage 3 |

These problems appear at different times and have different solutions. Solving them with a single "blueprint" feature would either be too complex too early or too limited too late.

---

## 2. Stage 1: Blueprint Capture (after Cold Forge, ~stage 4)

### 2.0 Selection UX (jetpack-aware)

The player builds in 3D on a rotating asteroid. A flat 2D selection box or a
single "aim and capture" sphere does not work: the player cannot see what is
behind them, machines are at different elevations, and jetpack movement makes
precision aiming difficult. The selection system must be **visible, editable,
and jetpack-friendly**.

#### 2.0.1 Selection volume (aim-anchored)

- A translucent sphere follows the aim point (raycast hit on the asteroid surface).
- Radius adjustable: **scroll wheel** (±1 m, range 2–20 m), or `+`/`-` keys.
- The sphere is always visible in capture mode, even through walls (no occlusion).
- Machines inside the volume are **highlighted** (green emission + pulsing outline).
- Machines outside are dimmed slightly so the selection is unambiguous.
- A wireframe outline on the sphere itself makes the boundary clear at all angles.

#### 2.0.2 Machine-by-machine toggle (precision)

- **LMB click** on any machine toggles it in/out of the selection, regardless of
  whether it is inside the volume.
- Selected machines get a **green highlight** (emission + outline).
- Deselected machines revert to normal.
- This lets the player fly around with the jetpack and "paint" machines one by
  one, or remove individual machines from a volume selection.

#### 2.0.3 Paint mode (jetpack-friendly)

- Hold **Shift** while in capture mode to enter paint mode.
- In paint mode, the selection volume is **anchored to the player** (not the aim
  point). As the player flies around with the jetpack, any machine that enters
  the volume is automatically added to the selection.
- This is the primary jetpack workflow: fly through a build, painting machines
  as you pass. The volume follows you; you don't need to aim precisely.
- Release Shift to return to aim-anchored mode.

#### 2.0.4 Selection HUD

A compact panel (bottom-right, always visible in capture mode) shows:
- **Selected count** and **total cost** (credits).
- **Machine type breakdown** (e.g., "3× Furnace, 2× Belt, 1× Fabricator").
- **Keybindings:**
  - `LMB` — toggle machine
  - `Scroll` — adjust radius
  - `Shift` — paint mode (volume follows player)
  - `C` — clear selection
  - `I` — invert selection
  - `Enter` — confirm capture
  - `Esc` — cancel

#### 2.0.5 Editing the selection

- **`C`** — clear all selected machines.
- **`I`** — invert (select all machines in the volume that aren't selected, deselect selected ones).
- **`Delete`** — remove the last-toggled machine from the selection.
- **`1–9`** — quick-radius presets (2 m, 4 m, 6 m, 8 m, 10 m, 12 m, 15 m, 18 m, 20 m).

#### 2.0.6 Preview and confirmation

- Before confirming, a **ghost preview** shows the blueprint at the target placement position (same as placement preview).
- The player can rotate the preview with `R` (same as build mode).
- `Enter` confirms and creates the blueprint item.
- `Esc` cancels without creating.

#### 2.0.7 Visual feedback summary

| State | Visual |
|---|---|
| Machine in selection volume (not selected) | Dimmed 30% opacity |
| Machine selected | Green emission + pulsing outline |
| Machine toggled out (explicitly deselected) | Red outline (briefly, then normal) |
| Selection volume boundary | Translucent green sphere with wireframe |
| Paint mode active | Sphere anchored to player, pulsing faster |

#### 2.0.8 Jetpack considerations

- The selection volume does **not** move with the camera. It stays anchored to the aim point (or player in paint mode). This prevents accidental deselection when looking around.
- The player can fly freely while in capture mode. The volume stays put.
- Machines that move (belts, moving parts) are captured at their current transform.
- The HUD panel is anchored to the screen (not the world) so it's always readable.


### 2.1 Unlock
- **Tech ID:** `mech_blueprint_capture`
- **Cost:** 4 science packs
- **Prereqs:** `computers`
- **Unlocks:** Blueprint Saver machine (new, 250 cr, 40 kW)

### 2.2 Mechanic
- Player aims at a cluster of machines and presses a "capture" key (e.g., `P` in build mode).
- The Blueprint Saver records the relative positions, types, and rotations of all machines within a 10 m radius.
- The blueprint is saved as a named item in the player's inventory (e.g., "Ore Line v1").
- Player can place the blueprint from inventory: it spawns all machines at the target position with correct offsets.
- Blueprint placement costs the sum of machine costs (or a discount for bulk).
- Blueprints are stored in save data and claim snapshots.

### 2.3 What it solves
- **Problem A:** Build a standard 4-machine line once, capture it, place it 10 times.
- **Problem B (partially):** Faster than hand-placing, but still one-at-a-time.

### 2.4 What it does NOT solve
- Grid stamping (Stage 2).
- Upgrading existing instances (Stage 3).
- Blueprints are static snapshots; changes to the original don't propagate.

### 2.5 Data model
```
Blueprint {
    id: String
    name: String
    version: int
    machines: [
        { type: String, offset: Vector3, rotation: float, recipe_override: String? }
    ]
    cost: int  # sum of machine costs
    created_at: String  # timestamp
}
```

### 2.6 Verification
- Capture a 4-machine layout, place it 3 times, verify all machines spawn with correct offsets and types.
- Verify blueprint persists across save/load and claim travel.

---

## 3. Stage 2: Grid Stamp (after Electronics, ~stage 6)

### 3.1 Unlock
- **Tech ID:** `mech_grid_stamp`
- **Cost:** 4 science packs
- **Prereqs:** `mech_blueprint_capture`
- **Unlocks:** Grid Stamp mode (no new machine; extends Blueprint Saver)

### 3.2 Mechanic
- When placing a blueprint, the player can enter "stamp mode" (hold Shift while placing).
- In stamp mode, the player drags a rectangle on the asteroid surface. The blueprint is placed at every grid cell within the rectangle, spaced by the blueprint's bounding box.
- A preview shows ghost machines at each stamp position.
- Stamp count is limited by available credits and cargo (machine costs).
- Stamp mode respects terrain (won't place on steep slopes or inside solid rock).

### 3.3 What it solves
- **Problem B:** Place 50 identical lines in a 5×10 grid with one drag.
- **Problem A (fully):** Common builds are now trivial to repeat.

### 3.4 What it does NOT solve
- Upgrading existing instances (Stage 3).
- Blueprints are still static snapshots.

### 3.5 Verification
- Stamp a 3×3 grid of a 2-machine blueprint. Verify 18 machines spawn with correct spacing.
- Verify terrain rejection (steep slope → no placement).
- Verify credit deduction matches placed count.

---

## 4. Stage 3: Blueprint Versioning & Upgrade (after Research, ~stage 12)

### 4.1 Unlock
- **Tech ID:** `mech_blueprint_upgrade`
- **Cost:** 8 science packs
- **Prereqs:** `mech_grid_stamp`, `research`
- **Unlocks:** Blueprint Versioning system (no new machine)

### 4.2 Mechanic

#### 4.2.1 Versioning
- When a blueprint is modified (machines added/removed/replaced), saving it creates a new version (v1 → v2 → v3).
- Old versions are retained. The player can revert to any previous version.
- Version history is stored per-blueprint.

#### 4.2.2 Instance tracking
- Every placed machine that came from a blueprint is tagged with `(blueprint_id, version, instance_id)`.
- The player can query "all instances of blueprint X" from the claim board or a new Blueprint Manager UI.

#### 4.2.3 Upgrade
- When a new blueprint version is created, the player can issue an "upgrade" command.
- The upgrade command finds all instances of the old version and:
  - **Additive changes:** spawns new machines at the correct offsets.
  - **Removals:** dismantles machines that are no longer in the blueprint (50% refund).
  - **Replacements:** swaps machine types in-place (dismantle old + place new, preserving position).
  - **Parameter changes:** updates recipe overrides on existing machines.
- Upgrade is previewed before execution (shows what will be added/removed/changed).
- Upgrade can be applied to a single instance, a selected group, or all instances.

#### 4.2.4 Diff view
- A "diff" view shows the difference between two blueprint versions:
  - Green: added machines
  - Red: removed machines
  - Yellow: changed machines (type or recipe)
  - Gray: unchanged

### 4.3 What it solves
- **Problem C:** Upgrade 20 identical ore lines to use a new machine type in one command.
- **Problem B (fully):** Large builds can be evolved incrementally.
- **Problem A (fully):** Common builds are versioned and upgradable.

### 4.4 Verification
- Create v1 (2 machines), place 3 instances. Create v2 (add 1 machine). Upgrade all instances. Verify 3 new machines spawned, positions correct.
- Create v3 (remove 1 machine, replace 1). Upgrade. Verify removals and replacements.
- Revert to v1. Verify machines restored.
- Diff view shows correct additions/removals/changes.

---

## 5. Data model

```
Blueprint {
    id: String
    name: String
    versions: [
        {
            version: int
            machines: [
                { type: String, offset: Vector3, rotation: float, recipe_override: String? }
            ]
            cost: int
            created_at: String
            parent_version: int  # -1 for v1
        }
    ]
    current_version: int
}

BlueprintInstance {
    blueprint_id: String
    version: int
    instance_id: int
    claim_id: String
    origin: Vector3  # world-space placement origin
    machine_ids: Array[int]  # net_ids of spawned machines
}
```

---

## 6. Save/load

- Blueprints are stored in `SaveManager` data (per-player, not per-claim).
- Blueprint instances are stored in `ClaimManager` state (per-claim, since machines are per-claim).
- On claim travel, blueprint instances on the current claim are snapshotted and restored.
- On save/load, blueprints and instances are persisted.

---

## 7. Co-op considerations

- Blueprint capture and placement are host-authoritative (like machine placement).
- Grid stamp is host-authoritative.
- Blueprint upgrade is host-authoritative (affects all machines on the claim).
- Clients can view blueprints but cannot capture or place.
- Blueprint versioning is shared (host owns the blueprint library).

---

## 8. UI

### 8.1 Blueprint capture (Stage 1)
- Build mode + `P` key: capture machines within 10 m of the aim point.
- Name dialog (text input).
- Blueprint appears in inventory as a special item.

### 8.2 Blueprint placement (Stage 1)
- Select blueprint from inventory, place like a machine.
- Ghost preview shows all machines at target position.
- Cost displayed.

### 8.3 Grid stamp (Stage 2)
- Hold Shift while placing: enter stamp mode.
- Drag rectangle on surface: preview grid of ghost machines.
- Release: place all (if affordable).

### 8.4 Blueprint Manager (Stage 3)
- New UI panel (key `P` when not in build mode) showing:
  - List of blueprints with version history.
  - Diff view between versions.
  - "Upgrade all instances" button.
  - "Upgrade selected instances" button.
  - "Revert to version" button.

---

## 9. Implementation order

1. **Stage 1 (Blueprint Capture):** Capture + place. ~3-5 days.
2. **Stage 2 (Grid Stamp):** Stamp mode + grid placement. ~3-5 days.
3. **Stage 3 (Versioning & Upgrade):** Version history, instance tracking, upgrade command, diff view. ~1-2 weeks.

Each stage should be committed separately with smoke tests.

---

## 10. Verification

### Stage 1
- Capture a 4-machine layout. Place it 3 times. Verify correct offsets and types.
- Verify blueprint persists across save/load and claim travel.

### Stage 2
- Stamp a 3×3 grid of a 2-machine blueprint. Verify 18 machines spawn.
- Verify terrain rejection and credit deduction.

### Stage 3
- Create v1, place 3 instances. Create v2 (add 1 machine). Upgrade all. Verify 3 new machines.
- Create v3 (remove + replace). Upgrade. Verify removals and replacements.
- Revert to v1. Verify restoration.
- Diff view shows correct changes.

---

## 11. What this does NOT address

- **Machine internals:** Blueprints capture machine type and position, not internal state (recipe overrides are optional). Full state serialization (input/output items, progress) is a future enhancement.
- **Blueprint sharing:** Blueprints are per-player. Sharing between players (co-op) is a future enhancement.
- **Blueprint marketplace:** Sharing blueprints between players online is a future enhancement.

---

## 12. Pain points addressed

| Pain point | Stage |
|---|---|
| Repeating common builds | Stage 1 (capture + place) |
| Large builds with homogeneous sections | Stage 2 (grid stamp) |
| Upgrading base sections | Stage 3 (versioning + upgrade) |
| Tedium of hand-placing 50 machines | Stage 2 |
| Tedium of upgrading 20 identical lines | Stage 3 |
EOF
python3 tools/check_docs.py | tail -2