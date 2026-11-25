extends RefCounted

# Canonical machine scene registry shared by save/load and claim persistence.
# Add new buildable machines here and in the player build list.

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
}
