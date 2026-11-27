extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "pipe_drawer"
    recipe_id = "draw_pipe"
    power_kw = 30.0
    accent_color = Color(0.5, 0.56, 0.64)
    body_size = Vector3(2.0, 1.6.0, 2.0)
    has_rotor = true
    rotor_speed = 3.0
    display_name = "Pipe Drawer"
    base_shape = "cylinder"
    super._ready()
