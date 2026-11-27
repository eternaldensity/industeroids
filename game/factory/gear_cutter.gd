extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "gear_cutter"
    recipe_id = "cut_gear"
    power_kw = 35.0
    accent_color = Color(0.48, 0.52, 0.58)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Gear Cutter"
    base_shape = "cylinder"
    super._ready()
