extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "control_assembler"
    recipe_ids = ["assemble_control", "control_regulator", "control_heavy2", "assemble_control3"]
    power_kw = 120.0
    accent_color = Color(0.58, 0.46, 0.88)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = true
    rotor_speed = 1.6
    display_name = "Control Assembler"
    base_shape = "flat"
    super._ready()
