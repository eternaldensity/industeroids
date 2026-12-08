extends "res://game/factory/generator.gd"

func _ready() -> void:
    machine_type = "radiator"
    display_name = "Radiator"
    power_output = 40.0
    accent_color = Color(1.0, 0.4, 0.35)
    super._ready()
