extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "glassblower"
    recipe_ids = ["blow_glass", "fiberglass", "lens_polish", "glass_panel", "glass_tube", "glass_sensor", "glass_insulation", "make_glass_panel"]
    power_kw = 60.0
    accent_color = Color(0.6, 0.8, 0.9)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Glassblower"
    base_shape = "dome"
    super._ready()
