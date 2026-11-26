# Code Quality and Structure Audit

**Date:** 2026-11-25
**Scope:** All GDScript, save/claim managers, co-op request handling, content/data checks, and repository hygiene.
**Status:** Findings fixed in the hardening pass; larger refactors listed at the end.

---

## 1. Defects fixed

| Area | Defect | Fix |
|---|---|---|
| Co-op contracts | Charter delivery incremented `contract_delivered` twice per accepted request | Single increment; verified 6 beams → `delivered=6`, one reward |
| Co-op pickups | Host sent both `_peer_cargo` and `_receive_pickup`, so the client applied the pickup twice | `_peer_cargo` is authoritative; `_receive_pickup` now only flashes |
| Co-op pickups | Pickup spawn request accepted any material/quantity/position | Validates material, 1–32 units, 25 m from host-known player, and rate |
| Co-op pickups | 100 ms rate limit silently dropped clustered pickups; hidden meshes could never reappear | Per-peer 50 ms limit, retry timer, no permanent mesh hiding |
| Co-op pickups | Expired pickups stayed in the host map after `queue_free()` | `_exit_tree()` releases the net id; host broadcasts removal |
| Co-op cargo | Sell/charter/forge/electronics fell back to the client-declared “have” when the host mirror was 0 | Host mirror is authoritative; first contact bootstraps from the clamped snapshot |
| Co-op cargo | Machine deposits accepted negative/oversized quantities and non-accepted materials | Positive quantities, ≤32 entries, ≤ cargo cap, host-known stock, machine `accepts()` |
| Co-op cargo | Machine collect trusted the client’s requested `space`, allowing arbitrary machine draining | Clamped to remaining cargo capacity and cargo cap |
| Co-op cargo | Jettison/vent were local-only and were resurrected by the next cargo snapshot | Host-validated `_request_jettison` plus correction sync |
| Co-op edits | Host appended every edit batch to `_pending_edit_batches` and never cleared it; timeout sweep only ran inside an ack | Batches are client-only; a process-time sweep reverts after 3 s |
| Co-op session | Auto-reconnect never ran: `OfflineMultiplayerPeer` reports `CONNECTION_CONNECTED`, and `_process` returned while offline | Reconnect state machine independent of `is_online()`; in-flight guard, 5 attempts, 8 s connect timeout |
| Co-op session | A stale `server_disconnected` from a replaced peer could tear down a fresh connection | Current-peer status guard and no offline-peer clobber during reconnect |
| Co-op session | `disconnect_network()` reset `_manual_disconnect` to false | Manual leave sets the flag, clears reconnect state, and resets the session |
| Co-op session | Peer cargo/rate-limit data leaked after a peer left | Per-peer cleanup on disconnect |
| Co-op claims | Claim unlock was still client-applied while online, then overwritten by crew sync | Licenses and travel are both blocked online |
| Saves | A structurally invalid `claims`/`player` section raised runtime errors instead of a clean failure | Type checks with a clear “Save invalid” message |
| Startup | `WorldSetup` duplicated `ClaimManager` beacon placement with slightly different height logic | `ClaimManager` owns the initial claim; `WorldSetup` removed |
| Registry | Player kept duplicate cost/scene/size/order tables beside `MachineRegistry` | Player aliases the canonical registry |
| Dead code | `_crew_synced`, `_last_credits`, and `_int_keys` were unused | Removed |

## 2. Repository hygiene

- **Rust build artifacts were tracked:** 3,840 files under `rust/target/` and `rust/target2/` (hundreds of MB on disk) were in Git. They are now untracked and ignored via `rust/target*/`. The existing Git history is still about 198 MB; use `git filter-repo` if history size matters.
- **Orphaned UID files:** `test_drill.gd.uid`, `test_mass.gd.uid`, `test_rust.gd.uid`, and `test_save.gd.uid` belonged to deleted scripts and were removed.
- **Stale binaries:** `rust/bin/industeroids_native.dll`, `_v2.dll`, and `_v3.dll` are tracked but unused; only `_v4.dll` is referenced. They are safe to delete in a later cleanup.
- **Line endings/format:** GDScript uses 4-space indentation consistently; no tabs or mixed indentation were introduced.

## 3. Structure review

The code is organized by feature (`game/autoload`, `game/factory`, `game/player`, `game/world`, `game/ui`) and data-driven recipes are separated cleanly. Two files are now disproportionately large:

| File | Lines | Responsibility |
|---|---:|---|
| `game/player/player.gd` | ~2.3k | Movement, drilling, building, charges, terminal, inventory, claims, co-op UI, tutorial hooks |
| `game/autoload/network_manager.gd` | ~1.3k | Transport, session lifecycle, edits, economy, cargo, pickups, charges, machines |

Recommended splits, in order:

1. **Extract player UI controllers:** `inventory_panel.gd`, `terminal_panel.gd`, `claim_board.gd`, `coop_panel.gd`. Each already has a clear block of `_create_*_ui`, `_refresh_*`, and handlers.
2. **Split network manager:** `network_session.gd` (transport/reconnect/players), `network_economy.gd` (crew/cargo/contracts), `network_factory.gd` (edits/machines/pickups/charges).
3. **Unify command paths:** co-op requests and offline actions duplicate the same validation and local mutation (sell, deliver, buy, upgrade, jettison). A single command function that applies locally and optionally forwards to the host would remove ~150 lines of paired branches.
4. **Move machine sizes/order into the registry** (done) and keep gameplay constants out of UI files.

## 4. Verification

| Check | Result |
|---|---|
| Godot headless boot + `--check-only` | Clean |
| Docs/content/balance/tests | 27 docs, 7 recipes, 44/44 checks, 8/8 tests |
| Initial claim ownership | Asteroid, furnace, generator, terminal, and player spawn present |
| Save round-trip | Credits/cargo restored; backup recovery still works |
| Co-op join | Client receives host claim, 3 machines, and crew credits |
| Co-op economy | Sell clamp, buy/upgrade, charge placement, deposit, collect, jettison |
| Contract integrity | 6 beams → `delivered=6`, one +400 cr reward |
| Edit rollback | Far edit rejected/reverted; near edit accepted; host batch queue empty |
| Abuse payloads | Negative deposit rejected; oversized collect clamped to 50 |
| Reconnect | Client reconnected to a restarted host and resumed the session |
| Connect timeout | Dead endpoint reports “Connection failed” within 8 s |

## 5. Remaining recommendations

- Add a checked-in two-process co-op smoke harness (host/client GDScript + a small shell runner) instead of relying on ad-hoc scripts.
- Add GDScript tests for cargo clamping, machine deposits/collects, contract single-count, and edit rollback.
- Interest management and bandwidth measurement with 4 clients and 50+ machines.
- Host migration/save transfer (reconnect is now functional; authority transfer is not).
- Server-side movement validation or at least anchor range checks to a host-simulated player position.
- Clarify the player limit: `MAX_PLAYERS = 4` currently means four clients plus the host, while the design text says 1–4 co-op.


---

## 6. Recommendation progress

### R1 — Split oversized files (partial)
- Extracted `game/ui/inventory_panel.gd` (`InventoryPanel`) owning all inventory UI creation, refresh, selection, jettison, and vent logic; player delegates to it.
- Extracted `game/autoload/coop_validation.gd` (`CoopValidation`) holding the rate limiter and all cargo helpers; `NetworkManager` now delegates to it.
- Added `tests/godot/` smoke scripts and `tools/coop_smoke.py`, giving a repeatable two-process harness.
- `player.gd` UI extraction (terminal/inventory/claim/co-op panels) is still pending; the cargo split was the lower-risk first slice.

### R2 — Checked-in smoke harness and tests (done)
- `tests/godot/test_singleplayer.gd`: boot, voxel edit/save-load, sell, charter, machine deposit/collect.
- `tests/godot/test_coop_host.gd` + `test_coop_client.gd`: host/client co-op flow with a crusher.
- `tools/coop_smoke.py`: locates Godot, runs both processes, checks tokens and errors.

### R3 — Stronger server-side authority (partial)
- Client transform positions clamped to 30 m/s; cargo snapshots ignored for 1 s after an action.
- Client transform positions are clamped to a 30 m/s envelope against the host-known last position.
- Client cargo snapshots are ignored for 1 s after an accepted action so the host mirror stays authoritative.
- Full server-side movement simulation and inventory generation remain open.

### Gap 1 — Content sweep (partial)
- Expanded claims from 3 to 5 (added Storm Rim and Abyssal Node sectors).
- Expanded data-driven recipes from 7 to 22 (bulk/alternate recipes for crusher, arc furnace, sinter press, wire mill, circuit/control assemblers).
- Remaining: ~98 recipes and additional machine types toward the 120-recipe/50-machine Alpha target; needs dedicated content design.

### Gap 2 — Host migration (partial)
- Added UDP broadcast/listen discovery so non-backup clients auto-rejoin the migrated host.
- Fixed audio_manager freed-instance errors during claim despawn.
- Host periodically sends a full session snapshot to the designated backup client (lowest peer id).
- Backup client auto-hosts with the snapshot on host disconnect, loading claim state and crew state.
- Migrated host prints its address for manual rejoin by other clients.
- Limitation: non-backup clients must manually rejoin the migrated host; auto-rejoin to the new address is not yet implemented.

### R4 — Interest management and soak (done)
- Machine state broadcasts already filtered to a 120 m per-peer radius; added `INTEREST_RADIUS_M` constant and periodic `NETSTAT` logging (peers, calls, states, avg states/call).
- Added `tests/godot/test_soak_host.gd` + `test_soak_client.gd` and `tools/soak_smoke.py` running 1 host + 4 clients with 50 machines.
- Verified `SOAK_OK`: 4 clients, ~50 machines synced, ~130 fps, ~52 states/call, no errors.
