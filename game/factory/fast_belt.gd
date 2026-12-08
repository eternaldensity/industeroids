extends "res://game/factory/belt.gd"

# Conveyor belt Mk II (480 u/min, double the item speed of Mk I).

func _ready() -> void:
    machine_type = "fast_belt"
    tier_name = "Mk II"
    rate_u_min = 480.0
    item_speed_base = 4.0
    super._ready()
