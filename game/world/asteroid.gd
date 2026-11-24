extends Node3D

# Vertical-slice placeholder asteroid.
# Phase 1 replaces this with a voxel brick map (0.5 m) + greedy meshing.
# For now it is a solid sphere with a mass/spin model so the player controller,
# suit, and HUD can be tested against a real body.

@export var radius_m: float = 25.0
@export var density_t_per_m3: float = 2.5
@export var seed: int = 12345

var mass_t: float = 0.0
var spin_rpm: float = 0.5
var inertia: float = 0.0
var removed_mass_t: float = 0.0

var mesh: MeshInstance3D
var body: StaticBody3D

func _ready() -> void:
    mesh = MeshInstance3D.new()
    mesh.name = "MeshInstance3D"
    add_child(mesh)
    body = StaticBody3D.new()
    body.name = "StaticBody3D"
    add_child(body)
    _recompute_mass()
    _build_mesh()
    print("Asteroid ready: radius=%f m mass=%.0f t spin=%.2f rpm" % [radius_m, mass_t, spin_rpm])

func _recompute_mass() -> void:
    var volume := 4.0 / 3.0 * PI * pow(radius_m, 3)
    mass_t = volume * density_t_per_m3
    # radius of gyration ~0.6*r for a solid sphere-ish body
    inertia = 0.4 * mass_t * 1000.0 * pow(radius_m * 0.6, 2)

func _build_mesh() -> void:
    if mesh == null:
        return
    var s := SphereMesh.new()
    s.radius = radius_m
    s.height = radius_m * 2.0
    s.radial_segments = 32
    s.rings = 16
    mesh.mesh = s
    # simple material
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.45, 0.38, 0.32)
    mat.roughness = 0.9
    mesh.material_override = mat

# Remove mass from the outer shell and conserve angular momentum.
func remove_mass(amount_t: float) -> void:
    if amount_t <= 0.0:
        return
    var old_i := inertia
    removed_mass_t += amount_t
    mass_t = maxf(1.0, mass_t - amount_t)
    # outer-shell removal reduces inertia ~1.6x mass fraction
    inertia = maxf(1.0, inertia * (1.0 - 1.6 * amount_t / (mass_t + amount_t)))
    var omega_old := spin_rpm * TAU / 60.0
    var omega_new := omega_old * old_i / inertia
    spin_rpm = omega_new * 60.0 / TAU
    print("Removed %.1f t; mass=%.0f t spin=%.3f rpm" % [amount_t, mass_t, spin_rpm])

func get_spin_gravity_g(r: float) -> float:
    var omega := spin_rpm * TAU / 60.0
    return omega * omega * r / 9.81
