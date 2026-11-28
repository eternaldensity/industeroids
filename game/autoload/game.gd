extends Node

# Global game state for the vertical slice. Kept deliberately small.

var player: Node3D
var current_asteroid: Node3D
var time_scale: float = 1.0
var paused: bool = false

func _ready() -> void:
    print("Industeroids vertical slice booting")
    # Keep the game window from being clipped by the OS taskbar: size the
    # window to the usable work area (taskbar excluded) instead of the full
    # screen.
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
    var usable: Rect2i = DisplayServer.screen_get_usable_rect()
    DisplayServer.window_set_position(usable.position)
    DisplayServer.window_set_size(usable.size)

func set_time_scale(s: float) -> void:
    time_scale = clampf(s, 0.0, 60.0)
    Engine.time_scale = time_scale
