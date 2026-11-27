extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "wire_drawer"
    recipe_ids = ["draw_copper_wire", "draw_aluminum_wire", "draw_fine_wire", "draw_wire_bundle", "draw_heat_wire", "draw_magnet", "draw_capacitor"]
    power_kw = 55.0
    accent_color = Color(0.92, 0.58, 0.26)
    body_size = Vector3(2.0, 1.6.0, 2.0)
    has_rotor = true
    rotor_speed = 3.2
    display_name = "Wire Drawer"
    base_shape = "cylinder"
    super._ready()
