extends Node

# Global game state for the vertical slice. Kept deliberately small.

var player: Node3D
var current_asteroid: Node3D
var time_scale: float = 1.0
var paused: bool = false

func _ready() -> void:
    print("Industeroids vertical slice booting")

func set_time_scale(s: float) -> void:
    time_scale = clampf(s, 0.0, 60.0)
    Engine.time_scale = time_scale
