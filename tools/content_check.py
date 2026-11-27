#!/usr/bin/env python3
"""Validate the data-driven recipe content used by Alpha processors.

Checks:
  * JSON parses and has a recipes object.
  * Every recipe has a name, positive time, power, machine, inputs, outputs.
  * All material keys are known to the runtime ContentDB mapping.
  * Quantities are positive integers.
  * Recipe ids and machine ids are unique/known.

Run: python3 tools/content_check.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPE_PATH = ROOT / "data" / "content" / "recipes.json"

KNOWN_MATERIALS = {
    "basalt", "regolith", "iron_ore", "ice",
    "iron_ingot", "steel", "steel_beam",
    "iron_concentrate", "machine_frame", "regolith_brick",
    "copper_ore", "silicon_ore", "copper_ingot", "silicon_wafer",
    "copper_wire", "circuit", "control_unit",
    "nickel_ore", "bauxite", "quartz", "carbon", "nickel_ingot",
    "aluminum_ingot", "glass", "carbon_powder", "polymer", "water",
    "oxygen", "acid", "plate", "pipe", "rod", "sheet", "gear",
    "bearing", "motor", "battery", "sensor", "servo", "computer",
    "radiator_panel", "solar_cell", "heat_pipe", "tank", "drill_head",
    "mining_head", "fabricator_head", "ship_engine", "thruster",
    "ai_core", "reactor_core", "drone_frame", "drone_brain", "nav_computer",
    "comms_array", "shield_emitter", "defense_turret", "hab_panel",
    "medbay_module", "solar_array", "fusion_core", "quantum_processor",
    "antimatter_cell", "research_data", "science_pack", "ceramic", "insulation",
    "lubricant", "coolant", "explosive", "propellant", "fuel_cell", "magnet",
    "capacitor", "resistor", "transistor", "microchip", "processor", "memory_module",
    "power_regulator", "cooling_tower", "heat_sink", "structural_truss",
    "scanner_array", "drill_rig_module", "fabricator_module", "refinery_module", "shipyard_module", "hab_ring", "foundry_module", "reactor_module", "shield_module", "weapon_module", "cargo_module", "engine_module", "thruster_module", "nav_module", "comms_module", "life_support_module", "research_module", "quantum_module", "antimatter_module", "ship_kit", "hauler_kit", "tug_kit", "station_kit", "habitat_ring", "ship_hull", "ship_cockpit", "ship_cargo_bay", "ship_fuel_tank", "ship_reactor", "ship_shield", "ship_weapon", "ship_sensor", "ship_computer", "drone_kit", "swarm_controller", "nano_assembler", "mass_driver", "orbital_tether", "precursor_key", "precursor_interface", "exotic_lattice", "metamaterial_panel", "quantum_chip", "antimatter_containment", "fusion_fuel_pellet", "he_3_canister", "rare_earth_concentrate", "uranium_fuel", "gold", "platinum", "nickel_alloy", "titanium_alloy", "superalloy", "stainless_steel", "concrete", "plastic", "rubber", "glass_panel", "heat_exchanger", "cryo_unit", "radiation_shield", "pressure_door", "battery_bank", "fusion_reactor", "ship_engine_mk_ii", "ship_engine_mk_iii", "charter_beacon",
}
KNOWN_MACHINES = {"crusher", "arc_furnace", "assembler", "sinter_press", "wire_mill", "circuit_assembler", "control_assembler",
    "glass_kiln", "polymerizer", "electrolyzer", "leach_unit", "plate_roller", "pipe_drawer", "rod_mill", "sheet_roller",
    "gear_cutter", "bearing_press", "motor_assembler", "battery_assembler", "sensor_assembler", "servo_assembler",
    "computer_assembler", "radiator_assembler", "solar_assembler", "heat_pipe_press", "tank_fabricator",
    "drill_head_fabricator", "mining_head_fabricator", "fabricator_head_fabricator", "thruster_assembler",
    "ship_engine_assembler", "ai_core_assembler", "reactor_assembler",
    "solar_panel", "battery_bank", "rtg", "fuel_cell", "radiator", "induction_furnace",
    "solar_furnace", "fractionator", "bore_rig", "muncher", "grinder", "printer",
    "sorter", "magnetic_separator", "centrifuge", "chemical_reactor", "crystal_grower", "foundry",
    "drone_dock", "assembly_bay", "nav_assembler", "comms_assembler", "shield_assembler", "turret_assembler",
    "hab_assembler", "medbay_assembler", "solar_array_assembler", "fusion_assembler", "quantum_assembler",
    "antimatter_assembler",
    "refinery", "electrorefinery", "alloy_forge", "ceramic_kiln", "glassblower", "wire_drawer",
    "circuit_etcher", "control_fabricator", "drone_assembler", "shipyard", "station_assembler",
    "life_support_assembler", "research_lab", "quantum_lab", "solar_foundry", "reactor_foundry",
    "turret_foundry", "comms_foundry"}


def main() -> int:
    errors: list[str] = []
    if not RECIPE_PATH.exists():
        print(f"ERROR missing {RECIPE_PATH.relative_to(ROOT)}")
        return 1
    try:
        data = json.loads(RECIPE_PATH.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        print(f"ERROR recipes.json: {exc}")
        return 1
    recipes = data.get("recipes")
    if not isinstance(recipes, dict):
        print("ERROR recipes.json must contain a recipes object")
        return 1

    seen = set()
    for recipe_id, raw in recipes.items():
        if recipe_id in seen:
            errors.append(f"duplicate recipe id: {recipe_id}")
        seen.add(recipe_id)
        if not isinstance(raw, dict):
            errors.append(f"{recipe_id}: recipe must be an object")
            continue
        if not str(raw.get("name", "")).strip():
            errors.append(f"{recipe_id}: missing name")
        if float(raw.get("time_s", 0)) <= 0:
            errors.append(f"{recipe_id}: time_s must be > 0")
        if float(raw.get("power_kw", 0)) <= 0:
            errors.append(f"{recipe_id}: power_kw must be > 0")
        machine = str(raw.get("machine", ""))
        if machine not in KNOWN_MACHINES:
            errors.append(f"{recipe_id}: unknown machine '{machine}'")
        for side in ("inputs", "outputs"):
            items = raw.get(side)
            if not isinstance(items, dict) or not items:
                errors.append(f"{recipe_id}: {side} must be a non-empty object")
                continue
            for material, qty in items.items():
                if material not in KNOWN_MATERIALS:
                    errors.append(f"{recipe_id}: unknown {side} material '{material}'")
                if not isinstance(qty, int) or qty <= 0:
                    errors.append(f"{recipe_id}: {side} quantity for {material} must be a positive integer")

    if errors:
        for err in errors:
            print(f"ERROR {err}")
        print(f"\nFAILED with {len(errors)} content error(s)")
        return 1
    print(f"checked {len(recipes)} recipes")
    print("OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
