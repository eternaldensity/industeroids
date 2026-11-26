extends Node3D

# Remote co-op player proxy. Transform is driven by NetworkManager RPCs at
# roughly 20 Hz and interpolated locally. Uses the Blender-generated EVA suit
# model (remote_prospector.glb) with stride & idle animations.

const ModelLoader = preload("res://game/factory/model_loader.gd")

var peer_id: int = 0
var target_pos: Vector3 = Vector3.ZERO
var target_basis: Basis = Basis.IDENTITY
var mesh_instance: MeshInstance3D
var model_root: Node3D
var torso_node: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var label: Label3D
var _stride_phase: float = 0.0
var _time: float = 0.0

const PALETTE: Array[Color] = [
    Color(0.30, 0.80, 1.00),
    Color(1.00, 0.58, 0.25),
    Color(0.55, 0.95, 0.55),
    Color(1.00, 0.45, 0.80),
]

func setup(id: int) -> void:
    peer_id = id
    var color: Color = PALETTE[absi(id) % PALETTE.size()]
    _apply_color(color)
    if label != null:
        label.text = "Prospector %d" % id
    name = "RemotePlayer_%d" % id

func _ready() -> void:
    var color: Color = PALETTE[absi(peer_id) % PALETTE.size()]
    model_root = ModelLoader.instantiate("res://game/models/remote_prospector.glb")
    if model_root != null:
        add_child(model_root)
        torso_node = ModelLoader.find_part(model_root, "Torso")
        left_arm = ModelLoader.find_part(model_root, "LeftArm")
        right_arm = ModelLoader.find_part(model_root, "RightArm")
        left_leg = ModelLoader.find_part(model_root, "LeftLeg")
        right_leg = ModelLoader.find_part(model_root, "RightLeg")
    else:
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
    if model_root != null:
        if torso_node != null:
            ModelLoader.tint_meshes(torso_node, color, 0.55)
        return
    if mesh_instance != null:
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
    _time += delta
    var prev_pos := global_position
    global_position = global_position.lerp(target_pos, clampf(delta * 14.0, 0.0, 1.0))
    global_transform.basis = global_transform.basis.slerp(target_basis, clampf(delta * 14.0, 0.0, 1.0)).orthonormalized()

    var speed := (global_position - prev_pos).length() / maxf(delta, 0.001)
    var move_weight := clampf(speed / 4.2, 0.0, 1.0)
    if move_weight > 0.05:
        _stride_phase += delta * (6.0 + speed * 1.4)
    else:
        _stride_phase = move_toward(_stride_phase, 0.0, delta * 5.0)
    var swing := sin(_stride_phase) * 0.52 * move_weight
    if left_leg != null:
        left_leg.rotation.x = swing
    if right_leg != null:
        right_leg.rotation.x = -swing
    if left_arm != null:
        left_arm.rotation.x = -swing * 0.75 + sin(_time * 1.8) * 0.03
    if right_arm != null:
        right_arm.rotation.x = swing * 0.45 + 0.12 + sin(_time * 2.1) * 0.03
    if torso_node != null:
        torso_node.position.y = 1.05 + absf(cos(_stride_phase)) * 0.04 * move_weight + sin(_time * 1.8) * 0.008
