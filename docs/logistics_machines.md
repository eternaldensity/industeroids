# Logistics machines

**Date:** 2026-12-08
**Scope:** Splitter, Merger, and Filter machines plus port-aware belt routing.

---

## 1. Why

The progression analysis ([`progression_analysis.md`](progression_analysis.md) §8) found that the machine lineup was wide but the verbs were narrow: after the first tiers, new machines mostly swapped materials instead of adding new ways to move items. The first three recommended logistics verbs are now implemented:

| Machine | Verb | Ports | Cost |
|---|---|---|---:|
| **Splitter** | One input stream, two output streams | A, B (left/right) | 45 cr |
| **Merger** | Many input streams, one output stream | OUT | 35 cr |
| **Filter** | Separate one material from everything else | PASS, REST | 55 cr |

All three are unlocked by the auto-granted `starter` tech and appear in the build palette after the belt.

## 2. Port model

Each logistics machine owns one item queue per output port. Belts normally pull from the nearest machine with `pull_one()`; the belt now prefers `pull_one_for(world_pos)` when the machine provides it. The machine resolves which output port is nearest to the belt intake and drains only that queue.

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

## 5. Co-op

All three machines implement `serialize()`/`restore()`, so the existing host-authoritative machine state broadcast keeps client visuals and buffer contents in sync. Placement goes through the same registry-validated host request path as every other machine.

## 6. Follow-ups

- Splitters currently alternate per unit; a future ratio mode (2:1, 3:1) would let players balance lines deliberately.
- A filter with more than two ports would allow multi-material sorting in one machine.
- Belt throughput is still 240 u/min regardless of machine; a fast belt tier would make mergers more valuable.
