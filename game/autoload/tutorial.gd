extends Node

# Simple tutorial manager for the vertical slice.
# Shows step-by-step objectives on screen. Advances when the player completes each step.

var steps: Array[Dictionary] = [
    {"text": "Step 1: Look for red iron-ore patches on the surface. Aim at one.", "done": false},
    {"text": "Step 2: LMB (or E) to drill. The reticle turns red over rock. Collect iron.", "done": false},
    {"text": "Step 3: Walk to the orange furnace, press E to deposit ore. Watch it smelt.", "done": false},
    {"text": "Step 4: Press B for build mode, aim at a flat spot, LMB to place a furnace.", "done": false},
    {"text": "Step 5: RMB (5m charge) or MMB (10m). Watch the mass and spin change.", "done": false},
    {"text": "Step 6: Press F5 to save, F9 to load. Try drilling a hole and walking in.", "done": false},
    {"text": "Tutorial complete! Explore, build, and experiment.", "done": false},
]

var current_step: int = 0
var step_timer: float = 0.0
var step_complete: bool = false

var label: Label
var asteroid: Node
var player: Node

func _ready() -> void:
    call_deferred("_setup")

func _setup() -> void:
    asteroid = get_tree().get_first_node_in_group("asteroid")
    player = get_tree().get_first_node_in_group("player")
    if player != null:
        label = player.get_node_or_null("HUD/TutorialPanel/TutorialLabel")
    if label == null:
        var hud = get_tree().root.find_child("HUD", true, false)
        if hud:
            label = Label.new()
            label.position = Vector2(16, 160)
            label.size = Vector2(600, 60)
            label.add_theme_font_size_override("font_size", 15)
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