extends CharacterBody3D

# Vertical-slice player controller.
# Mouse look, WASD relative to camera, jetpack with brake, mag-boots.
# LMB: drill 1m.  RMB: shaped charge 5m.  MMB: shaped charge 10m.
# B: build mode.  R: rotate hologram.  1: furnace.  F5/F9: save/load.

const WALK_SPEED: float = 3.6
const SPRINT_SPEED: float = 5.5
const JETPACK_THRUST: float = 26.0
const GRAVITY: float = -0.02  # very light microgravity drift
const MOUSE_SENS: float = 0.002
const MAT_AIR: int = 0
const MAT_IRON: int = 2
const MAT_ICE: int = 3
const CARGO_CAP: int = 200
const VOXEL_VOLUME: float = 1.0

var cargo_mass_kg: float = 0.0
var cargo: Dictionary = {}  # material id -> units
var cargo_units: int = 0
var cargo_capacity_kg: float = 5000.0
var suit_oxygen_s: float = 1200.0
var suit_power_s: float = 1800.0
var jetpack_fuel: float = 100.0

var asteroid: Node = null
var mass_label: Label
var mass_bar: ProgressBar
var spin_label: Label
var removed_label: Label
var mass_flash: Label
var beep_player: AudioStreamPlayer
var crosshair: Label
var cargo_label: Label
var interact_panel: PanelContainer
var interact_label: Label

var initial_mass: float = 0.0
var initial_spin: float = 0.5
var flash_timer: float = 0.0

# Build mode
var build_mode: bool = false
var hologram: MeshInstance3D = null
var selected_machine: String = "furnace"
var machine_options: Array[String] = ["furnace"]
var machine_index: int = 0
var hologram_rotation: float = 0.0
var placed_machines: Array[Node3D] = []
var hologram_valid: bool = false
var foundation_depth: float = 0.0
var placement_normal: Vector3 = Vector3.UP

var yaw: float = 0.0
var body_basis: Basis = Basis.IDENTITY
var pitch: float = 0.0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    add_to_group("player")
    asteroid = get_tree().get_first_node_in_group("asteroid")
    mass_label = $HUD/StatsPanel/VBox/MassLabel
    mass_bar = $HUD/StatsPanel/VBox/MassBar
    spin_label = $HUD/StatsPanel/VBox/SpinLabel
    removed_label = $HUD/StatsPanel/VBox/RemovedLabel
    mass_flash = $HUD/MassFlash
    beep_player = $BeepPlayer if has_node("BeepPlayer") else null
    crosshair = $HUD/Crosshair if has_node("HUD/Crosshair") else null
    cargo_label = $HUD/StatsPanel/VBox/CargoLabel if has_node("HUD/StatsPanel/VBox/CargoLabel") else null
    interact_panel = $HUD/InteractPanel if has_node("HUD/InteractPanel") else null
    interact_label = $HUD/InteractPanel/InteractLabel if has_node("HUD/InteractPanel/InteractLabel") else null
    if asteroid != null:
        initial_mass = asteroid.get_mass_t()
        initial_spin = asteroid.get_spin_rpm()
        mass_bar.max_value = initial_mass
        var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
        global_position = Vector3(0, r + 2.0, 0)
        pitch = -0.5  # look down at the surface
        var spawn_up: Vector3 = (global_position - asteroid.global_position).normalized()
        body_basis = _surface_basis(spawn_up, yaw)
        global_transform = Transform3D(body_basis, global_position)
        camera.rotation = Vector3(pitch, 0, 0)
    # make HUD labels ignore mouse so clicks reach _unhandled_input
    for child in $HUD.get_children():
        if child is Control:
            child.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _update_hud()
    _create_hologram()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_hologram() -> void:
    hologram = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(2, 2, 2)
    hologram.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2, 0.9, 0.3, 0.45)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    hologram.material_override = mat
    hologram.visible = false
    add_child(hologram)

func _input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        var up := body_basis.y
        body_basis = body_basis.rotated(up, -event.relative.x * MOUSE_SENS).orthonormalized()
        pitch -= event.relative.y * MOUSE_SENS
        pitch = clampf(pitch, -1.35, 1.35)

# Build a basis whose local Y is the given surface normal, rotated by yaw around it.
func _surface_basis(normal: Vector3, yaw_offset: float = 0.0) -> Basis:
    var up := normal.normalized()
    var ref := Vector3.FORWARD - up * up.dot(Vector3.FORWARD)
    if ref.length() < 0.01:
        ref = Vector3.RIGHT - up * up.dot(Vector3.RIGHT)
    ref = ref.normalized()
    var fwd := ref.rotated(up, yaw_offset)
    var right := fwd.cross(up).normalized()
    return Basis(right, up, -fwd)

func _physics_process(delta: float) -> void:
    _update_suit(delta)
    _update_flash(delta)
    if build_mode:
        _update_hologram()

    # local "up" is away from the asteroid centre; on the underside it points down
    var up := Vector3.UP
    var near_asteroid := false
    if asteroid != null:
        var to_center: Vector3 = asteroid.global_position - global_position
        var dist := to_center.length()
        var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
        up = -to_center.normalized()
        near_asteroid = dist < r + 15.0
    up_direction = up

    # parallel-transport the body basis so its Y follows the local gravity up
    # (incremental rotation avoids the reference-vector singularity at the poles)
    var old_up := body_basis.y
    if old_up.dot(up) < 0.999999:
        var q := Quaternion(old_up, up)
        body_basis = (Basis(q) * body_basis).orthonormalized()
    global_transform = Transform3D(body_basis, global_position)
    camera.position = Vector3(0, 1.6, 0)
    camera.rotation = Vector3(pitch, 0, 0)

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var cam_fwd := -camera.global_transform.basis.z
    var cam_right := camera.global_transform.basis.x
    var wish := cam_fwd * (-input_dir.y) + cam_right * input_dir.x
    wish = wish - up * wish.dot(up)  # project onto the tangent plane
    if wish.length() > 0.001:
        wish = wish.normalized()

    var speed := WALK_SPEED
    if Input.is_action_pressed("sprint") and cargo_mass_kg < cargo_capacity_kg * 0.8:
        speed = SPRINT_SPEED
    var load_factor := 1.0 - 0.3 * (cargo_mass_kg / cargo_capacity_kg)
    speed *= load_factor

    # tangential steering (does not wipe out jetpack/vertical velocity)
    var normal_vel := up * velocity.dot(up)
    var tangent_vel := velocity - normal_vel
    tangent_vel = tangent_vel.move_toward(wish * speed, 30.0 * delta)
    velocity = tangent_vel + normal_vel

    # spherical gravity toward the centre
    if near_asteroid:
        velocity += -up * 9.8 * delta

    # jetpack: Space = away from the local centre of gravity, Ctrl = toward it
    var thrust := 0.0
    if Input.is_action_pressed("jetpack") and jetpack_fuel > 0.0:
        thrust += 1.0
    if Input.is_action_pressed("jetpack_down") and jetpack_fuel > 0.0:
        thrust -= 1.0
    if thrust != 0.0:
        velocity += up * thrust * JETPACK_THRUST * delta
        jetpack_fuel -= 10.0 * delta
    else:
        jetpack_fuel = minf(100.0, jetpack_fuel + 6.0 * delta)

    velocity = velocity.limit_length(20.0)

    # ground contact: cancel motion into the surface
    var space := get_world_3d().direct_space_state
    if space != null:
        var q := PhysicsRayQueryParameters3D.create(global_position - up * 0.45, global_position - up * 0.95)
        var hit := space.intersect_ray(q)
        if not hit.is_empty():
            var vn := velocity.dot(up)
            if vn < 0.0:
                velocity -= up * vn

    move_and_slide()
    _update_crosshair()
    _update_interact_prompt()

func _update_interact_prompt() -> void:
    if interact_panel == null:
        return
    var near: Node = null
    var best := 5.0
    for f in get_tree().get_nodes_in_group("furnace"):
        var d: float = f.global_position.distance_to(global_position)
        if d < best:
            best = d
            near = f
    if near == null:
        interact_panel.visible = false
        return
    var ore: int = cargo.get(MAT_IRON, 0)
    if ore > 0:
        interact_label.text = "[E]  Deposit %d iron ore into furnace" % ore
        interact_label.modulate = Color(0.6, 0.95, 0.7)
    else:
        interact_label.text = "Furnace  ·  mine red iron veins, then press E here"
        interact_label.modulate = Color(0.8, 0.85, 0.9)
    interact_panel.visible = true

func _update_crosshair() -> void:
    if crosshair == null or asteroid == null:
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        crosshair.modulate = Color(1, 1, 1, 0.6)
        crosshair.text = "+"
    else:
        crosshair.modulate = Color(1, 0.3, 0.2, 1.0)
        crosshair.text = "◉"

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_ESCAPE:
            if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            else:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        if event.keycode == KEY_B:
            build_mode = not build_mode
            hologram.visible = build_mode
            return
        if build_mode:
            if event.keycode == KEY_R:
                hologram_rotation = fmod(hologram_rotation + 90.0, 360.0)
                return
            if event.keycode == KEY_1:
                machine_index = 0
                selected_machine = machine_options[0]
                return
        if event.keycode == KEY_F5:
            var sm = get_node_or_null("/root/SaveManager")
            if sm != null:
                sm.save_game(asteroid, self)
            return
        if event.keycode == KEY_F9:
            var sm = get_node_or_null("/root/SaveManager")
            if sm != null:
                sm.load_game(asteroid, self)
            return
        # Keyboard fallback for drilling (if mouse buttons are not reaching the game)
        if event.keycode == KEY_E:
            if not _try_deposit():
                _drill(0.6)
            return
        if event.keycode == KEY_F:
            _drill(5.0)
            return
        if event.keycode == KEY_G:
            _drill(10.0)
            return
    if event is InputEventMouseButton and event.pressed:
        # Always capture mouse on first click
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        if build_mode:
            if event.button_index == MOUSE_BUTTON_LEFT:
                if hologram_valid:
                    _place_machine()
            elif event.button_index == MOUSE_BUTTON_RIGHT:
                build_mode = false
                hologram.visible = false
        else:
            if event.button_index == MOUSE_BUTTON_LEFT:
                _drill(0.6)
            elif event.button_index == MOUSE_BUTTON_RIGHT:
                _drill(5.0)
            elif event.button_index == MOUSE_BUTTON_MIDDLE:
                _drill(10.0)

func _compute_placement(v: Vector3i, n: Vector3) -> Dictionary:
    if asteroid == null:
        return {}
    if n.y > 0.5:
        # 2x2 footprint: scan each column for its local surface height
        var x0: int = v.x
        var z0: int = v.z
        var min_top: int = 9999
        var max_top: int = -9999
        for dx in range(2):
            for dz in range(2):
                for y in range(v.y + 4, v.y - 12, -1):
                    if asteroid.get_voxel(x0 + dx, y, z0 + dz) != MAT_AIR:
                        min_top = mini(min_top, y)
                        max_top = maxi(max_top, y)
                        break
        if max_top == -9999:
            return {}
        var base_y: float = float(max_top + 1)
        var candidate := Vector3(x0 + 1.0, base_y + 1.0, z0 + 1.0)
        var ok: bool = asteroid.is_area_clear(candidate, Vector3(0.9, 0.9, 0.9))
        return {"position": candidate, "valid": ok, "foundation_depth": base_y - float(min_top + 1)}
    else:
        var vc := Vector3(v.x + 0.5, v.y + 0.5, v.z + 0.5)
        var candidate := vc + n * 1.0
        var ok: bool = asteroid.is_area_clear(candidate, Vector3(0.9, 0.9, 0.9))
        return {"position": candidate, "valid": ok, "foundation_depth": 0.0}

func _update_hologram() -> void:
    if asteroid == null:
        asteroid = get_tree().get_first_node_in_group("asteroid")
    if asteroid == null:
        hologram.visible = false
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        hologram.visible = false
        return
    hologram.visible = true
    var placement: Dictionary = _compute_placement(hit["voxel"], hit["normal"])
    if placement.is_empty():
        hologram.visible = false
        return
    placement_normal = hit["normal"]
    var pb := _surface_basis(placement_normal, deg_to_rad(hologram_rotation))
    hologram.global_transform = Transform3D(pb, placement["position"])
    hologram_valid = placement["valid"]
    foundation_depth = placement["foundation_depth"]
    var mat: StandardMaterial3D = hologram.material_override as StandardMaterial3D
    if mat != null:
        if hologram_valid:
            mat.albedo_color = Color(0.2, 0.9, 0.3, 0.45)
        else:
            mat.albedo_color = Color(0.9, 0.2, 0.2, 0.45)

func _place_machine() -> void:
    if hologram == null or not hologram.visible or not hologram_valid:
        return
    var pos: Vector3 = hologram.global_position
    var FurnaceScript = load("res://game/factory/furnace.gd")
    if FurnaceScript == null:
        return
    var machine: Node3D = FurnaceScript.new()
    if machine == null:
        return
    var parent: Node = get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(machine)
    var mb := _surface_basis(placement_normal, deg_to_rad(hologram_rotation))
    machine.global_transform = Transform3D(mb, pos)
    if foundation_depth > 0.05:
        var plate := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(2.0, foundation_depth, 2.0)
        plate.mesh = box
        plate.position = Vector3(0, -1.0 - foundation_depth * 0.5, 0)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.35, 0.33, 0.30)
        mat.roughness = 0.95
        plate.material_override = mat
        machine.add_child(plate)
    placed_machines.append(machine)

func _drill(radius: float) -> void:
    if asteroid == null:
        asteroid = get_tree().get_first_node_in_group("asteroid")
    if asteroid == null:
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        return
    var spin_before: float = asteroid.get_spin_rpm()
    var t0 := Time.get_ticks_msec()
    var removed: int = asteroid.drill_sphere(hit.position, radius)
    var dt := Time.get_ticks_msec() - t0
    if removed > 0:
        _collect_materials(asteroid.last_removed_materials)
        _update_hud()
        _flash_mass(removed, dt, spin_before)

func _collect_materials(materials: Dictionary) -> void:
    for mat in materials:
        if mat == MAT_IRON or mat == MAT_ICE:
            var add: int = materials[mat]
            var space: int = CARGO_CAP - cargo_units
            add = mini(add, space)
            if add > 0:
                cargo[mat] = cargo.get(mat, 0) + add
                cargo_units += add
    _update_cargo_label()

func _try_deposit() -> bool:
    var furnaces = get_tree().get_nodes_in_group("furnace")
    for f in furnaces:
        if f.global_position.distance_to(global_position) < 5.0:
            var ore: int = cargo.get(MAT_IRON, 0)
            if ore > 0 and f.has_method("add_input"):
                f.add_input(ore)
                cargo_units -= ore
                cargo.erase(MAT_IRON)
                _update_cargo_label()
                _flash("%d iron ore -> furnace" % ore)
                return true
            # near furnace but no ore: still consume the E press so we don't drill the furnace
            return true
    return false

func _update_cargo_label() -> void:
    if cargo_label == null:
        return
    var iron: int = cargo.get(MAT_IRON, 0)
    var ice: int = cargo.get(MAT_ICE, 0)
    cargo_label.text = "Cargo: %d iron, %d ice  (%d/%d)" % [iron, ice, cargo_units, CARGO_CAP]

func _flash(text: String) -> void:
    if mass_flash != null:
        mass_flash.text = text
        mass_flash.modulate.a = 1.0
        flash_timer = 1.2

func _update_suit(delta: float) -> void:
    suit_oxygen_s = maxf(0.0, suit_oxygen_s - delta)
    suit_power_s = maxf(0.0, suit_power_s - delta * 0.5)

func _raycast_down() -> Dictionary:
    var space := get_world_3d().direct_space_state
    if space == null:
        return {}
    var from := global_position
    var to := from + Vector3(0, -2.0, 0)
    var q := PhysicsRayQueryParameters3D.create(from, to)
    return space.intersect_ray(q)

func _update_hud() -> void:
    if asteroid == null:
        return
    var mass: float = asteroid.get_mass_t()
    var spin: float = asteroid.get_spin_rpm()
    var removed: float = asteroid.get_removed_mass_t()
    mass_label.text = "Mass: %.0f t" % mass
    mass_bar.value = mass
    var spin_pct: float = ((spin - initial_spin) / initial_spin) * 100.0 if initial_spin > 0 else 0.0
    spin_label.text = "Spin: %.4f rpm  (%+.1f%% vs start)" % [spin, spin_pct]
    removed_label.text = "Removed: %.1f t (%.2f%%)" % [removed, (removed / initial_mass) * 100.0 if initial_mass > 0 else 0.0]
    _update_cargo_label()

func _flash_mass(removed_voxels: int, dt_ms: int, spin_before: float = 0.0) -> void:
    if mass_flash == null:
        return
    var removed_t: float = removed_voxels * VOXEL_VOLUME * 2.5
    var pct: float = (removed_t / initial_mass) * 100.0 if initial_mass > 0 else 0.0
    var spin_after: float = asteroid.get_spin_rpm() if asteroid != null else 0.0
    var spin_pct: float = ((spin_after - spin_before) / spin_before) * 100.0 if spin_before > 0 else 0.0
    mass_flash.text = "-%.0f t  (%.2f%%)  spin %+.2f%%  %d ms" % [removed_t, pct, spin_pct, dt_ms]
    mass_flash.modulate.a = 1.0
    flash_timer = 1.5
    if spin_label != null:
        spin_label.modulate = Color(1.0, 0.85, 0.3)
    if beep_player != null:
        beep_player.play()

func _update_flash(delta: float) -> void:
    if flash_timer <= 0.0:
        mass_flash.modulate.a = 0.0
        return
    flash_timer -= delta
    mass_flash.modulate.a = clampf(flash_timer / 1.5, 0.0, 1.0)
    if flash_timer <= 0.0:
        mass_flash.text = ""
        if spin_label != null:
            spin_label.modulate = Color(1, 1, 1)