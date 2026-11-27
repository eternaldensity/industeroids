extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "computer_assembler"
    recipe_ids = ["assemble_computer", "computer_heavy", "computer_processor"]
    power_kw = 90.0
    accent_color = Color(0.3, 0.55, 0.75)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Computer Assembler"
    base_shape = "flat"
    super._ready()
