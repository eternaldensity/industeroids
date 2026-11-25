extends Node

# Save v3: persistent multi-claim state + player progression.
# ClaimManager owns per-claim snapshots (edits, machines, terminal, return point);
# this manager wraps them with player/tutorial data and performs migration of v2
# single-claim saves into one starter claim.

const SAVE_PATH := "user://vs_save.json"

func save_game(_asteroid: Node, player: Node) -> void:
    var cm := get_node_or_null("/root/ClaimManager")
    if cm == null:
        print("Save failed: ClaimManager unavailable")
        return
    var data := {"version": 3}
    var claim_data: Dictionary = cm.get_save_state(player)
    data.merge(claim_data)
    data["player"] = {
        "credits": player.credits,
        "credits_earned": player.credits_earned,
        "cargo": player.cargo,
        "cargo_units": player.cargo_units,
        "charges": player.charges,
        "drill_level": player.drill_level,
        "drill_power": player.drill_power,
        "drill_range": player.drill_range,
        "contract_delivered": player.contract_delivered,
        "contract_complete": player.contract_complete,
        "forge_complete": player.forge_complete,
        "electronics_complete": player.electronics_complete,
        "ores_deposited": player.ores_deposited,
    }
    var tutorial := get_node_or_null("/root/Tutorial")
    if tutorial != null:
        data["tutorial_step"] = tutorial.current_step
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
        file.close()
        var claims: Dictionary = data.get("claims", {})
        print("Saved: version 3, %d claims, current=%s" % [claims.size(), data.get("current_claim", "?")])
    else:
        print("Save failed")

func load_game(_asteroid: Node, player: Node) -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        print("No save file")
        return false
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        print("Could not open save file")
        return false
    var text := file.get_as_text()
    file.close()
    var json := JSON.new()
    var err := json.parse(text)
    if err != OK:
        print("Save parse error: %s" % json.get_error_message())
        return false
    var data: Dictionary = json.data
    var cm := get_node_or_null("/root/ClaimManager")
    if cm == null:
        print("Load failed: ClaimManager unavailable")
        return false

    if int(data.get("version", 0)) >= 3 and data.has("claims"):
        cm.load_save_state(data, player)
    else:
        _migrate_v2(data, cm, player)

    var pdata: Dictionary = data.get("player", data)
    if pdata.has("cargo"):
        player.cargo = _int_keys(pdata["cargo"])
        player.cargo_units = int(pdata.get("cargo_units", 0))
        player._update_cargo_label()
    if pdata.has("credits"):
        player.credits = int(pdata["credits"])
    player.credits_earned = int(pdata.get("credits_earned", 0))
    if pdata.has("charges"):
        player.charges = int(pdata["charges"])
    if pdata.has("drill_level"):
        player.drill_level = int(pdata["drill_level"])
        player.drill_power = float(pdata.get("drill_power", 1.0))
        player.drill_range = float(pdata.get("drill_range", 3.5))
    player.contract_delivered = int(pdata.get("contract_delivered", 0))
    player.contract_complete = bool(pdata.get("contract_complete", false))
    player.forge_complete = bool(pdata.get("forge_complete", false))
    player.electronics_complete = bool(pdata.get("electronics_complete", false))
    player.ores_deposited = int(pdata.get("ores_deposited", 0))
    player._update_cargo_label()
    player._update_progression_hud()

    var tutorial := get_node_or_null("/root/Tutorial")
    if tutorial != null and data.has("tutorial_step"):
        tutorial.current_step = int(data["tutorial_step"])
        tutorial._update_label()
    print("Loaded: version %d, current=%s" % [int(data.get("version", 2)), cm.current_id])
    return true

func _migrate_v2(data: Dictionary, cm: Node, player: Node) -> void:
    var state := {
        "visited": true,
        "seed": int(data.get("seed", 12345)),
        "radius": float(data.get("radius", 18.0)),
        "density": 2.5,
        "iron_threshold": 1.0,
        "ice_threshold": 1.5,
        "regolith_depth": 1.5,
        "edits": data.get("voxel_edits", []),
        "machines": data.get("machines", []),
        "player_pos": data.get("player_pos", []),
        "composition": {},
    }
    var migrated := {
        "version": 3,
        "current_claim": "cinder_shelf",
        "unlocked_claims": {"cinder_shelf": true},
        "claims": {"cinder_shelf": state},
        "player": data,
    }
    cm.load_save_state(migrated, player)

func _int_keys(d: Dictionary) -> Dictionary:
    var out := {}
    for k in d:
        out[int(k)] = int(d[k])
    return out
