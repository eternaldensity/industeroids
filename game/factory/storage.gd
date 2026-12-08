extends Node3D

# Storage container: generic item sink. Belts deposit anything it accepts,
# and a belt leaving it can pull items back out (useful as a buffer).

const Materials = preload("res://game/factory/materials.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")

var machine_type: String = "storage"
var items: Dictionary = {}
var mesh_instance: MeshInstance3D
var label: Label3D

func _ready() -> void:
    add_to_group("storage")
    add_to_group("machine")
    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.5, 1.5, 1.5)
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2, 0.5, 0.7)
    mat.roughness = 0.6
    mesh_instance.material_override = mat
    add_child(mesh_instance)

    MachineKit.add_base(self, Vector3(1.5, 1.5, 1.5), Color(0.15, 0.17, 0.20))
    MachineKit.add_bolts(self, Vector3(1.5, 1.5, 1.5))
    MachineKit.add_stripes(self, Vector3(1.5, 1.5, 1.5), 0.16)
    MachineKit.add_status_light(self, Vector3(1.5, 1.5, 1.5), Color(0.3, 0.75, 1.0))
    label = Label3D.new()
    label.position = Vector3(0, 1.2, 0)
    label.font_size = 26
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    _update_label()

func accepts(mat: int) -> bool:
    return mat > 0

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
            return mat
    return -1

func get_output() -> int:
    var total := 0
    for mat in items:
        total += items[mat]
    return total

func get_output_items() -> Dictionary:
    return items.duplicate()

func get_input_items() -> Dictionary:
    return items.duplicate()

func _update_label() -> void:
    if label == null:
        return
    var parts := PackedStringArray()
    for mat in items:
        if items[mat] > 0:
            parts.append("%d %s" % [items[mat], Materials.name_of(mat)])
    label.text = "Storage: %d\n%s" % [get_output(), ", ".join(parts) if parts.size() > 0 else "empty"]

func serialize() -> Dictionary:
    return {"items": items.duplicate()}

func restore(data: Dictionary) -> void:
    var raw: Dictionary = data.get("items", {})
    items = {}
    for k in raw:
        items[int(k)] = int(raw[k])
    _update_label()

func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
