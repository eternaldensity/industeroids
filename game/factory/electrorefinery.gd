extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "electrorefinery"
    recipe_ids = ["electro_nickel", "electro_copper", "electro_wafer", "electro_iron", "electro_gold", "electro_microchip", "electro_capacitor", "electro_transistor", "make_gold", "make_platinum"]
    power_kw = 100.0
    accent_color = Color(0.35, 0.55, 0.85)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Electrorefinery"
    base_shape = "dome"
    super._ready()
