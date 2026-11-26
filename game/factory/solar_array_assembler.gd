extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "solar_array_assembler"
    recipe_id = "assemble_solar_array"
    power_kw = 150.0
    accent_color = Color(0.2, 0.4, 0.7)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Solar Array Assembler"
    super._ready()
