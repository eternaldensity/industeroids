extends Node

# Alpha Phase 2: persistent multi-claim manager.
# Keeps one asteroid live at a time, snapshots edits/machines/terminal/player
# position on travel, and restores them when the player returns.

const Claims = preload("res://game/world/claims.gd")
const VoxelWorld = preload("res://game/world/voxel_world.gd")
const MachineRegistry = preload("res://game/factory/machine_registry.gd")
const TerminalScript = preload("res://game/factory/terminal.gd")
const FurnaceScript = preload("res://game/factory/furnace.gd")
const GeneratorScript = preload("res://game/factory/generator.gd")
const Materials = preload("res://game/factory/materials.gd")

const HOLDING_PERIOD_S: float = 30.0
const HOLDING_BUFFER_CAP: int = 100
const HOLDING_MARK_COST: int = 1
const HOLDING_CREDIT_COST: int = 300

var current_id: String = "cinder_shelf"
var states: Dictionary = {}
var unlocked: Dictionary = {"cinder_shelf": true}
var busy: bool = false
var _holding_accum: float = 0.0
# The menu suppresses the starter claim when it is about to load a save.
var suppress_autostart: bool = false

func _ready() -> void:
    call_deferred("_enter_initial_claim")

func _process(delta: float) -> void:
    # AI Holdings run while you are away from their claim. Host/offline only:
    # co-op sessions keep claim progression on the host.
    if busy:
        return
    var net := get_node_or_null("/root/NetworkManager")
    if net != null and net.is_online() and not net.is_host():
        return
    var player := get_tree().get_first_node_in_group("player")
    if player == null:
        return
    _holding_accum += delta
    while _holding_accum >= HOLDING_PERIOD_S:
        _holding_accum -= HOLDING_PERIOD_S
        tick_holdings(player)

func tick_holdings(player: Node) -> void:
    for id in states.keys():
        if id == current_id:
            continue
        var state: Dictionary = states[id]
        var h: Variant = state.get("holding")
        if not (h is Dictionary) or not bool(h.get("active", false)):
            continue
        var holding: Dictionary = h
        var cond := float(holding.get("condition", 1.0))
        var upkeep := int(holding.get("upkeep", 0))
        if player.credits >= upkeep:
            player.credits -= upkeep
            if player.has_method("_update_progression_hud"):
                player._update_progression_hud()
        else:
            cond = maxf(0.0, cond - 0.1)
            holding["condition"] = cond
        var prod: Dictionary = holding.get("production", {})
        var buf: Dictionary = holding.get("buffer", {})
        for mat in prod:
            var units := int(floor(float(prod[mat]) * cond))
            if units <= 0:
                continue
            buf[mat] = mini(HOLDING_BUFFER_CAP, int(buf.get(mat, 0)) + units)
        holding["buffer"] = buf
        state["holding"] = holding
        states[id] = state

func holding_eligible(id: String) -> bool:
    if id == current_id or not is_unlocked(id):
        return false
    var state: Dictionary = states.get(id, {})
    if not bool(state.get("visited", false)):
        return false
    return not (state.get("holding") is Dictionary)

func establish_holding(id: String, player: Node) -> bool:
    if player == null or not holding_eligible(id):
        return false
    if player.charter_marks < HOLDING_MARK_COST or player.credits < HOLDING_CREDIT_COST:
        return false
    var state: Dictionary = states.get(id, {})
    var machines: Array = state.get("machines", [])
    var machine_count := machines.size()
    var comp: Dictionary = state.get("composition", {})
    var ranked := []
    for mat in comp:
        var v := float(comp[mat])
        if v > 0.0:
            ranked.append({"mat": int(mat), "v": v})
    ranked.sort_custom(func(a, b): return a["v"] > b["v"])
    var production := {}
    var base: int = 2 + int(machine_count / 2)
    for i in range(mini(3, ranked.size())):
        production[int(ranked[i]["mat"])] = base
    if production.is_empty():
        production[2] = base  # iron fallback
    var upkeep := 10 + machine_count * 5
    player.charter_marks -= HOLDING_MARK_COST
    player.credits -= HOLDING_CREDIT_COST
    state["holding"] = {
        "active": true,
        "condition": 1.0,
        "production": production,
        "buffer": {},
        "upkeep": upkeep,
        "machines": machine_count,
    }
    states[id] = state
    player._update_progression_hud()
    return true

func collect_holding(id: String, player: Node) -> int:
    if player == null:
        return 0
    var state: Dictionary = states.get(id, {})
    var h: Variant = state.get("holding")
    if not (h is Dictionary):
        return 0
    var holding: Dictionary = h
    var buf: Dictionary = holding.get("buffer", {})
    var collected := 0
    # keys() is a copy: erasing from buf while iterating it is unsafe.
    for mat in buf.keys():
        var want := int(buf[mat])
        if want <= 0:
            buf.erase(mat)
            continue
        var space: int = player.cargo_cap() - player.cargo_units
        var take := mini(want, space)
        if take <= 0:
            break
        player.cargo[mat] = int(player.cargo.get(mat, 0)) + take
        player.cargo_units += take
        buf[mat] = want - take
        collected += take
        if buf[mat] <= 0:
            buf.erase(mat)
    holding["buffer"] = buf
    state["holding"] = holding
    states[id] = state
    if collected > 0:
        player._update_cargo_label()
    return collected

func repair_holding(id: String, player: Node) -> bool:
    if player == null:
        return false
    var state: Dictionary = states.get(id, {})
    var h: Variant = state.get("holding")
    if not (h is Dictionary):
        return false
    var holding: Dictionary = h
    var cond := float(holding.get("condition", 1.0))
    if cond >= 1.0:
        return false
    var cost := int(round((1.0 - cond) * 300.0))
    if player.credits < cost:
        return false
    player.credits -= cost
    holding["condition"] = 1.0
    state["holding"] = holding
    states[id] = state
    player._update_progression_hud()
    return true

func _enter_initial_claim() -> void:
    if suppress_autostart:
        return
    if get_tree().get_first_node_in_group("asteroid") != null:
        return
    var player := get_tree().get_first_node_in_group("player")
    if player == null:
        call_deferred("_enter_initial_claim")
        return
    _spawn_claim(current_id, player)

func get_order() -> Array:
    return Claims.ORDER

func get_def(id: String) -> Dictionary:
    return Claims.get_def(id)

func is_unlocked(id: String) -> bool:
    return bool(unlocked.get(id, false))

func get_current_name() -> String:
    return str(Claims.get_def(current_id).get("name", current_id))

func get_claim_info(id: String) -> Dictionary:
    var player := get_tree().get_first_node_in_group("player")
    var def := Claims.get_def(id)
    var state: Dictionary = states.get(id, {})
    var comp: Dictionary = state.get("composition", {})
    var mass := float(state.get("mass_t", 0.0))
    if id == current_id:
        var ast := get_tree().get_first_node_in_group("asteroid")
        if ast != null:
            comp = ast.get_composition()
            mass = ast.get_mass_t()
    return {
        "id": id,
        "def": def,
        "unlocked": is_unlocked(id),
        "current": id == current_id,
        "visited": bool(state.get("visited", false)),
        "composition": comp,
        "mass_t": mass,
        "license": required_license(id),
        "license_ok": has_license(id, player),
        "holding": state.get("holding", {}),
    }

func required_license(id: String) -> String:
    return str(Claims.get_def(id).get("license", "D"))

func has_license(id: String, player: Node) -> bool:
    if player == null:
        return false
    return Claims.license_rank(player.sector_license) >= Claims.license_rank(required_license(id))

func next_license_for(player: Node) -> String:
    if player == null:
        return ""
    return Claims.next_license(player.sector_license)

func license_cost(lic: String) -> Dictionary:
    return Claims.LICENSE_COSTS.get(lic, {})

func try_upgrade_license(player: Node) -> bool:
    if player == null:
        return false
    var next: String = Claims.next_license(player.sector_license)
    if next.is_empty():
        return false
    var cost: Dictionary = Claims.LICENSE_COSTS.get(next, {})
    var marks := int(cost.get("marks", 0))
    var credits := int(cost.get("credits", 0))
    if player.charter_marks < marks or player.credits < credits:
        return false
    player.charter_marks -= marks
    player.credits -= credits
    player.sector_license = next
    player._update_progression_hud()
    return true

func unlock_claim(id: String, player: Node) -> bool:
    if is_unlocked(id):
        return true
    var def := Claims.get_def(id)
    if not has_license(id, player):
        return false
    var cost := int(def.get("unlock_cost", 0))
    if player == null or player.credits < cost:
        return false
    player.credits -= cost
    player._update_progression_hud()
    unlocked[id] = true
    return true

func travel_to(id: String, player: Node) -> bool:
    var net := get_node_or_null("/root/NetworkManager")
    if net != null and net.is_online():
        return false
    if busy or id == current_id or not is_unlocked(id):
        return false
    busy = true
    snapshot_current(player)
    _despawn_current(player)
    current_id = id
    _spawn_claim(id, player)
    busy = false
    if player != null:
        player._flash("Arrived at %s" % str(Claims.get_def(id).get("name", id)))
    return true

func snapshot_current(player: Node) -> void:
    var ast := get_tree().get_first_node_in_group("asteroid")
    if ast == null:
        return
    var state: Dictionary = states.get(current_id, {})
    state["visited"] = true
    state["seed"] = int(ast.seed)
    state["radius"] = float(ast.radius_m)
    state["density"] = float(ast.density_t_per_m3)
    state["iron_threshold"] = float(ast.iron_threshold)
    state["ice_threshold"] = float(ast.ice_threshold)
    state["copper_threshold"] = float(ast.copper_threshold)
    state["silicon_threshold"] = float(ast.silicon_threshold)
    state["nickel_threshold"] = float(ast.nickel_threshold)
    state["bauxite_threshold"] = float(ast.bauxite_threshold)
    state["quartz_threshold"] = float(ast.quartz_threshold)
    state["carbon_threshold"] = float(ast.carbon_threshold)
    state["regolith_depth"] = float(ast.regolith_depth)
    state["archetype"] = str(ast.archetype)
    state["vug_count"] = int(ast.vug_count)
    state["edits"] = ast.get_edit_entries()
    state["machines"] = _collect_machines()
    state["composition"] = ast.get_composition()
    state["mass_t"] = ast.get_mass_t()
    var terminal := get_tree().get_first_node_in_group("terminal")
    if terminal != null:
        state["terminal_xform"] = _xform_to_array(terminal.global_transform)
    if player != null:
        state["player_pos"] = [player.global_position.x, player.global_position.y, player.global_position.z]
    states[current_id] = state

func _collect_machines() -> Array:
    var out := []
    for group in ["machine", "belt"]:
        for m in get_tree().get_nodes_in_group(group):
            var rec := {
                "type": str(m.get("machine_type")) if m.get("machine_type") != null else group,
                "xform": _xform_to_array(m.global_transform),
                "net_id": int(m.get_meta("net_id", 0)),
            }
            if m.has_method("serialize"):
                rec["state"] = m.serialize()
            out.append(rec)
    return out

func _despawn_current(player: Node) -> void:
    for group in ["machine", "belt", "terminal", "pickup", "charge"]:
        for n in get_tree().get_nodes_in_group(group):
            var parent := n.get_parent()
            if parent != null:
                parent.remove_child(n)
            n.queue_free()
    for ast in get_tree().get_nodes_in_group("asteroid"):
        var parent := ast.get_parent()
        if parent != null:
            parent.remove_child(ast)
        ast.queue_free()
    if player != null:
        player.placed_machines.clear()
        player.placed_charges.clear()
    var game := get_node_or_null("/root/Game")
    if game != null:
        game.current_asteroid = null

func _spawn_claim(id: String, player: Node) -> void:
    var def := Claims.get_def(id)
    var state: Dictionary = states.get(id, {})
    var parent := get_tree().current_scene
    if parent == null:
        parent = get_tree().root

    var ast: Node3D = VoxelWorld.new()
    ast.name = "Asteroid"
    ast.seed = int(state.get("seed", def.get("seed", 12345)))
    ast.radius_m = float(state.get("radius", def.get("radius", 18.0)))
    ast.density_t_per_m3 = float(state.get("density", def.get("density", 2.5)))
    ast.iron_threshold = float(state.get("iron_threshold", def.get("iron_threshold", 1.0)))
    ast.ice_threshold = float(state.get("ice_threshold", def.get("ice_threshold", 1.5)))
    ast.copper_threshold = float(state.get("copper_threshold", def.get("copper_threshold", 1.6)))
    ast.silicon_threshold = float(state.get("silicon_threshold", def.get("silicon_threshold", 1.9)))
    ast.nickel_threshold = float(state.get("nickel_threshold", def.get("nickel_threshold", 2.0)))
    ast.bauxite_threshold = float(state.get("bauxite_threshold", def.get("bauxite_threshold", 2.0)))
    ast.quartz_threshold = float(state.get("quartz_threshold", def.get("quartz_threshold", 2.0)))
    ast.carbon_threshold = float(state.get("carbon_threshold", def.get("carbon_threshold", 2.0)))
    ast.regolith_depth = float(state.get("regolith_depth", def.get("regolith_depth", 1.5)))
    ast.archetype = str(state.get("archetype", def.get("archetype", "stony")))
    ast.vug_count = int(state.get("vug_count", def.get("vug_count", 2)))
    ast.claim_name = str(def.get("name", id))
    parent.add_child(ast)

    var edits: Array = state.get("edits", [])
    if not edits.is_empty():
        ast.apply_edits(edits)

    var spawn_pos := Vector3.ZERO
    if not bool(state.get("visited", false)):
        state["visited"] = true
        state["seed"] = ast.seed
        state["radius"] = ast.radius_m
        state["density"] = ast.density_t_per_m3
        state["iron_threshold"] = ast.iron_threshold
        state["ice_threshold"] = ast.ice_threshold
        state["copper_threshold"] = ast.copper_threshold
        state["silicon_threshold"] = ast.silicon_threshold
        state["nickel_threshold"] = ast.nickel_threshold
        state["bauxite_threshold"] = ast.bauxite_threshold
        state["quartz_threshold"] = ast.quartz_threshold
        state["carbon_threshold"] = ast.carbon_threshold
        state["regolith_depth"] = ast.regolith_depth
        state["archetype"] = ast.archetype
        state["vug_count"] = ast.vug_count
        states[id] = state
        spawn_pos = _build_landing_beacon(ast, parent, state)
    else:
        _restore_machines(state, parent)
        var tx: Array = state.get("terminal_xform", [])
        if tx.size() == 12:
            _spawn_terminal(parent, tx)
        else:
            var term_pos := _find_spawn(ast)
            _spawn_terminal(parent, _xform_to_array(Transform3D(Basis.IDENTITY, term_pos + Vector3(2.0, -0.6, 0.0))))
        spawn_pos = _vec3(state.get("player_pos", []))
        if spawn_pos == Vector3.ZERO:
            spawn_pos = _find_spawn(ast)

    if player != null:
        player.bind_asteroid(ast, ast.get_pristine_mass_t())
        var up: Vector3 = (spawn_pos - ast.global_position).normalized()
        if up.length() < 0.1:
            up = Vector3.UP
        player.spawn_on_claim(spawn_pos, up)
    state["player_pos"] = [spawn_pos.x, spawn_pos.y, spawn_pos.z]
    state["composition"] = ast.get_composition()
    state["mass_t"] = ast.get_mass_t()
    states[id] = state
    var game := get_node_or_null("/root/Game")
    if game != null:
        game.current_asteroid = ast
    var net := get_node_or_null("/root/NetworkManager")
    if net != null:
        net.on_claim_loaded(ast)
    print("ClaimManager: entered %s (%s) mass=%.0f t machines=%d" % [
        def.get("name", id), id, ast.get_mass_t(), get_tree().get_nodes_in_group("machine").size()])

func _restore_machines(state: Dictionary, parent: Node) -> void:
    var machines: Array = state.get("machines", [])
    for md in machines:
        var mtype := str(md.get("type", "furnace"))
        var path := str(MachineRegistry.SCENES.get(mtype, MachineRegistry.SCENES["furnace"]))
        var Script = load(path)
        if Script == null:
            continue
        var machine: Node3D = Script.new()
        parent.add_child(machine)
        var net_id := int(md.get("net_id", 0))
        if net_id > 0:
            machine.set_meta("net_id", net_id)
        var xf: Array = md.get("xform", [])
        if xf.size() == 12:
            machine.global_transform = _array_to_xform(xf)
        if machine.has_method("restore"):
            machine.restore(md.get("state", {}))

func _build_landing_beacon(ast: Node, parent: Node, state: Dictionary) -> Vector3:
    var shelf := _find_shelf(ast)
    var chosen: Vector2i = shelf["chosen"]
    var top: int = shelf["top"]

    var furnace = FurnaceScript.new()
    parent.add_child(furnace)
    furnace.global_position = Vector3(chosen.x + 1.0, top + 2.0, chosen.y + 1.0)

    var generator = GeneratorScript.new()
    generator.is_starter = true
    parent.add_child(generator)
    var g_top := _top_at(ast, chosen.x - 3, chosen.y + 1)
    if g_top == -9999:
        g_top = top
    generator.global_position = Vector3(chosen.x - 2.5, g_top + 2.0, chosen.y + 1.5)

    var terminal = TerminalScript.new()
    parent.add_child(terminal)
    var t_top := _top_at(ast, chosen.x + 4, chosen.y)
    if t_top == -9999:
        t_top = top
    terminal.global_position = Vector3(chosen.x + 4.5, t_top + 1.9, chosen.y + 0.5)
    state["terminal_xform"] = _xform_to_array(terminal.global_transform)
    return Vector3(chosen.x + 0.5, top + 2.5, chosen.y + 0.5)

func _spawn_terminal(parent: Node, xform: Array) -> void:
    var terminal = TerminalScript.new()
    parent.add_child(terminal)
    terminal.global_transform = _array_to_xform(xform)

func _find_spawn(ast: Node) -> Vector3:
    var shelf := _find_shelf(ast)
    var chosen: Vector2i = shelf["chosen"]
    var top: int = shelf["top"]
    return Vector3(chosen.x + 0.5, top + 2.5, chosen.y + 0.5)

func _find_shelf(ast: Node) -> Dictionary:
    var spots := [
        Vector2i(4, 2), Vector2i(-4, 2), Vector2i(2, 4), Vector2i(-2, -4),
        Vector2i(4, -2), Vector2i(-4, -2), Vector2i(2, -4), Vector2i(-2, 4),
        Vector2i(5, 5), Vector2i(-5, 5), Vector2i(5, -5), Vector2i(-5, -5),
    ]
    var chosen := Vector2i(9999, 9999)
    for s in spots:
        if _is_flat(ast, s.x, s.y):
            chosen = s
            break
    if chosen.x == 9999:
        chosen = Vector2i(0, 0)
    var top := _top_at(ast, chosen.x, chosen.y)
    if top == -9999:
        top = int(ast.radius_m)
    return {"chosen": chosen, "top": top}

func _top_at(ast: Node, x: int, z: int) -> int:
    var start := int(ast.radius_m) + 6
    for y in range(start, 0, -1):
        if ast.get_voxel(x, y, z) != 0:
            return y
    return -9999

func _is_flat(ast: Node, x: int, z: int) -> bool:
    var t := _top_at(ast, x, z)
    if t == -9999:
        return false
    return _top_at(ast, x + 1, z) == t and _top_at(ast, x, z + 1) == t and _top_at(ast, x + 1, z + 1) == t

func get_save_state(player: Node) -> Dictionary:
    snapshot_current(player)
    return {
        "current_claim": current_id,
        "unlocked_claims": unlocked.duplicate(true),
        "claims": states.duplicate(true),
    }

func load_save_state(data: Dictionary, player: Node) -> void:
    var raw_value: Variant = data.get("claims", {})
    var raw: Dictionary = raw_value if raw_value is Dictionary else {}
    states = {}
    for id in raw:
        if not (raw[id] is Dictionary):
            continue
        var st: Dictionary = raw[id]
        var comp: Variant = st.get("composition", {})
        st["composition"] = _int_keys(comp) if comp is Dictionary else {}
        states[str(id)] = st
    unlocked = {}
    var raw_unlocked_value: Variant = data.get("unlocked_claims", {})
    var raw_unlocked: Dictionary = raw_unlocked_value if raw_unlocked_value is Dictionary else {}
    for id in raw_unlocked:
        unlocked[str(id)] = bool(raw_unlocked[id])
    unlocked["cinder_shelf"] = true
    current_id = str(data.get("current_claim", "cinder_shelf"))
    _despawn_current(player)
    _spawn_claim(current_id, player)

func _int_keys(d: Dictionary) -> Dictionary:
    var out := {}
    for k in d:
        out[int(k)] = d[k]
    return out

func _vec3(a: Array) -> Vector3:
    if a.size() >= 3:
        return Vector3(float(a[0]), float(a[1]), float(a[2]))
    return Vector3.ZERO

func _xform_to_array(xf: Transform3D) -> Array:
    var b := xf.basis
    var o := xf.origin
    return [b.x.x, b.x.y, b.x.z, b.y.x, b.y.y, b.y.z, b.z.x, b.z.y, b.z.z, o.x, o.y, o.z]

func _array_to_xform(a: Array) -> Transform3D:
    var b := Basis(
        Vector3(a[0], a[1], a[2]),
        Vector3(a[3], a[4], a[5]),
        Vector3(a[6], a[7], a[8])
    )
    return Transform3D(b, Vector3(a[9], a[10], a[11]))
