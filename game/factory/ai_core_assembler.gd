extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "ai_core_assembler"
    recipe_id = "assemble_ai_core"
    power_kw = 180.0
    accent_color = Color(0.6, 0.35, 0.85)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "AI Core Assembler"
    base_shape = "cylinder"
    super._ready()
