extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "quantum_lab"
    recipe_ids = ["quantum_core", "antimatter_cell2", "fusion_core2", "quantum_computer", "quantum_antimatter"]
    power_kw = 240.0
    accent_color = Color(0.65, 0.3, 0.9)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Quantum Lab"
    base_shape = "box"
    super._ready()
