extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "bore_rig"
    recipe_ids = ["bore_ore"]
    power_kw = 40.0
    accent_color = Color(0.9, 0.65, 0.3)
    body_size = Vector3(2, 2.5, 2)
    display_name = "Bore Rig"
    base_shape = "cylinder"
    has_rotor = true
    rotor_speed = 3.2
    super._ready()
