extends "res://game/factory/logistics_base.gd"

# Filter: routes the selected material to output A and everything else to
# output B. Press F near the machine to cycle the filtered material.

var filter_mat: int = Materials.IRON

func _ready() -> void:
    machine_type = "filter"
    display_name = "Filter"
    accent_color = Color(0.70, 0.85, 0.45)
    port_offsets = [Vector3(-1.35, 0.1, 0.0), Vector3(1.35, 0.1, 0.0)]
    super._ready()

func _route(mat: int) -> int:
    return 0 if mat == filter_mat else 1

func _port_name(i: int) -> String:
    if i == 0:
        return "PASS %s" % Materials.name_of(filter_mat)
    return "REST"

func _update_label() -> void:
    if label == null:
        return
    var lines := PackedStringArray([display_name + "  (F: cycle)"])
    lines.append("keep %s" % Materials.name_of(filter_mat))
    for i in range(queues.size()):
        lines.append("%s: %s" % [_port_name(i), _fmt(queues[i])])
    label.text = "\n".join(lines)

func cycle_filter() -> void:
    # Cycle through materials currently buffered, so the choice is relevant.
    var held := []
    for q in queues:
        for mat in q:
            if q[mat] > 0 and not held.has(int(mat)):
                held.append(int(mat))
    held.sort()
    if held.is_empty():
        return
    var idx := held.find(filter_mat)
    filter_mat = held[(idx + 1) % held.size()]
    _update_label()

func serialize() -> Dictionary:
    var d: Dictionary = super.serialize()
    d["filter_mat"] = filter_mat
    return d

func _on_restore(data: Dictionary) -> void:
    filter_mat = int(data.get("filter_mat", filter_mat))
