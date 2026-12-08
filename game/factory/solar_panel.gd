extends "res://game/factory/generator.gd"

func _ready() -> void:
    machine_type = "solar_panel"
    display_name = "Solar Panel"
    power_output = 60.0
    accent_color = Color(0.95, 0.85, 0.3)
    super._ready()
