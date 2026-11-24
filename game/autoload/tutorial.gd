extends Node

# Simple tutorial manager for the vertical slice.
# Shows step-by-step objectives on screen. Advances when the player completes each step.

var steps: Array[Dictionary] = [
    {"text": "Step 1: Press F to scan the asteroid. Look for iron ore (red).", "done": false},
    {"text": "Step 2: Aim at iron ore and hold LMB to drill. Collect 20 units.", "done": false},
    {"text": "Step 3: Carry ore to the furnace (orange box). It auto-processes.", "done": false},
    {"text": "Step 4: Press B for build mode. Aim at a flat surface, LMB to place a furnace.", "done": false},
    {"text": "Step 5: Press RMB (shaped charge 5m) on the asteroid. Watch the mass change!", "done": false},
    {"text": "Step 6: Press F5 to save. Press F9 to load. Try it!", "done": false},
    {"text": "Tutorial complete! Explore, build, and experiment.", "done": false},
]

var current_step: int = 0
var step_timer: float = 0.0
var step_complete: bool = false

var label: Label
var asteroid: Node
var player: Node

func _ready() -> void:
    asteroid = get_tree().get_first_node_in_group("asteroid")
    player = get_tree().get_first_node_in_group("player")
    # find or create label
    var hud = get_tree().root.find_child("HUD", true, false)
    if hud:
        label = Label.new()
        label.position = Vector2(16, 160)
        label.size = Vector2(600, 60)
        label.add_theme_font_size_override("font_size", 16)
        label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
        hud.add_child(label)
    _update_label()

func _process(delta: float) -> void:
    if current_step >= steps.size():
        if label:
            label.text = "Tutorial complete! Explore, build, experiment."
        return
    step_timer += delta
    _check_step()
    _update_label()

func _check_step() -> void:
    if current_step >= steps.size():
        return
    match current_step:
        0:
            # scan: just wait 3s
            if step_timer > 3.0:
                _advance()
        1:
            # drill 20 units: check if player has drilled
            if asteroid != null and asteroid.get_removed_mass_t() > 1.0:
                _advance()
        2:
            # carry ore to furnace: wait 5s
            if step_timer > 5.0:
                _advance()
        3:
            # build mode: check if any furnace was placed
            var furnaces = get_tree().get_nodes_in_group("furnace")
            if furnaces.size() > 1:  # more than the one in main.tscn
                _advance()
        4:
            # shaped charge: check if removed mass > 50t
            if asteroid != null and asteroid.get_removed_mass_t() > 50.0:
                _advance()
        5:
            # save/load: wait 3s
            if step_timer > 3.0:
                _advance()
        6:
            _advance()

func _advance() -> void:
    current_step += 1
    step_timer = 0.0
    _update_label()

func _update_label() -> void:
    if label == null:
        return
    if current_step < steps.size():
        label.text = steps[current_step]["text"]
    else:
        label.text = "Tutorial complete! Explore, build, experiment."