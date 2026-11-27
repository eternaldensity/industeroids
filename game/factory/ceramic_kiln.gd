extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "ceramic_kiln"
    recipe_ids = ["fire_brick", "ceramic_plate", "ceramic_insulator", "ceramic_tile", "ceramic_crucible", "kiln_ceramic", "kiln_insulation", "kiln_cooling", "make_concrete", "make_rad_shield"]
    power_kw = 60.0
    accent_color = Color(0.62, 0.5, 0.38)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Ceramic Kiln"
    base_shape = "dome"
    super._ready()
