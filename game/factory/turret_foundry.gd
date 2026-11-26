extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "turret_foundry"
    recipe_ids = ["turret2", "shield2", "point_defense", "turret_small", "shield_small"]
    power_kw = 180.0
    accent_color = Color(0.6, 0.35, 0.3)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Turret Foundry"
    super._ready()
