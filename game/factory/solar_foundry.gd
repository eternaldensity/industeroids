extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "solar_foundry"
    recipe_ids = ["solar_array2", "solar_cell2", "radiator2", "solar_panel", "radiator_small", "make_metamaterial"]
    power_kw = 120.0
    accent_color = Color(0.2, 0.4, 0.7)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Solar Foundry"
    base_shape = "box"
    super._ready()
