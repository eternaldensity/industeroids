extends Node

const MachineRegistry = preload("res://game/factory/machine_registry.gd")

# Blueprint storage and placement manager.
# Stage 1: capture a selection of machines, place them as a group.
# Stage 2 (future): grid stamp.
# Stage 3 (future): versioning and upgrade.

var blueprints: Array[Dictionary] = []
var next_id: int = 1
var _instances: Array[Dictionary] = []
var _next_instance_id: int = 1

func _ready() -> void:
    pass

func capture(name: String, entries: Array, parent_id: String = "") -> Dictionary:
    var bp_id := "bp_%d" % next_id
    next_id += 1
    var version := 1
    var parent_version := -1
    if not parent_id.is_empty():
        var parent_bp := get_blueprint(parent_id)
        if not parent_bp.is_empty():
            version = int(parent_bp.get("current_version", 1)) + 1
            parent_version = int(parent_bp.get("current_version", 1))
    var bp := {
        "id": bp_id,
        "name": name,
        "versions": [{
            "version": version,
            "machines": entries.duplicate(true),
            "cost": _compute_cost(entries),
            "created_at": Time.get_datetime_string_from_system(),
            "parent_version": parent_version,
        }],
        "current_version": version,
        "created_at": Time.get_datetime_string_from_system(),
    }
    blueprints.append(bp)
    return bp

func get_version(bp: Dictionary, version: int) -> Dictionary:
    for v in bp.get("versions", []):
        if int(v.get("version", -1)) == version:
            return v
    return {}

func current_machines(bp: Dictionary) -> Array:
    var v: Dictionary = get_version(bp, int(bp.get("current_version", 1)))
    return v.get("machines", [])

func create_version(bp_id: String, entries: Array) -> Dictionary:
    var bp := get_blueprint(bp_id)
    if bp.is_empty():
        return {}
    var new_version := int(bp.get("current_version", 1)) + 1
    var version_data := {
        "version": new_version,
        "machines": entries.duplicate(true),
        "cost": _compute_cost(entries),
        "created_at": Time.get_datetime_string_from_system(),
        "parent_version": int(bp.get("current_version", 1)),
    }
    bp["versions"].append(version_data)
    bp["current_version"] = new_version
    return version_data

func _compute_cost(entries: Array) -> int:
    var total := 0
    for e in entries:
        total += int(MachineRegistry.COSTS.get(str(e.get("type", "")), 0))
    return total

func get_blueprint(id: String) -> Dictionary:
    for bp in blueprints:
        if str(bp.get("id", "")) == id:
            return bp
    return {}

func get_all() -> Array:
    return blueprints

func delete_blueprint(id: String) -> bool:
    for i in range(blueprints.size()):
        if str(blueprints[i].get("id", "")) == id:
            blueprints.remove_at(i)
            return true
    return false

func place_blueprint(bp: Dictionary, origin: Vector3, rotation_deg: float, host: bool) -> Array:
    # Returns array of spawned machine nodes
    var spawned := []
    var machine_ids := []
    var machines_data: Array = current_machines(bp)
    var net := get_node_or_null("/root/NetworkManager")
    for m in machines_data:
        var mtype := str(m.get("type", ""))
        var offset: Vector3 = m.get("offset", Vector3.ZERO)
        var rot: float = float(m.get("rotation", 0.0)) + rotation_deg
        var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(rot)), origin + offset)
        if net != null and net.is_client():
            net.request_machine_place(mtype, xf)
        else:
            var Script = load(str(MachineRegistry.SCENES.get(mtype, "")))
            if Script == null:
                continue
            var machine: Node3D = Script.new()
            if machine == null:
                continue
            var parent: Node = get_tree().current_scene
            if parent == null:
                parent = get_tree().root
            parent.add_child(machine)
            machine.global_transform = xf
            var size := Vector3(2, 2, 2)
            if MachineRegistry.SIZES.has(mtype):
                size = MachineRegistry.SIZES[mtype]
            if foundation_depth_placeholder() > 0.05:
                pass
            spawned.append(machine)
            var mid := 0
            if net != null and net.is_host():
                net.register_machine(machine)
                mid = int(machine.get_meta("net_id", 0))
            machine_ids.append(mid)
    if host and not spawned.is_empty():
        var claim_id := ""
        var cm := get_node_or_null("/root/ClaimManager")
        if cm != null:
            claim_id = str(cm.current_id)
        register_instance(str(bp.get("id", "")), int(bp.get("current_version", 1)), claim_id, origin, machine_ids)
    return spawned

func foundation_depth_placeholder() -> float:
    return 0.0

func register_instance(bp_id: String, version: int, claim_id: String, origin: Vector3, machine_ids: Array) -> int:
    var iid := _next_instance_id
    _next_instance_id += 1
    _instances.append({
        "instance_id": iid,
        "blueprint_id": bp_id,
        "version": version,
        "claim_id": claim_id,
        "origin": [origin.x, origin.y, origin.z],
        "machine_ids": machine_ids.duplicate(),
    })
    return iid

func get_instances(bp_id: String = "") -> Array:
    if bp_id.is_empty():
        return _instances.duplicate(true)
    var out := []
    for inst in _instances:
        if str(inst.get("blueprint_id", "")) == bp_id:
            out.append(inst)
    return out

func get_instance(iid: int) -> Dictionary:
    for inst in _instances:
        if int(inst.get("instance_id", -1)) == iid:
            return inst
    return {}

func remove_instance(iid: int) -> void:
    for i in range(_instances.size() - 1, -1, -1):
        if int(_instances[i].get("instance_id", -1)) == iid:
            _instances.remove_at(i)
            return

func instances_on_claim(claim_id: String) -> Array:
    var out := []
    for inst in _instances:
        if str(inst.get("claim_id", "")) == claim_id:
            out.append(inst)
    return out

func diff_versions(bp: Dictionary, v1: int, v2: int) -> Dictionary:
    var a: Array = get_version(bp, v1).get("machines", [])
    var b: Array = get_version(bp, v2).get("machines", [])
    var added := []
    var removed := []
    var changed := []
    var unchanged := []
    var used_b := []
    for ma in a:
        var found := false
        for i in range(b.size()):
            if used_b.has(i):
                continue
            var mb: Dictionary = b[i]
            if str(ma.get("type", "")) == str(mb.get("type", "")) and ma.get("offset", Vector3.ZERO) == mb.get("offset", Vector3.ZERO):
                used_b.append(i)
                found = true
                if ma.get("rotation", 0.0) != mb.get("rotation", 0.0) or str(ma.get("recipe_override", "")) != str(mb.get("recipe_override", "")):
                    changed.append({"old": ma, "new": mb})
                else:
                    unchanged.append(ma)
                break
        if not found:
            removed.append(ma)
    for i in range(b.size()):
        if not used_b.has(i):
            added.append(b[i])
    return {"added": added, "removed": removed, "changed": changed, "unchanged": unchanged}

func upgrade_instance(iid: int, new_version: int) -> Dictionary:
    var inst := get_instance(iid)
    if inst.is_empty():
        return {"error": "instance not found"}
    var bp: Dictionary = get_blueprint(str(inst.get("blueprint_id", "")))
    if bp.is_empty():
        return {"error": "blueprint not found"}
    var old_v := int(inst.get("version", 1))
    if old_v == new_version:
        return {"error": "already at version %d" % new_version}
    var diff := diff_versions(bp, old_v, new_version)
    var origin: Vector3 = _vec3_from_array(inst.get("origin", []))
    var net := get_node_or_null("/root/NetworkManager")
    var claim_id := str(inst.get("claim_id", ""))
    var machine_ids: Array = inst.get("machine_ids", []).duplicate()
    var removed_count := 0
    var added_count := 0
    var changed_count := 0
    # Handle removed machines: free them and refund
    for m in diff["removed"]:
        var offset: Vector3 = m.get("offset", Vector3.ZERO)
        var target_pos := origin + offset
        # Find machine at this position
        for mid in machine_ids.duplicate():
            # Find by position
            pass
        # Dismantle machine at target_pos
        for node in get_tree().get_nodes_in_group("machine"):
            if is_instance_valid(node) and node.global_position.distance_to(target_pos) < 1.0:
                var mtype := str(node.get("machine_type")) if node.get("machine_type") != null else "machine"
                var refund := int(MachineRegistry.COSTS.get(mtype, 0) * 0.5)
                var p := get_tree().get_first_node_in_group("player")
                if p != null:
                    p.credits += refund
                    p._update_progression_hud() if p.has_method("_update_progression_hud") else null
                var parent: Node = node.get_parent()
                if parent != null:
                    parent.remove_child(node)
                node.queue_free()
                removed_count += 1
                break
    # Handle changed machines: replace in-place
    for c in diff["changed"]:
        var old_m: Dictionary = c["old"]
        var new_m: Dictionary = c["new"]
        var offset: Vector3 = new_m.get("offset", Vector3.ZERO)
        var target_pos := origin + offset
        var new_type := str(new_m.get("type", ""))
        # Find and replace machine at target_pos
        for node in get_tree().get_nodes_in_group("machine"):
            if is_instance_valid(node) and node.global_position.distance_to(target_pos) < 1.0:
                var parent: Node = node.get_parent()
                if parent != null:
                    parent.remove_child(node)
                node.queue_free()
                # Spawn new
                var Script = load(str(MachineRegistry.SCENES.get(new_type, "")))
                if Script != null:
                    var machine: Node3D = Script.new()
                    if machine != null:
                        var p_parent: Node = get_tree().current_scene
                        if p_parent == null:
                            p_parent = get_tree().root
                        p_parent.add_child(machine)
                        machine.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(new_m.get("rotation", 0.0)))), target_pos)
                        var mid := 0
                        if net != null and net.is_host():
                            net.register_machine(machine)
                            mid = int(machine.get_meta("net_id", 0))
                        machine_ids.append(mid)
                        changed_count += 1
                break
    # Handle added machines: spawn new
    for m in diff["added"]:
        var mtype := str(m.get("type", ""))
        var offset: Vector3 = m.get("offset", Vector3.ZERO)
        var rot := float(m.get("rotation", 0.0))
        var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(rot)), origin + offset)
        if net != null and net.is_client():
            net.request_machine_place(mtype, xf)
        else:
            var Script = load(str(MachineRegistry.SCENES.get(mtype, "")))
            if Script == null:
                continue
            var machine: Node3D = Script.new()
            if machine == null:
                continue
            var parent: Node = get_tree().current_scene
            if parent == null:
                parent = get_tree().root
            parent.add_child(machine)
            machine.global_transform = xf
            var mid := 0
            if net != null and net.is_host():
                net.register_machine(machine)
                mid = int(machine.get_meta("net_id", 0))
            machine_ids.append(mid)
            added_count += 1
    # Update instance
    inst["version"] = new_version
    inst["machine_ids"] = machine_ids
    return {"instance_id": iid, "old_version": old_v, "new_version": new_version, "added": added_count, "removed": removed_count, "changed": changed_count}


func revert_instance(iid: int) -> Dictionary:
    var inst := get_instance(iid)
    if inst.is_empty():
        return {"error": "instance not found"}
    var bp: Dictionary = get_blueprint(str(inst.get("blueprint_id", "")))
    if bp.is_empty():
        return {"error": "blueprint not found"}
    var current_v := int(inst.get("version", 1))
    var parent_v := int(get_version(bp, current_v).get("parent_version", -1))
    if parent_v < 1:
        return {"error": "no parent version"}
    return upgrade_instance(iid, parent_v)

func _vec3_from_array(a: Array) -> Vector3:
    if a.size() >= 3:
        return Vector3(float(a[0]), float(a[1]), float(a[2]))
    return Vector3.ZERO

func get_state() -> Dictionary:
    return {"blueprints": blueprints.duplicate(true), "next_id": next_id, "instances": _instances.duplicate(true), "next_instance_id": _next_instance_id}

func load_state(data: Dictionary) -> void:
    blueprints = []
    var raw: Array = data.get("blueprints", [])
    for bp in raw:
        blueprints.append(bp)
    next_id = int(data.get("next_id", blueprints.size() + 1))
    _instances = []
    var raw_inst: Array = data.get("instances", [])
    for inst in raw_inst:
        _instances.append(inst)
    _next_instance_id = int(data.get("next_instance_id", _instances.size() + 1))
