extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "solar_assembler"
    recipe_id = "assemble_solar"
    power_kw = 65.0
    accent_color = Color(0.18, 0.3, 0.55)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Solar Assembler"
    base_shape = "box"
    super._ready()
