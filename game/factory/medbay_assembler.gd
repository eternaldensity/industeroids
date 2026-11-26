extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "medbay_assembler"
    recipe_id = "assemble_medbay"
    power_kw = 170.0
    accent_color = Color(0.85, 0.9, 0.92)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Medbay Assembler"
    super._ready()
