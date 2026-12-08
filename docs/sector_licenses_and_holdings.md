# Sector Licenses and AI Holdings

**Date:** 2026-12-08
**Status:** Implemented and verified
**Scope:** L5 claim progression: a license ladder gating claims, charter marks as its currency, and holdings that keep left-behind claims productive.

---

## 1. Sector licenses

Claims now carry a required license tier. The ladder is `D → C → B → A`, and the player starts at `D`.

| Claim | Required license |
|---|---|
| Cinder Shelf 7 | D |
| Rustline Vein | D |
| Glass Cryo Pocket | C |
| Storm Rim | C |
| Abyssal Node | B |
| Nickel Belt | B |
| Carbon Deep | A |
| Hollow Shell | A |

Unlocking a claim still costs its credit price, but the license check runs first: a claim whose tier is above the player's license cannot be licensed at any price.

### Buying licenses

| License | Charter marks | Credits |
|---|---:|---:|
| C | 2 | 500 |
| B | 5 | 1,500 |
| A | 10 | 4,000 |

The claim board (`M`) shows the current license, mark balance, and an upgrade button with the next tier's price. The button disables when the player cannot afford it.

### Earning charter marks

One mark is awarded per completed contract:

- The seven story contracts (charter, Cold Forge, electronics, alloy, systems, research, energy).
- Every board contract delivered through `ContractManager`.

In co-op, marks are part of the host-authoritative crew state, like credits and contract flags.

## 2. AI Holdings

A visited, unlocked, non-current claim can be converted into a Holding for **1 charter mark + 300 credits**. The claim's machines must stay behind, and they determine the holding's scale.

### Production

- Every **30 seconds**, each active holding produces a shipment.
- Output uses the claim's three richest materials, with `2 + machines/2` units each (minimum 2).
- Output is multiplied by the holding's condition.
- Shipments accumulate in a per-claim buffer capped at 100 units per material.

### Upkeep and condition

- Each shipment charges `10 + machines × 5` credits.
- If the player cannot pay, condition drops by 0.1 per missed shipment and output falls with it.
- Repairing restores condition to 100% for `(1 - condition) × 300` credits.

This keeps holdings from being a pure idle faucet: they need a credit buffer, and neglect visibly throttles them.

### Collecting

The claim board row shows condition, upkeep, and waiting units. The holding button:

- **Establish Holding** when eligible.
- **Collect N units** when the buffer has cargo (clamped to suit capacity).
- **Repair Holding** when condition is below 100%.
- **Holding active** when there is nothing to do.

Holdings tick on the host (or offline) only. Co-op clients see the state through the claim snapshot and cannot manage holdings themselves, matching the existing rule that claim progression is host-side.

## 3. Persistence

- `sector_license` and `charter_marks` are saved in the player section of save v3.
- Holding dictionaries live inside each claim's snapshot, so production, buffers, condition, and upkeep survive save/load and travel.
- Old saves default to license `D` and zero marks.

## 4. Verification

- `test_singleplayer.gd` covers: a C-tier claim refusing to unlock at license D, license upgrade requiring marks, marks being deducted, the claim unlocking at license C, holding establishment, upkeep charging, shipment production, collection into cargo, condition decay when unpaid, and repair.
- Co-op smoke verifies the expanded crew state RPC still round-trips.
