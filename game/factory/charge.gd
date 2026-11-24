extends Node3D

# Placed demolition charge. Blinks, beeps, and detonates when the player
# triggers the remote. Carves a radius around its position and spawns drops.

var armed: bool = true
var blast_radius: float = 4.0
var age: float = 0.0
var blink: float = 0.0
var mesh_instance: MeshInstance3D
var light: OmniLight3D

func _ready() -> void:
    add_to_group("charge")
    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.3, 0.3, 0.3)
    mesh_instance.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.9, 0.15, 0.1)
    mat.emission_enabled = true
    mat.emission = Color(1, 0.2, 0.1)
    mesh_instance.material_override = mat
    add_child(mesh_instance)
    light = OmniLight3D.new()
    light.light_color = Color(1, 0.2, 0.1)
    light.light_energy = 1.5
    light.omni_range = 3.0
    add_child(light)

func _process(delta: float) -> void:
    age += delta
    blink += delta * 6.0
    var on := sin(blink) > 0.0
    light.light_energy = 2.0 if on else 0.0