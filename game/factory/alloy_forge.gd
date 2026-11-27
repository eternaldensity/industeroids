extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "alloy_forge"
    recipe_ids = ["alloy_stainless", "alloy_duralumin", "alloy_marine", "alloy_super", "alloy_tool", "alloy_light", "alloy_truss", "alloy_heatsink", "alloy_regulator", "make_refinery_module", "make_foundry_module", "make_nickel_alloy", "make_titanium_alloy", "alloy_superalloy"]
    power_kw = 120.0
    accent_color = Color(0.6, 0.52, 0.45)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.2
    display_name = "Alloy Forge"
    base_shape = "dome"
    super._ready()
