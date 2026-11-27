extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "assembly_bay"
    recipe_ids = ["assemble_drone_brain", "bay_nav", "bay_comms", "make_nano"]
    power_kw = 120.0
    accent_color = Color(0.4, 0.7, 0.6)
    body_size = Vector3(2.0, 2.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Assembly Bay"
    base_shape = "box"
    super._ready()
