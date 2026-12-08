extends "res://game/factory/generator.gd"

func _ready() -> void:
    machine_type = "battery_bank"
    display_name = "Battery Bank"
    power_output = 80.0
    accent_color = Color(0.35, 0.75, 1.0)
    super._ready()
