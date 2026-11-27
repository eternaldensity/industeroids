extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "turret_foundry"
    recipe_ids = ["turret2", "shield2", "point_defense", "turret_small", "shield_small", "make_shield_module", "make_weapon_module", "make_ship_shield", "make_ship_weapon", "make_mass_driver"]
    power_kw = 180.0
    accent_color = Color(0.6, 0.35, 0.3)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Turret Foundry"
    base_shape = "box"
    super._ready()
