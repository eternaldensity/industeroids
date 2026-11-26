extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "comms_assembler"
    recipe_ids = ["assemble_comms", "comms_heavy", "comms_light"]
    power_kw = 130.0
    accent_color = Color(0.55, 0.75, 0.9)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Comms Assembler"
    super._ready()
