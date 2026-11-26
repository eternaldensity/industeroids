extends Node3D

signal voxel_changed(vx: int, vy: int, vz: int, mat: int, old_mat: int)

# Vertical-slice voxel asteroid — Rust-accelerated meshing.
# 0.5 m voxels, 16^3 bricks (8 m), per-voxel face culling in Rust (gdext).
# Material 0 = air, 1 = basalt, 2 = iron ore, 3 = ice, 4 = regolith.

const VOXEL_SIZE: float = 1.0
const BRICK_SIZE: int = 16
const MAT_AIR: int = 0
const MAT_BASALT: int = 1
const MAT_IRON: int = 2
const MAT_ICE: int = 3
const MAT_REGOLITH: int = 4

const DIRS: Array[Vector3i] = [
    Vector3i(1,0,0), Vector3i(-1,0,0),
    Vector3i(0,1,0), Vector3i(0,-1,0),
    Vector3i(0,0,1), Vector3i(0,0,-1),
]
const FACE_NORMALS: Array[Vector3] = [
    Vector3(1,0,0), Vector3(-1,0,0),
    Vector3(0,1,0), Vector3(0,-1,0),
    Vector3(0,0,1), Vector3(0,0,-1),
]
const FACE_VERTS: Array = [
    [Vector3(1,0,0), Vector3(1,0,1), Vector3(1,1,1), Vector3(1,1,0)],
    [Vector3(0,0,1), Vector3(0,0,0), Vector3(0,1,0), Vector3(0,1,1)],
    [Vector3(0,1,0), Vector3(1,1,0), Vector3(1,1,1), Vector3(0,1,1)],
    [Vector3(0,0,1), Vector3(1,0,1), Vector3(1,0,0), Vector3(0,0,0)],
    [Vector3(1,0,1), Vector3(0,0,1), Vector3(0,1,1), Vector3(1,1,1)],
    [Vector3(0,0,0), Vector3(1,0,0), Vector3(1,1,0), Vector3(0,1,0)],
]

@export var radius_m: float = 25.0
@export var density_t_per_m3: float = 2.5
@export var seed: int = 12345
@export var iron_threshold: float = 1.0
@export var ice_threshold: float = 1.5
@export var copper_threshold: float = 1.6
@export var silicon_threshold: float = 1.9
@export var nickel_threshold: float = 2.0
@export var bauxite_threshold: float = 2.0
@export var quartz_threshold: float = 2.0
@export var carbon_threshold: float = 2.0
@export var regolith_depth: float = 1.5
@export var claim_name: String = "Claim"
@export var archetype: String = "stony"
@export var vug_count: int = 2

var mass_t: float = 0.0
var spin_rpm: float = 0.5
var inertia: float = 0.0
var removed_mass_t: float = 0.0
var removed_volume_m3: float = 0.0
var solid_voxels: int = 0
var last_removed_materials: Dictionary = {}
var material_counts: Dictionary = {}
var asteroid_material: ShaderMaterial = null
var edit_log: Dictionary = {}
var _generating: bool = false
var _suppress_sync: bool = false

var bricks: Dictionary = {}
var dirty: bool = true
var mesh_instance: MeshInstance3D
var body: StaticBody3D
var collision_shape: CollisionShape3D
var rng: RandomNumberGenerator
var mesher: Object = null

func _ready() -> void:
    rng = RandomNumberGenerator.new()
    rng.seed = seed
    add_to_group("asteroid")

    mesh_instance = MeshInstance3D.new()
    mesh_instance.name = "VoxelMesh"
    add_child(mesh_instance)

    body = StaticBody3D.new()
    body.name = "VoxelBody"
    add_child(body)
    collision_shape = CollisionShape3D.new()
    collision_shape.shape = ConcavePolygonShape3D.new()
    body.add_child(collision_shape)

    # Use Rust mesher (fast greedy meshing, air-only culling)
    if ClassDB.class_exists("VoxelMesher"):
        mesher = ClassDB.instantiate("VoxelMesher")
        print("Using Rust VoxelMesher")
    else:
        mesher = null
        print("Rust VoxelMesher unavailable, using GDScript fallback")

    _generate()
    _recompute_mass()
    _rebuild_mesh()
    print("Voxel asteroid ready: radius=%.1f m mass=%.0f t bricks=%d" % [radius_m, mass_t, bricks.size()])

func _voxel_index(lx: int, ly: int, lz: int) -> int:
    return lx + ly * BRICK_SIZE + lz * BRICK_SIZE * BRICK_SIZE

func brick_coord(vx: int, vy: int, vz: int) -> Vector3i:
    return Vector3i(
        int(floor(float(vx) / BRICK_SIZE)),
        int(floor(float(vy) / BRICK_SIZE)),
        int(floor(float(vz) / BRICK_SIZE))
    )

func local_coord(vx: int, vy: int, vz: int) -> Vector3i:
    var b := brick_coord(vx, vy, vz)
    return Vector3i(vx - b.x * BRICK_SIZE, vy - b.y * BRICK_SIZE, vz - b.z * BRICK_SIZE)

func get_voxel(vx: int, vy: int, vz: int) -> int:
    var b := brick_coord(vx, vy, vz)
    if not bricks.has(b):
        return MAT_AIR
    var brick: PackedByteArray = bricks[b]
    var l := local_coord(vx, vy, vz)
    if l.x < 0 or l.x >= BRICK_SIZE or l.y < 0 or l.y >= BRICK_SIZE or l.z < 0 or l.z >= BRICK_SIZE:
        return MAT_AIR
    return brick[_voxel_index(l.x, l.y, l.z)]

func set_voxel(vx: int, vy: int, vz: int, mat: int) -> void:
    var old := get_voxel(vx, vy, vz)
    if old == mat:
        return
    if not _generating:
        edit_log[Vector3i(vx, vy, vz)] = mat
    if old != MAT_AIR:
        material_counts[old] = maxi(0, material_counts.get(old, 0) - 1)
        solid_voxels -= 1
    if mat != MAT_AIR:
        material_counts[mat] = material_counts.get(mat, 0) + 1
        solid_voxels += 1
    var b := brick_coord(vx, vy, vz)
    if not bricks.has(b):
        if mat == MAT_AIR:
            return
        var arr := PackedByteArray()
        arr.resize(BRICK_SIZE * BRICK_SIZE * BRICK_SIZE)
        arr.fill(MAT_AIR)
        bricks[b] = arr
    var brick: PackedByteArray = bricks[b]
    var l := local_coord(vx, vy, vz)
    if l.x < 0 or l.x >= BRICK_SIZE or l.y < 0 or l.y >= BRICK_SIZE or l.z < 0 or l.z >= BRICK_SIZE:
        return
    brick[_voxel_index(l.x, l.y, l.z)] = mat
    dirty = true
    if not _generating and not _suppress_sync:
        voxel_changed.emit(vx, vy, vz, mat, old)

func _in_vug(p: Vector3, v: Dictionary) -> bool:
    var d: Vector3 = p - v["c"]
    match str(v["shape"]):
        "ellipsoid":
            var sc: Vector3 = v["scale"]
            d = Vector3(d.x / sc.x, d.y / sc.y, d.z / sc.z)
            return d.length() < float(v["r"])
        "tube":
            var rr: float = sqrt(d.x * d.x + d.z * d.z)
            return rr < float(v["r"]) and absf(d.y) < float(v["len"])
        "cluster":
            var r: float = float(v["r"])
            return d.length() < r or d.distance_to(Vector3(r * 1.2, 0, 0)) < r * 0.8 \
                or d.distance_to(Vector3(-r * 1.2, 0, 0)) < r * 0.8
        "geode":
            return false  # geode is a shell only
        _:
            return d.length() < float(v["r"])

func _in_vug_shell(p: Vector3, v: Dictionary) -> bool:
    var d: Vector3 = p - v["c"]
    var r: float = float(v["r"])
    match str(v["shape"]):
        "ellipsoid":
            var sc: Vector3 = v["scale"]
            var e := Vector3(d.x / sc.x, d.y / sc.y, d.z / sc.z)
            return e.length() >= r and e.length() < r + 1.2
        "tube":
            var rr: float = sqrt(d.x * d.x + d.z * d.z)
            return rr >= r and rr < r + 1.2 and absf(d.y) < float(v["len"])
        "geode":
            var dg: float = d.length()
            return dg >= r * 0.75 and dg < r
        "cluster":
            return false
        _:
            var dd: float = d.length()
            return dd >= r and dd < r + 1.2

const VUG_TEMPLATES: Array[Dictionary] = [
    {"shape": "sphere", "rmin": 1.8, "rmax": 3.8},
    {"shape": "ellipsoid", "rmin": 1.6, "rmax": 3.4, "scale": Vector3(1.6, 1.0, 1.0)},
    {"shape": "ellipsoid", "rmin": 1.6, "rmax": 3.4, "scale": Vector3(1.0, 1.8, 1.0)},
    {"shape": "ellipsoid", "rmin": 1.6, "rmax": 3.4, "scale": Vector3(1.0, 1.0, 1.8)},
    {"shape": "tube", "rmin": 1.2, "rmax": 2.2, "len": 4.0},
    {"shape": "tube", "rmin": 1.2, "rmax": 2.2, "len": 6.0},
    {"shape": "cluster", "rmin": 1.0, "rmax": 2.0},
    {"shape": "geode", "rmin": 2.2, "rmax": 4.2},
    {"shape": "cavity", "rmin": 2.5, "rmax": 5.0},
    {"shape": "pocket", "rmin": 1.4, "rmax": 2.6},
    {"shape": "sphere", "rmin": 2.2, "rmax": 4.6},
    {"shape": "geode", "rmin": 2.8, "rmax": 5.0},
]

func _make_vugs() -> Array:
    var out := []
    if vug_count <= 0:
        return out
    var rng := RandomNumberGenerator.new()
    rng.seed = seed + 9001
    var ores := [MAT_IRON, 11, 18, 20, 21]
    for i in range(vug_count):
        var t: Dictionary = VUG_TEMPLATES[rng.randi() % VUG_TEMPLATES.size()]
        var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
        var dist := rng.randf_range(radius_m * 0.15, radius_m * 0.55)
        var r := rng.randf_range(float(t["rmin"]), float(t["rmax"]))
        if dist + r > radius_m - 3.0:
            r = maxf(1.0, radius_m - 3.0 - dist)
        out.append({
            "c": dir * dist,
            "r": r,
            "ore": ores[rng.randi() % ores.size()],
            "shape": str(t["shape"]),
            "scale": t.get("scale", Vector3.ONE),
            "len": float(t.get("len", r)),
        })
    return out

func _generate() -> void:
    _generating = true
    edit_log.clear()
    var r_vox := int(ceil(radius_m / VOXEL_SIZE))
    var r2 := radius_m * radius_m
    var vugs := _make_vugs()
    for vx in range(-r_vox, r_vox + 1):
        for vy in range(-r_vox, r_vox + 1):
            for vz in range(-r_vox, r_vox + 1):
                var wx := vx * VOXEL_SIZE
                var wy := vy * VOXEL_SIZE
                var wz := vz * VOXEL_SIZE
                var d2 := wx*wx + wy*wy + wz*wz
                if d2 > r2:
                    continue
                var depth := radius_m - sqrt(d2)
                if archetype == "hollow" and depth > radius_m * 0.45:
                    continue
                var mat := MAT_BASALT
                if depth < regolith_depth:
                    mat = MAT_REGOLITH
                # coherent ore veins (wavy planes) rather than random speckles
                var vein := sin(vx * 0.35) + sin(vy * 0.35 + 1.3) + sin(vz * 0.35 + 2.1)
                if vein > iron_threshold and depth > 0.5:
                    mat = MAT_IRON
                var ice_vein := sin(vx * 0.28 + 3.0) + sin(vy * 0.28 + 0.7) + sin(vz * 0.28 + 4.2)
                if ice_vein > ice_threshold and depth > 1.0:
                    mat = MAT_ICE
                var copper_vein := sin(vx * 0.31 + 1.1) + sin(vy * 0.31 + 2.7) + sin(vz * 0.31 + 0.3)
                if copper_vein > copper_threshold and depth > 0.8:
                    mat = 11
                var silicon_vein := sin(vx * 0.26 + 4.0) + sin(vy * 0.26 + 1.9) + sin(vz * 0.26 + 3.3)
                if silicon_vein > silicon_threshold and depth > 0.7:
                    mat = 12
                var nickel_vein := sin(vx * 0.33 + 2.4) + sin(vy * 0.33 + 0.9) + sin(vz * 0.33 + 1.7)
                if nickel_vein > nickel_threshold and depth > 1.2:
                    mat = 18
                var bauxite_vein := sin(vx * 0.24 + 0.6) + sin(vy * 0.24 + 3.8) + sin(vz * 0.24 + 2.9)
                if bauxite_vein > bauxite_threshold and depth > 0.9:
                    mat = 19
                var quartz_vein := sin(vx * 0.29 + 5.1) + sin(vy * 0.29 + 2.2) + sin(vz * 0.29 + 0.8)
                if quartz_vein > quartz_threshold and depth > 0.6:
                    mat = 20
                var carbon_vein := sin(vx * 0.22 + 1.9) + sin(vy * 0.22 + 4.6) + sin(vz * 0.22 + 3.1)
                if carbon_vein > carbon_threshold and depth > 1.4:
                    mat = 21
                # Authored vug pockets: hollow interior lined with an ore
                for v in vugs:
                    if _in_vug(Vector3(wx, wy, wz), v):
                        mat = MAT_AIR
                        break
                    if _in_vug_shell(Vector3(wx, wy, wz), v):
                        mat = v["ore"]
                set_voxel(vx, vy, vz, mat)
    _generating = false

func apply_edits(edits: Array) -> void:
    _suppress_sync = true
    for e in edits:
        if e.size() >= 4:
            set_voxel(int(e[0]), int(e[1]), int(e[2]), int(e[3]))
    _suppress_sync = false
    _recompute_mass()
    _rebuild_mesh()

func apply_network_edits(edits: Array) -> void:
    _suppress_sync = true
    for e in edits:
        if e.size() >= 4:
            set_voxel(int(e[0]), int(e[1]), int(e[2]), int(e[3]))
    _suppress_sync = false
    _recompute_mass()
    _rebuild_mesh()

func revert_network_edits(edits: Array, old_materials: Array) -> void:
    _suppress_sync = true
    for i in range(min(edits.size(), old_materials.size())):
        var e: Array = edits[i]
        if e.size() >= 4:
            set_voxel(int(e[0]), int(e[1]), int(e[2]), int(old_materials[i]))
    _suppress_sync = false
    _recompute_mass()
    _rebuild_mesh()

func get_edit_entries() -> Array:
    var out := []
    for v in edit_log:
        out.append([v.x, v.y, v.z, int(edit_log[v])])
    return out

func get_pristine_mass_t() -> float:
    return (4.0 / 3.0) * PI * pow(radius_m, 3) * density_t_per_m3

func _recompute_mass() -> void:
    var old_inertia := inertia
    var vol := solid_voxels * VOXEL_SIZE * VOXEL_SIZE * VOXEL_SIZE
    var new_mass := vol * density_t_per_m3
    if new_mass < 1.0:
        new_mass = 1.0
    # inertia: approximate as 0.4 * M * (r_g)^2
    # as mass is removed from outer shell, radius of gyration shrinks
    var mass_ratio := new_mass / mass_t if mass_t > 0 else 1.0
    var r_g := radius_m * 0.6 * pow(mass_ratio, 0.3)
    inertia = 0.4 * new_mass * 1000.0 * r_g * r_g
    removed_mass_t = (4.0/3.0*PI*pow(radius_m,3)*density_t_per_m3) - new_mass
    removed_volume_m3 = removed_mass_t * 1000.0 / density_t_per_m3
    # conserve angular momentum
    if old_inertia > 0 and inertia > 0:
        spin_rpm = spin_rpm * old_inertia / inertia
    mass_t = new_mass
    if mass_t < 1.0:
        mass_t = 1.0

func _rebuild_mesh() -> void:
    if not dirty:
        return
    dirty = false

    if mesher != null:
        _rebuild_mesh_rust()
    else:
        _rebuild_mesh_gdscript()

func _rebuild_mesh_rust() -> void:
    # Flatten brick dictionary into a single voxel array with offset.
    # Compute bounding box from brick coords.
    var min_b := Vector3i(999999, 999999, 999999)
    var max_b := Vector3i(-999999, -999999, -999999)
    for b in bricks:
        var bc: Vector3i = b
        min_b.x = mini(min_b.x, bc.x)
        min_b.y = mini(min_b.y, bc.y)
        min_b.z = mini(min_b.z, bc.z)
        max_b.x = maxi(max_b.x, bc.x)
        max_b.y = maxi(max_b.y, bc.y)
        max_b.z = maxi(max_b.z, bc.z)

    var sx := (max_b.x - min_b.x + 1) * BRICK_SIZE
    var sy := (max_b.y - min_b.y + 1) * BRICK_SIZE
    var sz := (max_b.z - min_b.z + 1) * BRICK_SIZE
    var offset_x := min_b.x * BRICK_SIZE
    var offset_y := min_b.y * BRICK_SIZE
    var offset_z := min_b.z * BRICK_SIZE

    var voxels := PackedByteArray()
    voxels.resize(sx * sy * sz)
    voxels.fill(MAT_AIR)

    for b in bricks:
        var bc: Vector3i = b
        var brick: PackedByteArray = bricks[b]
        var bx := (bc.x - min_b.x) * BRICK_SIZE
        var by := (bc.y - min_b.y) * BRICK_SIZE
        var bz := (bc.z - min_b.z) * BRICK_SIZE
        for lz in range(BRICK_SIZE):
            for ly in range(BRICK_SIZE):
                for lx in range(BRICK_SIZE):
                    var mat := brick[_voxel_index(lx, ly, lz)]
                    if mat != MAT_AIR:
                        var idx := (bx + lx) + (by + ly) * sx + (bz + lz) * sx * sy
                        if idx >= 0 and idx < voxels.size():
                            voxels[idx] = mat

    var t0 := Time.get_ticks_usec()
    var result: Dictionary = mesher.build_mesh(voxels, sx, sy, sz, VOXEL_SIZE, offset_x * VOXEL_SIZE, offset_y * VOXEL_SIZE, offset_z * VOXEL_SIZE)
    var dt := (Time.get_ticks_usec() - t0) / 1000.0

    var verts: PackedVector3Array = result["vertices"]
    var norms: PackedVector3Array = result["normals"]
    var idxs: PackedInt32Array = result["indices"]
    var cols: PackedColorArray = result.get("colors", PackedColorArray())

    var arr := ArrayMesh.new()
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = verts
    arrays[Mesh.ARRAY_NORMAL] = norms
    arrays[Mesh.ARRAY_INDEX] = idxs
    if cols.size() == verts.size():
        arrays[Mesh.ARRAY_COLOR] = cols
    arr.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

    if asteroid_material == null:
        asteroid_material = ShaderMaterial.new()
        asteroid_material.shader = load("res://game/world/asteroid.gdshader")
    arr.surface_set_material(0, asteroid_material)
    mesh_instance.mesh = arr

    _update_collision(verts, idxs)
    print("Rust mesh rebuild: %d verts, %d tris, %.2f ms" % [verts.size(), idxs.size() / 3, dt])

func _update_collision(verts: PackedVector3Array, idxs: PackedInt32Array) -> void:
    var faces := PackedVector3Array()
    faces.resize(idxs.size())
    for i in range(idxs.size()):
        faces[i] = verts[idxs[i]]
    var shape := ConcavePolygonShape3D.new()
    shape.set_faces(faces)
    shape.backface_collision = true
    collision_shape.shape = shape

func _rebuild_mesh_gdscript() -> void:
    # (original GDScript face-culling, kept as fallback)
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var vertex_count: int = 0
    for b_var in bricks:
        var b: Vector3i = b_var
        var brick: PackedByteArray = bricks[b]
        var base_x: int = b.x * BRICK_SIZE
        var base_y: int = b.y * BRICK_SIZE
        var base_z: int = b.z * BRICK_SIZE
        for lz in range(BRICK_SIZE):
            for ly in range(BRICK_SIZE):
                for lx in range(BRICK_SIZE):
                    var mat: int = brick[_voxel_index(lx, ly, lz)]
                    if mat == MAT_AIR:
                        continue
                    var vx: int = base_x + lx
                    var vy: int = base_y + ly
                    var vz: int = base_z + lz
                    for fi in range(6):
                        var nx: int = vx + int(DIRS[fi].x)
                        var ny: int = vy + int(DIRS[fi].y)
                        var nz: int = vz + int(DIRS[fi].z)
                        var nmat: int = get_voxel(nx, ny, nz)
                        if nmat != MAT_AIR:
                            continue
                        var nrm: Vector3 = FACE_NORMALS[fi]
                        st.set_normal(nrm)
                        var base_idx: int = vertex_count
                        for vi in range(4):
                            var corner: Vector3 = FACE_VERTS[fi][vi]
                            var pos := Vector3(
                                (vx + corner.x) * VOXEL_SIZE,
                                (vy + corner.y) * VOXEL_SIZE,
                                (vz + corner.z) * VOXEL_SIZE
                            )
                            st.add_vertex(pos)
                            vertex_count += 1
                        st.add_index(base_idx + 0)
                        st.add_index(base_idx + 1)
                        st.add_index(base_idx + 2)
                        st.add_index(base_idx + 0)
                        st.add_index(base_idx + 2)
                        st.add_index(base_idx + 3)
    var arr_mesh := st.commit()
    mesh_instance.mesh = arr_mesh
    if arr_mesh.get_surface_count() > 0:
        var arrays := arr_mesh.surface_get_arrays(0)
        _update_collision(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX])
    print("GDScript mesh: %d surfaces, %d verts" % [arr_mesh.get_surface_count(), arr_mesh.surface_get_array_len(0) if arr_mesh.get_surface_count() > 0 else 0])
    if asteroid_material == null:
        asteroid_material = ShaderMaterial.new()
        asteroid_material.shader = load("res://game/world/asteroid.gdshader")
    mesh_instance.material_override = asteroid_material

func drill_sphere(world_pos: Vector3, radius_m: float) -> int:
    var r_vox := int(ceil(radius_m / VOXEL_SIZE))
    var cx := int(floor(world_pos.x / VOXEL_SIZE))
    var cy := int(floor(world_pos.y / VOXEL_SIZE))
    var cz := int(floor(world_pos.z / VOXEL_SIZE))
    var removed := 0
    last_removed_materials.clear()
    var r2 := radius_m * radius_m
    for vx in range(cx - r_vox, cx + r_vox + 1):
        for vy in range(cy - r_vox, cy + r_vox + 1):
            for vz in range(cz - r_vox, cz + r_vox + 1):
                var wx := (vx - cx) * VOXEL_SIZE
                var wy := (vy - cy) * VOXEL_SIZE
                var wz := (vz - cz) * VOXEL_SIZE
                if wx*wx + wy*wy + wz*wz > r2:
                    continue
                var m := get_voxel(vx, vy, vz)
                if m != MAT_AIR:
                    last_removed_materials[m] = last_removed_materials.get(m, 0) + 1
                    set_voxel(vx, vy, vz, MAT_AIR)
                    removed += 1
    if removed > 0:
        _recompute_mass()
        _rebuild_mesh()
        print("Drilled %d voxels; mass=%.0f removed=%.1f" % [removed, mass_t, removed_mass_t])
    return removed

# Voxel DDA raycast: returns the first solid voxel and its face normal.
func raycast_voxel(from: Vector3, to: Vector3) -> Dictionary:
    var vf := from / VOXEL_SIZE
    var vt := to / VOXEL_SIZE
    var dir := vt - vf
    if dir.length() < 0.0001:
        return {}
    var v := Vector3i(floor(vf.x), floor(vf.y), floor(vf.z))
    var step := Vector3i(sign(dir.x), sign(dir.y), sign(dir.z))
    var t_delta := Vector3(
        abs(1.0 / dir.x) if abs(dir.x) > 0.0001 else INF,
        abs(1.0 / dir.y) if abs(dir.y) > 0.0001 else INF,
        abs(1.0 / dir.z) if abs(dir.z) > 0.0001 else INF
    )
    var t_max := Vector3(
        ((v.x + (1 if step.x > 0 else 0)) - vf.x) / dir.x if abs(dir.x) > 0.0001 else INF,
        ((v.y + (1 if step.y > 0 else 0)) - vf.y) / dir.y if abs(dir.y) > 0.0001 else INF,
        ((v.z + (1 if step.z > 0 else 0)) - vf.z) / dir.z if abs(dir.z) > 0.0001 else INF
    )
    var last_axis: int = -1
    for i in range(256):
        if get_voxel(v.x, v.y, v.z) != MAT_AIR:
            var n := Vector3i.ZERO
            if last_axis == 0:
                n = Vector3i(-step.x, 0, 0)
            elif last_axis == 1:
                n = Vector3i(0, -step.y, 0)
            elif last_axis == 2:
                n = Vector3i(0, 0, -step.z)
            else:
                n = Vector3i(-signi(int(round(dir.x))), -signi(int(round(dir.y))), -signi(int(round(dir.z))))
            var center := (Vector3(v) + Vector3(0.5, 0.5, 0.5)) * VOXEL_SIZE
            return {"voxel": v, "position": center, "normal": Vector3(n)}
        if t_max.x < t_max.y and t_max.x < t_max.z:
            last_axis = 0
            v.x += step.x
            t_max.x += t_delta.x
        elif t_max.y < t_max.z:
            last_axis = 1
            v.y += step.y
            t_max.y += t_delta.y
        else:
            last_axis = 2
            v.z += step.z
            t_max.z += t_delta.z
    return {}

func get_composition() -> Dictionary:
    var total := 0
    for m in material_counts:
        total += material_counts[m]
    var out := {}
    if total > 0:
        for m in material_counts:
            out[m] = 100.0 * material_counts[m] / total
    return out

func set_scan(strength: float, origin: Vector3, radius: float) -> void:
    if asteroid_material == null:
        return
    asteroid_material.set_shader_parameter("scan_strength", strength)
    asteroid_material.set_shader_parameter("scan_origin", origin)
    asteroid_material.set_shader_parameter("scan_radius", radius)

func hardness_of(mat: int) -> float:
    match mat:
        2: return 1.6  # iron ore
        3: return 0.9  # ice
        1: return 1.0  # basalt
        4: return 0.6  # regolith
        _: return 1.0

func is_area_clear(center: Vector3, half_extents: Vector3) -> bool:
    var min_v := Vector3i(
        int(floor((center.x - half_extents.x) / VOXEL_SIZE)),
        int(floor((center.y - half_extents.y) / VOXEL_SIZE)),
        int(floor((center.z - half_extents.z) / VOXEL_SIZE))
    )
    var max_v := Vector3i(
        int(floor((center.x + half_extents.x) / VOXEL_SIZE)),
        int(floor((center.y + half_extents.y) / VOXEL_SIZE)),
        int(floor((center.z + half_extents.z) / VOXEL_SIZE))
    )
    for vx in range(min_v.x, max_v.x + 1):
        for vy in range(min_v.y, max_v.y + 1):
            for vz in range(min_v.z, max_v.z + 1):
                if get_voxel(vx, vy, vz) != MAT_AIR:
                    return false
    return true

func raycast_hit(from: Vector3, to: Vector3) -> Dictionary:
    var space := get_world_3d().direct_space_state
    if space == null:
        return {}
    var q := PhysicsRayQueryParameters3D.create(from, to)
    return space.intersect_ray(q)

func get_mass_t() -> float:
    return mass_t

func get_spin_rpm() -> float:
    return spin_rpm

func get_removed_mass_t() -> float:
    return removed_mass_t