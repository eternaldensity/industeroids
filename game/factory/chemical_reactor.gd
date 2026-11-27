extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "chemical_reactor"
    recipe_ids = ["synthesize_polymer", "synthesize_lubricant", "synthesize_explosive", "make_uranium", "make_plastic", "make_rubber", "synthesize_propellant"]
    power_kw = 70.0
    accent_color = Color(0.45, 0.55, 0.65)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Chemical Reactor"
    base_shape = "cylinder"
    super._ready()
