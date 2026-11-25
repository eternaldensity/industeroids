extends RefCounted

# Small art-pass VFX helpers: blast flash and drill chips.

static func blast(parent: Node, pos: Vector3, radius: float) -> void:
    if parent == null:
        return
    var light := OmniLight3D.new()
    light.light_color = Color(1.0, 0.55, 0.22)
    light.light_energy = 7.0
    light.omni_range = radius * 2.5
    parent.add_child(light)
    light.global_position = pos

    var flash := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = radius * 0.32
    sphere.height = radius * 0.64
    flash.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(1.0, 0.72, 0.35, 0.55)
    mat.emission_enabled = true
    mat.emission = Color(1.0, 0.55, 0.20)
    mat.emission_energy_multiplier = 4.0
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    flash.material_override = mat
    parent.add_child(flash)
    flash.global_position = pos

    var tween := parent.create_tween()
    tween.set_parallel(true)
    tween.tween_property(flash, "scale", Vector3.ONE * 2.8, 0.35)
    tween.tween_property(mat, "albedo_color:a", 0.0, 0.35)
    tween.tween_property(light, "light_energy", 0.0, 0.30)
    tween.chain().tween_callback(flash.queue_free)
    tween.chain().tween_callback(light.queue_free)

static func drill_chips(parent: Node, pos: Vector3, color: Color) -> void:
    if parent == null:
        return
    for i in range(6):
        var chip := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(0.045, 0.045, 0.045)
        chip.mesh = box
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = 1.3
        mat.roughness = 0.4
        chip.material_override = mat
        parent.add_child(chip)
        chip.global_position = pos
        var dir := Vector3(randf_range(-1.0, 1.0), randf_range(0.2, 1.4), randf_range(-1.0, 1.0))
        var target := pos + dir * randf_range(0.45, 1.0)
        var tw := parent.create_tween()
        tw.set_parallel(true)
        tw.tween_property(chip, "global_position", target, 0.26)
        tw.tween_property(chip, "scale", Vector3.ONE * 0.15, 0.26)
        tw.chain().tween_callback(chip.queue_free)

static func scan_pulse(parent: Node, pos: Vector3, color: Color = Color(0.35, 0.85, 1.0)) -> void:
    if parent == null:
        return
    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 0.9
    torus.outer_radius = 1.0
    ring.mesh = torus
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(color.r, color.g, color.b, 0.55)
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 1.4
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    ring.material_override = mat
    parent.add_child(ring)
    ring.global_position = pos
    var tween := parent.create_tween()
    tween.set_parallel(true)
    tween.tween_property(ring, "scale", Vector3.ONE * 18.0, 0.7)
    tween.tween_property(mat, "albedo_color:a", 0.0, 0.7)
    tween.chain().tween_callback(ring.queue_free)
