extends Node3D

# Drone Carrier: launches visible drones that collect nearby dropped ore
# chunks into an internal buffer. Belts can pull from the buffer and the
# player can collect it with E. Host-authoritative in co-op sessions.

const Materials = preload("res://game/factory/materials.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")
const MachinePower = preload("res://game/factory/machine_power.gd")

const BODY := Vector3(2.0, 1.6, 2.0)
const RANGE_M := 20.0
const DRONE_SPEED := 7.0
const LAUNCH_INTERVAL := 1.5
const MAX_DRONES := 2
const BUFFER_CAP := 200

var machine_type: String = "drone_carrier"
var display_name: String = "Drone Carrier"
var powered: bool = false
var processing: bool = false
var items: Dictionary = {}
var drones: Array[Dictionary] = []
var launch_timer: float = 0.0
var label: Label3D
var status_light: MeshInstance3D
var pad_y: float = 1.15
var _anim_time: float = 0.0

func _ready() -> void:
    add_to_group("machine")
    MachineKit.add_base(self, BODY, Color(0.14, 0.17, 0.20))
    MachineKit.add_bolts(self, BODY)
    MachineKit.add_stripes(self, BODY, 0.14)
    status_light = MachineKit.add_status_light(self, BODY, Color(0.35, 0.85, 1.0))
    var pad := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.7
    cyl.bottom_radius = 0.7
    cyl.height = 0.08
    pad.mesh = cyl
    var pmat := StandardMaterial3D.new()
    pmat.albedo_color = Color(0.2, 0.3, 0.36)
    pmat.emission_enabled = true
    pmat.emission = Color(0.15, 0.55, 0.7)
    pmat.emission_energy_multiplier = 0.5
    pad.material_override = pmat
    pad.position = Vector3(0, 0.82, 0)
    add_child(pad)
    var parts := MachineKit.decorate_processor(self, "drone_dock", BODY, Color(0.3, 0.8, 1.0))
    if parts.has("rotor"):
        pad.set_meta("rotor", parts["rotor"])
    label = Label3D.new()
    label.position = Vector3(0, 1.9, 0)
    label.font_size = 24
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    _update_label()

func _process(delta: float) -> void:
    _anim_time += delta
    powered = MachinePower.has_power(self, global_position)
    _update_drones(delta)
    if powered and not _is_client():
        launch_timer -= delta
        if launch_timer <= 0.0 and drones.size() < MAX_DRONES:
            launch_timer = LAUNCH_INTERVAL
            _try_launch()
    processing = drones.size() > 0
    if status_light != null and status_light.material_override is StandardMaterial3D:
        var em: StandardMaterial3D = status_light.material_override
        em.emission_energy_multiplier = 0.6 if powered else 0.15
    _update_label()

func _is_client() -> bool:
    var net := get_node_or_null("/root/NetworkManager")
    return net != null and is_instance_valid(net) and net.is_client()

func _try_launch() -> void:
    var target := _find_target()
    if target == null:
        return
    var d := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.35, 0.14, 0.35)
    d.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.3, 0.75, 0.95)
    mat.emission_enabled = true
    mat.emission = Color(0.25, 0.7, 1.0)
    mat.emission_energy_multiplier = 1.2
    d.material_override = mat
    add_child(d)
    d.global_position = global_position + Vector3(0, pad_y, 0)
    drones.append({"node": d, "target": target, "state": "out", "mat": 0, "units": 0})

func _find_target() -> Node:
    var claimed := {}
    for rec in drones:
        if is_instance_valid(rec.get("target")):
            claimed[rec["target"]] = true
    var best: Node = null
    var best_d := RANGE_M
    for pk in get_tree().get_nodes_in_group("pickup"):
        if claimed.has(pk):
            continue
        var d: float = pk.global_position.distance_to(global_position)
        if d < best_d:
            best_d = d
            best = pk
    return best

func _update_drones(delta: float) -> void:
    var home := global_position + Vector3(0, pad_y, 0)
    for i in range(drones.size() - 1, -1, -1):
        var rec: Dictionary = drones[i]
        var node: Node3D = rec.get("node")
        if not is_instance_valid(node):
            drones.remove_at(i)
            continue
        var step: float = DRONE_SPEED * delta
        if rec["state"] == "out":
            var target = rec.get("target")
            if not is_instance_valid(target):
                rec["state"] = "back"
                continue
            var to: Vector3 = target.global_position - node.global_position
            if to.length() <= step:
                # Clamp onto the target so fast drones never overshoot it.
                node.global_position = target.global_position
                rec["mat"] = int(target.get("material_id"))
                rec["units"] = int(target.get("units"))
                target.queue_free()
                rec["state"] = "back"
            else:
                node.global_position += to.normalized() * step
        else:
            var to_home: Vector3 = home - node.global_position
            if to_home.length() <= step:
                node.global_position = home
                var mat: int = int(rec.get("mat", 0))
                var units: int = int(rec.get("units", 0))
                if units > 0 and _buffer_units() < BUFFER_CAP:
                    items[mat] = items.get(mat, 0) + units
                node.queue_free()
                drones.remove_at(i)
            else:
                node.global_position += to_home.normalized() * step

func _buffer_units() -> int:
    var total := 0
    for mat in items:
        total += int(items[mat])
    return total

# ---- belt / player interface ---------------------------------------------
func accepts(mat: int) -> bool:
    return mat > 0 and _buffer_units() < BUFFER_CAP

func add_input(mat: int, amount: int = 1) -> bool:
    if not accepts(mat) or amount <= 0:
        return false
    items[mat] = items.get(mat, 0) + amount
    _update_label()
    return true

func add_item(mat: int, amount: int = 1) -> bool:
    return add_input(mat, amount)

func pull_one() -> int:
    for mat in items:
        if items[mat] > 0:
            items[mat] -= 1
            _update_label()
            return int(mat)
    return -1

func get_output() -> int:
    return _buffer_units()

func get_output_items() -> Dictionary:
    return items.duplicate()

func get_input_items() -> Dictionary:
    return items.duplicate()

func _fmt(inv: Dictionary) -> String:
    var parts := PackedStringArray()
    for mat in inv:
        if inv[mat] > 0:
            parts.append("%d %s" % [inv[mat], Materials.name_of(mat)])
    return ", ".join(parts) if parts.size() > 0 else "empty"

func _update_label() -> void:
    if label == null:
        return
    var state := "NO POWER" if not powered else ("%d drones" % drones.size())
    label.text = "%s [%s]\n%s" % [display_name, state, _fmt(items)]

func serialize() -> Dictionary:
    return {"items": items.duplicate(), "drones": drones.size()}

func restore(data: Dictionary) -> void:
    items = {}
    var raw: Dictionary = data.get("items", {})
    for k in raw:
        items[int(k)] = int(raw[k])
    _update_label()

func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
