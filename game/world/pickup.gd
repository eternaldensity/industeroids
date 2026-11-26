extends Node3D

const Materials = preload("res://game/factory/materials.gd")

# Dropped ore chunk. Floats, spins, magnets toward the player, and is only
# collected if there is cargo space. If cargo is full it stays on the ground.

var material_id: int = 1
var units: int = 1
var player: Node = null
var mesh_instance: MeshInstance3D
var age: float = 0.0
var collect_timer: float = 0.0
var _net: Node = null

const MAGNET_RANGE: float = 4.5
const COLLECT_RANGE: float = 1.4
const MAGNET_SPEED: float = 9.0
const LIFETIME: float = 120.0

func setup(mat: int, u: int) -> void:
    material_id = mat
    units = u

func _ready() -> void:
    add_to_group("pickup")
    player = get_tree().get_first_node_in_group("player")
    _net = get_node_or_null("/root/NetworkManager")
    mesh_instance = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.35, 0.35, 0.35)
    mesh_instance.mesh = box
    var col := Materials.color_of(material_id)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = col
    mat.emission_enabled = true
    mat.emission = col
    mat.emission_energy_multiplier = 0.6
    mat.roughness = 0.4
    mesh_instance.material_override = mat
    add_child(mesh_instance)

func _process(delta: float) -> void:
    age += delta
    rotation.y += delta * 1.5
    if player == null:
        return
    var to_player: Vector3 = player.global_position - global_position
    var dist := to_player.length()
    if dist < MAGNET_RANGE:
        global_position += to_player.normalized() * MAGNET_SPEED * delta
    if dist < COLLECT_RANGE and player.has_method("try_collect"):
        collect_timer -= delta
        if collect_timer > 0.0:
            return
        collect_timer = 0.5
        if _net != null and is_instance_valid(_net) and _net.is_online():
            var net_id := int(get_meta("net_id", 0))
            if _net.is_host() and net_id > 0:
                if _net.collect_pickup_host(self, player):
                    return
            elif _net.is_client() and net_id > 0:
                if player.cargo_units + units <= player.cargo_cap():
                    _net.request_pickup_collect(net_id, player.cargo.duplicate(), player.cargo_units)
                return
        if player.try_collect(material_id, units):
            queue_free()
            return
    var online_client: bool = _net != null and is_instance_valid(_net) and _net.is_client()
    if age > LIFETIME and not online_client:
        queue_free()

func _exit_tree() -> void:
    if _net != null and is_instance_valid(_net):
        _net.release_pickup(int(get_meta("net_id", 0)))