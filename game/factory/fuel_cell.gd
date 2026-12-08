extends "res://game/factory/generator.gd"

func _ready() -> void:
    machine_type = "fuel_cell"
    display_name = "Fuel Cell"
    power_output = 100.0
    accent_color = Color(1.0, 0.6, 0.25)
    super._ready()
