extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "control_fabricator"
    recipe_ids = ["fabricate_control", "fabricate_computer", "fabricate_ai", "fabricate_nav", "fabricate_comms2", "fabricate_memory", "fabricate_processor2"]
    power_kw = 110.0
    accent_color = Color(0.58, 0.46, 0.88)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Control Fabricator"
    base_shape = "flat"
    super._ready()
