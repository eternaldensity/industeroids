extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "leach_unit"
    recipe_ids = ["leach_nickel", "make_rare_earth"]
    power_kw = 60.0
    accent_color = Color(0.7, 0.85, 0.25)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Leach Unit"
    base_shape = "cylinder"
    super._ready()
