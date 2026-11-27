extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "bearing_press"
    recipe_id = "press_bearing"
    power_kw = 35.0
    accent_color = Color(0.66, 0.68, 0.72)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Bearing Press"
    base_shape = "box"
    super._ready()
