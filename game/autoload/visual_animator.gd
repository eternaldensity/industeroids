extends Node

# Client-side machine animation. Co-op clients freeze authoritative simulation
# but still animate rotors, secondary rotors, reciprocators, oscillators,
# status lights, glow, and drills from the host-synced processing state.

const MachineKit = preload("res://game/factory/machine_kit.gd")

var _time: float = 0.0

func _process(delta: float) -> void:
    var net := get_node_or_null("/root/NetworkManager")
    if net == null or not net.is_client():
        return
    _time += delta
    for m in get_tree().get_nodes_in_group("machine"):
        if not is_instance_valid(m):
            continue
        MachineKit.animate_machine(m as Node3D, delta, _time)
