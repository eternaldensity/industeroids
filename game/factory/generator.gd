extends Node3D

const MachineKit = preload("res://game/factory/machine_kit.gd")

# Generator: supplies power to machines within a radius (no cable network yet).

var machine_type: String = "generator"
var is_starter: bool = false
var power_output: float = 120.0
var radius: float = 16.0

func _ready() -> void:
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
    var lamp := MeshInstance3D.new()
    var orb := SphereMesh.new()
    orb.radius = 0.25
    orb.height = 0.5
    lamp.mesh = orb
    var lmat := StandardMaterial3D.new()
    lmat.albedo_color = Color(0.2, 0.9, 1.0)
    lmat.emission_enabled = true
    lmat.emission = Color(0.2, 0.9, 1.0)
    lmat.emission_energy_multiplier = 1.2
    lamp.material_override = lmat
    lamp.position = Vector3(0, 1.1, 0)
    add_child(lamp)
    var label := Label3D.new()
    label.text = ("Starter Generator\n120 kW" if is_starter else "Generator\n120 kW")
    label.position = Vector3(0, 1.6, 0)
    label.font_size = 26
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)

func get_power() -> float:
    return power_output

func serialize() -> Dictionary:
    return {}

func restore(_data: Dictionary) -> void:
    pass