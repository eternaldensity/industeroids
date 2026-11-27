extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "drone_dock"
    recipe_ids = ["assemble_drone_frame", "dock_frame", "dock_brain", "make_drone_kit"]
    power_kw = 110.0
    accent_color = Color(0.5, 0.58, 0.66)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Drone Dock"
    base_shape = "box"
    super._ready()
