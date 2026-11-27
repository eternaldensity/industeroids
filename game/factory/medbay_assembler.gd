extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "medbay_assembler"
    recipe_ids = ["assemble_medbay", "medbay_heavy", "medbay_light"]
    power_kw = 170.0
    accent_color = Color(0.85, 0.9, 0.92)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Medbay Assembler"
    base_shape = "box"
    super._ready()
