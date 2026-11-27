extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "comms_foundry"
    recipe_ids = ["comms2", "nav2", "sensor_pack", "comms_small", "nav_small"]
    power_kw = 160.0
    accent_color = Color(0.55, 0.75, 0.9)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Comms Foundry"
    base_shape = "box"
    super._ready()
