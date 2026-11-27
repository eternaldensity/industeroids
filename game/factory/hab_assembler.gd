extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "hab_assembler"
    recipe_ids = ["assemble_hab_panel", "hab_heavy", "hab_light"]
    power_kw = 80.0
    accent_color = Color(0.75, 0.72, 0.62)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Hab Assembler"
    base_shape = "box"
    super._ready()
