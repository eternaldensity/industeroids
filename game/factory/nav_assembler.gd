extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "nav_assembler"
    recipe_ids = ["assemble_nav_computer", "nav_heavy", "nav_light", "make_nav_module"]
    power_kw = 130.0
    accent_color = Color(0.35, 0.55, 0.8)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Nav Assembler"
    base_shape = "box"
    super._ready()
