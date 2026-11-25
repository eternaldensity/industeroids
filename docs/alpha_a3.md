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
| Disconnect | proxies removed; local machine processing re-enabled |
| Single-player regression | claim travel and save/load still work offline |

### Remaining limits
- **Machine animations on clients are static** (labels/state update, rotors/glow do not animate).
- **Contracts, terminal trading, and credits are per-player**, not a shared crew economy.
- **Claim travel, F5/F9, and co-op claim switching are disabled online.**
- **Host build validation is permissive:** clients deduct their own credits and host accepts placement/removal requests; client voxel edit batches are also accepted without range/rate validation. Anti-cheat and server-side cost/permission checks are later work.
- **Shared pickups are first-come, first-served**: host removes the pickup when the first valid collector requests it.
- Dedicated-server build, host migration, and interest management are later work.

---

## 3. Controls

Same as Alpha A2, plus **C** for the co-op panel. Build mode and X-dismantle work through host requests when connected.

---

## 4. Next

- **A3.3:** client machine visual animation, shared crew contracts/economy, anti-cheat/server validation, dedicated server, interest management.
- **A4:** art/audio pass (machine kits, drill/furnace/belt audio, onboarding polish).
- **A5:** copper/silicon/electronics content scale.
