extends Node3D

const MachineKit = preload("res://game/factory/machine_kit.gd")

# Generator: supplies power to machines within a radius (expanded by power_radius tech).

var machine_type: String = "generator"
var display_name: String = "Generator"
var is_starter: bool = false
var power_output: float = 120.0
var accent_color: Color = Color(0.2, 0.9, 1.0)
var radius: float = 16.0
var processing: bool = true
var powered: bool = true
var rotor: Node3D
var secondary_rotor: Node3D
var status_light: MeshInstance3D
var label: Label3D
var _anim_time: float = 0.0

func _ready() -> void:
    if is_starter:
        display_name = "Starter Generator"
    add_to_group("generator")
    add_to_group("machine")
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2, 2, 2)
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2, 0.35, 0.45)
    mat.roughness = 0.6
    mesh.material_override = mat
    add_child(mesh)

    MachineKit.add_base(self, Vector3(2, 2, 2), Color(0.14, 0.16, 0.19))
    MachineKit.add_bolts(self, Vector3(2, 2, 2))
    MachineKit.add_stripes(self, Vector3(2, 2, 2))
    status_light = MachineKit.add_status_light(self, Vector3(2, 2, 2), accent_color)
    var parts := MachineKit.decorate_processor(self, "reactor_assembler", Vector3(2, 2, 2), accent_color)
    if parts.has("rotor"):
        rotor = parts["rotor"]
    if parts.has("secondary_rotor"):
        secondary_rotor = parts["secondary_rotor"]

    label = Label3D.new()
    label.text = "%s\n%.0f kW" % [display_name, get_power()]
    label.position = Vector3(0, 2.15, 0)
    label.font_size = 26
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func _process(delta: float) -> void:
    _anim_time += delta
    MachineKit.animate_machine(self, delta, _anim_time)
    if label != null:
        label.text = "%s\n%.0f kW" % [display_name, get_power()]

func get_power() -> float:
    var tt := get_node_or_null("/root/TechTree")
    var bonus := float(tt.get_bonus("power_output")) if (tt != null and tt.has_method("get_bonus")) else 0.0
    return power_output + bonus

func serialize() -> Dictionary:
    return {}

func restore(_data: Dictionary) -> void:
    pass

func set_highlight(on: bool) -> void:
    for c in get_children():
        if c is MeshInstance3D:
            c.scale = Vector3(1.08, 1.08, 1.08) if on else Vector3.ONE
