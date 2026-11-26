extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "fusion_assembler"
    recipe_id = "assemble_fusion_core"
    power_kw = 240.0
    accent_color = Color(0.95, 0.6, 0.2)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Fusion Assembler"
    super._ready()
