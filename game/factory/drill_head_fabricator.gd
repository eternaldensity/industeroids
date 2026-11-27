extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "drill_head_fabricator"
    recipe_id = "fabricate_drill_head"
    power_kw = 85.0
    accent_color = Color(0.5, 0.45, 0.4)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Drill Head Fabricator"
    base_shape = "cylinder"
    super._ready()
