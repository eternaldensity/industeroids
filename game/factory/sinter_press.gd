extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "sinter_press"
    recipe_ids = ["sinter_brick", "sinter_brick2"]
    power_kw = 20.0
    accent_color = Color(0.70, 0.56, 0.38)
    body_size = Vector3(2.0, 1.6, 2.0)
    has_rotor = false
    display_name = "Sinter Press"
    base_shape = "box"
    super._ready()
