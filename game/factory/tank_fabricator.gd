extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "tank_fabricator"
    recipe_id = "fabricate_tank"
    power_kw = 70.0
    accent_color = Color(0.55, 0.6, 0.55)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Tank Fabricator"
    base_shape = "cylinder"
    super._ready()
