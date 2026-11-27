extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "radiator_assembler"
    recipe_id = "assemble_radiator"
    power_kw = 60.0
    accent_color = Color(0.7, 0.74, 0.8)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Radiator Assembler"
    base_shape = "cylinder"
    super._ready()
