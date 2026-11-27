extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "thruster_assembler"
    recipe_ids = ["assemble_thruster", "make_thruster_module"]
    power_kw = 100.0
    accent_color = Color(0.45, 0.47, 0.52)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Thruster Assembler"
    base_shape = "cylinder"
    super._ready()
