# Alpha Phase 3 — Co-op Foundation

**Status:** Implemented and verified (2-process loopback; up to 4 peers configured)
**Goal:** Add a host-authoritative co-op layer on top of the persistent-claim Alpha: shared world edits, shared machines, remote player presence, and host-owned factory simulation.
**Build:** Godot 4.7.2 + Rust GDExtension (`godot-rust` / `gdext`), ENet multiplayer

---

## 1. What was added

### Session UI (`C`)
- **Host** starts an ENet server on port `7777` (up to 4 peers).
- **Join** connects to a LAN/loopback host IP (default `127.0.0.1`).
- **Leave** disconnects and resumes local single-player simulation.
- The panel shows live status (`Hosting…`, `Connecting…`, `Connected — N player(s)`, `Host disconnected`).
- Opening the panel pauses movement/drilling, releases the mouse, and closes build/inventory/terminal/claim modals.

### Remote player presence
- Lightweight interpolated `RemotePlayer` proxies with colored capsules and `Prospector N` labels.
- Local players send transforms at ~20 Hz; host relays clients to each other.
- Proxies are created/removed on peer join/leave.

### Host-authoritative world edits
- `VoxelWorld` emits `voxel_changed` for every post-generation edit (including air).
- Local edits are batched at 10 Hz:
  - Host broadcasts to clients.
  - Client sends to host; host applies and relays to other clients.
- Carved holes, blasts, and mining-rig edits stay in sync.
- `apply_edits` / `apply_network_edits` suppress re-broadcast loops.

### A3.2 — Shared pickups, charges, and belt visuals
- **Shared pickups:** host-authoritative spawn/collect. Host drops broadcast; clients collect by requesting the host, which removes the pickup on every peer and sends the units to the collector. Host drops are shared too.
- **Shared charges:** host-authoritative charge beacons. Host placement broadcasts; client placement requests a host charge; detonation is host-run (H on any peer requests/executes) and clears the beacon list on all peers. Blast edits and resulting pickups are shared.
- **Belt visual replication:** host broadcasts logical belt item positions at 4 Hz; clients render synchronized colored item cubes while their belt simulation remains frozen. Disconnect clears remote item visuals and resumes local belts.

### Host-authoritative machines
- Every machine/belt gets a network id (`net_id` meta) at host session start.
- Host broadcasts machine placement and removal; clients instantiate/remove the matching node.
- Clients request placement with **B** + LMB and dismantle with **X**; host creates/removes and broadcasts.
- Host runs the factory simulation and broadcasts serialized machine state at 4 Hz:
  - input/output inventories, recipe progress, processing flag, power state.
- Clients' machine/belt `_process` is frozen while connected, so only the host mutates factory state.
- Machine labels/diagnostic panels update from host state.
- Client **E** interactions are host requests:
  - Deposit accepted cargo → host machine inputs.
  - Collect output → host pulls and sends items back to the client.
- Players keep individual cargo, credits, and contracts.

### A3.3 — Crew economy, shared contracts, client visuals, validation
- **Shared crew bank:** the host owns the bank. Machine placement/removal is host-validated and paid/refunded from the shared balance; wallet changes sync between peers. Contract rewards land in the shared bank.
- **Shared contracts:** charter and Cold Forge progress are host-authoritative. Clients deliver beams/frames through host requests; the host updates progress/rewards and broadcasts crew state.
- **Contract HUD/terminal:** clients receive host contract counters and refresh `Charter`/`Cold Forge` labels and terminal buttons.
- **Client machine visuals:** `VisualAnimator` rotates rotors, drives furnace/processor glow, and bobs mining-rig drills from host-synced `processing`/`progress`—clients still do not simulate factory ticks.
- **Server validation:** client machine placement is range- and cost-checked; dismantle is range-checked; voxel edit batches are capped at 512 entries and rejected outside 16 m of the sender.
- **Shared-wallet caveat:** terminal charge/drill purchases are still client-applied shared-bank changes; they sync to the host but are not yet individually rate/authority validated.

### Joining a host
- The host snapshots its current claim (voxel edits, machines, net ids, terminal, profile) and sends it to the joining client.
- The client replaces its local live claim with the host snapshot and spawns near the host.
- Claim travel and save/load are disabled while in a co-op session to avoid divergent world state.

### Network ids and snapshots
- `ClaimManager` machine records include `net_id` so a client can rebuild the host machine map after loading the join snapshot.
- Host assigns ids to pre-existing machines when hosting starts.
- Net ids survive the session snapshot; single-player saves simply store `0`.

---

## 2. Verified

| Check | Result |
|---|---|
| Host/join | two headless Godot processes connected over ENet loopback |
| Remote presence | host and client each created one remote proxy |
| Host → client edit | host air voxel visible as air on client |
| Client → host edit | client air voxel visible as air on host |
| Machine placement | client-requested crusher appeared on host and client |
| Machine state sync | host set crusher input `{2:5}`; client mirror updated |
| Client deposit | client `E` deposit reached host crusher input `{2:3}` |
| Client collect | host output `{8:4}` delivered to client cargo |
| Shared pickup | host pickup visible on client; client collected it and cargo gained 1 iron |
| Shared charge | client-requested charge appeared on both peers; host detonation cleared both |
| Belt visuals | host belt item appeared as a client remote item cube |
| Shared crew bank | client spend and host credit changes converged on both peers |
| Crew charter | client delivered 6 beams; host marked complete and both wallets gained +400 cr |
| Shared build cost | client-requested crusher deducted 60 cr from the shared bank on host and client |
| Client visuals | client rotor advanced ~1.45 rad and glow rose to 1.9 while host processing |
| Server validation | client edit + in-range machine placement accepted; build cost/range checks active |
| Disconnect | proxies removed; local machine processing re-enabled |
| Single-player regression | claim travel and save/load still work offline |

### Remaining limits
- **Terminal purchases/upgrades** apply client-side then sync as shared-bank changes; per-action server validation is still pending.
- **Claim travel, F5/F9, and co-op claim switching are disabled online.**
- **Validation is basic:** voxel edits are range/size capped and builds are cost/range checked; rate limiting, permissions, full anti-cheat, and client-side rollback are later work.
- **Dedicated server, interest management, and host migration** remain later Alpha/Beta work.
- **Shared pickups are first-come, first-served**: host removes the pickup when the first valid collector requests it.
- Dedicated-server build, host migration, and interest management are later work.

---

## 3. Controls

Same as Alpha A2, plus **C** for the co-op panel. Build mode and X-dismantle work through host requests when connected.

---

## 4. Next

- **A3.3:** completed (crew bank/contracts, client visuals, basic validation).
- **A4:** completed; see [`alpha_a4.md`](alpha_a4.md).
- **A5:** content scale. See the roadmap in `docs/spec/08-content-plan.md`.
- **A5:** copper/silicon/electronics content scale.
