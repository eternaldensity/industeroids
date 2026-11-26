extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "heat_pipe_press"
    recipe_id = "press_heat_pipe"
    power_kw = 45.0
    accent_color = Color(0.72, 0.55, 0.4)
    body_size = Vector3(2.0, 1.6.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Heat Pipe Press"
    super._ready()
