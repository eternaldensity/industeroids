extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "foundry"
    recipe_ids = ["cast_plate", "cast_truss", "cast_heatsink", "cast_stainless"]
    power_kw = 60.0
    accent_color = Color(0.55, 0.4, 0.3)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Foundry"
    base_shape = "dome"
    super._ready()
