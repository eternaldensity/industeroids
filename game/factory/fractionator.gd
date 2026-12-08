extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "fractionator"
    recipe_ids = ["fractionate_gas", "fractionate_oil"]
    power_kw = 80.0
    accent_color = Color(0.35, 0.85, 0.8)
    body_size = Vector3(2, 2.5, 2)
    display_name = "Fractionator"
    base_shape = "cylinder"
    has_rotor = true
    super._ready()
