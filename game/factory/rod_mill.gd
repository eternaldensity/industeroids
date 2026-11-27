extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "rod_mill"
    recipe_id = "mill_rod"
    power_kw = 30.0
    accent_color = Color(0.55, 0.6, 0.67)
    body_size = Vector3(2.0, 1.6.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Rod Mill"
    base_shape = "cylinder"
    super._ready()
