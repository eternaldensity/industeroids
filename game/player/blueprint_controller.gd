extends RefCounted
class_name BlueprintController

const MachineRegistry = preload("res://game/factory/machine_registry.gd")

var player: Node
var capture_mode: bool = false
var placement_mode: bool = false
var stamp_mode: bool = false
var stamp_start: Vector3 = Vector3.ZERO
var stamp_end: Vector3 = Vector3.ZERO
var stamp_has_start: bool = false
var stamp_ghosts: Array[Node3D] = []
var placing_blueprint_id: String = ""
var selection_radius: float = 6.0
var selection_origin: Vector3 = Vector3.ZERO
var selected_machines: Array[Node] = []
var deselected: Dictionary = {}
var paint_mode: bool = false
var selection_volume: MeshInstance3D = null
var ghost_nodes: Array[Node3D] = []
var capture_hud: Label = null
var _time: float = 0.0

func _init(p: Node) -> void:
    player = p

func setup() -> void:
    _create_selection_volume()
    _create_capture_hud()

func _create_selection_volume() -> void:
    selection_volume = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = selection_radius
    sphere.height = selection_radius * 2.0
    selection_volume.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color = Color(0.2, 0.9, 0.4, 0.12)
    mat.emission_enabled = true
    mat.emission = Color(0.2, 0.9, 0.4)
    mat.emission_energy_multiplier = 0.3
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.no_depth_test = true
    selection_volume.material_override = mat
    selection_volume.visible = false
    player.add_child(selection_volume)

func _create_capture_hud() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 14
    player.add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)
    capture_hud = Label.new()
    capture_hud.position = Vector2(20, 600)
    capture_hud.size = Vector2(400, 120)
    capture_hud.add_theme_font_size_override("font_size", 13)
    capture_hud.add_theme_color_override("font_color", Color(0.6, 0.95, 0.7))
    capture_hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    capture_hud.visible = false
    root.add_child(capture_hud)

func enter_capture_mode() -> void:
    capture_mode = true
    selected_machines.clear()
    deselected.clear()
    selection_volume.visible = true
    capture_hud.visible = true
    _update_selection_volume()
    player._flash("Blueprint capture mode — LMB toggle, Shift paint, Enter confirm, Esc cancel")

func exit_capture_mode() -> void:
    capture_mode = false
    selection_volume.visible = false
    capture_hud.visible = false
    _clear_highlights()
    selected_machines.clear()
    deselected.clear()
    stamp_mode = false
    stamp_has_start = false
    _clear_stamp_ghosts()

func _clear_highlights() -> void:
    for m in player.get_tree().get_nodes_in_group("machine"):
        if m.has_method("set_highlight"):
            m.set_highlight(false)

func _highlight(m: Node, on: bool) -> void:
    if m.has_method("set_highlight"):
        m.set_highlight(on)

func _update_selection_volume() -> void:
    if selection_volume == null:
        return
    var sphere: SphereMesh = selection_volume.mesh as SphereMesh
    if sphere != null:
        sphere.radius = selection_radius
        sphere.height = selection_radius * 2.0
    selection_volume.scale = Vector3.ONE

func is_in_volume(m: Node) -> bool:
    if selection_origin == Vector3.ZERO:
        return false
    return m.global_position.distance_to(selection_origin) <= selection_radius

func toggle_machine(m: Node) -> void:
    if selected_machines.has(m):
        selected_machines.erase(m)
        deselected[m] = true
        _highlight(m, false)
    else:
        selected_machines.append(m)
        deselected.erase(m)
        _highlight(m, true)

func _update_capture(delta: float) -> void:
    if not capture_mode:
        return
    _time += delta
    # Update selection origin from aim point
    var from: Vector3 = player.camera.global_position
    var to: Vector3 = from + (-player.camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = player.asteroid.raycast_voxel(from, to) if player.asteroid != null else {}
    if not hit.is_empty():
        selection_origin = hit["position"]
    else:
        selection_origin = from + (-player.camera.global_transform.basis.z) * 10.0
    selection_volume.global_position = selection_origin
    # Paint mode: anchor to player
    if paint_mode:
        selection_origin = player.global_position
        selection_volume.global_position = selection_origin
    # Highlight machines
    for m in player.get_tree().get_nodes_in_group("machine"):
        if not is_instance_valid(m):
            continue
        var in_vol := is_in_volume(m)
        var is_sel := selected_machines.has(m)
        var is_desel := deselected.has(m)
        if is_sel:
            _highlight(m, true)
        elif in_vol and not is_desel:
            _highlight(m, false)  # dimmed but not selected
        else:
            _highlight(m, false)
    # Auto-add in paint mode
    if paint_mode:
        for m in player.get_tree().get_nodes_in_group("machine"):
            if not is_instance_valid(m):
                continue
            if is_in_volume(m) and not selected_machines.has(m) and not deselected.has(m):
                selected_machines.append(m)
                _highlight(m, true)
    _update_capture_hud()

func _update_capture_hud() -> void:
    if capture_hud == null:
        return
    var types := {}
    var total_cost := 0
    for m in selected_machines:
        if not is_instance_valid(m):
            continue
        var t := str(m.get("machine_type")) if m.get("machine_type") != null else "machine"
        types[t] = int(types.get(t, 0)) + 1
        total_cost += int(MachineRegistry.COSTS.get(t, 0))
    var breakdown := PackedStringArray()
    for t in types:
        breakdown.append("%d× %s" % [types[t], t.capitalize()])
    var text := "BLUEPRINT CAPTURE  ·  radius %.0f m\n" % selection_radius
    text += "Selected: %d machines  ·  %d cr\n" % [selected_machines.size(), total_cost]
    if breakdown.size() > 0:
        text += ", ".join(breakdown) + "\n"
    text += "LMB toggle  ·  Scroll radius  ·  Shift paint  ·  C clear  ·  I invert  ·  Enter confirm  ·  Esc cancel"
    capture_hud.text = text

func confirm_capture(name: String = "") -> Dictionary:
    if selected_machines.is_empty():
        player._flash("Nothing selected")
        return {}
    if name.is_empty():
        name = "Blueprint %d" % (player.get_node_or_null("/root/BlueprintManager").get_all().size() + 1)
    # Build entries
    var origin := _compute_origin()
    var entries := []
    for m in selected_machines:
        if not is_instance_valid(m):
            continue
        var t := str(m.get("machine_type")) if m.get("machine_type") != null else "machine"
        var rot: float = m.global_transform.basis.get_euler().y
        entries.append({
            "type": t,
            "offset": m.global_position - origin,
            "rotation": rad_to_deg(rot),
        })
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").capture(name, entries)
    exit_capture_mode()
    player._flash("Captured blueprint '%s' (%d machines)" % [bp.get("name", name), entries.size()])
    return bp

func _compute_origin() -> Vector3:
    if selected_machines.is_empty():
        return Vector3.ZERO
    var sum := Vector3.ZERO
    for m in selected_machines:
        if is_instance_valid(m):
            sum += m.global_position
    return sum / float(selected_machines.size())

func enter_placement_mode(bp_id: String) -> void:
    placement_mode = true
    placing_blueprint_id = bp_id
    _create_ghosts()
    player._flash("Blueprint placement — LMB place, R rotate, Esc cancel")

func exit_placement_mode() -> void:
    placement_mode = false
    placing_blueprint_id = ""
    stamp_mode = false
    stamp_has_start = false
    _clear_stamp_ghosts()
    _clear_ghosts()

func _create_ghosts() -> void:
    _clear_ghosts()
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").get_blueprint(placing_blueprint_id)
    if bp.is_empty():
        return
    for m in bp.get("versions", [{}])[0].get("machines", []):
        var mtype := str(m.get("type", ""))
        var path := str(MachineRegistry.SCENES.get(mtype, ""))
        if path.is_empty():
            continue
        var Script = load(path)
        if Script == null:
            continue
        var ghost: Node3D = Script.new()
        if ghost == null:
            continue
        ghost.set_process(false)
        _ghostify(ghost)
        player.add_child(ghost)
        ghost_nodes.append(ghost)

func _ghostify(node: Node) -> void:
    if node is MeshInstance3D:
        var mi := node as MeshInstance3D
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.2, 0.9, 0.4, 0.35)
        mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        mi.material_override = mat
    for c in node.get_children():
        _ghostify(c)

func _update_placement() -> void:
    if not placement_mode:
        return
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").get_blueprint(placing_blueprint_id)
    if bp.is_empty():
        exit_placement_mode()
        return
    var origin := _placement_origin()
    var rot: float = _placement_rotation()
    var machines: Array = bp.get("versions", [{}])[0].get("machines", [])
    for i in range(ghost_nodes.size()):
        if i >= machines.size():
            break
        var m: Dictionary = machines[i]
        var offset: Vector3 = m.get("offset", Vector3.ZERO)
        var mrot: float = float(m.get("rotation", 0.0)) + rot
        ghost_nodes[i].global_position = origin + offset
        ghost_nodes[i].rotation_degrees.y = mrot

func _placement_origin() -> Vector3:
    var from: Vector3 = player.camera.global_position
    var to: Vector3 = from + (-player.camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = player.asteroid.raycast_voxel(from, to) if player.asteroid != null else {}
    if not hit.is_empty():
        return hit["position"]
    return from + (-player.camera.global_transform.basis.z) * 10.0

func confirm_placement() -> void:
    if not placement_mode:
        return
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").get_blueprint(placing_blueprint_id)
    if bp.is_empty():
        exit_placement_mode()
        return
    var origin := _placement_origin()
    var rot: float = _placement_rotation()
    var net: Node = player._network()
    var v: Dictionary = bp.get("versions", [{}])[0] if bp.get("versions", []).size() > 0 else {}
    var cost := int(v.get("cost", 0))
    if net == null or not net.is_client():
        if player.credits < cost:
            player._flash("Need %d cr" % cost)
            return
        player.credits -= cost
        player._update_progression_hud()
    player.get_node_or_null("/root/BlueprintManager").place_blueprint(bp, origin, rot, net == null or not net.is_online() or net.is_host())
    exit_placement_mode()
    player._flash("Placed blueprint '%s'" % bp.get("name", ""))

func _stamp_grid_positions() -> Array:
    var positions := []
    if not stamp_has_start:
        return positions
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").get_blueprint(placing_blueprint_id)
    if bp.is_empty():
        return positions
    var machines: Array = bp.get("versions", [{}])[0].get("machines", [])
    if machines.is_empty():
        return positions
    # Compute blueprint bounding box
    var min_off := Vector3(INF, 0, INF)
    var max_off := Vector3(-INF, 0, -INF)
    for m in machines:
        var off: Vector3 = m.get("offset", Vector3.ZERO)
        min_off.x = minf(min_off.x, off.x)
        min_off.z = minf(min_off.z, off.z)
        max_off.x = maxf(max_off.x, off.x)
        max_off.z = maxf(max_off.z, off.z)
    var span_x := maxf(max_off.x - min_off.x + 2.0, 2.0)
    var span_z := maxf(max_off.z - min_off.z + 2.0, 2.0)
    # Direction from start to end
    var dir := stamp_end - stamp_start
    var dist := dir.length()
    if dist < 0.5:
        positions.append(stamp_start)
        return positions
    var steps_x := maxi(1, int(floor(dist / span_x)) + 1)
    var steps_z := 1
    # Simple 1D stamp along the direction for now
    var norm := dir.normalized()
    var perp := Vector3(-norm.z, 0, norm.x)
    for xi in range(steps_x):
        for zi in range(steps_z):
            var pos := stamp_start + norm * (xi * span_x) + perp * (zi * span_z)
            # Check terrain validity
            if _is_valid_stamp_pos(pos):
                positions.append(pos)
    return positions

func _is_valid_stamp_pos(pos: Vector3) -> bool:
    if player.asteroid == null:
        return true
    var ast: Node = player.asteroid
    # Check if position is on surface (not inside solid)
    var vx := int(floor(pos.x))
    var vy := int(floor(pos.y))
    var vz := int(floor(pos.z))
    if ast.get_voxel(vx, vy, vz) != 0:
        return false
    # Check slope (normal should be roughly up)
    var hit: Dictionary = ast.raycast_voxel(pos, pos + Vector3(0, -5, 0))
    if hit.is_empty():
        return false
    return true

func _update_stamp_ghosts() -> void:
    _clear_stamp_ghosts()
    var positions := _stamp_grid_positions()
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").get_blueprint(placing_blueprint_id)
    if bp.is_empty():
        return
    var machines: Array = bp.get("versions", [{}])[0].get("machines", [])
    for pos in positions:
        for m in machines:
            var mtype := str(m.get("type", ""))
            var path := str(MachineRegistry.SCENES.get(mtype, ""))
            if path.is_empty():
                continue
            var Script = load(path)
            if Script == null:
                continue
            var ghost: Node3D = Script.new()
            if ghost == null:
                continue
            ghost.set_process(false)
            _ghostify(ghost)
            player.add_child(ghost)
            var offset: Vector3 = m.get("offset", Vector3.ZERO)
            var mrot: float = float(m.get("rotation", 0.0)) + _placement_rotation_deg
            ghost.global_position = pos + offset
            ghost.rotation_degrees.y = mrot
            stamp_ghosts.append(ghost)

func _clear_stamp_ghosts() -> void:
    for g in stamp_ghosts:
        if is_instance_valid(g):
            g.queue_free()
    stamp_ghosts.clear()

func _confirm_stamp() -> void:
    if not stamp_mode or not stamp_has_start:
        return
    var positions := _stamp_grid_positions()
    if positions.is_empty():
        player._flash("No valid stamp positions")
        return
    var bp: Dictionary = player.get_node_or_null("/root/BlueprintManager").get_blueprint(placing_blueprint_id)
    if bp.is_empty():
        return
    var v: Dictionary = bp.get("versions", [{}])[0] if bp.get("versions", []).size() > 0 else {}
    var cost := int(v.get("cost", 0)) * positions.size()
    var net: Node = player._network()
    if net == null or not net.is_client():
        if player.credits < cost:
            player._flash("Need %d cr for %d stamps" % [cost, positions.size()])
            return
        player.credits -= cost
        player._update_progression_hud()
    for pos in positions:
        player.get_node_or_null("/root/BlueprintManager").place_blueprint(bp, pos, _placement_rotation_deg, net == null or not net.is_online() or net.is_host())
    _clear_stamp_ghosts()
    stamp_has_start = false
    exit_placement_mode()
    player._flash("Stamped %d blueprints" % positions.size())

func _clear_ghosts() -> void:
    for g in ghost_nodes:
        if is_instance_valid(g):
            g.queue_free()
    ghost_nodes.clear()

func is_active() -> bool:
    return capture_mode or placement_mode

func handle_input(event: InputEvent) -> bool:
    if capture_mode:
        if event is InputEventMouseButton and event.pressed:
            if event.button_index == MOUSE_BUTTON_LEFT:
                var from: Vector3 = player.camera.global_position
                var to: Vector3 = from + (-player.camera.global_transform.basis.z) * 30.0
                var hit: Dictionary = player.asteroid.raycast_voxel(from, to) if player.asteroid != null else {}
                if not hit.is_empty():
                    var aim_pos: Vector3 = hit["position"]
                    # Find nearest machine to aim point
                    var nearest: Node = null
                    var best_d := 5.0
                    for m in player.get_tree().get_nodes_in_group("machine"):
                        if not is_instance_valid(m):
                            continue
                        var d: float = m.global_position.distance_to(aim_pos)
                        if d < best_d:
                            best_d = d
                            nearest = m
                    if nearest != null:
                        toggle_machine(nearest)
                return true
            return false
        if event is InputEventKey and event.pressed:
            if event.keycode == KEY_ESCAPE:
                exit_capture_mode()
                return true
            if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
                confirm_capture()
                return true
            if event.keycode == KEY_C:
                selected_machines.clear()
                deselected.clear()
                _clear_highlights()
                return true
            if event.keycode == KEY_I:
                # Invert
                var in_vol := []
                for m in player.get_tree().get_nodes_in_group("machine"):
                    if is_instance_valid(m) and is_in_volume(m):
                        in_vol.append(m)
                for m in in_vol:
                    if selected_machines.has(m):
                        selected_machines.erase(m)
                        _highlight(m, false)
                    else:
                        selected_machines.append(m)
                        _highlight(m, true)
                return true
            if event.keycode == KEY_SHIFT:
                paint_mode = true
                return true
        if event is InputEventKey and not event.pressed:
            if event.keycode == KEY_SHIFT:
                paint_mode = false
                return true
        if event is InputEventMouseButton and event.pressed:
            if event.button_index == MOUSE_BUTTON_WHEEL_UP:
                selection_radius = minf(20.0, selection_radius + 1.0)
                _update_selection_volume()
                return true
            if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
                selection_radius = maxf(2.0, selection_radius - 1.0)
                _update_selection_volume()
                return true
        return false
    if placement_mode:
        if event is InputEventKey and event.pressed:
            if event.keycode == KEY_ESCAPE:
                exit_placement_mode()
                return true
            if event.keycode == KEY_R:
                _placement_rotation_deg = fmod(_placement_rotation_deg + 90.0, 360.0)
                _update_placement()
                return true
            if event.keycode == KEY_SHIFT:
                stamp_mode = not stamp_mode
                stamp_has_start = false
                _clear_stamp_ghosts()
                if stamp_mode:
                    player._flash("Stamp mode: click-drag a rectangle, release to place")
                else:
                    player._flash("Stamp mode off")
                return true
        if event is InputEventMouseButton:
            if event.button_index == MOUSE_BUTTON_LEFT:
                if event.pressed:
                    if stamp_mode:
                        stamp_start = _placement_origin()
                        stamp_has_start = true
                        stamp_end = stamp_start
                        _update_stamp_ghosts()
                    else:
                        confirm_placement()
                else:
                    if stamp_mode and stamp_has_start:
                        _confirm_stamp()
                return true
        if event is InputEventMouseMotion:
            if stamp_mode and stamp_has_start:
                stamp_end = _placement_origin()
                _update_stamp_ghosts()
            elif not stamp_mode:
                _update_placement()
            return true
        return false
    return false

var _placement_rotation_deg: float = 0.0

func _placement_rotation() -> float:
    return _placement_rotation_deg

func _update(delta: float) -> void:
    if capture_mode:
        _update_capture(delta)
    if placement_mode:
        if stamp_mode:
            _update_stamp_ghosts()
        else:
            _update_placement()
    # Update selection volume visibility
    if selection_volume != null:
        selection_volume.visible = capture_mode
