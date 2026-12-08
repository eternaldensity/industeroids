extends Node

# Tutorial / objective chain for the vertical slice.
# Each step advances from real player state, not timers, so it teaches the
# actual loop: scan -> drill -> collect -> smelt -> sell -> automate -> refine
# -> assemble -> deliver the charter contract.

const Materials = preload("res://game/factory/materials.gd")

var steps: Array[Dictionary] = [
    {"text": "0. You start with 60 cr (charter advance). Sell processed goods at the terminal (T) for more. Press B and pick Mining Rig (70 cr) on iron ore, then a Belt (10 cr) toward the furnace. The starter generator powers both.", "done": false},
    {"text": "1. Hold Q to scan. Red iron, blue ice, green copper, gold silicon.", "done": false},
    {"text": "2. Hold LMB to drill. Hardness sets the time; the bar under the crosshair fills.", "done": false},
    {"text": "3. Walk over drops to collect them. Press I to inspect cargo and vent unwanted rock.", "done": false},
    {"text": "4. Take ore to the furnace and press E. Ice + iron smelts into steel.", "done": false},
    {"text": "5. Press E again at the furnace to collect ingots, then T at the terminal to sell.", "done": false},
    {"text": "6. Build automation: B, then 2 = mining rig, 3 = belt. The starter generator powers them.", "done": false},
    {"text": "7. Build a Fabricator from the build palette (B, then Tab to page 2 if needed). It turns 4 steel into 2 beams.", "done": false},
    {"text": "8. Deliver 6 steel beams at the terminal (T) to complete the charter.", "done": false},
    {"text": "9. Cold Forge: build a Crusher, Arc Furnace, and Assembler. Deliver 4 frames + 6 beams at the terminal.", "done": false},
    {"text": "10. Electronics: build Wire Mill, Circuit Assembler, and Control Assembler. Deliver 2 control units + 6 circuits.", "done": false},
    {"text": "11. Alloy: smelt nickel and aluminum, roll plates, and deliver 4 nickel + 4 aluminum + 4 plate.", "done": false},
    {"text": "12. Systems: assemble computers, sensors, and servos, then deliver 2 of each.", "done": false},
    {"text": "13. Research: build a Research Lab, produce research data and science packs, deliver 2 of each.", "done": false},
    {"text": "14. Energy: build solar arrays and fusion cores, deliver 2 of each.", "done": false},
]

var current_step: int = 0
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

func _process(_delta: float) -> void:
    if current_step >= steps.size():
        return
    _check_step()
    _update_label()

func _check_step() -> void:
    if current_step >= steps.size() or player == null:
        return
    match current_step:
        0:
            if get_tree().get_nodes_in_group("mining_rig").size() > 0 and get_tree().get_nodes_in_group("belt").size() > 0:
                _advance()
        1:
            if player.scan_strength > 0.5:
                _advance()
        2:
            if asteroid != null and asteroid.get_removed_mass_t() > 1.0:
                _advance()
        3:
            if player.cargo_units > 0:
                _advance()
        4:
            if player.ores_deposited > 0:
                _advance()
        5:
            if player.credits_earned > 0:
                _advance()
        6:
            if get_tree().get_nodes_in_group("mining_rig").size() > 0 \
                    and get_tree().get_nodes_in_group("belt").size() > 0:
                _advance()
        7:
            if get_tree().get_nodes_in_group("fabricator").size() > 0:
                _advance()
        8:
            if _has_steel():
                _advance()
        9:
            if player.contract_complete:
                _advance()
        10:
            if player.forge_complete:
                _advance()
        11:
            if player.electronics_complete:
                _advance()
        12:
            if player.alloy_complete:
                _advance()
        13:
            if player.systems_complete:
                _advance()
        14:
            if player.research_complete:
                _advance()
        15:
            if player.energy_complete:
                _advance()

func _has_steel() -> bool:
    for f in get_tree().get_nodes_in_group("furnace"):
        if f.has_method("get_output_items") and f.get_output_items().get(Materials.STEEL, 0) > 0:
            return true
    return player.cargo.get(Materials.STEEL, 0) > 0

func _advance() -> void:
    current_step += 1
    _update_label()

func _update_label() -> void:
    if label == null:
        return
    if current_step < steps.size():
        label.text = "STEP %d/%d  ·  %s" % [current_step + 1, steps.size(), steps[current_step]["text"]]
    else:
        label.text = "ALL CONTRACTS COMPLETE. The belt is yours — expand, automate, and chase richer rock."
