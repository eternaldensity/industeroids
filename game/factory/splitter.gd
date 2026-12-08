extends "res://game/factory/logistics_base.gd"

# Splitter: one input stream, two output ports. Items alternate between the
# ports; belts anchored at each port drain their own stream.

func _ready() -> void:
    machine_type = "splitter"
    display_name = "Splitter"
    accent_color = Color(0.95, 0.75, 0.30)
    port_offsets = [Vector3(-1.35, 0.1, 0.0), Vector3(1.35, 0.1, 0.0)]
    super._ready()

func _port_name(i: int) -> String:
    return "A" if i == 0 else "B"
