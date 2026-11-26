extends Node3D
class_name ToolViewmodel

# First-person multi-tool viewmodel attached to the player's Camera3D.
# Uses the Blender-generated viewmodel_drill.glb hierarchy and animates:
#   - Idle breathing, walk/sprint stride bob, mouse-look sway, jetpack lag
#   - Drill bit spin, counter-rotating chuck, axial percussion chatter, 3D cutting beam
#   - Foldable sub-surface scanner arm + pulsing radar ring (Hold Q)
#   - Holographic build projector head + holo-beam (Build Mode B)
#   - Tier Mk I / II / III visual upgrades and action recoil kicks

const ModelLoader = preload("res://game/factory/model_loader.gd")

const REST_POS := Vector3(0.31, -0.25, -0.42)
const DRILL_POS := Vector3(0.24, -0.21, -0.37)
const BUILD_POS := Vector3(0.26, -0.22, -0.39)
const SCAN_POS := Vector3(0.27, -0.22, -0.38)

var player: Node = null
var model_root: Node3D = null
var body_node: Node3D = null
var chuck_node: Node3D = null
var bit_node: Node3D = null
var tier2_node: Node3D = null
var tier3_node: Node3D = null
var scanner_node: Node3D = null
var projector_node: Node3D = null

var beam_mesh: MeshInstance3D = null
var beam_mat: StandardMaterial3D = null
var flare_mesh: MeshInstance3D = null
var scan_ring: MeshInstance3D = null

var _time: float = 0.0
var _bob_phase: float = 0.0
var _sway_pos: Vector3 = Vector3.ZERO
var _sway_rot: Vector3 = Vector3.ZERO
var _kick_offset: Vector3 = Vector3.ZERO
var _kick_rot: Vector3 = Vector3.ZERO
var _spin_speed: float = 0.0
var _scanner_deploy: float = 0.0
var _projector_deploy: float = 0.0

var is_drilling: bool = false
var drill_hit_world: Vector3 = Vector3.ZERO
var drill_color: Color = Color(1.0, 0.62, 0.20)

func setup(p: Node) -> void:
    player = p

func _ready() -> void:
    position = REST_POS
    model_root = ModelLoader.instantiate("res://game/models/viewmodel_drill.glb")
    if model_root == null:
        model_root = _build_fallback_model()
    add_child(model_root)
    _disable_shadows(model_root)

    body_node = ModelLoader.find_part(model_root, "Body")
    chuck_node = ModelLoader.find_part(model_root, "Chuck")
    bit_node = ModelLoader.find_part(model_root, "Bit")
    tier2_node = ModelLoader.find_part(model_root, "TierMk2")
    tier3_node = ModelLoader.find_part(model_root, "TierMk3")
    scanner_node = ModelLoader.find_part(model_root, "ScannerArm")
    projector_node = ModelLoader.find_part(model_root, "ProjectorHead")

    _create_fx_meshes()
    update_tier_visuals()

func _build_fallback_model() -> Node3D:
    var root := Node3D.new()
    root.name = "ViewmodelRoot"
    var b := MeshInstance3D.new()
    b.name = "Body"
    var box := BoxMesh.new()
    box.size = Vector3(0.14, 0.14, 0.36)
    b.mesh = box
    root.add_child(b)
    var bit := MeshInstance3D.new()
    bit.name = "Bit"
    var cone := CylinderMesh.new()
    cone.top_radius = 0.01
    cone.bottom_radius = 0.04
    cone.height = 0.24
    bit.mesh = cone
    bit.rotation_degrees.x = -90.0
    bit.position = Vector3(0, 0, -0.35)
    root.add_child(bit)
    return root

func _create_fx_meshes() -> void:
    beam_mesh = MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.014
    cyl.bottom_radius = 0.024
    cyl.height = 1.0
    beam_mesh.mesh = cyl
    beam_mat = StandardMaterial3D.new()
    beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    beam_mat.albedo_color = Color(1.0, 0.65, 0.22, 0.78)
    beam_mesh.material_override = beam_mat
    beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    beam_mesh.visible = false
    add_child(beam_mesh)

    flare_mesh = MeshInstance3D.new()
    var sph := SphereMesh.new()
    sph.radius = 0.075
    sph.height = 0.15
    flare_mesh.mesh = sph
    flare_mesh.material_override = beam_mat
    flare_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    flare_mesh.visible = false
    add_child(flare_mesh)

    scan_ring = MeshInstance3D.new()
    var ring := CylinderMesh.new()
    ring.top_radius = 0.09
    ring.bottom_radius = 0.09
    ring.height = 0.012
    scan_ring.mesh = ring
    var smat := StandardMaterial3D.new()
    smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    smat.albedo_color = Color(0.25, 0.95, 0.80, 0.55)
    scan_ring.material_override = smat
    scan_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    scan_ring.rotation_degrees.x = 90.0
    scan_ring.visible = false
    add_child(scan_ring)

func _disable_shadows(node: Node) -> void:
    if node is GeometryInstance3D:
        (node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for c in node.get_children():
        _disable_shadows(c)

func update_tier_visuals() -> void:
    if player == null:
        return
    var lvl: int = int(player.get("drill_level")) if "drill_level" in player else 1
    var pwr: float = float(player.effective_drill_power()) if player.has_method("effective_drill_power") else 1.0
    if tier2_node != null:
        tier2_node.visible = lvl >= 2 or pwr >= 1.25
    if tier3_node != null:
        tier3_node.visible = lvl >= 3 or pwr >= 2.2

func add_look_sway(rel_x: float, rel_y: float) -> void:
    _sway_pos.x = clampf(_sway_pos.x - rel_x * 0.00045, -0.045, 0.045)
    _sway_pos.y = clampf(_sway_pos.y + rel_y * 0.00045, -0.045, 0.045)
    _sway_rot.y = clampf(_sway_rot.y - rel_x * 0.0018, -0.14, 0.14)
    _sway_rot.x = clampf(_sway_rot.x - rel_y * 0.0018, -0.14, 0.14)

func trigger_kick(impulse: float = 1.0) -> void:
    _kick_offset.z = clampf(_kick_offset.z + 0.055 * impulse, 0.0, 0.11)
    _kick_offset.y = clampf(_kick_offset.y - 0.018 * impulse, -0.04, 0.04)
    _kick_rot.x = clampf(_kick_rot.x + 0.16 * impulse, 0.0, 0.32)

func set_drill_beam(active: bool, hit_world: Vector3 = Vector3.ZERO, tint: Color = Color(1.0, 0.62, 0.20)) -> void:
    is_drilling = active
    drill_hit_world = hit_world
    drill_color = tint

func _process(delta: float) -> void:
    if player == null or not is_instance_valid(player):
        return
    _time += delta
    update_tier_visuals()

    var build_mode: bool = bool(player.get("build_mode"))
    var scan_strength: float = float(player.get("scan_strength"))
    var drill_progress: float = float(player.get("drill_progress"))
    var vel: Vector3 = player.velocity if "velocity" in player else Vector3.ZERO
    var up: Vector3 = player.up_direction if "up_direction" in player else Vector3.UP
    var vertical_speed := vel.dot(up)
    var tangent_speed := (vel - up * vertical_speed).length()

    # Locomotion bobbing
    if tangent_speed > 0.25:
        _bob_phase += delta * (7.5 + tangent_speed * 1.15)
    else:
        _bob_phase = move_toward(_bob_phase, roundf(_bob_phase / PI) * PI, delta * 4.0)
    var bob_amp := clampf(tangent_speed / 5.5, 0.0, 1.0) * 0.018
    var bob_offset := Vector3(
        sin(_bob_phase) * bob_amp * 0.85,
        absf(cos(_bob_phase)) * bob_amp,
        0.0
    )
    var breath_offset := Vector3(
        sin(_time * 1.6) * 0.0025,
        cos(_time * 2.1) * 0.0035,
        0.0
    )

    # Decay look sway and recoil kick
    _sway_pos = _sway_pos.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
    _sway_rot = _sway_rot.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
    _kick_offset = _kick_offset.lerp(Vector3.ZERO, clampf(delta * 14.0, 0.0, 1.0))
    _kick_rot = _kick_rot.lerp(Vector3.ZERO, clampf(delta * 14.0, 0.0, 1.0))

    # Target stance
    var target_pos := REST_POS
    var target_rot := Vector3(0.0, 0.04, 0.0)
    if is_drilling:
        target_pos = DRILL_POS
        target_rot = Vector3(0.03, 0.08, -0.04)
    elif build_mode:
        target_pos = BUILD_POS
        target_rot = Vector3(0.06, 0.12, -0.08)
    elif scan_strength > 0.05:
        target_pos = SCAN_POS
        target_rot = Vector3(0.02, 0.10, 0.06)

    # Drill chatter vibration when actively cutting rock
    var chatter := Vector3.ZERO
    if is_drilling:
        var amp := 0.0035 + 0.0045 * clampf(drill_progress, 0.0, 1.0)
        chatter = Vector3(
            sin(_time * 68.0) * amp,
            cos(_time * 83.0) * amp,
            sin(_time * 97.0) * amp * 1.4
        )

    var jet_lag := clampf(-vertical_speed * 0.003, -0.025, 0.025)
    var desired_pos := target_pos + bob_offset + breath_offset + _sway_pos + _kick_offset + chatter + Vector3(0, jet_lag, 0)
    position = position.lerp(desired_pos, clampf(delta * 18.0, 0.0, 1.0))

    var roll_bob := sin(_bob_phase) * bob_amp * 1.8
    var desired_rot := target_rot + _sway_rot + _kick_rot + Vector3(0, 0, roll_bob)
    rotation = rotation.lerp(desired_rot, clampf(delta * 16.0, 0.0, 1.0))

    # Animate bit & chuck
    var pwr: float = float(player.effective_drill_power()) if player.has_method("effective_drill_power") else 1.0
    var target_spin := (28.0 * clampf(pwr, 1.0, 3.0)) if is_drilling else (1.2 if not build_mode else 0.4)
    _spin_speed = move_toward(_spin_speed, target_spin, delta * 45.0)
    if bit_node != null:
        bit_node.rotate_z(delta * _spin_speed)
        var axial := -0.35 + (sin(_time * 85.0) * 0.016 if is_drilling else 0.0)
        bit_node.position.z = move_toward(bit_node.position.z, axial, delta * 0.6)
    if chuck_node != null:
        chuck_node.rotate_z(-delta * _spin_speed * 0.45)

    # Animate foldable ScannerArm (Hold Q)
    _scanner_deploy = move_toward(_scanner_deploy, 1.0 if scan_strength > 0.05 else 0.0, delta * 6.0)
    if scanner_node != null:
        scanner_node.position.x = -0.095 - 0.045 * _scanner_deploy
        scanner_node.rotation.z = _scanner_deploy * (0.35 + sin(_time * 6.0) * 0.12)
        scanner_node.rotation.y = _scanner_deploy * sin(_time * 4.5) * 0.25
    if scan_ring != null:
        scan_ring.visible = _scanner_deploy > 0.15
        if scan_ring.visible:
            var pulse := fmod(_time * 2.4, 1.0)
            scan_ring.position = Vector3(-0.14, 0.04, -0.22 - pulse * 0.55)
            var sc := 0.5 + pulse * 2.2
            scan_ring.scale = Vector3(sc, 1.0, sc)

    # Animate Build ProjectorHead (Build mode B)
    _projector_deploy = move_toward(_projector_deploy, 1.0 if build_mode else 0.0, delta * 6.0)
    if projector_node != null:
        projector_node.position.y = 0.085 + 0.035 * _projector_deploy
        projector_node.rotate_z(delta * (1.2 + 5.5 * _projector_deploy))

    _update_beam_fx()

func _update_beam_fx() -> void:
    if beam_mesh == null or flare_mesh == null:
        return
    var build_mode: bool = bool(player.get("build_mode"))
    var holo: Node3D = player.get("hologram") if "hologram" in player else null
    var show_holo_beam := build_mode and holo != null and holo.visible
    if not is_drilling and not show_holo_beam:
        beam_mesh.visible = false
        flare_mesh.visible = false
        return

    var muzzle_local := Vector3(0.0, 0.0, -0.58)
    if show_holo_beam and not is_drilling:
        muzzle_local = Vector3(0.0, 0.11, -0.28)
    var muzzle_world := to_global(muzzle_local)
    var target_world := drill_hit_world if is_drilling else holo.global_position
    var dist := muzzle_world.distance_to(target_world)
    if dist < 0.05 or dist > 35.0:
        beam_mesh.visible = false
        flare_mesh.visible = false
        return

    beam_mesh.visible = true
    flare_mesh.visible = is_drilling
    var mid_world := (muzzle_world + target_world) * 0.5
    var dir := (target_world - muzzle_world).normalized()
    var up_ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
    var x_axis := dir.cross(up_ref).normalized()
    var z_axis := x_axis.cross(dir).normalized()
    var pulse := 0.85 + 0.30 * sin(_time * 42.0)
    var width_scale := (1.0 if is_drilling else 0.65) * pulse
    beam_mesh.global_transform = Transform3D(
        Basis(x_axis * width_scale, dir * dist, z_axis * width_scale),
        mid_world
    )
    if is_drilling:
        var lvl: int = int(player.get("drill_level")) if "drill_level" in player else 1
        var core_col := drill_color.lightened(0.25)
        if lvl >= 3:
            core_col = core_col.lerp(Color(0.35, 0.92, 1.0), 0.45)
        elif lvl == 2:
            core_col = core_col.lerp(Color(1.0, 0.78, 0.28), 0.35)
        beam_mat.albedo_color = Color(core_col.r, core_col.g, core_col.b, 0.82)
        flare_mesh.global_position = target_world
        var fsc := 0.85 + 0.35 * sin(_time * 55.0)
        flare_mesh.scale = Vector3(fsc, fsc, fsc)
    else:
        var valid: bool = bool(player.get("hologram_valid"))
        var hcol := Color(0.25, 0.95, 0.45, 0.38) if valid else Color(0.95, 0.25, 0.25, 0.38)
        beam_mat.albedo_color = hcol
