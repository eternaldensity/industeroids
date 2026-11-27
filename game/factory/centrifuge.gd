extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "centrifuge"
    recipe_ids = ["centrifuge_ice", "centrifuge_water", "centrifuge_carbon"]
    power_kw = 55.0
    accent_color = Color(0.45, 0.65, 0.85)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Centrifuge"
    base_shape = "cylinder"
    super._ready()
