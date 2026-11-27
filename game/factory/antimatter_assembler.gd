extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "antimatter_assembler"
    recipe_ids = ["assemble_antimatter", "antimatter_heavy", "antimatter_light", "make_antimatter_module", "make_antimatter_containment"]
    power_kw = 280.0
    accent_color = Color(0.9, 0.25, 0.75)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Antimatter Assembler"
    base_shape = "box"
    super._ready()
