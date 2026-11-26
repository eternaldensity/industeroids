extends Node

# Data-driven achievement tracker. Checks player/claim state a few times per
# second and unlocks matching achievements. Unlocks are persisted by SaveManager.

const PATH := "res://data/content/achievements.json"

var definitions: Dictionary = {}
var unlocked: Dictionary = {}
var _timer: float = 0.0
var _last_check: Dictionary = {}

func _ready() -> void:
    load_definitions()

func load_definitions() -> void:
    definitions.clear()
    if not FileAccess.file_exists(PATH):
        return
    var file := FileAccess.open(PATH, FileAccess.READ)
    if file == null:
        return
    var json := JSON.new()
    if json.parse(file.get_as_text()) != OK:
        push_error("Achievements: JSON parse error: %s" % json.get_error_message())
        return
    var root: Variant = json.data
    if root is Dictionary and root.get("achievements") is Dictionary:
        definitions = root["achievements"]

func _process(delta: float) -> void:
    _timer += delta
    if _timer < 0.5:
        return
    _timer = 0.0
    check_all()

func check_all() -> void:
    var player := get_tree().get_first_node_in_group("player")
    if player == null:
        return
    for id in definitions:
        if unlocked.has(id):
            continue
        var def: Dictionary = definitions[id]
        if _condition_met(def, player):
            unlock(id)

func _condition_met(def: Dictionary, player: Node) -> bool:
    var key := str(def.get("check", ""))
    var target := float(def.get("target", 1))
    match key:
        "placed_machines":
            return get_tree().get_nodes_in_group("machine").size() >= int(target)
        "unlocked_claims":
            var cm := get_node_or_null("/root/ClaimManager")
            return cm != null and cm.unlocked.size() >= int(target)
        "techs":
            var tt := get_node_or_null("/root/TechTree")
            return tt != null and tt.unlocked.size() >= int(target)
        "contracts_done":
            var cman := get_node_or_null("/root/ContractManager")
            if cman == null:
                return false
            var total := 0
            for k in cman.completed:
                total += int(cman.completed[k])
            return total >= int(target)
        "cargo_types":
            var n := 0
            for mat in player.cargo:
                if int(player.cargo[mat]) > 0:
                    n += 1
            return n >= int(target)
        "machine_types":
            var kinds := {}
            for m in get_tree().get_nodes_in_group("machine"):
                if m.get("machine_type") != null:
                    kinds[str(m.machine_type)] = true
            return kinds.size() >= int(target)
        _:
            if not (key in player):
                return false
            return float(player.get(key)) >= target

func unlock(id: String) -> void:
    if unlocked.has(id) or not definitions.has(id):
        return
    unlocked[id] = true
    var def: Dictionary = definitions[id]
    var player := get_tree().get_first_node_in_group("player")
    if player != null and player.has_method("_flash"):
        player._flash("ACHIEVEMENT: %s — %s" % [def.get("name", id), def.get("description", "")])
    var audio := get_node_or_null("/root/AudioManager")
    if audio != null and audio.has_method("play_success"):
        audio.play_success()

func get_state() -> Array:
    return unlocked.keys()

func load_state(ids: Array) -> void:
    unlocked.clear()
    for id in ids:
        unlocked[str(id)] = true
