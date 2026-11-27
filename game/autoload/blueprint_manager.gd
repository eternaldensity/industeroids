extends Node

const MachineRegistry = preload("res://game/factory/machine_registry.gd")

# Blueprint storage and placement manager.
# Stage 1: capture a selection of machines, place them as a group.
# Stage 2 (future): grid stamp.
# Stage 3 (future): versioning and upgrade.

var blueprints: Array[Dictionary] = []
var next_id: int = 1

func _ready() -> void:
    pass

func capture(name: String, entries: Array) -> Dictionary:
    var bp := {
        "id": "bp_%d" % next_id,
        "name": name,
        "version": 1,
        "machines": entries.duplicate(true),
        "cost": _compute_cost(entries),
        "created_at": Time.get_datetime_string_from_system(),
    }
    next_id += 1
    blueprints.append(bp)
    return bp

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
    var machines_data: Array = bp.get("machines", [])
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
            if net != null and net.is_host():
                net.register_machine(machine)
    return spawned

func foundation_depth_placeholder() -> float:
    return 0.0

func get_state() -> Dictionary:
    return {"blueprints": blueprints.duplicate(true), "next_id": next_id}

func load_state(data: Dictionary) -> void:
    blueprints = []
    var raw: Array = data.get("blueprints", [])
    for bp in raw:
        blueprints.append(bp)
    next_id = int(data.get("next_id", blueprints.size() + 1))
