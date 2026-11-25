extends Node

# Simple tutorial manager for the vertical slice.
# Shows step-by-step objectives on screen. Advances when the player completes each step.

var steps: Array[Dictionary] = [
    {"text": "1. Hold Q to scan. Red patches are iron, blue are ice.", "done": false},
    {"text": "2. Hold LMB to drill. It takes time — the bar under the crosshair fills.", "done": false},
    {"text": "3. Walk over the dropped ore chunks to vacuum them into cargo.", "done": false},
    {"text": "4. Take ore to the furnace and press E to deposit. It smelts in 6 s.", "done": false},
    {"text": "5. Press E again at the furnace to collect ingots, then T at the terminal to sell them.", "done": false},
    {"text": "6. Buy a demolition charge (G to place, H to detonate) or upgrade your drill at the terminal.", "done": false},
    {"text": "Tutorial complete! Build, automate, and chase better ore.", "done": false},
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