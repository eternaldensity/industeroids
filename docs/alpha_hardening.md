# Alpha Hardening Pass

**Status:** Implemented and verified
**Goal:** Turn the Alpha feature stack into a more trustworthy build: host-owned economy, validated co-op requests, recoverable saves, and a headless-host entry point.
**Build:** Godot 4.7.2 + Rust GDExtension v4

---

## 1. Host-authoritative terminal economy

The shared crew bank is now authoritative for credit-affecting actions:

| Action | Client behavior | Host authority |
|---|---|---|
| Sell processed cargo | Deducts cargo, sends `_request_sell(mat, amount)` | Rate-limits, clamps amount to 1–200, validates sellable material, adds credits, syncs crew state |
| Buy demolition charge | Sends request | Checks credits, deducts cost, increments crew charges, syncs |
| Upgrade drill | Sends request | Checks credits/level cap, deducts cost, upgrades crew drill, syncs |
| Place charge | Sends position + validation point | Checks crew charges and range, decrements, creates charge, syncs |
| Build machine | Request (cost/range) | Checks shared bank cost and 14 m range, deducts/refunds, spawns/removes |
| Charter / Cold Forge / Electronics delivery | Request + local cargo deduction | Validates targets/state, awards shared credits, syncs contracts |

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
| Voxel edit batch | ≤512 entries, each within 16 m of sender, ≤50 batches/s |
| Machine placement | known type, shared-bank cost, ≤14 m from sender, ≤5/s |
| Machine dismantle | known net id, ≤14 m, ≤3/s |
| Machine deposit | machine within 8 m, ≤6/s |
| Machine collect | machine within 8 m, ≤6/s |
| Pickup collect | pickup within 6 m, ≤10/s |
| Charge placement | crew charges >0, ≤10 m, ≤6/s |
| Charge detonation | ≤2/s |
| Sell | known sellable material, clamp 1–200, ≤10/s |
| Buy charge | cost/credits, ≤4/s |
| Drill upgrade | cost/level cap, ≤2/s |
| Contract deliveries | targets/state, ≤2/s (charter) / ≤1/s (forge/electronics) |

**Known boundary:** selling still trusts the client’s reported quantity after clamp/rate-limit; host-authoritative cargo is A3.4/Beta work. Pickup/charge/machine positions are validated against the sender’s reported player position.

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
| Host-authoritative cargo | peer cargo snapshots, sell/deposit/collect validation, host-side updates, correction sync |
| Dedicated CLI | headless `--host=7803` started host |
| Existing regression | content 7 recipes, balance 44/44, docs 27 files, unit tests 8/8 |

---

## 6. Remaining hardening / Alpha gate

- Host-authoritative cargo/inventory (terminal sell quantity and machine deposits currently trust clamped client payloads).
- Client rollback when the host rejects an edit, plus edit conflict reconciliation.
- Interest management for multiple claims/asteroids and 4-player bandwidth soak.
- Host migration, reconnect/resume, and save transfer.
- Long-run performance soak (50+ machines, 1000 belt items, 4 clients).
- Full terminal/purchase permission model and rate-limit telemetry.
- Content sweep toward 3 sectors / 50 machines / 120 recipes for the Alpha gate.
