extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "solar_furnace"
    recipe_ids = ["solar_steel", "solar_ingot"]
    power_kw = 60.0
    accent_color = Color(0.95, 0.85, 0.35)
    body_size = Vector3(2, 2, 2)
    display_name = "Solar Furnace"
    base_shape = "dome"
    super._ready()
