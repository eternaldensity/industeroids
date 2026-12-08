extends Node3D

# Shared behavior for logistics machines (splitter, merger, filter).
# Each machine owns one item queue per output port. Belts pull from a port
# through pull_one_for(world_pos), so a belt anchored near a given port drains
# only that port's queue.

const Materials = preload("res://game/factory/materials.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")

var machine_type: String = "logistics"
var display_name: String = "Logistics"
var body_size: Vector3 = Vector3(2.0, 1.4, 2.0)
var accent_color: Color = Color(0.6, 0.7, 0.4)
var port_offsets: Array[Vector3] = [Vector3(-1.35, 0.1, 0.0), Vector3(1.35, 0.1, 0.0)]
var queues: Array[Dictionary] = []
var label: Label3D
var _rr: int = 0

func _ready() -> void:
    add_to_group("machine")
    queues.clear()
    for _i in range(port_offsets.size()):
        queues.append({})
    _build_visuals()
    _build_label()
    _update_label()

func _build_visuals() -> void:
    MachineKit.add_base(self, body_size, Color(0.15, 0.17, 0.20))
    MachineKit.add_bolts(self, body_size)
    MachineKit.add_stripes(self, body_size, 0.14)
    MachineKit.add_status_light(self, body_size, accent_color)
    for i in range(port_offsets.size()):
        var chute := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(0.7, 0.35, 0.9)
        chute.mesh = box
        var mat := StandardMaterial3D.new()
        mat.albedo_color = accent_color.darkened(0.25)
        mat.metallic = 0.4
        mat.roughness = 0.5
        chute.material_override = mat
        chute.position = Vector3(port_offsets[i].x * 1.08, 0.05, 0)
        add_child(chute)
        var lip := MeshInstance3D.new()
        var lip_box := BoxMesh.new()
        lip_box.size = Vector3(0.12, 0.12, 0.9)
        lip.mesh = lip_box
        var lmat := StandardMaterial3D.new()
        lmat.albedo_color = accent_color
        lmat.emission_enabled = true
        lmat.emission = accent_color
        lmat.emission_energy_multiplier = 0.5
        lip.material_override = lmat
        lip.position = Vector3(port_offsets[i].x * 1.45, 0.22, 0)
        add_child(lip)

func _build_label() -> void:
    label = Label3D.new()
    label.position = Vector3(0, 1.15, 0)
    label.font_size = 26
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func accepts(mat: int) -> bool:
    return mat > 0

func add_input(mat: int, amount: int = 1) -> bool:
    if not accepts(mat) or amount <= 0 or queues.is_empty():
        return false
    # Route unit by unit so a multi-unit batch still spreads across ports.
    for _i in range(amount):
        var port: int = _route(mat)
        queues[port][mat] = queues[port].get(mat, 0) + 1
    _update_label()
    return true

func add_item(mat: int, amount: int = 1) -> bool:
    return add_input(mat, amount)

# Which port an incoming material is routed to. Subclasses override.
func _route(_mat: int) -> int:
    var port: int = _rr % maxi(queues.size(), 1)
    _rr += 1
    return port

func _take(port: int) -> int:
    if port < 0 or port >= queues.size():
        return -1
    var q: Dictionary = queues[port]
    for mat in q:
        if q[mat] > 0:
            q[mat] -= 1
            _update_label()
            return int(mat)
    return -1

func _port_world(port: int) -> Vector3:
    if port < 0 or port >= port_offsets.size():
        return global_position
    return global_transform * port_offsets[port]

# Belt-aware pull: the caller passes its intake position so it drains the
# nearest output port only.
func pull_one_for(world_pos: Vector3) -> int:
    var best := -1
    var best_d := INF
    for i in range(queues.size()):
        var d: float = _port_world(i).distance_to(world_pos)
        if d < best_d:
            best_d = d
            best = i
    return _take(best)

func pull_one() -> int:
    for k in range(queues.size()):
        var i: int = (_rr + k) % queues.size()
        var mat := _take(i)
        if mat >= 0:
            _rr = i + 1
            return mat
    return -1

func get_input_items() -> Dictionary:
    return get_output_items()

func get_output_items() -> Dictionary:
    var out := {}
    for q in queues:
        for mat in q:
            if q[mat] > 0:
                out[mat] = out.get(mat, 0) + q[mat]
    return out

func get_output() -> int:
    var total := 0
    for q in queues:
        for mat in q:
            total += int(q[mat])
    return total

func _fmt(inv: Dictionary) -> String:
    var parts := PackedStringArray()
    for mat in inv:
        if inv[mat] > 0:
            parts.append("%d %s" % [inv[mat], Materials.name_of(mat)])
    return ", ".join(parts) if parts.size() > 0 else "empty"

func _update_label() -> void:
    if label == null:
        return
    var lines := PackedStringArray([display_name])
    for i in range(queues.size()):
        lines.append("%s: %s" % [_port_name(i), _fmt(queues[i])])
    label.text = "\n".join(lines)

func _port_name(i: int) -> String:
    return "OUT %d" % (i + 1)

func serialize() -> Dictionary:
    var qs := []
    for q in queues:
        qs.append(q.duplicate())
    return {"queues": qs}

func restore(data: Dictionary) -> void:
    var raw: Array = data.get("queues", [])
    for i in range(queues.size()):
        queues[i] = {}
        if i < raw.size() and raw[i] is Dictionary:
            for k in raw[i]:
                queues[i][int(k)] = int(raw[i][k])
    _on_restore(data)
    _update_label()

# Hook for subclasses that persist extra configuration.
func _on_restore(_data: Dictionary) -> void:
    pass

func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
