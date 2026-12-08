extends Node3D

# In-world look-at machine panel. Shows live state for the machine the player
# is aiming at (no physics colliders needed on machines).

const Materials = preload("res://game/factory/materials.gd")

var target_machine: Node = null
var panel: Label3D = null
var look_range: float = 9.0
var hidden_labels: Array[Node] = []
var _dist_timer: float = 0.0

func _ready() -> void:
    add_to_group("machine_panel")
    panel = Label3D.new()
    panel.text = ""
    panel.font_size = 22
    panel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    panel.fixed_size = true
    panel.pixel_size = 0.0032
    panel.outline_size = 8
    panel.outline_modulate = Color(0.02, 0.03, 0.05)
    panel.visible = false
    panel.no_depth_test = true
    add_child(panel)

func _process(delta: float) -> void:
    _update_target()
    # Label culling/scaling is cosmetic; 10 Hz is plenty and keeps the cost
    # off the per-frame path as machine counts grow.
    _dist_timer += delta
    if _dist_timer >= 0.1:
        _dist_timer = 0.0
        _update_label_distances()

func _update_target() -> void:
    var player = get_tree().get_first_node_in_group("player")
    if player == null:
        _hide_panel()
        return
    var cam = player.get_node_or_null("Camera3D")
    if cam == null:
        _hide_panel()
        return
    var from: Vector3 = cam.global_position
    var fwd: Vector3 = -cam.global_transform.basis.z
    var best: Node = null
    var best_score := 0.0
    for m in get_tree().get_nodes_in_group("machine"):
        var to: Vector3 = m.global_position - from
        var dist := to.length()
        if dist < 1.0 or dist > look_range:
            continue
        var score := fwd.dot(to / dist)
        if score < 0.82:
            continue
        if score > best_score:
            best_score = score
            best = m
    if best == null:
        _hide_panel()
        return
    _show_panel(best)

func _show_panel(machine: Node) -> void:
    if panel == null:
        return
    # Replace the machine's permanent nameplate with the detailed panel while
    # the player is looking at it, so the two labels never overlap.
    if machine != target_machine:
        _restore_labels()
        target_machine = machine
        for child in machine.get_children():
            if child is Label3D:
                child.visible = false
                hidden_labels.append(child)
    panel.visible = true
    var up: Vector3 = Vector3.UP
    var player = get_tree().get_first_node_in_group("player")
    if player != null:
        up = player.global_transform.basis.y
    panel.global_position = machine.global_position + up * 1.6
    var kind := str(machine.get("machine_type")) if machine.get("machine_type") != null else "machine"
    var shown = machine.get("display_name")
    var title := str(shown) if shown != null else kind.capitalize()
    var lines := PackedStringArray([title])
    if machine.has_method("get_input_items"):
        lines.append("In: " + _fmt(machine.get_input_items()))
    if machine.has_method("get_output_items"):
        lines.append("Out: " + _fmt(machine.get_output_items()))
    elif machine.has_method("get_output"):
        lines.append("Stored: %d" % machine.get_output())
    if "powered" in machine:
        lines.append("Power: %s" % ("OK" if machine.powered else "NO POWER"))
    if "power_kw" in machine:
        lines.append("Draw: %.0f kW" % float(machine.power_kw))
    if kind == "generator":
        lines.append("%.0f kW · 16 m radius" % machine.get_power())
    lines.append("Press R: full recipe book")
    panel.text = "\n".join(lines)

func _fmt(inv: Dictionary) -> String:
    if inv.is_empty():
        return "empty"
    var parts := PackedStringArray()
    for mat in inv:
        if inv[mat] > 0:
            parts.append("%d %s" % [inv[mat], Materials.name_of(mat)])
    return ", ".join(parts) if parts.size() > 0 else "empty"

func _restore_labels() -> void:
    for lbl in hidden_labels:
        if is_instance_valid(lbl):
            lbl.visible = true
    hidden_labels.clear()

func get_target_machine_type() -> String:
    if target_machine != null and target_machine.get("machine_type") != null:
        return str(target_machine.get("machine_type"))
    return ""

func _update_label_distances() -> void:
    var player = get_tree().get_first_node_in_group("player")
    if player == null:
        return
    var ppos: Vector3 = player.global_position
    for group in ["machine", "belt", "terminal"]:
        for m in get_tree().get_nodes_in_group(group):
            var m3: Node3D = m as Node3D
            if m3 == null:
                continue
            for child in m3.get_children():
                if not (child is Label3D):
                    continue
                # Don't touch the panel's own look-at label (it's a child of machine_panel).
                var dist := (m3.global_position - ppos).length()
                if hidden_labels.has(child):
                    continue
                if dist > 6.0:
                    child.visible = false
                else:
                    child.visible = true
                    # Fade with distance so labels from neighbouring machines
                    # stop competing with the one you are near.
                    var fade := clampf((6.0 - dist) / 3.0, 0.0, 1.0)
                    child.modulate.a = lerpf(0.15, 1.0, fade)
                    if child.fixed_size:
                        if dist > 2.5:
                            child.pixel_size = 0.0032 * clampf(2.5 / dist, 0.35, 1.0)
                        else:
                            child.pixel_size = 0.0032

func _hide_panel() -> void:
    if panel != null:
        panel.visible = false
    _restore_labels()
    target_machine = null
