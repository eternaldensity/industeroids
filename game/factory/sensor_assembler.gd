extends "res://game/factory/processor.gd"

func _ready() -> void:
    machine_type = "sensor_assembler"
    recipe_id = "assemble_sensor"
    power_kw = 50.0
    accent_color = Color(0.35, 0.7, 0.85)
    body_size = Vector3(2.0, 1.8.0, 2.0)
    has_rotor = false
    rotor_speed = 3.0
    display_name = "Sensor Assembler"
    super._ready()
