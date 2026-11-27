extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "drone_assembler"
    recipe_ids = ["assemble_nav", "assemble_comms", "assemble_drone_brain", "assemble_drone2", "assemble_drone_pack", "make_swarm"]
    power_kw = 130.0
    accent_color = Color(0.4, 0.7, 0.6)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Drone Assembler"
    base_shape = "box"
    super._ready()
