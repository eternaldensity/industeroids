extends Node3D

# Fabricator: 4 steel -> 2 steel beams, 4 s per cycle.
# Needs a generator within 16 m. Beams are the charter contract item.

const Materials = preload("res://game/factory/materials.gd")
const MachinePower = preload("res://game/factory/machine_power.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")

const RECIPE_TIME: float = 4.0
const TICK_RATE: float = 10.0
const INPUT_STEEL: int = 4
const OUT_BEAM: int = 2
const POWER_RADIUS: float = 16.0

var machine_type: String = "fabricator"
var input_items: Dictionary = {}
var output_items: Dictionary = {}
var progress: float = 0.0
var processing: bool = false
var powered: bool = true
var _tick_accum: float = 0.0

var mesh_instance: MeshInstance3D
var rotor: Node3D
var oscillator: Node3D
var status_light: MeshInstance3D
var label: Label3D
var _anim_time: float = 0.0

func _ready() -> void:
    add_to_group("fabricator")
    add_to_group("machine")
    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2, 1.6, 2)
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.24, 0.34, 0.42)
    mat.roughness = 0.55
    mat.metallic = 0.35
    mesh_instance.material_override = mat
    add_child(mesh_instance)

    label = Label3D.new()
    label.position = Vector3(0, 1.85, 0)
    label.font_size = 26
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    MachineKit.add_base(self, Vector3(2, 1.6, 2), Color(0.15, 0.16, 0.18))
    MachineKit.add_bolts(self, Vector3(2, 1.6, 2))
    MachineKit.add_stripes(self, Vector3(2, 1.6, 2))
    status_light = MachineKit.add_status_light(self, Vector3(2, 1.6, 2), Color(0.3, 0.9, 0.75))
    MachineKit.add_pipe(self, Vector3(-0.8, 0.45, -0.5), 0.09, 0.7, Color(0.30, 0.32, 0.36))
    var parts := MachineKit.decorate_processor(self, "fabricator", Vector3(2, 1.6, 2), Color(0.3, 0.9, 0.75))
    if parts.has("rotor"):
        rotor = parts["rotor"]
    if parts.has("oscillator"):
        oscillator = parts["oscillator"]
    _update_label()

func accepted_materials() -> Array:
    return [Materials.STEEL]

func accepts(mat: int) -> bool:
    return mat == Materials.STEEL

func add_input(mat: int, amount: int = 1) -> bool:
    if not accepts(mat) or amount <= 0:
        return false
    input_items[mat] = input_items.get(mat, 0) + amount
    return true

func add_item(mat: int, amount: int = 1) -> bool:
    return add_input(mat, amount)

func pull_one() -> int:
    for mat in output_items:
        if output_items[mat] > 0:
            output_items[mat] -= 1
            return mat
    return -1

func get_output() -> int:
    var total := 0
    for mat in output_items:
        total += output_items[mat]
    return total

func get_output_items() -> Dictionary:
    return output_items.duplicate()

func get_input_items() -> Dictionary:
    return input_items.duplicate()

func _process(delta: float) -> void:
    _anim_time += delta
    powered = MachinePower.has_power(self, global_position, POWER_RADIUS)
    _tick_accum += delta
    var tick_dt := 1.0 / TICK_RATE
    while _tick_accum >= tick_dt:
        _tick_accum -= tick_dt
        if powered:
            _tick(tick_dt)
    MachineKit.animate_machine(self, delta, _anim_time)
    _update_label()

func _tick(tick_dt: float) -> void:
    var steel: int = input_items.get(Materials.STEEL, 0)
    if steel < INPUT_STEEL:
        processing = false
        progress = 0.0
        return
    if not processing:
        processing = true
        progress = 0.0
    var speed := 1.0
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and tt.has_method("get_bonus"):
        speed += float(tt.get_bonus("machine_speed"))
    progress += (tick_dt * speed) / RECIPE_TIME
    if progress < 1.0:
        return
    progress = 0.0
    input_items[Materials.STEEL] = steel - INPUT_STEEL
    output_items[Materials.BEAM] = output_items.get(Materials.BEAM, 0) + OUT_BEAM
    if input_items.get(Materials.STEEL, 0) < INPUT_STEEL:
        processing = false

func _update_label() -> void:
    if label == null:
        return
    var steel: int = input_items.get(Materials.STEEL, 0)
    var beams: int = output_items.get(Materials.BEAM, 0)
    var state := "%.0f%%" % (progress * 100.0) if processing else "idle"
    if not powered:
        state = "NO POWER"
    label.text = "Fabricator [%s]\nin %d steel  ·  out %d beam" % [state, steel, beams]

# ---- save/load -----------------------------------------------------------
func serialize() -> Dictionary:
    return {
        "input": input_items.duplicate(),
        "output": output_items.duplicate(),
        "progress": progress,
        "processing": processing,
    }

func restore(data: Dictionary) -> void:
    input_items = _int_keys(data.get("input", {}).duplicate())
    output_items = _int_keys(data.get("output", {}).duplicate())
    progress = data.get("progress", 0.0)
    processing = data.get("processing", false)
    _update_label()

func _int_keys(d: Dictionary) -> Dictionary:
    var out := {}
    for k in d:
        out[int(k)] = int(d[k])
    return out

func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
