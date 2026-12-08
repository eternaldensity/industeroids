extends "res://game/factory/generator.gd"

func _ready() -> void:
    machine_type = "rtg"
    display_name = "RTG"
    power_output = 90.0
    accent_color = Color(0.45, 0.95, 0.55)
    super._ready()
