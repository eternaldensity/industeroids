extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "sorter"
    recipe_ids = ["sort_regolith", "sort_iron", "sort_copper"]
    power_kw = 30.0
    accent_color = Color(0.55, 0.6, 0.5)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Sorter"
    base_shape = "cone"
    super._ready()
