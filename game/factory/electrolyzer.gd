extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "electrolyzer"
    recipe_id = "electrolyze_water"
    power_kw = 50.0
    accent_color = Color(0.3, 0.55, 0.85)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Electrolyzer"
    base_shape = "cylinder"
    super._ready()
