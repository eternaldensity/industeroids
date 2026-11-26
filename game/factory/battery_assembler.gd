extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "battery_assembler"
    recipe_id = "assemble_battery"
    power_kw = 55.0
    accent_color = Color(0.3, 0.65, 0.4)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Battery Assembler"
    super._ready()
