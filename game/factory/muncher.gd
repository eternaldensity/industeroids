extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "muncher"
    recipe_ids = ["munch_surface"]
    power_kw = 20.0
    accent_color = Color(0.65, 0.5, 0.35)
    body_size = Vector3(2, 1.5, 2)
    display_name = "Muncher"
    base_shape = "cone"
    has_rotor = true
    super._ready()
