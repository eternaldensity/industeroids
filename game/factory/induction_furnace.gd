extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "induction_furnace"
    recipe_ids = ["induction_steel", "induction_ingot"]
    power_kw = 200.0
    accent_color = Color(1.0, 0.55, 0.2)
    body_size = Vector3(2, 2, 2)
    display_name = "Induction Furnace"
    base_shape = "cylinder"
    has_rotor = true
    super._ready()
