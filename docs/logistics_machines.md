# Logistics machines

**Date:** 2026-12-08
**Scope:** Splitter, Merger, and Filter machines plus port-aware belt routing.

---

## 1. Why

The progression analysis ([`progression_analysis.md`](progression_analysis.md) §8) found that the machine lineup was wide but the verbs were narrow: after the first tiers, new machines mostly swapped materials instead of adding new ways to move items. The first three recommended logistics verbs are now implemented:

| Machine | Verb | Ports | Cost |
|---|---|---|---:|
| **Belt Mk II** | Same belt verb at double speed (480 u/min) | – | 25 cr |
| **Splitter** | One input stream, two output streams, configurable ratio | A, B (left/right) | 45 cr |
| **Merger** | Many input streams, one output stream | OUT | 35 cr |
| **Filter** | Separate one material from everything else | PASS, REST | 55 cr |
| **Drone Carrier** | Drones collect nearby dropped ore into a buffer | – | 140 cr |

The first four are unlocked by the auto-granted `starter` tech and appear in the build palette after the belt. The Drone Carrier is unlocked by the `mech_drone_carrier` tech (4 science packs, requires Navigation).

The splitter starts at a 1:1 ratio. Press `F` near it to cycle 1:1 → 2:1 → 1:2 → 3:1 → 1:3. The ratio is persisted in the machine's serialized state.

Belt Mk II reuses the Mk I belt script with a higher rate and item speed (`fast_belt.gd`), so pull, deposit, and co-op visual sync behave identically.

## 2. Port model

Each logistics machine owns one item queue per output port. Belts normally pull from the nearest machine with `pull_one()`; the belt now prefers `pull_one_for(world_pos)` when the machine provides it. The machine resolves which output port is nearest to the belt intake and drains only that queue.

Belts apply backpressure: an item that reaches the end waits there until a destination accepts it, and the belt refuses new items while its intake is blocked. Items never vanish at the end of a belt.

This is what makes the verbs real:

- Two belts anchored on opposite sides of a **Splitter** each receive their own alternating stream.
- A **Filter** belt on the PASS side receives only the selected material; a belt on the REST side receives everything else.
- A **Merger** exposes a single port, so any number of incoming belts feed one outgoing stream.

Machines without ports keep the old `pull_one()` behavior, so existing factories are unchanged.

## 3. Filter configuration

A filter starts set to iron. Stand within five meters of a filter and press `F` to cycle the selected material among the materials currently buffered in its queues. The machine nameplate shows the current material and the port contents, and the interaction prompt shows the `[F] keep <material>` hint.

## 4. Implementation

| File | Role |
|---|---|
| `game/factory/logistics_base.gd` | Shared queues, port routing, belt-aware pull, serialization, visuals |
| `game/factory/splitter.gd` | Alternating route across two ports |
| `game/factory/merger.gd` | Single-port FIFO buffer |
| `game/factory/filter.gd` | Material route plus `F` cycling and persisted filter state |
| `game/factory/belt.gd` | Prefers `pull_one_for(belt_intake)` |
| `game/factory/machine_registry.gd` | Cost, order, size, and scene entries |
| `tests/godot/test_logistics.gd` | Port routing, filter cycling, serialization, belt integration |

Run the test with:

```bash
godot --headless --path <repo> --script res://tests/godot/test_logistics.gd
```

It prints `LOGISTICS_OK` on success.

## 4b. Drone Carrier

The Drone Carrier is a powered machine that launches up to two visible drones:

1. A drone picks the nearest dropped ore chunk (`pickup` group) within 20 m that no other drone is already chasing.
2. It flies to the chunk, absorbing it on arrival, and returns to the pad.
3. On landing, the cargo enters the carrier's 200-unit buffer.

The buffer exposes the standard belt/player interface (`accepts`, `add_input`, `pull_one`, `get_output`), so belts can drain it and the player can collect with `E`. Drones are host-authoritative in co-op: clients receive the buffer contents through machine state sync, while drone flight is simulated on the host.

Drone movement clamps onto its target instead of stepping past it, so fast drones cannot orbit a target forever.

## 5. Co-op

All three machines implement `serialize()`/`restore()`, so the existing host-authoritative machine state broadcast keeps client visuals and buffer contents in sync. Placement goes through the same registry-validated host request path as every other machine.

## 6. Follow-ups

- A filter with more than two ports would allow multi-material sorting in one machine.
- A belt Mk III and machine-side throughput tiers would keep logistics ahead of late-game processors.
- Ratio splitters could gain a locked mode so a build can be copied without re-cycling.

## 7. Network helper extraction

The pure interest logic in `NetworkManager` (range checks and per-peer machine
state record building) now lives in `game/autoload/network_interest.gd`, the
first slice of the recommended session/economy/factory split. It has no
transport state and is covered by `tests/godot/test_logistics.gd`.
