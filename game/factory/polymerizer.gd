extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "polymerizer"
    recipe_id = "polymerize"
    power_kw = 35.0
    accent_color = Color(0.45, 0.55, 0.65)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Polymerizer"
    base_shape = "cylinder"
    super._ready()
