extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "grinder"
    recipe_ids = ["grind_ore", "grind_copper", "grind_quartz"]
    power_kw = 30.0
    accent_color = Color(0.6, 0.6, 0.65)
    body_size = Vector3(2, 1.8, 2)
    display_name = "Grinder"
    base_shape = "cone"
    has_rotor = true
    rotor_speed = 4.0
    super._ready()
