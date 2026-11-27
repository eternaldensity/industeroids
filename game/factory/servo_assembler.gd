extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "servo_assembler"
    recipe_ids = ["assemble_servo", "servo_heavy", "servo_lubricated"]
    power_kw = 70.0
    accent_color = Color(0.6, 0.5, 0.4)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Servo Assembler"
    base_shape = "flat"
    super._ready()
