extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "battery_assembler"
    recipe_ids = ["assemble_battery", "battery_heavy", "battery_capacitor", "make_battery_bank"]
    power_kw = 55.0
    accent_color = Color(0.3, 0.65, 0.4)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Battery Assembler"
    base_shape = "flat"
    super._ready()
