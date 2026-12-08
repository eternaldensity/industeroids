extends "res://game/factory/logistics_base.gd"

# Merger: many input belts deposit here, one output port drains the FIFO
# buffer. Use it to combine two production lines onto a single belt.

func _ready() -> void:
    machine_type = "merger"
    display_name = "Merger"
    accent_color = Color(0.45, 0.75, 0.95)
    port_offsets = [Vector3(0.0, 0.1, 1.35)]
    super._ready()

func _port_name(_i: int) -> String:
    return "OUT"
