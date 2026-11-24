extends CharacterBody3D

# Vertical-slice player controller. Walk + sprint + jetpack in microgravity.
# LMB drills the asteroid; HUD shows mass/spin.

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

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    asteroid = get_tree().get_first_node_in_group("asteroid")
    mass_label = $HUD/MassLabel
    _update_hud()

func _physics_process(delta: float) -> void:
    _update_suit(delta)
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
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _drill()

func _drill() -> void:
    if asteroid == null:
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 20.0
    var space := get_world_3d().direct_space_state
    if space == null:
        return
    var q := PhysicsRayQueryParameters3D.create(from, to)
    var hit := space.intersect_ray(q)
    if hit.is_empty():
        return
    var removed: int = asteroid.drill_sphere(hit.position, 1.0)
    if removed > 0:
        _update_hud()

func _update_suit(delta: float) -> void:
    suit_oxygen_s = maxf(0.0, suit_oxygen_s - delta)
    suit_power_s = maxf(0.0, suit_power_s - delta * 0.5)
    if suit_oxygen_s <= 0.0:
        pass

func _raycast_down() -> Dictionary:
    var space := get_world_3d().direct_space_state
    if space == null:
        return {}
    var from := global_position
    var to := from + Vector3(0, -2.0, 0)
    var q := PhysicsRayQueryParameters3D.create(from, to)
    return space.intersect_ray(q)

func _update_hud() -> void:
    if mass_label == null or asteroid == null:
        return
    mass_label.text = "Mass: %.0f t   Spin: %.3f rpm   Removed: %.1f t" % [
        asteroid.get_mass_t(), asteroid.get_spin_rpm(), asteroid.get_removed_mass_t()
    ]