extends RefCounted

# Pure interest-management helpers shared by NetworkManager. Kept free of
# transport and session state so they can be unit tested without a peer.

# A zero target means the peer position is not known yet; treat it as
# interested in everything (the old inline behavior).
static func in_range(pos: Vector3, target: Vector3, radius: float) -> bool:
    if target == Vector3.ZERO:
        return true
    return target.distance_to(pos) <= radius

# Builds the per-peer machine state payload: belts send their visible items,
# everything else sends serialized state plus power status.
static func machine_states(machines: Dictionary, target: Vector3, radius: float) -> Array:
    var states := []
    for id in machines:
        var m = machines[id]
        if not is_instance_valid(m):
            continue
        if not in_range(m.global_position, target, radius):
            continue
        if m.has_method("get_sync_items"):
            states.append({"id": id, "belt_items": m.get_sync_items()})
            continue
        if not m.has_method("serialize"):
            continue
        var rec := {"id": id, "state": m.serialize()}
        if "powered" in m:
            rec["powered"] = m.powered
        states.append(rec)
    return states
