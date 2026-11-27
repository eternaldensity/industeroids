extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "arc_furnace"
    recipe_ids = ["arc_steel", "arc_steel2"]
    power_kw = 150.0
    accent_color = Color(1.0, 0.42, 0.12)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    display_name = "Arc Furnace"
    base_shape = "dome"
    super._ready()
