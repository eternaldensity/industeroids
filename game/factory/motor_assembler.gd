extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "motor_assembler"
    recipe_ids = ["assemble_motor", "motor_heavy", "motor_fuel"]
    power_kw = 60.0
    accent_color = Color(0.52, 0.44, 0.38)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Motor Assembler"
    base_shape = "flat"
    super._ready()
