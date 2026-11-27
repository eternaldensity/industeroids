extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "crusher"
    recipe_ids = ["crush_iron", "crush_iron2"]
    power_kw = 15.0
    accent_color = Color(0.62, 0.42, 0.28)
    body_size = Vector3(2.0, 1.8, 2.0)
    has_rotor = true
    rotor_speed = 4.2
    display_name = "Crusher"
    base_shape = "cone"
    super._ready()
