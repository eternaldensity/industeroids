# QoL pass

**Date:** 2026-12-08
**Scope:** Readability, recipe book usability, belt behavior, mining rig telemetry, and control discoverability.

---

## 1. Floating text

- Machine nameplates and the look-at panel are 20% smaller (`pixel_size` 0.004 → 0.0032).
- All labels gained an 8 px dark outline for contrast against ore and machine colors.
- Labels fade with distance (full within 2.5 m, dimming to 15% at 6 m, hidden beyond 6 m) and shrink past 2.5 m, so neighbouring machines stop competing.
- The terminal nameplate moved above the terminal instead of in front of its screen, where the screen mesh could occlude it.

## 2. Feedback text

- The center flash (item deposits, collections, sales, errors) is now 26 px, near-white with a dark outline, and stays for 2 s instead of 1.2 s.

## 3. Recipe book (R)

- Filters by the machine you are looking at when opened.
- Machine filter entries use display names ("Arc Furnace") and carry the internal id as item metadata.
- The filter only lists machines that have recipes, sorted by display name.
- Furnace and Fabricator code-defined recipes are included as built-in entries, so filtering to them is not empty.
- Added a sort selector: machine, name, or processing time.
- Opening while aimed at a machine without recipes falls back to All machines.

## 4. Belts

- Items no longer disappear at the end of a belt. The front item waits at the output until a machine or another belt accepts it, and following items queue behind it with 0.5 m spacing.
- A belt refuses new items when its intake is blocked, which propagates backpressure through belt chains.
- The hint bar explains the 3.5 m intake and 3 m output ranges while building belts.

## 5. Mining rig

- The nameplate and interaction prompt show bore reach (7 m), bore radius (2.2 m), and the depth of the current ore target.

## 6. Controls

- The long static hint bar is replaced with contextual hints: build mode, belt range tips, and a drift warning.
- `F1` opens a grouped controls overlay (movement, mining, suit, building, claims, lab, data).
- Jetpacking beyond the local gravity field now applies a gentle recall pull (3.5 m/s²) toward the asteroid, and Ctrl descend thrust is 25% stronger, so leaving the rock is recoverable.
- The tutorial's first step explains the 60 cr charter advance, machine costs, and earning credits at the terminal.

## 7. Follow-up audit fixes

After the QoL pass, a registry and data audit found:

- **12 registry entries pointed at scripts that did not exist** (solar panel, battery bank, RTG, fuel cell, radiator, induction furnace, solar furnace, fractionator, bore rig, muncher, grinder, printer). Building them silently did nothing and their 13 recipes were uncraftable. All 12 scripts now exist: five generator variants and seven processor variants using their authored recipes.
- **None of those 12 machines was unlocked by any tech**, so they could never appear in the build palette. They are now attached to Solar Power, Thermal Systems, Metallurgy, Motors & Power, Reactors, Separation, Drilling Systems, and Fabrication Systems.
- **Belt intake ignored backpressure when pulling from a machine**; a backed-up belt could keep pulling and stack items at its start. It now refuses to pull while its intake is blocked.
- **`grind_copper` produced iron concentrate from copper ore**; it now produces 8 copper ingots.
- **Holding collection erased dictionary entries while iterating**; it iterates a key copy now.
- **The center flash assumed its label always exists**; it now guards against a missing HUD node.
- The registry integrity test now also checks that every scene path exists and that every machine is unlocked by a tech.
