extends Node3D

const MachineKit = preload("res://game/factory/machine_kit.gd")

# Trade / upgrade terminal. Walk up and press T to open the panel.
# Placed by ClaimManager on a flat shelf near the spawn.

func _ready() -> void:
    add_to_group("terminal")
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.2, 1.8, 0.6)
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.15, 0.18, 0.22)
    mat.roughness = 0.6
    mesh.material_override = mat
    add_child(mesh)

    var screen := MeshInstance3D.new()
    var plane := BoxMesh.new()
    plane.size = Vector3(0.9, 1.0, 0.05)
    screen.mesh = plane
    var smat := StandardMaterial3D.new()
    smat.albedo_color = Color(0.1, 0.8, 0.7)
    smat.emission_enabled = true
    smat.emission = Color(0.1, 0.9, 0.7)
    smat.emission_energy_multiplier = 0.8
    screen.material_override = smat
    screen.position = Vector3(0, 0.2, 0.32)
    add_child(screen)

    MachineKit.add_base(self, Vector3(1.2, 1.8, 0.6), Color(0.12, 0.14, 0.17))
    MachineKit.add_status_light(self, Vector3(1.2, 1.8, 0.6), Color(0.1, 0.9, 0.7), Vector3(0.45, 0.72, 0.31))
    var label := Label3D.new()
    label.text = "ASSAY TERMINAL\n[T] trade"
    # Above the terminal rather than in front of the screen: the screen mesh
    # would otherwise occlude the text from most angles.
    label.position = Vector3(0, 2.15, 0)
    label.font_size = 28
    label.fixed_size = true
    label.pixel_size = 0.0032
    label.outline_size = 8
    label.outline_modulate = Color(0.02, 0.03, 0.05)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(label)