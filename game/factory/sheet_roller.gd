extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "sheet_roller"
    recipe_id = "roll_sheet"
    power_kw = 30.0
    accent_color = Color(0.64, 0.7, 0.78)
    body_size = Vector3(2.0, 1.6.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Sheet Roller"
    base_shape = "cylinder"
    super._ready()
