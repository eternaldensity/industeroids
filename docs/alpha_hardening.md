# Alpha Hardening Pass

**Status:** Implemented and verified
**Goal:** Turn the Alpha feature stack into a more trustworthy build: host-owned economy, validated co-op requests, recoverable saves, and a headless-host entry point.
**Build:** Godot 4.7.2 + Rust GDExtension v4

---

## 1. Host-authoritative terminal economy

The shared crew bank is now authoritative for credit-affecting actions:

| Action | Client behavior | Host authority |
|---|---|---|
| Sell processed cargo | Deducts cargo, sends `_request_sell(mat, amount, cargo_snapshot)` | Rate-limits, clamps amount to host-known cargo (max 200), validates sellable material, adds credits, corrects cargo, syncs crew state |
| Buy demolition charge | Sends request | Checks credits, deducts cost, increments crew charges, syncs |
| Upgrade drill | Sends request | Checks credits/level cap, deducts cost, upgrades crew drill, syncs |
| Place charge | Sends position + validation point | Checks crew charges and range, decrements, creates charge, syncs |
| Build machine | Request (cost/range) | Checks shared bank cost and 14 m range, deducts/refunds, spawns/removes |
| Charter / Cold Forge / Electronics delivery | Request + local cargo deduction | Validates host-known cargo and contract state, awards shared credits once, corrects cargo, syncs contracts |
| Jettison / vent rock | Request + local cargo deduction | Removes only host-known cargo, corrects cargo, no credits |

Crew state now synchronizes:

- credits
- contract counters/completion
- charges
- drill level / power / range

Clients no longer last-write the wallet for ordinary terminal purchases.

## 2. Request validation and rate limits

Host-side checks added:

| Request | Validation |
|---|---|
| Voxel edit batch | ≤512 entries, each within 16 m of host-known sender position, ≤50 batches/s; rejected entries rolled back on the client |
| Machine placement | known type, shared-bank cost, ≤14 m, ≤5/s |
| Machine dismantle | known net id, ≤14 m, ≤3/s, 50% refund |
| Machine deposit | ≤32 entries, positive materials/quantities only, total ≤ cargo cap, each ≤ host-known cargo, machine accepts material, ≤8 m, ≤6/s |
| Machine collect | requested space clamped to remaining cargo capacity, ≤8 m, ≤6/s |
| Pickup spawn | known material, 1–32 units, ≤25 m, ≤10/s |
| Pickup collect | pickup within 6 m, cargo-space guard, ≤20/s |
| Charge placement | crew charges >0, ≤10 m, ≤6/s |
| Charge detonation | ≤2/s |
| Sell | host-known material/cargo only, clamp 1–200, ≤10/s |
| Jettison | host-known material/cargo only, ≤5/s |
| Buy charge | cost/credits, ≤4/s |
| Drill upgrade | cost/level cap, ≤2/s |
| Contract deliveries | host-known cargo + state, ≤2/s (charter) / ≤1/s (forge/electronics) |

**Known boundary:** the host’s cargo mirror starts from the client’s first cargo snapshot, and player positions come from client transform updates. A modified client can still lie about its cargo before the first snapshot or spoof movement. Full server-side movement/inventory simulation remains Beta work. Range checks prefer the host-known remote-player position over the per-request fallback.

## 3. Save hardening

- Saves write to `user://vs_save.tmp.json`, flush, then atomically rename over the main save.
- The previous main save is copied to `user://vs_save.bak.json` before replacement.
- Loads try the main file first; on parse failure they fall back to the backup and repair the main file from it.
- Verified: corrupting the main save loads the prior backup with intact credits/state, repairs the main file, and removes the temp file.

## 4. Dedicated/headless host

- `--host` or `--host=PORT` on user command line auto-starts a host after the world is ready.
- `--join=IP` auto-joins.
- Verified `godot --headless --path ... -- --host=7803` prints `dedicated host started`.
- The host uses the same authoritative factory/world loop; a dedicated no-render deployment can now run the session.

## 5. Verified

| Check | Result |
|---|---|
| Crew sell | client sale moved shared bank from 1000 → 1050 on both peers |
| Crew buy/upgrade | client request produced host/client `charges=3`, `drill=2`, credits 990 |
| Crew charge placement | client request decremented crew charges to 1 and placed a charge on both peers |
| Shared build cost | earlier crusher test deducted 60 cr on host/client |
| Atomic save | second save created backup; corrupted main loaded backup successfully |
| Host-authoritative cargo | peer cargo snapshots, sell/deposit/collect/jettison/contract validation, host-side updates, correction sync |
| Jettison sync | client jettison 3→1 ingots mirrored by host correction |
| Contract single-count | 6 beams produced exactly `delivered=6` and one +400 cr reward |
| Payload abuse | negative deposit rejected; oversized collect clamped to cargo capacity |
| Reconnect | client auto-reconnected to a restarted host and resumed the crew session |
| Claim actions | claim unlock and travel both disabled while online |
| Startup ownership | `ClaimManager` now creates the initial claim; `WorldSetup` duplication removed |
| Dedicated CLI | headless `--host=7803` started host |
| Existing regression | content 77 recipes, 7 claims, balance 44/44, docs 29 files, unit tests 8/8 |

---

## 6. Remaining hardening / Alpha gate

- Full host-authoritative movement and inventory generation (first cargo snapshot and transform updates are still client-supplied).
- Interest management at sector scale (machine-state filtering and a 4-client/50-machine soak are implemented and verified).
- Host migration: backup client auto-hosts with session snapshot on host disconnect; manual rejoin for other clients. Save transfer follows reconnect.
- Permissions/anti-cheat telemetry and richer rejection feedback.
- Content sweep toward 3 sectors / 50 machines / 120 recipes for the Alpha gate.

See `docs/code_audit.md` for the structure review, fixed defects, and larger refactor recommendations.
