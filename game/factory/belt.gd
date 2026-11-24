extends Node3D

# Vertical-slice belt segment: straight, 240 u/min (Mk I).
# Moves item cubes along the segment for visual feedback.
# Simplified: single straight segment, items as visual cubes.

const RATE_U_MIN: float = 240.0
const ITEM_SPACING: float = 0.5  # meters between items on belt

var start_pos: Vector3 = Vector3(0, 0, 0)
var end_pos: Vector3 = Vector3(4, 0, 0)
var length: float = 4.0
var direction: Vector3 = Vector3(1, 0, 0)
var items: Array[Dictionary] = []  # {pos: float, mesh: MeshInstance3D}
var spawn_timer: float = 0.0
var spawn_interval: float = 60.0 / RATE_U_MIN  # seconds per item

var belt_mesh: MeshInstance3D
var label: Label3D

func receive_item() -> void:
    _spawn_item()

func _ready() -> void:
    add_to_group("belt")
    start_pos = Vector3(0, 0, -2)
    end_pos = Vector3(0, 0, 2)
    direction = (end_pos - start_pos).normalized()
    length = start_pos.distance_to(end_pos)
    # belt body
    belt_mesh = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.5, 0.1, length)
    belt_mesh.mesh = box
    belt_mesh.position = (start_pos + end_pos) * 0.5
    belt_mesh.look_at_from_position(belt_mesh.position, end_pos, Vector3.UP)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.3, 0.3, 0.35)
    mat.roughness = 0.8
    belt_mesh.material_override = mat
    add_child(belt_mesh)

    # label
    label = Label3D.new()
    label.text = "Belt Mk I: 240 u/min"
    label.position = Vector3(0, 0.5, 0)
    label.font_size = 24
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func set_endpoints(s: Vector3, e: Vector3) -> void:
    start_pos = s
    end_pos = e
    direction = (e - s).normalized()
    length = s.distance_to(e)
    if belt_mesh != null and belt_mesh.mesh is BoxMesh:
        (belt_mesh.mesh as BoxMesh).size = Vector3(0.5, 0.1, length)
        belt_mesh.position = (s + e) * 0.5
        belt_mesh.look_at(e, Vector3.UP)

func _process(delta: float) -> void:
    # spawn items
    spawn_timer += delta
    while spawn_timer >= spawn_interval:
        spawn_timer -= spawn_interval
        _spawn_item()

    # move items at belt speed (Mk I = 2 m/s)
    var item_speed: float = 2.0
    var to_remove: Array[int] = []
    for i in range(items.size()):
        var item: Dictionary = items[i]
        item.pos += item_speed * delta
        var mesh: MeshInstance3D = item.mesh
        mesh.position = start_pos + direction * item.pos
        if item.pos >= length:
            to_remove.append(i)
    for i in range(to_remove.size() - 1, -1, -1):
        var idx: int = to_remove[i]
        var mesh: MeshInstance3D = items[idx].mesh
        mesh.queue_free()
        items.remove_at(idx)
        # deposit into nearest machine or chain to next belt
        _deposit_into_machine()

func _deposit_into_machine() -> void:
    # find nearest machine within 3m of belt end
    var belt_end_world := global_position + end_pos
    var machines := get_tree().get_nodes_in_group("machine")
    var best: Node = null
    var best_dist: float = 3.0
    for f in machines:
        var d: float = f.global_position.distance_to(belt_end_world)
        if d < best_dist:
            best_dist = d
            best = f
    if best != null and best.has_method("add_input"):
        best.add_input(1)
        return
    # no machine: try to chain to a nearby belt
    var belts := get_tree().get_nodes_in_group("belt")
    var best_belt: Node = null
    var best_belt_dist: float = 2.0
    for b in belts:
        if b == self:
            continue
        var d: float = b.global_position.distance_to(belt_end_world)
        if d < best_belt_dist:
            best_belt_dist = d
            best_belt = b
    if best_belt != null and best_belt.has_method("receive_item"):
        best_belt.receive_item()

func _spawn_item() -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.3, 0.3, 0.3)
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.6, 0.5, 0.3)
    mat.roughness = 0.6
    mesh.material_override = mat
    mesh.position = start_pos
    add_child(mesh)
    items.append({"pos": 0.0, "mesh": mesh})