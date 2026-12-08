extends Node3D

const Materials = preload("res://game/factory/materials.gd")

# Conveyor belt Mk I (240 u/min). Pulls items from an adjacent machine's output,
# carries them visibly, and deposits into a machine (or the next belt) at the end.

var machine_type: String = "belt"

const RATE_U_MIN: float = 240.0
const ITEM_SPACING: float = 0.5

# Overridable tier parameters (fast_belt.gd raises these before _ready).
var tier_name: String = "Mk I"
var rate_u_min: float = RATE_U_MIN
var item_speed_base: float = 2.0

var start_pos: Vector3 = Vector3(0, 0, -2)
var end_pos: Vector3 = Vector3(0, 0, 2)
var length: float = 4.0
var direction: Vector3 = Vector3(0, 0, 1)
var items: Array[Dictionary] = []
var spawn_timer: float = 0.0
var spawn_interval: float = 0.25

var belt_mesh: MeshInstance3D
var label: Label3D
var remote_meshes: Array[MeshInstance3D] = []

func _ready() -> void:
    add_to_group("belt")
    spawn_interval = 60.0 / maxf(rate_u_min, 1.0)
    start_pos = Vector3(0, 0, -2)
    end_pos = Vector3(0, 0, 2)
    direction = (end_pos - start_pos).normalized()
    length = start_pos.distance_to(end_pos)
    belt_mesh = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.5, 0.1, length)
    belt_mesh.mesh = box
    belt_mesh.position = (start_pos + end_pos) * 0.5
    add_child(belt_mesh)
    belt_mesh.look_at_from_position(belt_mesh.position, end_pos, Vector3.UP)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.3, 0.3, 0.35)
    mat.roughness = 0.8
    belt_mesh.material_override = mat
    # direction arrow: belts flow from -Z to +Z (poll at start, deliver at end)
    for sx in [-0.30, 0.30]:
        var rail := MeshInstance3D.new()
        var rail_box := BoxMesh.new()
        rail_box.size = Vector3(0.05, 0.10, length)
        rail.mesh = rail_box
        var rmat := StandardMaterial3D.new()
        rmat.albedo_color = Color(0.42, 0.36, 0.18)
        rmat.metallic = 0.4
        rmat.roughness = 0.55
        rail.material_override = rmat
        rail.position = Vector3(sx, 0.14, 0)
        add_child(rail)
    for z in [-1.2, 1.2]:
        var leg := MeshInstance3D.new()
        var leg_box := BoxMesh.new()
        leg_box.size = Vector3(0.10, 0.55, 0.10)
        leg.mesh = leg_box
        var lmat := StandardMaterial3D.new()
        lmat.albedo_color = Color(0.18, 0.19, 0.22)
        lmat.roughness = 0.8
        leg.material_override = lmat
        leg.position = Vector3(0, -0.30, z)
        add_child(leg)
    var arrow := MeshInstance3D.new()
    var cone := CylinderMesh.new()
    cone.top_radius = 0.0
    cone.bottom_radius = 0.22
    cone.height = 0.45
    arrow.mesh = cone
    var amat := StandardMaterial3D.new()
    amat.albedo_color = Color(1.0, 0.8, 0.2)
    amat.emission_enabled = true
    amat.emission = Color(0.9, 0.65, 0.1)
    amat.emission_energy_multiplier = 0.5
    arrow.material_override = amat
    arrow.position = Vector3(0, 0.18, 1.65)
    arrow.rotation_degrees.x = 90.0
    add_child(arrow)
    label = Label3D.new()
    label.text = "Belt %s: %d u/min" % [tier_name, int(rate_u_min)]
    label.position = Vector3(0, 0.5, 0)
    label.font_size = 22
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func _process(delta: float) -> void:
    var speed_mult := 1.0
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and tt.has_method("get_bonus"):
        speed_mult += float(tt.get_bonus("belt_speed"))
    var eff_interval := spawn_interval / maxf(speed_mult, 0.25)
    # pull from an adjacent machine at the belt rate
    spawn_timer += delta
    while spawn_timer >= eff_interval:
        spawn_timer -= eff_interval
        if not _try_pull_from_machine():
            break

    # Move items front-first, enforcing spacing. The front item stays on the
    # belt if nothing accepts it (backpressure) instead of vanishing.
    var item_speed: float = item_speed_base * speed_mult
    for i in range(items.size()):
        var item: Dictionary = items[i]
        var max_pos: float = length if i == 0 else float(items[i - 1].get("pos", 0.0)) - ITEM_SPACING
        max_pos = maxf(max_pos, 0.0)
        item.pos = minf(float(item.pos) + item_speed * delta, max_pos)
        var mesh: MeshInstance3D = item.mesh
        mesh.position = start_pos + direction * item.pos
        mesh.rotation.y += delta * 0.9
    var guard := 0
    while items.size() > 0 and guard < 8:
        guard += 1
        var front: Dictionary = items[0]
        if float(front.get("pos", 0.0)) < length - 0.01:
            break
        if not _deposit_into_machine(int(front.get("mat", 1))):
            break
        var fmesh: MeshInstance3D = front.mesh
        fmesh.queue_free()
        items.remove_at(0)

func _intake_blocked() -> bool:
    return items.size() > 0 and float(items[items.size() - 1].get("pos", 0.0)) < ITEM_SPACING

func _try_pull_from_machine() -> bool:
    if _intake_blocked():
        return false
    var belt_start_world := global_position + start_pos
    var candidates: Array[Dictionary] = []
    for m in get_tree().get_nodes_in_group("machine"):
        if m == self or not m.has_method("pull_one"):
            continue
        var d: float = m.global_position.distance_to(belt_start_world)
        if d < 3.5:
            candidates.append({"node": m, "d": d})
    candidates.sort_custom(func(a, b): return a["d"] < b["d"])
    for c in candidates:
        var node: Node = c["node"]
        var mat: int = node.pull_one_for(belt_start_world) if node.has_method("pull_one_for") else node.pull_one()
        if mat >= 0:
            _spawn_item(mat)
            return true
    return false

func _deposit_into_machine(mat: int) -> bool:
    var belt_end_world := global_position + end_pos
    var best: Node = null
    var best_dist: float = 3.0
    for f in get_tree().get_nodes_in_group("machine"):
        if f == self or not f.has_method("add_input"):
            continue
        if f.has_method("accepts") and not f.accepts(mat):
            continue
        var d: float = f.global_position.distance_to(belt_end_world)
        if d < best_dist:
            best_dist = d
            best = f
    if best != null:
        return bool(best.add_input(mat, 1))
    var best_belt: Node = null
    var best_belt_dist: float = 2.0
    for b in get_tree().get_nodes_in_group("belt"):
        if b == self:
            continue
        var d: float = b.global_position.distance_to(belt_end_world)
        if d < best_belt_dist:
            best_belt_dist = d
            best_belt = b
    if best_belt != null and best_belt.has_method("receive_item"):
        return bool(best_belt.receive_item(mat))
    return false

func receive_item(mat: int = 1) -> bool:
    # Refuse when the tail is still at the intake: the belt is backed up.
    if _intake_blocked():
        return false
    _spawn_item(mat)
    return true

# ---- visual sync for co-op clients --------------------------------------
func get_sync_items() -> Array:
    var out := []
    for item in items:
        out.append([int(item.get("mat", 1)), float(item.get("pos", 0.0))])
    return out

func clear_sync_items() -> void:
    for mesh in remote_meshes:
        if is_instance_valid(mesh):
            mesh.queue_free()
    remote_meshes.clear()

func sync_items(data: Array) -> void:
    clear_sync_items()
    for rec in data:
        if rec.size() < 2:
            continue
        var mat := int(rec[0])
        var dist := float(rec[1])
        var mesh := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(0.3, 0.3, 0.3)
        mesh.mesh = box
        var m := StandardMaterial3D.new()
        m.albedo_color = Materials.color_of(mat)
        m.roughness = 0.6
        mesh.material_override = m
        mesh.position = start_pos + direction * dist
        add_child(mesh)
        remote_meshes.append(mesh)

func _spawn_item(mat: int) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.3, 0.3, 0.3)
    mesh.mesh = box
    var m := StandardMaterial3D.new()
    m.albedo_color = _mat_color(mat)
    m.roughness = 0.6
    mesh.material_override = m
    mesh.position = start_pos
    add_child(mesh)
    items.append({"pos": 0.0, "mesh": mesh, "mat": mat})

func _mat_color(mat: int) -> Color:
    return Materials.color_of(mat)
func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
