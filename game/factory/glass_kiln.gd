extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "glass_kiln"
    recipe_id = "melt_glass"
    power_kw = 45.0
    accent_color = Color(0.55, 0.8, 0.92)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Glass Kiln"
    base_shape = "dome"
    super._ready()
