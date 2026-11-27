extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "refinery"
    recipe_ids = ["refine_nickel", "refine_aluminum", "refine_copper", "refine_iron", "refine_silicon", "refine_quartz", "refine_magnet", "refine_lubricant", "refine_coolant"]
    power_kw = 90.0
    accent_color = Color(0.55, 0.45, 0.35)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Refinery"
    base_shape = "dome"
    super._ready()
