extends Node

# Client-side machine animation. Co-op clients freeze authoritative simulation
# but still animate rotors/glow/drill from the host-synced processing state.

var _time: float = 0.0

func _process(delta: float) -> void:
    var net := get_node_or_null("/root/NetworkManager")
    if net == null or not net.is_client():
        return
    _time += delta
    for m in get_tree().get_nodes_in_group("machine"):
        if not is_instance_valid(m):
            continue
        var processing: bool = bool(m.get("processing")) if "processing" in m else false
        var progress: float = float(m.get("progress")) if "progress" in m else 0.0
        var powered: bool = bool(m.get("powered")) if "powered" in m else true
        if "rotor" in m:
            var rotor = m.get("rotor")
            if rotor is Node3D:
                var speed := 2.4 if processing else 0.2
                rotor.rotate_y(delta * speed)
        if "glow_mesh" in m:
            var glow = m.get("glow_mesh")
            if glow is MeshInstance3D and glow.material_override is StandardMaterial3D:
                var em: StandardMaterial3D = glow.material_override
                var energy := 0.5
                if processing:
                    energy += 1.5 * progress
                em.emission_energy_multiplier = energy
        if "drill_mesh" in m:
            var drill = m.get("drill_mesh")
            if drill is Node3D:
                var base_y := -1.2
                if processing and powered:
                    drill.position.y = base_y + sin(_time * 14.0) * 0.06
                else:
                    drill.position.y = base_y
