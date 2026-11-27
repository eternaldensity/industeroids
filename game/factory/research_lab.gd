extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "research_lab"
    recipe_ids = ["research_basic", "research_advanced", "research_pack", "research_data2", "research_science2"]
    power_kw = 150.0
    accent_color = Color(0.3, 0.8, 0.9)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Research Lab"
    base_shape = "box"
    super._ready()
