extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "magnetic_separator"
    recipe_ids = ["separate_iron", "separate_nickel", "separate_quartz"]
    power_kw = 45.0
    accent_color = Color(0.6, 0.55, 0.65)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Magnetic Separator"
    base_shape = "cylinder"
    super._ready()
