extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "circuit_assembler"
    recipe_ids = ["print_circuit", "print_microchip", "print_memory", "print_processor", "print_circuit2"]
    power_kw = 80.0
    accent_color = Color(0.20, 0.75, 0.38)
    body_size = Vector3(2.0, 1.8, 2.0)
    has_rotor = true
    rotor_speed = 2.0
    display_name = "Circuit Assembler"
    super._ready()
