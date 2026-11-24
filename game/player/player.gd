extends CharacterBody3D

# Vertical-slice player controller. Walk + sprint + jetpack in microgravity.
# Mag-boots stick to ferrous asteroid surfaces; jetpack for gaps.

const WALK_SPEED: float = 3.2
const SPRINT_SPEED: float = 5.5
const JETPACK_THRUST: float = 6.0
const GRAVITY: float = -0.05  # microgravity baseline

var cargo_mass_kg: float = 0.0
var cargo_capacity_kg: float = 5000.0  # 100 u
var suit_oxygen_s: float = 1200.0
var suit_power_s: float = 1800.0
var jetpack_fuel: float = 100.0

@onready var camera: Camera3D = $Camera3D

func _physics_process(delta: float) -> void:
    _update_suit(delta)
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := camera.global_transform.basis
    var wish := (basis.z * input_dir.y + basis.x * input_dir.x).normalized()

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

    # mag-boots: snap to surface when close and not jetpacking
    if not Input.is_action_pressed("jetpack"):
        var hit := _raycast_down()
        if hit and hit.position.distance_to(global_position) < 1.2:
            global_position.y = hit.position.y + 1.8

    move_and_slide()

func _update_suit(delta: float) -> void:
    suit_oxygen_s = maxf(0.0, suit_oxygen_s - delta)
    suit_power_s = maxf(0.0, suit_power_s - delta * 0.5)
    if suit_oxygen_s <= 0.0:
        # damage tick would go here
        pass

func _raycast_down() -> Dictionary:
    var space := get_world_3d().direct_space_state
    if space == null:
        return {}
    var from := global_position
    var to := from + Vector3(0, -2.0, 0)
    var q := PhysicsRayQueryParameters3D.create(from, to)
    return space.intersect_ray(q)
