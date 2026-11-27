extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "assembler"
    recipe_ids = ["assemble_frame", "assemble_frame2", "make_pressure_door"]
    power_kw = 40.0
    accent_color = Color(0.28, 0.78, 0.86)
    body_size = Vector3(2.0, 1.8, 2.0)
    has_rotor = true
    rotor_speed = 2.8
    display_name = "Assembler"
    base_shape = "flat"
    super._ready()
