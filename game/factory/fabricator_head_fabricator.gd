extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "fabricator_head_fabricator"
    recipe_ids = ["fabricate_fabricator_head", "make_fab_module"]
    power_kw = 130.0
    accent_color = Color(0.45, 0.55, 0.65)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Fab Head Fabricator"
    base_shape = "cylinder"
    super._ready()
