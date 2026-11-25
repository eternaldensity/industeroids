extends RefCounted

# Canonical machine scene registry shared by save/load and claim persistence.
# Add new buildable machines here and in the player build list.

const COSTS := {
    "furnace": 40, "mining_rig": 70, "belt": 10, "storage": 20, "generator": 80,
    "fabricator": 90, "crusher": 60, "arc_furnace": 150, "assembler": 120, "sinter_press": 50,
    "wire_mill": 70, "circuit_assembler": 110, "control_assembler": 160,
}

const SCENES := {
    "furnace": "res://game/factory/furnace.gd",
    "fabricator": "res://game/factory/fabricator.gd",
    "mining_rig": "res://game/factory/mining_rig.gd",
    "storage": "res://game/factory/storage.gd",
    "generator": "res://game/factory/generator.gd",
    "belt": "res://game/factory/belt.gd",
    "crusher": "res://game/factory/crusher.gd",
    "arc_furnace": "res://game/factory/arc_furnace.gd",
    "assembler": "res://game/factory/assembler.gd",
    "sinter_press": "res://game/factory/sinter_press.gd",
    "wire_mill": "res://game/factory/wire_mill.gd",
    "circuit_assembler": "res://game/factory/circuit_assembler.gd",
    "control_assembler": "res://game/factory/control_assembler.gd",
}
