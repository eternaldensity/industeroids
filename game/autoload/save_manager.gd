extends Node

# Save v3: persistent multi-claim state + player progression.
# ClaimManager owns per-claim snapshots (edits, machines, terminal, return point);
# this manager wraps them with player/tutorial data and performs migration of v2
# single-claim saves into one starter claim.
# Saves live in numbered slots under user://saves; the menu manages them.

const SAVE_DIR := "user://saves"
const SLOT_COUNT := 3
const LEGACY_SAVE := "user://vs_save.json"
const LEGACY_BACKUP := "user://vs_save.bak.json"

var current_slot: int = 1
var pending_action: Dictionary = {}

func _ready() -> void:
    _migrate_legacy()

func _slot_path(slot: int) -> String:
    return "%s/slot_%d.json" % [SAVE_DIR, slot]

func _slot_temp(slot: int) -> String:
    return "%s/slot_%d.tmp.json" % [SAVE_DIR, slot]

func _slot_backup(slot: int) -> String:
    return "%s/slot_%d.bak.json" % [SAVE_DIR, slot]

func _ensure_dir() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))

func _migrate_legacy() -> void:
    if not FileAccess.file_exists(LEGACY_SAVE):
        return
    if FileAccess.file_exists(_slot_path(1)):
        return
    _ensure_dir()
    DirAccess.copy_absolute(ProjectSettings.globalize_path(LEGACY_SAVE), ProjectSettings.globalize_path(_slot_path(1)))
    if FileAccess.file_exists(LEGACY_BACKUP):
        DirAccess.copy_absolute(ProjectSettings.globalize_path(LEGACY_BACKUP), ProjectSettings.globalize_path(_slot_backup(1)))
    print("SaveManager: migrated legacy save into slot 1")

func get_slots() -> Array:
    var out := []
    for i in range(1, SLOT_COUNT + 1):
        var path := _slot_path(i)
        var exists := FileAccess.file_exists(path)
        var meta: Dictionary = {}
        if exists:
            var data := _read_save(path)
            var m: Variant = data.get("meta")
            if m is Dictionary:
                meta = m
            else:
                var pdata: Variant = data.get("player", {})
                meta = {
                    "claim": str(data.get("current_claim", "?")),
                    "credits": int(pdata.get("credits", 0)) if pdata is Dictionary else 0,
                }
        out.append({"slot": i, "exists": exists, "meta": meta})
    return out

func has_any_save() -> bool:
    for s in get_slots():
        if bool(s["exists"]):
            return true
    return false

func delete_slot(slot: int) -> void:
    for path in [_slot_path(slot), _slot_backup(slot), _slot_temp(slot)]:
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func peek_pending_action() -> Dictionary:
    return pending_action.duplicate()

func take_pending_action() -> Dictionary:
    var action := pending_action.duplicate()
    pending_action = {}
    return action

func save_game(_asteroid: Node, player: Node, slot: int = -1) -> void:
    var cm := get_node_or_null("/root/ClaimManager")
    if cm == null:
        print("Save failed: ClaimManager unavailable")
        return
    var use_slot: int = current_slot if slot < 0 else slot
    current_slot = use_slot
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
        "alloy_complete": player.alloy_complete,
        "systems_complete": player.systems_complete,
        "research_complete": player.research_complete,
        "energy_complete": player.energy_complete,
        "ores_deposited": player.ores_deposited,
        "sector_license": player.sector_license,
        "charter_marks": player.charter_marks,
    }
    var tutorial := get_node_or_null("/root/Tutorial")
    if tutorial != null:
        data["tutorial_step"] = tutorial.current_step
    var ach := get_node_or_null("/root/Achievements")
    if ach != null:
        data["achievements"] = ach.get_state()
    var bp := get_node_or_null("/root/BlueprintManager")
    if bp != null:
        data["blueprints"] = bp.get_state()
    var tt := get_node_or_null("/root/TechTree")
    if tt != null:
        data["techs"] = tt.get_state()
    var cman := get_node_or_null("/root/ContractManager")
    if cman != null:
        data["contracts_done"] = cman.get_state()
    data["meta"] = {
        "saved_at": Time.get_datetime_string_from_system(),
        "claim": cm.get_current_name(),
        "credits": int(player.credits) if player != null else 0,
        "license": str(player.sector_license) if player != null else "D",
        "marks": int(player.charter_marks) if player != null else 0,
        "machines": get_tree().get_nodes_in_group("machine").size(),
    }
    _ensure_dir()
    var main_path := _slot_path(use_slot)
    var temp_path := _slot_temp(use_slot)
    var backup_path := _slot_backup(use_slot)
    var file := FileAccess.open(temp_path, FileAccess.WRITE)
    if file == null:
        print("Save failed: cannot open temp file")
        return
    file.store_string(JSON.stringify(data))
    file.flush()
    file.close()
    var global_main := ProjectSettings.globalize_path(main_path)
    var global_temp := ProjectSettings.globalize_path(temp_path)
    var global_backup := ProjectSettings.globalize_path(backup_path)
    if FileAccess.file_exists(main_path):
        DirAccess.copy_absolute(global_main, global_backup)
    var moved := DirAccess.rename_absolute(global_temp, global_main)
    if moved != OK:
        DirAccess.copy_absolute(global_temp, global_main)
        DirAccess.remove_absolute(global_temp)
    var claims: Dictionary = data.get("claims", {})
    print("Saved: slot %d, version 3, %d claims, current=%s" % [use_slot, claims.size(), data.get("current_claim", "?")])

func _read_save(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {}
    var text := file.get_as_text()
    file.close()
    var json := JSON.new()
    var err := json.parse(text)
    if err != OK:
        print("Save parse error in %s: %s" % [path, json.get_error_message()])
        return {}
    if not (json.data is Dictionary):
        return {}
    return json.data

func load_game(_asteroid: Node, player: Node, slot: int = -1) -> bool:
    var use_slot: int = current_slot if slot < 0 else slot
    current_slot = use_slot
    var main_path := _slot_path(use_slot)
    var backup_path := _slot_backup(use_slot)
    var data := _read_save(main_path)
    if data.is_empty():
        data = _read_save(backup_path)
        if not data.is_empty():
            DirAccess.copy_absolute(ProjectSettings.globalize_path(backup_path), ProjectSettings.globalize_path(main_path))
            print("Loaded and repaired slot %d save from backup" % use_slot)
    if data.is_empty():
        print("No usable save file in slot %d" % use_slot)
        return false
    var cm := get_node_or_null("/root/ClaimManager")
    if cm == null:
        print("Load failed: ClaimManager unavailable")
        return false

    if int(data.get("version", 0)) >= 3:
        if not (data.get("claims") is Dictionary):
            print("Save invalid: claims section is not an object")
            return false
        cm.load_save_state(data, player)
    else:
        _migrate_v2(data, cm, player)

    var pdata_value: Variant = data.get("player", data)
    if not (pdata_value is Dictionary):
        print("Save invalid: player section is not an object")
        return false
    var pdata: Dictionary = pdata_value
    if pdata.get("cargo") is Dictionary:
        player.cargo = _int_keys(pdata["cargo"])
        player.cargo_units = clampi(int(pdata.get("cargo_units", 0)), 0, player.cargo_cap())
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
    player.alloy_complete = bool(pdata.get("alloy_complete", false))
    player.systems_complete = bool(pdata.get("systems_complete", false))
    player.research_complete = bool(pdata.get("research_complete", false))
    player.energy_complete = bool(pdata.get("energy_complete", false))
    player.ores_deposited = int(pdata.get("ores_deposited", 0))
    player.sector_license = str(pdata.get("sector_license", "D"))
    player.charter_marks = int(pdata.get("charter_marks", 0))
    player._update_cargo_label()
    player._update_progression_hud()

    var tutorial := get_node_or_null("/root/Tutorial")
    if tutorial != null and data.has("tutorial_step"):
        tutorial.current_step = int(data["tutorial_step"])
        tutorial._update_label()
    var ach := get_node_or_null("/root/Achievements")
    if ach != null and data.get("achievements") is Array:
        ach.load_state(data["achievements"])
    var bp := get_node_or_null("/root/BlueprintManager")
    if bp != null and data.get("blueprints") is Dictionary:
        bp.load_state(data["blueprints"])
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and data.get("techs") is Array:
        tt.load_state(data["techs"])
    var cman := get_node_or_null("/root/ContractManager")
    if cman != null and data.get("contracts_done") is Dictionary:
        cman.load_state(data["contracts_done"])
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
