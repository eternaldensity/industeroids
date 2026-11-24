extends CharacterBody3D

# Vertical-slice player controller.
# Mouse look, WASD relative to camera, jetpack with brake, mag-boots.
# LMB: drill 1m.  RMB: shaped charge 5m.  MMB: shaped charge 10m.
# B: build mode.  R: rotate hologram.  1: furnace.  F5/F9: save/load.

const WALK_SPEED: float = 3.2
const SPRINT_SPEED: float = 5.5
const JETPACK_THRUST: float = 8.0
const GRAVITY: float = -0.02  # very light microgravity drift
const MOUSE_SENS: float = 0.002

var cargo_mass_kg: float = 0.0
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

var initial_mass: float = 0.0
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

var yaw: float = 0.0
var pitch: float = 0.0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    asteroid = get_tree().get_first_node_in_group("asteroid")
    mass_label = $HUD/MassLabel
    mass_bar = $HUD/MassBar
    spin_label = $HUD/SpinLabel
    removed_label = $HUD/RemovedLabel
    mass_flash = $HUD/MassFlash
    beep_player = $BeepPlayer if has_node("BeepPlayer") else null
    crosshair = $HUD/Crosshair if has_node("HUD/Crosshair") else null
    if asteroid != null:
        initial_mass = asteroid.get_mass_t()
        mass_bar.max_value = initial_mass
        var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
        global_position = Vector3(0, 0, r + 2.0)
        look_at(Vector3.ZERO, Vector3.UP)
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
        yaw -= event.relative.x * MOUSE_SENS
        pitch -= event.relative.y * MOUSE_SENS
        pitch = clampf(pitch, -1.2, 1.2)
        rotation.y = yaw
        camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
    _update_suit(delta)
    _update_flash(delta)
    if build_mode:
        _update_hologram()
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := global_transform.basis
    var wish := (basis.z * input_dir.y + basis.x * input_dir.x)
    if wish.length() > 0.001:
        wish = wish.normalized()

    var speed := WALK_SPEED
    if Input.is_action_pressed("sprint") and cargo_mass_kg < cargo_capacity_kg * 0.8:
        speed = SPRINT_SPEED
    var load_factor := 1.0 - 0.3 * (cargo_mass_kg / cargo_capacity_kg)
    speed *= load_factor

    velocity.x = wish.x * speed
    velocity.z = wish.z * speed

    # jetpack: Space = thrust forward/up, Ctrl = brake/down
    if Input.is_action_pressed("jetpack") and jetpack_fuel > 0.0:
        var thrust_dir := camera.global_transform.basis.z * -1.0  # forward
        if Input.is_action_pressed("sprint"):
            thrust_dir = Vector3.UP
        velocity += thrust_dir * JETPACK_THRUST * delta
        jetpack_fuel -= 5.0 * delta
    else:
        # light drift toward asteroid (microgravity)
        var to_center := (Vector3.ZERO - global_position).normalized()
        velocity += to_center * 0.3 * delta
        jetpack_fuel = minf(100.0, jetpack_fuel + 2.0 * delta)

    # mag-boots: snap to asteroid surface when close
    if asteroid != null and not Input.is_action_pressed("jetpack"):
        var to_center: Vector3 = (asteroid.global_position - global_position).normalized()
        var space := get_world_3d().direct_space_state
        if space != null:
            var from: Vector3 = global_position
            var to_pt: Vector3 = from + to_center * 3.0
            var q := PhysicsRayQueryParameters3D.create(from, to_pt)
            var hit := space.intersect_ray(q)
            if not hit.is_empty() and hit.position.distance_to(global_position) < 2.5:
                global_position = hit.position + hit.normal * 1.8
                velocity = Vector3.ZERO

    move_and_slide()
    _update_crosshair()

func _update_crosshair() -> void:
    if crosshair == null or asteroid == null:
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var space := get_world_3d().direct_space_state
    if space == null:
        return
    var q := PhysicsRayQueryParameters3D.create(from, to)
    var hit := space.intersect_ray(q)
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
                hologram_rotation += 90.0
                hologram.rotation_degrees.y = hologram_rotation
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
            _drill(1.0)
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
                _drill(1.0)
            elif event.button_index == MOUSE_BUTTON_RIGHT:
                _drill(5.0)
            elif event.button_index == MOUSE_BUTTON_MIDDLE:
                _drill(10.0)

func _update_hologram() -> void:
    if asteroid == null:
        asteroid = get_tree().get_first_node_in_group("asteroid")
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var space := get_world_3d().direct_space_state
    if space == null:
        hologram.visible = false
        return
    var q := PhysicsRayQueryParameters3D.create(from, to)
    var hit := space.intersect_ray(q)
    if hit.is_empty():
        hologram.visible = false
        return
    hologram.visible = true
    var pos: Vector3 = hit.position
    pos.x = roundf(pos.x / 0.5) * 0.5
    pos.y = roundf(pos.y / 0.5) * 0.5
    pos.z = roundf(pos.z / 0.5) * 0.5
    hologram.global_position = pos
    var dist: float = pos.distance_to(asteroid.global_position) if asteroid != null else 999.0
    var radius: float = asteroid.radius_m if asteroid != null and "radius_m" in asteroid else 25.0
    hologram_valid = dist > radius - 1.0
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
    machine.global_position = pos
    machine.rotation_degrees.y = hologram_rotation
    placed_machines.append(machine)

func _drill(radius: float) -> void:
    if asteroid == null:
        asteroid = get_tree().get_first_node_in_group("asteroid")
    if asteroid == null:
        print("Drill failed: no asteroid in group")
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var space := get_world_3d().direct_space_state
    if space == null:
        return
    var q := PhysicsRayQueryParameters3D.create(from, to)
    var hit := space.intersect_ray(q)
    if hit.is_empty():
        print("Drill failed: raycast missed (from=%s to=%s)" % [str(from), str(to)])
        return
    var t0 := Time.get_ticks_msec()
    var removed: int = asteroid.drill_sphere(hit.position, radius)
    var dt := Time.get_ticks_msec() - t0
    if removed > 0:
        _update_hud()
        _flash_mass(removed, dt)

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
    spin_label.text = "Spin: %.4f rpm" % spin
    removed_label.text = "Removed: %.1f t (%.2f%%)" % [removed, (removed / initial_mass) * 100.0 if initial_mass > 0 else 0.0]

func _flash_mass(removed_voxels: int, dt_ms: int) -> void:
    if mass_flash == null:
        return
    var removed_t: float = removed_voxels * 0.5 * 2.5
    var pct: float = (removed_t / initial_mass) * 100.0 if initial_mass > 0 else 0.0
    mass_flash.text = "-%.0f t  (%.2f%%)  %d ms" % [removed_t, pct, dt_ms]
    mass_flash.modulate.a = 1.0
    flash_timer = 1.5
    var bp = get_node_or_null("BeepPlayer")
    if bp != null:
        bp.play()

func _update_flash(delta: float) -> void:
    if flash_timer <= 0.0:
        mass_flash.modulate.a = 0.0
        return
    flash_timer -= delta
    mass_flash.modulate.a = clampf(flash_timer / 1.5, 0.0, 1.0)
    if flash_timer <= 0.0:
        mass_flash.text = ""