extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "reactor_assembler"
    recipe_id = "assemble_reactor_core"
    power_kw = 220.0
    accent_color = Color(0.9, 0.45, 0.2)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Reactor Assembler"
    base_shape = "cylinder"
    super._ready()
