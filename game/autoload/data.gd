extends Node

# Minimal data table for the vertical slice. Full data loading lands in Phase 2.

const U_KG: float = 50.0

var items: Dictionary = {
    "iron_ore": {"name": "Iron ore", "mass_kg": 50, "value_cr": 20},
    "iron_ingot": {"name": "Iron ingot", "mass_kg": 50, "value_cr": 80},
    "steel_plate": {"name": "Steel plate", "mass_kg": 50, "value_cr": 200},
}

var machines: Dictionary = {
    "furnace": {"name": "Furnace", "power_kw": 60.0, "heat_kw": 40.0, "rate_u_min": 100.0},
    "mining_rig": {"name": "Mining rig", "power_kw": 25.0, "heat_kw": 15.0, "rate_u_min": 600.0},
}

func _ready() -> void:
    pass
