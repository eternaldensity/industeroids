extends RefCounted

# Reusable low-poly industrial detailing kit for machine silhouettes.

const STRIPE_SHADER = preload("res://game/factory/warning_stripe.gdshader")

static func _metal(color: Color, rough: float = 0.65, metallic: float = 0.35) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = rough
    m.metallic = metallic
    return m

static func add_base(parent: Node3D, size: Vector3, color: Color = Color(0.16, 0.17, 0.19)) -> void:
    var base := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(size.x + 0.22, 0.14, size.z + 0.22)
    base.mesh = box
    base.material_override = _metal(color, 0.8, 0.2)
    base.position = Vector3(0, -size.y * 0.5 + 0.07, 0)
    parent.add_child(base)

static func add_bolts(parent: Node3D, size: Vector3) -> void:
    for sx in [-1.0, 1.0]:
        for sz in [-1.0, 1.0]:
            var bolt := MeshInstance3D.new()
            var cyl := CylinderMesh.new()
            cyl.top_radius = 0.045
            cyl.bottom_radius = 0.045
            cyl.height = 0.10
            bolt.mesh = cyl
            bolt.material_override = _metal(Color(0.42, 0.44, 0.48), 0.4, 0.7)
            bolt.position = Vector3(sx * (size.x * 0.5 - 0.16), size.y * 0.5 + 0.03, sz * (size.z * 0.5 - 0.16))
            parent.add_child(bolt)

static func add_status_light(parent: Node3D, size: Vector3, color: Color, pos_override: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var light := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.085
    sphere.height = 0.17
    light.mesh = sphere
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.emission_enabled = true
    m.emission = color
    m.emission_energy_multiplier = 1.8
    m.roughness = 0.25
    light.material_override = m
    if pos_override != Vector3.ZERO:
        light.position = pos_override
    else:
        light.position = Vector3(0, size.y * 0.5 + 0.10, size.z * 0.5 - 0.22)
    parent.add_child(light)
    return light

static func add_stripes(parent: Node3D, size: Vector3, height: float = 0.20) -> void:
    var quad := MeshInstance3D.new()
    var plane := QuadMesh.new()
    plane.size = Vector2(size.x * 0.82, height)
    quad.mesh = plane
    var mat := ShaderMaterial.new()
    mat.shader = STRIPE_SHADER
    quad.material_override = mat
    quad.position = Vector3(0, -size.y * 0.5 + 0.26, size.z * 0.5 + 0.012)
    parent.add_child(quad)

static func add_pipe(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color = Color(0.32, 0.34, 0.38), horizontal: bool = false) -> void:
    var pipe := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = radius
    cyl.bottom_radius = radius
    cyl.height = height
    pipe.mesh = cyl
    pipe.material_override = _metal(color, 0.45, 0.6)
    pipe.position = pos
    if horizontal:
        pipe.rotation_degrees.z = 90.0
    parent.add_child(pipe)

static func add_vent(parent: Node3D, size: Vector3, pos: Vector3) -> void:
    for i in range(3):
        var slat := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(size.x * 0.42, 0.035, 0.035)
        slat.mesh = box
        slat.material_override = _metal(Color(0.09, 0.10, 0.11), 0.55, 0.5)
        slat.position = pos + Vector3(0, -0.10 + i * 0.10, 0)
        parent.add_child(slat)

static func add_hopper(parent: Node3D, size: Vector3, color: Color) -> void:
    var hopper := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = size.x * 0.42
    cyl.bottom_radius = 0.35
    cyl.height = 0.55
    hopper.mesh = cyl
    hopper.material_override = _metal(color, 0.6, 0.3)
    hopper.position = Vector3(0, size.y * 0.5 + 0.28, 0)
    parent.add_child(hopper)

static func add_fins(parent: Node3D, size: Vector3, color: Color) -> void:
    for i in range(4):
        var fin := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(0.06, size.y * 0.55, size.z * 0.55)
        fin.mesh = box
        fin.material_override = _metal(color, 0.55, 0.55)
        fin.position = Vector3(-size.x * 0.5 - 0.04 + i * 0.055, 0, 0)
        parent.add_child(fin)
        var fin2 := fin.duplicate()
        fin2.position = Vector3(size.x * 0.5 + 0.04 - i * 0.055, 0, 0)
        parent.add_child(fin2)

static func add_ram(parent: Node3D, size: Vector3, color: Color) -> void:
    add_pipe(parent, Vector3(0, size.y * 0.5 + 0.35, 0), 0.18, 0.8, color)
    var plate := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(size.x * 0.55, 0.10, size.z * 0.35)
    plate.mesh = box
    plate.material_override = _metal(color, 0.5, 0.6)
    plate.position = Vector3(0, size.y * 0.5 + 0.78, 0)
    parent.add_child(plate)

static func add_side_arms(parent: Node3D, size: Vector3, color: Color) -> void:
    for sx in [-1.0, 1.0]:
        add_pipe(parent, Vector3(sx * (size.x * 0.5 + 0.18), size.y * 0.10, 0), 0.08, 0.7, color)
        var joint := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.13
        sphere.height = 0.26
        joint.mesh = sphere
        joint.material_override = _metal(color.lightened(0.1), 0.35, 0.7)
        joint.position = Vector3(sx * (size.x * 0.5 + 0.18), size.y * 0.10, 0)
        parent.add_child(joint)
