extends RefCounted

# Reusable low-poly industrial detailing kit and Blender .glb mechanism binder
# for all 75 machine silhouettes, plus shared host/client machine animation.

const STRIPE_SHADER = preload("res://game/factory/warning_stripe.gdshader")
const ModelLoader = preload("res://game/factory/model_loader.gd")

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

static func topper_for_machine(mtype: String) -> Dictionary:
    match mtype:
        "crusher", "sorter":
            return {"glb": "res://game/models/machine_rotor_crusher.glb", "axis": "x", "side": "pipes"}
        "arc_furnace", "refinery", "alloy_forge", "foundry", "glass_kiln", "ceramic_kiln", "glassblower":
            return {"glb": "res://game/models/machine_arc_hood.glb", "axis": "y", "side": "fins"}
        "magnetic_separator", "centrifuge", "crystal_grower":
            return {"glb": "res://game/models/machine_centrifuge_drum.glb", "axis": "y", "side": "pipes"}
        "polymerizer", "electrolyzer", "leach_unit", "chemical_reactor", "electrorefinery", "life_support_assembler", "tank_fabricator":
            return {"glb": "res://game/models/machine_chem_column.glb", "axis": "y", "side": "pipes"}
        "wire_mill", "wire_drawer", "plate_roller", "pipe_drawer", "rod_mill", "sheet_roller", "gear_cutter":
            return {"glb": "res://game/models/machine_roller_mill.glb", "axis": "x", "side": "arms"}
        "sinter_press", "bearing_press", "heat_pipe_press":
            return {"glb": "res://game/models/machine_press_ram.glb", "axis": "y", "side": "fins"}
        "sensor_assembler", "nav_assembler", "comms_assembler", "comms_foundry":
            return {"glb": "res://game/models/machine_radar_dish.glb", "axis": "y", "side": "arms"}
        "shield_assembler", "turret_assembler", "turret_foundry":
            return {"glb": "res://game/models/machine_turret_head.glb", "axis": "y", "side": "fins"}
        "solar_assembler", "solar_array_assembler", "solar_foundry", "radiator_assembler":
            return {"glb": "res://game/models/machine_solar_wing.glb", "axis": "y", "side": "fins"}
        "reactor_assembler", "reactor_foundry", "fusion_assembler", "quantum_assembler", "quantum_lab", "antimatter_assembler", "ai_core_assembler", "research_lab":
            return {"glb": "res://game/models/machine_reactor_core.glb", "axis": "y", "side": "fins"}
        "drone_dock", "assembly_bay", "drone_assembler", "shipyard", "station_assembler", "hab_assembler", "medbay_assembler", "thruster_assembler", "ship_engine_assembler":
            return {"glb": "res://game/models/machine_drone_pad.glb", "axis": "y", "side": "arms"}
        _:
            return {"glb": "res://game/models/machine_gantry_arm.glb", "axis": "y", "side": "arms"}

static func decorate_processor(parent: Node3D, mtype: String, size: Vector3, accent: Color) -> Dictionary:
    var spec := topper_for_machine(mtype)
    var side := str(spec.get("side", "arms"))
    if side == "fins":
        add_fins(parent, size, accent.darkened(0.25))
    elif side == "pipes":
        add_pipe(parent, Vector3(-size.x * 0.38, -0.1, -size.z * 0.34), 0.11, size.y * 0.65, Color(0.30, 0.33, 0.37))
        add_pipe(parent, Vector3(size.x * 0.38, -0.1, -size.z * 0.34), 0.11, size.y * 0.65, Color(0.30, 0.33, 0.37))
    else:
        add_side_arms(parent, size, accent)

    var out := {}
    var topper := ModelLoader.instantiate(str(spec.get("glb", "")))
    if topper != null:
        topper.position = Vector3(0, size.y * 0.5, 0)
        parent.add_child(topper)
        var frame := ModelLoader.find_part(topper, "Frame")
        if frame != null:
            ModelLoader.tint_meshes(frame, accent.darkened(0.2), 0.28)
        var r := ModelLoader.find_part(topper, "Rotor")
        if r != null:
            r.set_meta("spin_axis", str(spec.get("axis", "y")))
            out["rotor"] = r
        var sr := ModelLoader.find_part(topper, "SecondaryRotor")
        if sr != null:
            sr.set_meta("spin_axis", str(spec.get("axis", "y")))
            out["secondary_rotor"] = sr
        var rec := ModelLoader.find_part(topper, "Reciprocator")
        if rec != null:
            rec.set_meta("base_y", rec.position.y)
            out["reciprocator"] = rec
        var osc := ModelLoader.find_part(topper, "Oscillator")
        if osc != null:
            out["oscillator"] = osc
    return out

static func animate_machine(m: Node3D, delta: float, time: float) -> void:
    if m == null or not is_instance_valid(m):
        return
    var processing: bool = bool(m.get("processing")) if "processing" in m else false
    var progress: float = float(m.get("progress")) if "progress" in m else 0.0
    var powered: bool = bool(m.get("powered")) if "powered" in m else true
    var base_speed: float = float(m.get("rotor_speed")) if "rotor_speed" in m else 2.6
    var active_speed: float = (base_speed if processing else 0.25) if powered else 0.0

    if "rotor" in m:
        var rotor = m.get("rotor")
        if rotor is Node3D:
            var rnode := rotor as Node3D
            var axis := str(rnode.get_meta("spin_axis", "y"))
            if axis == "x":
                rnode.rotate_x(delta * active_speed)
            else:
                rnode.rotate_y(delta * active_speed)

    if "secondary_rotor" in m:
        var srotor = m.get("secondary_rotor")
        if srotor is Node3D:
            var srnode := srotor as Node3D
            var axis := str(srnode.get_meta("spin_axis", "y"))
            if axis == "x":
                srnode.rotate_x(-delta * active_speed)
            else:
                srnode.rotate_y(-delta * active_speed * 1.25)
                srnode.rotate_x(delta * active_speed * 0.65)

    if "reciprocator" in m:
        var rec = m.get("reciprocator")
        if rec is Node3D:
            var rec_node := rec as Node3D
            var by := float(rec_node.get_meta("base_y", rec_node.position.y))
            var offset := (sin(time * 9.5) * 0.13) if (processing and powered) else 0.0
            rec_node.position.y = move_toward(rec_node.position.y, by + offset, delta * 1.5)

    if "oscillator" in m:
        var osc = m.get("oscillator")
        if osc is Node3D:
            var osc_node := osc as Node3D
            var sweep_rate := 2.8 if processing else (0.55 if powered else 0.0)
            var target_yaw := sin(time * sweep_rate) * (0.62 if processing else 0.25)
            osc_node.rotation.y = lerp_angle(osc_node.rotation.y, target_yaw, clampf(delta * 8.0, 0.0, 1.0))

    if "glow_mesh" in m:
        var glow = m.get("glow_mesh")
        if glow is MeshInstance3D and glow.material_override is StandardMaterial3D:
            var em: StandardMaterial3D = glow.material_override
            var energy := 0.12 if not powered else 0.55
            if processing and powered:
                energy += 1.55 * progress + 0.35 * sin(time * 10.0)
            em.emission_energy_multiplier = energy

    if "status_light" in m:
        var light = m.get("status_light")
        if light is MeshInstance3D and light.material_override is StandardMaterial3D:
            var lm: StandardMaterial3D = light.material_override
            if not powered:
                lm.emission_energy_multiplier = 2.4 if sin(time * 10.0) > 0.0 else 0.15
            elif processing:
                lm.emission_energy_multiplier = 2.1 + 0.7 * sin(time * 12.0)
            else:
                lm.emission_energy_multiplier = 0.95

    if "drill_mesh" in m:
        var drill = m.get("drill_mesh")
        if drill is Node3D:
            var dnode := drill as Node3D
            var base_y := -1.2
            if powered:
                dnode.rotate_y(delta * 8.5)
                dnode.position.y = base_y + sin(time * 14.0) * 0.06
            else:
                dnode.position.y = move_toward(dnode.position.y, base_y, delta * 0.5)
