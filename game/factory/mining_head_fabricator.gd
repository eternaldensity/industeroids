extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "mining_head_fabricator"
    recipe_ids = ["fabricate_mining_head", "make_rig_module"]
    power_kw = 110.0
    accent_color = Color(0.55, 0.48, 0.42)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Mining Head Fabricator"
    base_shape = "cylinder"
    super._ready()
