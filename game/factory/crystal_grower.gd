extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "crystal_grower"
    recipe_ids = ["grow_wafer", "grow_microchip", "grow_crystal"]
    power_kw = 75.0
    accent_color = Color(0.6, 0.75, 0.9)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Crystal Grower"
    base_shape = "cylinder"
    super._ready()
