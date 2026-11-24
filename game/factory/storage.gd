extends Node3D

# Vertical-slice storage container: holds items, receives from belts.
# Simplified: just a box with an item count and a label.

var item_count: int = 0
var mesh_instance: MeshInstance3D
var label: Label3D

func _ready() -> void:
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

    label = Label3D.new()
    label.text = "Storage: 0"
    label.position = Vector3(0, 1.2, 0)
    label.font_size = 28
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func add_input(amount: int) -> void:
    item_count += amount
    _update_label()

func get_output() -> int:
    return item_count

func take_output(amount: int) -> int:
    var take := mini(amount, item_count)
    item_count -= take
    _update_label()
    return take

func _update_label() -> void:
    if label != null:
        label.text = "Storage: %d" % item_count