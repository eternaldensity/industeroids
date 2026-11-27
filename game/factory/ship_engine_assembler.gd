extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "ship_engine_assembler"
    recipe_ids = ["assemble_ship_engine", "make_ship_engine2", "make_ship_engine3"]
    power_kw = 200.0
    accent_color = Color(0.4, 0.42, 0.48)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Ship Engine Assembler"
    base_shape = "cylinder"
    super._ready()
