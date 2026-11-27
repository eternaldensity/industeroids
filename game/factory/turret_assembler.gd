extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "turret_assembler"
    recipe_ids = ["assemble_turret", "turret_heavy", "turret_light"]
    power_kw = 160.0
    accent_color = Color(0.6, 0.35, 0.3)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Turret Assembler"
    base_shape = "box"
    super._ready()
