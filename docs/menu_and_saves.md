# Title menu and save slots

**Date:** 2026-12-08
**Status:** Implemented and verified

---

## 1. Menu

The project now launches into `game/menu.tscn` instead of the game scene.

- Title, tagline, and a short premise paragraph introduce the game. The old in-game welcome overlay (lore plus a wall of hotkeys) is gone.
- **Save slot list** with three slots. Each row shows the claim, credits, sector license, charter marks, and save time, with **Load** and **Delete** buttons. Delete requires a second click to confirm.
- **New Game** picks the first empty slot. If every slot is full it warns and requires a second click before overwriting slot 1.
- **Quit** exits.
- Dedicated `--host` / `--join` command-line runs skip the menu.

In-game controls are no longer listed in the opening overlay. `F1` opens the grouped controls screen, and the bottom hint bar stays contextual.

## 2. Save slots

`SaveManager` now stores saves in numbered slots:

| Item | Value |
|---|---|
| Directory | `user://saves/` |
| Slot file | `slot_<n>.json` |
| Backup | `slot_<n>.bak.json` |
| Temp | `slot_<n>.tmp.json` |
| Slots | 3 |

- Writes are still atomic: write temp, flush, back up the old file, rename over the main file.
- Loading falls back to the backup and repairs the main file if needed.
- Each save carries a `meta` block (`saved_at`, claim, credits, license, marks, machines) that the menu displays without loading the whole world.
- `F5` saves to the current slot, `F9` loads it. The HUD flash reports the slot number.
- The legacy single save at `user://vs_save.json` is migrated into slot 1 on first launch when slot 1 is empty.

## 3. Start flow

1. The menu sets `SaveManager.current_slot` and `SaveManager.pending_action`.
2. For a load, it also sets `ClaimManager.suppress_autostart` so the starter claim is not spawned first.
3. The game scene loads. `game/boot.gd` takes the pending action and, after one frame, loads the slot.
4. If the slot cannot be read, boot falls back to the starter claim so a corrupt save is never a dead end.
5. For a new game, no suppression is set, the starter claim spawns, and the arrival sequence plays. A loaded game skips the arrival sequence.

## 4. Verification

- Headless boot of the menu scene: clean.
- `tests/godot/test_singleplayer.gd`: slot save/load round trip, slot listing, current-slot tracking, and slot deletion.
- `tests/godot/menu_flow.tscn`: full menu-to-game flow. It saves a distinctive credit value to slot 3, tears the session down, simulates the menu's load action, and verifies the game boots with the saved value → `MENU_FLOW_OK`.
