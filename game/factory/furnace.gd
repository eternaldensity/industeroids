extends Node3D

# Furnace: direct ore/concentrate with optional ice flux.
#   10 iron + 5 ice -> 8 steel      |  10 iron -> 10 ingot
#   10 concentrate + 5 ice -> 10 steel | 10 concentrate -> 14 ingot
#   10 copper ore -> 10 copper ingot | 10 silicon ore -> 8 silicon wafer
# 6 s per cycle, 10 Hz tick, needs a generator within 16 m.

const Materials = preload("res://game/factory/materials.gd")
const MachinePower = preload("res://game/factory/machine_power.gd")
const MachineKit = preload("res://game/factory/machine_kit.gd")

const RECIPE_TIME: float = 6.0
const TICK_RATE: float = 10.0
const INPUT_IRON: int = 10
const INPUT_CONCENTRATE: int = 10
const INPUT_ICE: int = 5
const OUT_INGOT: int = 10
const OUT_STEEL: int = 8
const OUT_INGOT_CONC: int = 14
const OUT_STEEL_CONC: int = 10
const INPUT_COPPER: int = 10
const OUT_COPPER: int = 10
const INPUT_SILICON: int = 10
const OUT_WAFER: int = 8
const POWER_RADIUS: float = 16.0

var machine_type: String = "furnace"
var input_items: Dictionary = {Materials.IRON: 10}
var output_items: Dictionary = {}
var progress: float = 0.0
var processing: bool = false
var powered: bool = true
var _tick_accum: float = 0.0

var mesh_instance: MeshInstance3D
var glow_mesh: MeshInstance3D
var label: Label3D

func _ready() -> void:
    add_to_group("furnace")
    add_to_group("machine")
    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2, 2, 2)
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.75, 0.38, 0.15)
    mat.roughness = 0.7
    mesh_instance.material_override = mat
    add_child(mesh_instance)

    glow_mesh = MeshInstance3D.new()
    var grate := BoxMesh.new()
    grate.size = Vector3(1.2, 0.5, 0.05)
    glow_mesh.mesh = grate
    var gmat := StandardMaterial3D.new()
    gmat.albedo_color = Color(1.0, 0.55, 0.2)
    gmat.emission_enabled = true
    gmat.emission = Color(1.0, 0.45, 0.12)
    gmat.emission_energy_multiplier = 0.5
    glow_mesh.material_override = gmat
    glow_mesh.position = Vector3(0, -0.15, 1.01)
    add_child(glow_mesh)

    label = Label3D.new()
    label.position = Vector3(0, 1.6, 0)
    label.font_size = 26
    label.fixed_size = true
    label.pixel_size = 0.004
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)
    MachineKit.add_base(self, Vector3(2, 2, 2), Color(0.15, 0.16, 0.18))
    MachineKit.add_bolts(self, Vector3(2, 2, 2))
    MachineKit.add_stripes(self, Vector3(2, 2, 2))
    MachineKit.add_status_light(self, Vector3(2, 2, 2), Color(1.0, 0.55, 0.15))
    MachineKit.add_pipe(self, Vector3(-0.66, 1.22, -0.45), 0.13, 0.9, Color(0.28, 0.30, 0.34))
    MachineKit.add_pipe(self, Vector3(0.66, 1.22, -0.45), 0.13, 0.9, Color(0.28, 0.30, 0.34))
    MachineKit.add_vent(self, Vector3(2, 2, 2), Vector3(0, 0.25, 1.03))
    _update_label()

func accepted_materials() -> Array:
    return [Materials.IRON, Materials.CONCENTRATE, Materials.ICE, Materials.COPPER_ORE, Materials.SILICON_ORE]

func accepts(mat: int) -> bool:
    return mat == Materials.IRON or mat == Materials.CONCENTRATE or mat == Materials.ICE \
        or mat == Materials.COPPER_ORE or mat == Materials.SILICON_ORE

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

func get_input() -> int:
    return input_items.get(Materials.IRON, 0)

func get_input_items() -> Dictionary:
    return input_items.duplicate()

func _process(delta: float) -> void:
    powered = MachinePower.has_power(self, global_position, POWER_RADIUS)
    _tick_accum += delta
    var tick_dt := 1.0 / TICK_RATE
    while _tick_accum >= tick_dt:
        _tick_accum -= tick_dt
        if powered:
            _tick(tick_dt)
    if glow_mesh != null and glow_mesh.material_override is StandardMaterial3D:
        var em: StandardMaterial3D = glow_mesh.material_override
        var energy := 0.5
        if processing:
            energy += 1.4 * progress
        em.emission_energy_multiplier = energy
    _update_label()

func _tick(tick_dt: float) -> void:
    var iron: int = input_items.get(Materials.IRON, 0)
    var conc: int = input_items.get(Materials.CONCENTRATE, 0)
    var copper: int = input_items.get(Materials.COPPER_ORE, 0)
    var silicon: int = input_items.get(Materials.SILICON_ORE, 0)
    var has_conc := conc >= INPUT_CONCENTRATE
    var has_iron := iron >= INPUT_IRON
    var has_copper := copper >= INPUT_COPPER
    var has_silicon := silicon >= INPUT_SILICON
    if not has_conc and not has_iron and not has_copper and not has_silicon:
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
    var ice: int = input_items.get(Materials.ICE, 0)
    var fluxed := ice >= INPUT_ICE
    if has_copper:
        input_items[Materials.COPPER_ORE] = copper - INPUT_COPPER
        output_items[Materials.COPPER_INGOT] = output_items.get(Materials.COPPER_INGOT, 0) + OUT_COPPER
    elif has_silicon:
        input_items[Materials.SILICON_ORE] = silicon - INPUT_SILICON
        output_items[Materials.WAFER] = output_items.get(Materials.WAFER, 0) + OUT_WAFER
    elif has_conc:
        input_items[Materials.CONCENTRATE] = conc - INPUT_CONCENTRATE
        if fluxed:
            input_items[Materials.ICE] = ice - INPUT_ICE
            output_items[Materials.STEEL] = output_items.get(Materials.STEEL, 0) + OUT_STEEL_CONC
        else:
            output_items[Materials.INGOT] = output_items.get(Materials.INGOT, 0) + OUT_INGOT_CONC
    else:
        input_items[Materials.IRON] = iron - INPUT_IRON
        if fluxed:
            input_items[Materials.ICE] = ice - INPUT_ICE
            output_items[Materials.STEEL] = output_items.get(Materials.STEEL, 0) + OUT_STEEL
        else:
            output_items[Materials.INGOT] = output_items.get(Materials.INGOT, 0) + OUT_INGOT
    if input_items.get(Materials.CONCENTRATE, 0) < INPUT_CONCENTRATE \
            and input_items.get(Materials.IRON, 0) < INPUT_IRON \
            and input_items.get(Materials.COPPER_ORE, 0) < INPUT_COPPER \
            and input_items.get(Materials.SILICON_ORE, 0) < INPUT_SILICON:
        processing = false

func _update_label() -> void:
    if label == null:
        return
    var iron: int = input_items.get(Materials.IRON, 0)
    var conc: int = input_items.get(Materials.CONCENTRATE, 0)
    var ice: int = input_items.get(Materials.ICE, 0)
    var copper: int = input_items.get(Materials.COPPER_ORE, 0)
    var silicon: int = input_items.get(Materials.SILICON_ORE, 0)
    var ingot: int = output_items.get(Materials.INGOT, 0)
    var steel: int = output_items.get(Materials.STEEL, 0)
    var cingot: int = output_items.get(Materials.COPPER_INGOT, 0)
    var wafer: int = output_items.get(Materials.WAFER, 0)
    var state := "%.0f%%" % (progress * 100.0) if processing else "idle"
    if not powered:
        state = "NO POWER"
    label.text = "Furnace [%s]\nin %d Fe %d Cu %d Si %d ice  ·  out %d ingot %d steel %d Cu %d wafer" % [state, iron, copper, silicon, ice, ingot, steel, cingot, wafer]

# ---- save/load -----------------------------------------------------------
func serialize() -> Dictionary:
    return {
        "input": input_items.duplicate(),
        "output": output_items.duplicate(),
        "progress": progress,
        "processing": processing,
    }

func restore(data: Dictionary) -> void:
    input_items = data.get("input", input_items).duplicate()
    # JSON turns numeric keys into strings; normalise back to ints.
    input_items = _int_keys(input_items)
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
