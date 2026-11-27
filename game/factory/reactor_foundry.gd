extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "reactor_foundry"
    recipe_ids = ["reactor_core2", "fusion_core3", "heat_pipe2", "reactor_small", "fusion_small", "make_reactor_module", "make_ship_reactor"]
    power_kw = 220.0
    accent_color = Color(0.9, 0.45, 0.2)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Reactor Foundry"
    base_shape = "box"
    super._ready()
