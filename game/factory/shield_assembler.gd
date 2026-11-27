extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "shield_assembler"
    recipe_ids = ["assemble_shield", "shield_heavy", "shield_light"]
    power_kw = 150.0
    accent_color = Color(0.45, 0.65, 0.95)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Shield Assembler"
    base_shape = "box"
    super._ready()
