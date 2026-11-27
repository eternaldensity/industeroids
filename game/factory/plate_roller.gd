extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "plate_roller"
    recipe_id = "roll_plate"
    power_kw = 30.0
    accent_color = Color(0.6, 0.66, 0.74)
    body_size = Vector3(2.0, 1.6.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Plate Roller"
    base_shape = "cylinder"
    super._ready()
