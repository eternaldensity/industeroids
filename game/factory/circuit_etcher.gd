extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "circuit_etcher"
    recipe_ids = ["etch_circuit", "etch_control", "etch_computer", "etch_sensor", "etch_servo", "etch_microchip", "etch_resistor", "etch_transistor"]
    power_kw = 90.0
    accent_color = Color(0.2, 0.68, 0.36)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Circuit Etcher"
    super._ready()
