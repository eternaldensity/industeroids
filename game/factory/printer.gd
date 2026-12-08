extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "printer"
    recipe_ids = ["print_part", "print_frame"]
    power_kw = 60.0
    accent_color = Color(0.7, 0.5, 0.95)
    body_size = Vector3(2, 2, 2)
    display_name = "Printer"
    base_shape = "box"
    super._ready()
