extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "life_support_assembler"
    recipe_ids = ["make_oxygen", "make_water", "make_tank", "make_oxygen2", "make_water2", "make_life_module", "make_he3", "make_cryo"]
    power_kw = 100.0
    accent_color = Color(0.25, 0.5, 0.85)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Life Support Assembler"
    base_shape = "box"
    super._ready()
