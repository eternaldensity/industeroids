# Content Production Pass

**Status:** Implemented and verified
**Scope:** Expand the data-driven Alpha content toward the launch matrix.

## Materials

- 18 → **150 materials**.
- New ores: nickel ore (18), bauxite (19), quartz (20), carbon (21); each has a voxel vein pass, Rust/GDScript color, and claim thresholds.
- New processed tiers: nickel/aluminum ingots, glass, carbon powder, polymer, water, oxygen, acid.
- New components: plate, pipe, rod, sheet, gear, bearing, motor, battery.
- New systems: sensor, servo, computer, radiator panel, solar cell, heat pipe, tank, drill head, mining head, fabricator head, ship engine, thruster, AI core, reactor core.

## Machines

- 13 → **87 machine types**.
- New processor machines: Glass Kiln, Polymerizer, Electrolyzer, Leach Unit, Plate Roller, Pipe Drawer, Rod Mill, Sheet Roller, Gear Cutter, Bearing Press, Motor/Battery/Sensor/Servo/Computer Assemblers, Radiator/Solar Assemblers, Heat Pipe Press, Tank Fabricator, Drill/Mining/Fabricator Head Fabricators, Thruster/Ship Engine Assemblers, AI Core/Reactor Assemblers.
- All use the shared `processor.gd` data pipeline and the canonical `MachineRegistry` tables.

## Recipes

- 7 → **77 data-driven recipes**.
- Smelting for nickel/aluminum, glass melting, polymerization, electrolysis, acid leaching, plate/pipe/rod/sheet rolling, gear/bearing cutting, motor/battery/sensor/servo/computer assembly, radiator/solar/heat-pipe/tank fabrication, drill/mining/fabricator heads, thrusters, ship engines, AI cores, and reactor cores.
- `content_check.py` validates 59/59.

## Contracts

- 3 → **42 contracts**: added **Alloy** (4 nickel + 4 aluminum + 4 plate → 1600 cr) and **Systems** (2 computers + 2 sensors + 2 servos → 2400 cr) after Electronics, plus **Research** (2 data + 2 science → 3200 cr) and **Energy** (2 solar arrays + 2 fusion cores → 4000 cr).
- Tutorial extended to 12 steps.

## Sectors

- 5 → **7 claims**: added Nickel Belt (nickel/aluminum-rich) and Carbon Deep (carbon/quartz-rich).
- Claim snapshots carry the four new ore thresholds.

## UI

- Inventory and terminal lists now scroll, so 51 materials and 41 sellable goods fit without overflow.

## Verified

- Godot headless boot: clean.
- `content_check.py`: 77 recipes OK.
- `balance_check.py`: 44/44.
- Single-player smoke: `SINGLEPLAYER_OK`.
- Co-op smoke and soak: `COOP_SMOKE_OK` / `SOAK_OK`.

## Remaining

- Rust DLL rebuilt as `rust/bin/industeroids_native_v5.dll` with the new ore colors; `industeroids.gdextension` updated.
- More recipes/machines toward the 75/245 Beta target, plus techs and localization.
