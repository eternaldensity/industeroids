extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "shipyard"
    recipe_ids = ["build_thruster", "build_ship_engine", "build_ship_frame", "build_ship_tank", "build_ship_computer", "make_cargo_module", "make_engine_module", "make_ship_kit", "make_hauler_kit", "make_tug_kit", "make_ship_hull", "make_ship_cockpit", "make_ship_cargo", "make_ship_fuel"]
    power_kw = 180.0
    accent_color = Color(0.4, 0.42, 0.48)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Shipyard"
    base_shape = "box"
    super._ready()
