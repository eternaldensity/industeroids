extends Node

# Data-driven technology tree. Techs gate buildable machines, grant stacking
# passive bonuses across all factory/suit/drill systems, and sync across co-op.

const PATH := "res://data/content/techs.json"
const Materials = preload("res://game/factory/materials.gd")

const BONUS_LABELS := {
    "drill_power": "Drill speed",
    "drill_range": "Drill reach",
    "machine_speed": "Factory speed",
    "belt_speed": "Belt speed",
    "sell_bonus": "Market value",
    "cargo_cap": "Cargo cap",
    "power_radius": "Power radius",
    "power_output": "Generator output",
    "jetpack_efficiency": "Jetpack eff",
    "research_speed": "Lab speed",
    "contract_reward": "Contract pay",
    "blast_radius": "Blast radius",
}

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

func prereqs_met(id: String) -> bool:
    if not techs.has(id):
        return false
    var t: Dictionary = techs[id]
    for pre in t.get("prereqs", []):
        if not is_unlocked(str(pre)):
            return false
    return true

func can_research(id: String, player: Node) -> bool:
    if not techs.has(id) or is_unlocked(id) or player == null:
        return false
    if not prereqs_met(id):
        return false
    var t: Dictionary = techs[id]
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
    var net := get_node_or_null("/root/NetworkManager")
    if net != null and net.is_client():
        var before: Dictionary = player.cargo.duplicate()
        var units_before: int = int(player.cargo_units)
        for key in cost:
            var mat := _mat_for(str(key))
            var qty := int(cost[key])
            player.cargo[mat] = int(player.cargo.get(mat, 0)) - qty
            if player.cargo[mat] <= 0:
                player.cargo.erase(mat)
            player.cargo_units -= qty
        if player.has_method("_update_cargo_label"):
            player._update_cargo_label()
        net.request_research(id, before, units_before)
        if player.has_method("_flash"):
            player._flash("Requested crew research: %s" % t.get("name", id))
        return true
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
    var audio := get_node_or_null("/root/AudioManager")
    if audio != null and audio.has_method("play_success"):
        audio.play_success()
    if net != null and net.is_host() and net.has_method("broadcast_tech_state"):
        net.broadcast_tech_state()
    return true

func next_available(player: Node) -> String:
    for id in techs:
        if can_research(id, player):
            return id
    return ""

func format_bonus(bonus: Dictionary) -> String:
    var parts := PackedStringArray()
    for k in bonus:
        var v := float(bonus[k])
        var lbl := str(BONUS_LABELS.get(str(k), str(k)))
        if k in ["cargo_cap"]:
            parts.append("%s +%d u" % [lbl, int(round(v))])
        elif k in ["drill_range", "power_radius", "blast_radius"]:
            parts.append("%s +%.2f m" % [lbl, v])
        elif k in ["power_output"]:
            parts.append("%s +%.0f kW" % [lbl, v])
        else:
            parts.append("%s +%.0f%%" % [lbl, v * 100.0])
    return " · ".join(parts)

func bonus_summary_text() -> String:
    var parts := PackedStringArray()
    parts.append("Techs %d/%d" % [unlocked.size(), techs.size()])
    var dp := get_bonus("drill_power")
    if dp > 0.0:
        parts.append("Drill +%.0f%%" % (dp * 100.0))
    var dr := get_bonus("drill_range")
    if dr > 0.0:
        parts.append("Reach +%.1fm" % dr)
    var ms := get_bonus("machine_speed")
    if ms > 0.0:
        parts.append("Factory +%.0f%%" % (ms * 100.0))
    var bs := get_bonus("belt_speed")
    if bs > 0.0:
        parts.append("Belt +%.0f%%" % (bs * 100.0))
    var cc := get_bonus("cargo_cap")
    if cc > 0.0:
        parts.append("Cargo +%du" % int(round(cc)))
    var sb := get_bonus("sell_bonus")
    if sb > 0.0:
        parts.append("Market +%.0f%%" % (sb * 100.0))
    var pr := get_bonus("power_radius")
    if pr > 0.0:
        parts.append("Grid +%.1fm" % pr)
    var rs := get_bonus("research_speed")
    if rs > 0.0:
        parts.append("Lab +%.0f%%" % (rs * 100.0))
    var br := get_bonus("blast_radius")
    if br > 0.0:
        parts.append("Blast +%.1fm" % br)
    return "   ·   ".join(parts)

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
