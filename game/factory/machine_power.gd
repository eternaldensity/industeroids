extends RefCounted

# Small shared helpers for the factory machines.

static func has_power(node: Node, pos: Vector3, radius: float = 16.0) -> bool:
    var eff_radius := radius
    var tt := node.get_node_or_null("/root/TechTree")
    if tt != null and tt.has_method("get_bonus"):
        eff_radius += float(tt.get_bonus("power_radius"))
    for g in node.get_tree().get_nodes_in_group("generator"):
        if g.global_position.distance_to(pos) <= eff_radius:
            return true
    return false

# Nearest node in a group, optionally filtered by a method/signature.
static func nearest(node: Node, group: String, pos: Vector3, max_dist: float) -> Node:
    var best: Node = null
    var best_d := max_dist
    for n in node.get_tree().get_nodes_in_group(group):
        if n == node:
            continue
        var d: float = n.global_position.distance_to(pos)
        if d < best_d:
            best_d = d
            best = n
    return best
