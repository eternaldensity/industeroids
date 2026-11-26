extends Node3D

# Generic data-driven factory processor.
# Subclasses set machine_type / recipe_id / power_kw / accent_color / body_size
# and call super._ready(). Recipe data comes from ContentDB.
# Implements the same accepts/add_input/pull_one/serialize contract as other machines.

const Materials = preload("res://game/factory/materials.gd")
const MachinePower = preload("res://game/factory/machine_power.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")

const TICK_RATE: float = 10.0
const POWER_RADIUS: float = 16.0

var machine_type: String = "processor"
var recipe_id: String = ""
var recipe_ids: Array[String] = []
var recipes: Array[Dictionary] = []
var active_recipe: Dictionary = {}
var power_kw: float = 20.0
var accent_color: Color = Color(0.4, 0.7, 0.9)
var body_size: Vector3 = Vector3(2, 2, 2)
var has_rotor: bool = false
var rotor_speed: float = 2.4
var display_name: String = "Processor"

var recipe: Dictionary = {}
var input_items: Dictionary = {}
var output_items: Dictionary = {}
var progress: float = 0.0
var processing: bool = false
var powered: bool = true
var _tick_accum: float = 0.0

var mesh_instance: MeshInstance3D
var glow_mesh: MeshInstance3D
var rotor: MeshInstance3D
var label: Label3D

func _ready() -> void:
    add_to_group("machine")
    add_to_group(machine_type)
    if recipe_ids.is_empty() and not recipe_id.is_empty():
        recipe_ids = [recipe_id]
    for rid in recipe_ids:
        var r := ContentDB.get_recipe(rid)
        if r.is_empty():
            push_error("%s: missing recipe '%s'" % [machine_type, rid])
        else:
            recipes.append(r)
    recipe = recipes[0] if not recipes.is_empty() else {}

    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = body_size
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = accent_color.darkened(0.45)
    mat.roughness = 0.6
    mat.metallic = 0.25
    mesh_instance.material_override = mat
    add_child(mesh_instance)

    glow_mesh = MeshInstance3D.new()
    var strip := BoxMesh.new()
    strip.size = Vector3(body_size.x * 0.55, body_size.y * 0.28, 0.05)
    glow_mesh.mesh = strip
    var gmat := StandardMaterial3D.new()
    gmat.albedo_color = accent_color
    gmat.emission_enabled = true
    gmat.emission = accent_color
    gmat.emission_energy_multiplier = 0.5
    glow_mesh.material_override = gmat
    glow_mesh.position = Vector3(0, 0, body_size.z * 0.5 + 0.03)
    add_child(glow_mesh)

    if has_rotor:
        rotor = MeshInstance3D.new()
        var cyl := CylinderMesh.new()
        cyl.top_radius = 0.6
        cyl.bottom_radius = 0.6
        cyl.height = 0.16
        rotor.mesh = cyl
        var rmat := StandardMaterial3D.new()
        rmat.albedo_color = accent_color.lightened(0.25)
        rmat.roughness = 0.3
        rmat.metallic = 0.7
        rotor.material_override = rmat
        rotor.position = Vector3(0, body_size.y * 0.5 + 0.12, 0)
        add_child(rotor)

    label = Label3D.new()
    label.position = Vector3(0, body_size.y * 0.5 + 0.75, 0)
    label.font_size = 24
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    MachineKit.add_base(self, body_size, accent_color.darkened(0.6))
    MachineKit.add_bolts(self, body_size)
    MachineKit.add_stripes(self, body_size)
    MachineKit.add_status_light(self, body_size, accent_color)
    MachineKit.add_vent(self, body_size, Vector3(0, 0.15, body_size.z * 0.5 + 0.03))
    match machine_type:
        "crusher":
            MachineKit.add_hopper(self, body_size, accent_color.darkened(0.15))
            MachineKit.add_pipe(self, Vector3(-0.72, -0.2, -0.65), 0.10, 0.8, Color(0.3, 0.32, 0.36))
        "arc_furnace":
            MachineKit.add_pipe(self, Vector3(-0.48, body_size.y * 0.5 + 0.35, 0), 0.16, 0.8, Color(0.9, 0.35, 0.10))
            MachineKit.add_pipe(self, Vector3(0.48, body_size.y * 0.5 + 0.35, 0), 0.16, 0.8, Color(0.9, 0.35, 0.10))
            MachineKit.add_pipe(self, Vector3(-0.80, 0.2, -0.55), 0.10, 0.9, Color(0.3, 0.32, 0.36))
        "assembler":
            MachineKit.add_side_arms(self, body_size, accent_color)
        "sinter_press":
            MachineKit.add_ram(self, body_size, accent_color.darkened(0.2))
    _update_label()

func accepted_materials() -> Array:
    var out := []
    for r in recipes:
        for mat in r.get("inputs", {}):
            if not out.has(mat):
                out.append(mat)
    return out

func accepts(mat: int) -> bool:
    for r in recipes:
        if r.get("inputs", {}).has(mat):
            return true
    return false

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

func get_recipe_summary() -> String:
    if active_recipe.is_empty():
        return "idle"
    return "%s -> %s" % [_fmt(active_recipe.get("inputs", {})), _fmt(active_recipe.get("outputs", {}))]

func _process(delta: float) -> void:
    powered = MachinePower.has_power(self, global_position, POWER_RADIUS)
    _tick_accum += delta
    var tick_dt := 1.0 / TICK_RATE
    while _tick_accum >= tick_dt:
        _tick_accum -= tick_dt
        if powered:
            _tick(tick_dt)
    if rotor != null:
        rotor.rotate_y(delta * (rotor_speed if processing else 0.2))
    if glow_mesh != null and glow_mesh.material_override is StandardMaterial3D:
        var em: StandardMaterial3D = glow_mesh.material_override
        var energy := 0.5
        if processing:
            energy += 1.5 * progress
        em.emission_energy_multiplier = energy
    _update_label()

func _tick(tick_dt: float) -> void:
    if recipes.is_empty():
        return
    # Keep the active recipe if it can still run; otherwise pick the first satisfiable one.
    if active_recipe.is_empty() or not _can_run(active_recipe):
        active_recipe = {}
        for r in recipes:
            if _can_run(r):
                active_recipe = r
                break
    if active_recipe.is_empty():
        processing = false
        progress = 0.0
        return
    if not processing:
        processing = true
        progress = 0.0
    var speed := 1.0
    var tt := get_node_or_null("/root/TechTree")
    if tt != null:
        speed += tt.get_bonus("machine_speed")
    progress += tick_dt * speed / float(active_recipe["time_s"])
    if progress < 1.0:
        return
    progress = 0.0
    for mat in active_recipe["inputs"]:
        input_items[mat] = input_items.get(mat, 0) - active_recipe["inputs"][mat]
    for mat in active_recipe["outputs"]:
        output_items[mat] = output_items.get(mat, 0) + active_recipe["outputs"][mat]
    processing = false
    active_recipe = {}

func _can_run(r: Dictionary) -> bool:
    for mat in r.get("inputs", {}):
        if input_items.get(mat, 0) < r["inputs"][mat]:
            return false
    return true

func _update_label() -> void:
    if label == null:
        return
    var state := "%.0f%%" % (progress * 100.0) if processing else "idle"
    if not powered:
        state = "NO POWER"
    label.text = "%s [%s]\nin %s  ·  out %s" % [
        display_name, state, _fmt(input_items), _fmt(output_items)]

func _fmt(inv: Dictionary) -> String:
    var parts := PackedStringArray()
    for mat in inv:
        if inv[mat] > 0:
            parts.append("%d %s" % [inv[mat], Materials.name_of(mat)])
    return ", ".join(parts) if parts.size() > 0 else "empty"

func serialize() -> Dictionary:
    return {
        "input": input_items.duplicate(),
        "output": output_items.duplicate(),
        "progress": progress,
        "processing": processing,
    }

func restore(data: Dictionary) -> void:
    input_items = _int_keys(data.get("input", {}))
    output_items = _int_keys(data.get("output", {}))
    progress = float(data.get("progress", 0.0))
    processing = bool(data.get("processing", false))
    _update_label()

func _int_keys(d: Dictionary) -> Dictionary:
    var out := {}
    for k in d:
        out[int(k)] = int(d[k])
    return out
