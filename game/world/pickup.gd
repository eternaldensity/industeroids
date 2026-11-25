extends Node3D

# Dropped ore chunk. Floats, spins, magnets toward the player, and is only
# collected if there is cargo space. If cargo is full it stays on the ground.

var material_id: int = 1
var units: int = 1
var player: Node = null
var mesh_instance: MeshInstance3D
var age: float = 0.0
var collect_requested: bool = false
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
    var col := _material_color(material_id)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = col
    mat.emission_enabled = true
    mat.emission = col
    mat.emission_energy_multiplier = 0.6
    mat.roughness = 0.4
    mesh_instance.material_override = mat
    add_child(mesh_instance)

func _material_color(m: int) -> Color:
    match m:
        2: return Color(0.85, 0.35, 0.18)  # iron
        3: return Color(0.55, 0.8, 0.95)   # ice
        1: return Color(0.45, 0.38, 0.32)  # basalt
        4: return Color(0.55, 0.5, 0.45)   # regolith
        11: return Color(0.22, 0.70, 0.48)  # copper ore
        12: return Color(0.82, 0.82, 0.56)  # silicon ore
        _: return Color(0.6, 0.6, 0.6)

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
        if _net != null and _net.is_online():
            var net_id := int(get_meta("net_id", 0))
            if _net.is_host():
                if net_id > 0:
                    if _net.collect_pickup_host(self, player):
                        return
                elif player.try_collect(material_id, units):
                    queue_free()
                    return
            elif _net.is_client() and net_id > 0:
                if not collect_requested and player.cargo_units + units <= player.CARGO_CAP:
                    collect_requested = true
                    _net.request_pickup_collect(net_id)
                    if mesh_instance != null:
                        mesh_instance.visible = false
                return
        if player.try_collect(material_id, units):
            queue_free()
            return
    if age > LIFETIME:
        queue_free()