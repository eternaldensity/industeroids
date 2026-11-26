extends RefCounted
class_name ModelLoader

# Runtime GLB loader with in-memory prototype caching.
# Uses GLTFDocument so Blender-generated .glb files in res://game/models/ load
# reliably in both editor and headless test runs without requiring .import files.

static var _cache: Dictionary = {}

static func instantiate(res_path: String) -> Node3D:
    if not _cache.has(res_path):
        var proto := _load_prototype(res_path)
        if proto == null:
            return null
        _cache[res_path] = proto
    var cached: Node3D = _cache[res_path]
    if cached == null or not is_instance_valid(cached):
        _cache.erase(res_path)
        return null
    return cached.duplicate() as Node3D

static func _load_prototype(res_path: String) -> Node3D:
    if not FileAccess.file_exists(res_path):
        return null
    var doc := GLTFDocument.new()
    var state := GLTFState.new()
    var global_path := ProjectSettings.globalize_path(res_path)
    var err := doc.append_from_file(global_path, state)
    if err != OK:
        var bytes := FileAccess.get_file_as_bytes(res_path)
        if bytes.is_empty():
            return null
        state = GLTFState.new()
        err = doc.append_from_buffer(bytes, "", state)
        if err != OK:
            return null
    var scene := doc.generate_scene(state)
    if scene is Node3D:
        return scene as Node3D
    return null

static func find_part(root: Node, part_name: String) -> Node3D:
    if root == null:
        return null
    if root.name == part_name and root is Node3D:
        return root as Node3D
    var found := root.find_child(part_name, true, false)
    if found is Node3D:
        return found as Node3D
    return null

static func tint_meshes(root: Node, color: Color, blend: float = 0.35) -> void:
    if root == null:
        return
    if root is MeshInstance3D:
        var mi := root as MeshInstance3D
        if mi.mesh != null and mi.mesh.get_surface_count() > 0:
            var base_mat := mi.get_active_material(0)
            if base_mat is BaseMaterial3D:
                var copy := (base_mat as BaseMaterial3D).duplicate() as BaseMaterial3D
                copy.albedo_color = copy.albedo_color.lerp(color, blend)
                mi.material_override = copy
    for c in root.get_children():
        tint_meshes(c, color, blend)
