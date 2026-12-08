extends Node

const Materials = preload("res://game/factory/materials.gd")

# Data-driven contract board. Template contracts live in contracts.json and
# consume converted cargo for credits. Single-player/offline for now.

const PATH := "res://data/content/contracts.json"

var contracts: Dictionary = {}
var completed: Dictionary = {}

func _ready() -> void:
    load_contracts()

func load_contracts() -> void:
    contracts.clear()
    if not FileAccess.file_exists(PATH):
        return
    var file := FileAccess.open(PATH, FileAccess.READ)
    if file == null:
        return
    var json := JSON.new()
    if json.parse(file.get_as_text()) != OK:
        push_error("Contracts: JSON parse error: %s" % json.get_error_message())
        return
    var root: Variant = json.data
    if root is Dictionary and root.get("contracts") is Dictionary:
        contracts = root["contracts"]

func get_contracts() -> Dictionary:
    return contracts

func is_complete(id: String) -> bool:
    return int(completed.get(id, 0)) > 0

func can_deliver(id: String, player: Node) -> bool:
    if not contracts.has(id) or player == null:
        return false
    var deliverables: Dictionary = contracts[id].get("deliverables", {})
    for key in deliverables:
        var mat := int(ContentDB.MATERIAL_KEYS.get(str(key), -1))
        if mat < 0 or int(player.cargo.get(mat, 0)) < int(deliverables[key]):
            return false
    return true

func deliver(id: String, player: Node) -> bool:
    if not can_deliver(id, player):
        return false
    var c: Dictionary = contracts[id]
    var deliverables: Dictionary = c.get("deliverables", {})
    for key in deliverables:
        var mat := int(ContentDB.MATERIAL_KEYS.get(str(key), -1))
        var qty := int(deliverables[key])
        player.cargo[mat] = int(player.cargo.get(mat, 0)) - qty
        if player.cargo[mat] <= 0:
            player.cargo.erase(mat)
        player.cargo_units -= qty
    # Scale reward by material value: 2x sell price x quantity, floored at the authored reward.
    var computed := 0
    for key in deliverables:
        var mat := int(ContentDB.MATERIAL_KEYS.get(str(key), -1))
        var qty := int(deliverables[key])
        computed += Materials.sell_price(mat) * qty
    computed *= 2
    var authored := int(c.get("reward", 0))
    var reward := maxi(computed, authored)
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and tt.has_method("get_bonus"):
        reward = int(round(reward * (1.0 + float(tt.get_bonus("contract_reward")))))
    player.credits += reward
    player.credits_earned += reward
    player.charter_marks += 1
    completed[id] = int(completed.get(id, 0)) + 1
    if player.has_method("_update_cargo_label"):
        player._update_cargo_label()
    if player.has_method("_update_progression_hud"):
        player._update_progression_hud()
    if player.has_method("_flash"):
        player._flash("CONTRACT: %s  +%d cr" % [c.get("name", id), reward])
    var audio := get_node_or_null("/root/AudioManager")
    if audio != null and audio.has_method("play_success"):
        audio.play_success()
    return true

func get_state() -> Dictionary:
    return completed.duplicate()

func load_state(state: Dictionary) -> void:
    completed.clear()
    for k in state:
        completed[str(k)] = int(state[k])
