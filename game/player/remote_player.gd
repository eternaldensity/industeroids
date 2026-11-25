extends Node3D

# Remote co-op player proxy. Transform is driven by NetworkManager RPCs at
# roughly 20 Hz and interpolated locally. No collision so it cannot block the
# local CharacterBody3D.

var peer_id: int = 0
var target_pos: Vector3 = Vector3.ZERO
var target_basis: Basis = Basis.IDENTITY
var mesh_instance: MeshInstance3D
var label: Label3D

const PALETTE: Array[Color] = [
    Color(0.30, 0.80, 1.00),
    Color(1.00, 0.58, 0.25),
    Color(0.55, 0.95, 0.55),
    Color(1.00, 0.45, 0.80),
]

func setup(id: int) -> void:
    peer_id = id
    var color: Color = PALETTE[id % PALETTE.size()]
    if mesh_instance != null:
        _apply_color(color)
    if label != null:
        label.text = "Prospector %d" % id
    name = "RemotePlayer_%d" % id

func _ready() -> void:
    var color: Color = PALETTE[peer_id % PALETTE.size()]
    mesh_instance = MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.35
    capsule.height = 1.8
    mesh_instance.mesh = capsule
    mesh_instance.position = Vector3(0, 0.9, 0)
    add_child(mesh_instance)
    _apply_color(color)

    label = Label3D.new()
    label.text = "Prospector %d" % peer_id
    label.position = Vector3(0, 2.3, 0)
    label.font_size = 24
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.no_depth_test = true
    add_child(label)

    global_position = target_pos
    global_transform.basis = target_basis

func _apply_color(color: Color) -> void:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 0.18
    mat.roughness = 0.55
    mesh_instance.material_override = mat

func set_remote_transform(pos: Vector3, basis: Basis) -> void:
    target_pos = pos
    target_basis = basis.orthonormalized()

func _process(delta: float) -> void:
    global_position = global_position.lerp(target_pos, clampf(delta * 14.0, 0.0, 1.0))
    global_transform.basis = global_transform.basis.slerp(target_basis, clampf(delta * 14.0, 0.0, 1.0)).orthonormalized()
