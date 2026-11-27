extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "wire_mill"
    recipe_id = "wire_copper"
    power_kw = 40.0
    accent_color = Color(0.90, 0.55, 0.25)
    body_size = Vector3(2.0, 1.8, 2.0)
    has_rotor = true
    rotor_speed = 5.0
    display_name = "Wire Mill"
    base_shape = "cylinder"
    super._ready()
