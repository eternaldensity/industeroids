extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "quantum_assembler"
    recipe_ids = ["assemble_quantum", "quantum_heavy", "quantum_light", "make_quantum_module", "make_quantum_chip", "make_exotic_lattice", "make_precursor_key", "make_precursor_interface"]
    power_kw = 230.0
    accent_color = Color(0.65, 0.3, 0.9)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Quantum Assembler"
    base_shape = "box"
    super._ready()
