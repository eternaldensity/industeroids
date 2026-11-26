extends Node

# Data-driven technology tree. Techs gate buildable machines and cost research
# data / science packs. Research is single-player/offline for now; co-op shares
# the host's tech state through the session snapshot.

const PATH := "res://data/content/techs.json"
const Materials = preload("res://game/factory/materials.gd")

var techs: Dictionary = {}
var unlocked: Dictionary = {}

func _ready() -> void:
    load_techs()

func load_techs() -> void:
    techs.clear()
    if not FileAccess.file_exists(PATH):
        return
    var file := FileAccess.open(PATH, FileAccess.READ)
    if file == null:
        return
    var json := JSON.new()
    if json.parse(file.get_as_text()) != OK:
        push_error("TechTree: JSON parse error: %s" % json.get_error_message())
        return
    var root: Variant = json.data
    if root is Dictionary and root.get("techs") is Dictionary:
        techs = root["techs"]
    for id in techs:
        if bool(techs[id].get("auto", false)):
            unlocked[str(id)] = true

func is_unlocked(id: String) -> bool:
    return bool(unlocked.get(id, false))

func get_bonus(key: String) -> float:
    var total := 0.0
    for id in unlocked:
        if id in techs:
            var bonus: Dictionary = techs[id].get("bonus", {})
            total += float(bonus.get(key, 0.0))
    return total

func is_machine_unlocked(mtype: String) -> bool:
    for id in unlocked:
        if id in techs and techs[id].get("unlocks", []).has(mtype):
            return true
    return false

func machine_tech(mtype: String) -> String:
    for id in techs:
        if techs[id].get("unlocks", []).has(mtype):
            return id
    return ""

func can_research(id: String, player: Node) -> bool:
    if not techs.has(id) or is_unlocked(id) or player == null:
        return false
    var t: Dictionary = techs[id]
    for pre in t.get("prereqs", []):
        if not is_unlocked(pre):
            return false
    var cost: Dictionary = t.get("cost", {})
    for key in cost:
        var mat := _mat_for(str(key))
        if mat < 0 or int(player.cargo.get(mat, 0)) < int(cost[key]):
            return false
    return true

func research(id: String, player: Node) -> bool:
    if not can_research(id, player):
        return false
    var t: Dictionary = techs[id]
    var cost: Dictionary = t.get("cost", {})
    for key in cost:
        var mat := _mat_for(str(key))
        var qty := int(cost[key])
        player.cargo[mat] = int(player.cargo.get(mat, 0)) - qty
        if player.cargo[mat] <= 0:
            player.cargo.erase(mat)
        player.cargo_units -= qty
    unlocked[id] = true
    if player.has_method("_update_cargo_label"):
        player._update_cargo_label()
    if player.has_method("_flash"):
        player._flash("RESEARCHED: %s" % t.get("name", id))
    return true

func next_available(player: Node) -> String:
    for id in techs:
        if can_research(id, player):
            return id
    return ""

func get_state() -> Array:
    return unlocked.keys()

func load_state(ids: Array) -> void:
    unlocked.clear()
    for id in ids:
        unlocked[str(id)] = true
    for id in techs:
        if bool(techs[id].get("auto", false)):
            unlocked[str(id)] = true

func _mat_for(key: String) -> int:
    match key:
        "research_data": return Materials.RESEARCH_DATA
        "science_pack": return Materials.SCIENCE_PACK
        _: return -1
