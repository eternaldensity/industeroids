extends CharacterBody3D

# Vertical-slice player controller.
# LMB: 1 m drill.  RMB: 5 m shaped charge (mass-change test).
# HUD shows mass/spin/removed with a flash on significant change.

const WALK_SPEED: float = 3.2
const SPRINT_SPEED: float = 5.5
const JETPACK_THRUST: float = 6.0
const GRAVITY: float = -0.05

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

var initial_mass: float = 0.0
var flash_timer: float = 0.0
var last_removed: float = 0.0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    asteroid = get_tree().get_first_node_in_group("asteroid")
    mass_label = $HUD/MassLabel
    mass_bar = $HUD/MassBar
    spin_label = $HUD/SpinLabel
    removed_label = $HUD/RemovedLabel
    mass_flash = $HUD/MassFlash
    if asteroid != null:
        initial_mass = asteroid.get_mass_t()
        mass_bar.max_value = initial_mass
    _update_hud()

func _physics_process(delta: float) -> void:
    _update_suit(delta)
    _update_flash(delta)
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := camera.global_transform.basis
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

    if Input.is_action_pressed("jetpack") and jetpack_fuel > 0.0:
        velocity.y += JETPACK_THRUST * delta
        jetpack_fuel -= 10.0 * delta
    else:
        velocity.y += GRAVITY * delta

    if not Input.is_action_pressed("jetpack"):
        var hit := _raycast_down()
        if not hit.is_empty() and hit.position.distance_to(global_position) < 1.5:
            global_position.y = hit.position.y + 1.8

    move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_LEFT:
            _drill(1.0)
        elif event.button_index == MOUSE_BUTTON_RIGHT:
            _drill(5.0)

func _drill(radius: float) -> void:
    if asteroid == null:
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var space := get_world_3d().direct_space_state
    if space == null:
        return
    var q := PhysicsRayQueryParameters3D.create(from, to)
    var hit := space.intersect_ray(q)
    if hit.is_empty():
        print("no hit")
        return
    var t0 := Time.get_ticks_msec()
    var removed: int = asteroid.drill_sphere(hit.position, radius)
    var dt := Time.get_ticks_msec() - t0
    if removed > 0:
        _update_hud()
        _flash_mass(removed, dt)
        print("drilled %d voxels in %d ms; mass=%.0f removed=%.1f spin=%.4f" % [removed, dt, asteroid.get_mass_t(), asteroid.get_removed_mass_t(), asteroid.get_spin_rpm()])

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
    var removed_t: float = removed_voxels * 0.5 * 2.5  # voxels * 0.125 m3 * 2.5 t/m3
    mass_flash.text = "-%.0f t  (%d ms)" % [removed_t, dt_ms]
    mass_flash.modulate.a = 1.0
    flash_timer = 1.2

func _update_flash(delta: float) -> void:
    if flash_timer <= 0.0:
        mass_flash.modulate.a = 0.0
        return
    flash_timer -= delta
    mass_flash.modulate.a = clampf(flash_timer / 1.2, 0.0, 1.0)
    if flash_timer <= 0.0:
        mass_flash.text = ""
