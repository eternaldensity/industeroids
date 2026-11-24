extends Node3D

# Vertical-slice furnace: consumes iron ore, produces iron ingot.
# Recipe: 20 iron ore -> 20 iron ingot, 12s, 60 kW, 40 kW heat.
# Runs at a fixed 10 Hz tick (spec: factory sim 10 Hz).

const RECIPE_TIME: float = 12.0
const INPUT_PER_CYCLE: int = 20
const OUTPUT_PER_CYCLE: int = 20
const TICK_RATE: float = 10.0

var input_ore: int = 0
var output_ingot: int = 0
var progress: float = 0.0
var processing: bool = false

var _tick_accum: float = 0.0

var mesh_instance: MeshInstance3D
var label: Label3D

func _ready() -> void:
    add_to_group("furnace")
    add_to_group("machine")
    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2, 2, 2)
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.8, 0.4, 0.15)
    mat.roughness = 0.7
    mesh_instance.material_override = mat
    add_child(mesh_instance)

    label = Label3D.new()
    label.text = "Furnace: idle"
    label.position = Vector3(0, 1.5, 0)
    label.font_size = 32
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

    input_ore = 60

func _process(delta: float) -> void:
    _tick_accum += delta
    var tick_dt := 1.0 / TICK_RATE
    while _tick_accum >= tick_dt:
        _tick_accum -= tick_dt
        _tick(tick_dt)
    _update_label()

func _tick(tick_dt: float) -> void:
    if input_ore >= INPUT_PER_CYCLE:
        if not processing:
            processing = true
            progress = 0.0
        progress += tick_dt / RECIPE_TIME
        if progress >= 1.0:
            input_ore -= INPUT_PER_CYCLE
            output_ingot += OUTPUT_PER_CYCLE
            progress = 0.0
            if input_ore < INPUT_PER_CYCLE:
                processing = false
            # auto-deposit output into nearby belt
            _deposit_output()
    else:
        processing = false
        progress = 0.0

func _update_label() -> void:
    if label == null:
        return
    var state := "processing %.0f%%" % (progress * 100.0) if processing else "idle"
    label.text = "Furnace [%s]\nin: %d ore  out: %d ingot" % [state, input_ore, output_ingot]

func get_input() -> int:
    return input_ore

func get_output() -> int:
    return output_ingot

func add_input(amount: int) -> void:
    input_ore += amount

func _deposit_output() -> void:
    # deposit one output item into nearest belt within 3m
    var belts := get_tree().get_nodes_in_group("belt")
    var best: Node = null
    var best_dist: float = 3.0
    for b in belts:
        var d: float = b.global_position.distance_to(global_position)
        if d < best_dist:
            best_dist = d
            best = b
    if best != null and best.has_method("receive_item"):
        if output_ingot > 0:
            output_ingot -= 1
            best.receive_item()
            _update_label()

func take_output(amount: int) -> int:
    var take := mini(amount, output_ingot)
    output_ingot -= take
    _update_label()
    return take