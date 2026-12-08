extends Node3D

const Materials = preload("res://game/factory/materials.gd")
const MachinePower = preload("res://game/factory/machine_power.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")

# Mining rig: autonomously removes ore voxels beneath it and exposes output.
# Needs a generator within range; a belt nearby pulls the output.

const REACH_M: float = 7.0
const BORE_RADIUS_M: float = 2.2

var machine_type: String = "mining_rig"
var power_required: float = 25.0
var mine_rate: float = 1.0  # voxels per second
var output: Dictionary = {}  # material id -> units
var last_depth_m: float = 0.0

var _timer: float = 0.0
var _anim_time: float = 0.0
var asteroid: Node = null
var label: Label3D
var drill_mesh: MeshInstance3D
var status_light: MeshInstance3D
var powered: bool = false
var processing: bool = false

func _ready() -> void:
    add_to_group("mining_rig")
    add_to_group("machine")
    asteroid = get_tree().get_first_node_in_group("asteroid")
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2, 2, 2)
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.55, 0.45, 0.25)
    mat.roughness = 0.7
    mesh.material_override = mat
    add_child(mesh)
    var drill := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = 0.25
    cyl.bottom_radius = 0.05
    cyl.height = 1.2
    drill.mesh = cyl
    var dmat := StandardMaterial3D.new()
    dmat.albedo_color = Color(0.8, 0.75, 0.65)
    dmat.roughness = 0.4
    drill.material_override = dmat
    drill.position = Vector3(0, -1.2, 0)
    add_child(drill)
    drill_mesh = drill
    label = Label3D.new()
    label.position = Vector3(0, 1.5, 0)
    label.font_size = 26
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    MachineKit.add_base(self, Vector3(2, 2, 2), Color(0.15, 0.16, 0.18))
    MachineKit.add_bolts(self, Vector3(2, 2, 2))
    MachineKit.add_stripes(self, Vector3(2, 2, 2))
    status_light = MachineKit.add_status_light(self, Vector3(2, 2, 2), Color(1.0, 0.72, 0.2))
    MachineKit.add_pipe(self, Vector3(-0.78, -0.1, 0.0), 0.09, 1.2, Color(0.32, 0.34, 0.38))
    MachineKit.add_pipe(self, Vector3(0.78, -0.1, 0.0), 0.09, 1.2, Color(0.32, 0.34, 0.38))

func _process(delta: float) -> void:
    _anim_time += delta
    powered = _has_power()
    processing = powered
    MachineKit.animate_machine(self, delta, _anim_time)
    if not powered:
        _update_label("no power")
        return
    var eff_rate := mine_rate
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and tt.has_method("get_bonus"):
        eff_rate *= 1.0 + float(tt.get_bonus("drill_power")) * 0.5
    _timer += delta
    if _timer >= 1.0 / maxf(eff_rate, 0.1):
        _timer = 0.0
        _mine_one()
    _update_label("mining")

func _has_power() -> bool:
    return MachinePower.has_power(self, global_position, 16.0)

func _mine_one() -> void:
    if asteroid == null:
        return
    # scan downward for the first solid voxel within REACH_M, then drill there
    var base := global_position + Vector3(0, -1.4, 0)
    var target := Vector3.ZERO
    var found := false
    for i in range(int(REACH_M / 0.5)):
        var p := base + Vector3(0, -0.5 * i, 0)
        var v := Vector3i(int(floor(p.x)), int(floor(p.y)), int(floor(p.z)))
        if asteroid.get_voxel(v.x, v.y, v.z) != 0:
            target = Vector3(v.x + 0.5, v.y + 0.5, v.z + 0.5)
            last_depth_m = (i + 1) * 0.5
            found = true
            break
    if not found:
        last_depth_m = REACH_M
        return
    var removed: int = asteroid.drill_sphere(target, 2.2)
    if removed <= 0:
        return
    for mat in asteroid.last_removed_materials:
        if Materials.is_ore(mat):  # only ore/ice/copper/silicon is worth output
            output[mat] = output.get(mat, 0) + asteroid.last_removed_materials[mat]

func get_output() -> int:
    var total := 0
    for mat in output:
        total += output[mat]
    return total

func get_output_items() -> Dictionary:
    return output.duplicate()

func pull_one() -> int:
    for mat in output:
        if output[mat] > 0:
            output[mat] -= 1
            return mat
    return -1

func has_output() -> bool:
    for mat in output:
        if output[mat] > 0:
            return true
    return false

func serialize() -> Dictionary:
    return {"output": output.duplicate()}

func restore(data: Dictionary) -> void:
    var raw: Dictionary = data.get("output", {})
    output = {}
    for k in raw:
        output[int(k)] = int(raw[k])
    _update_label("idle")

func _update_label(state: String) -> void:
    if label == null:
        return
    var total := 0
    for mat in output:
        total += output[mat]
    label.text = "Mining Rig\n%s  ·  out %d\nbore %.1f / %.0f m  ·  r %.1f m" % [
        state, total, last_depth_m, REACH_M, BORE_RADIUS_M]
func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
