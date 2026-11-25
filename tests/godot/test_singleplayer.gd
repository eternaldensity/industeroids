extends SceneTree
# Single-player smoke test. Run with:
#   godot --headless --path <repo> --script res://tests/godot/test_singleplayer.gd
# Prints SINGLEPLAYER_OK on success or FAIL: <reason> on failure.

var _failures: Array[String] = []

func _fail(reason: String) -> void:
    _failures.append(reason)

func _check(cond: bool, reason: String) -> void:
    if not cond:
        _fail(reason)

func _init() -> void:
    var inst = load("res://game/main.tscn").instantiate()
    get_root().add_child(inst)
    for i in range(5):
        await process_frame
    var p = inst.get_node("Player")
    var ast = get_first_node_in_group("asteroid")
    var sm = get_root().get_node("SaveManager")
    var cm = get_root().get_node("ClaimManager")

    _check(ast != null, "no asteroid")
    _check(p != null, "no player")
    _check(sm != null, "no save manager")
    if _failures.size() > 0:
        _finish()
        return

    # Voxel edit + save/load round trip
    ast.set_voxel(5, 5, 5, 2)
    _check(ast.get_voxel(5, 5, 5) == 2, "set_voxel did not stick")
    p.credits = 123
    p.cargo = {5: 4}
    p.cargo_units = 4
    sm.save_game(ast, p)
    p.credits = 0
    p.cargo = {}
    p.cargo_units = 0
    var ok = sm.load_game(ast, p)
    ast = get_first_node_in_group("asteroid")
    _check(ok, "load_game failed")
    _check(p.credits == 123, "credits not restored")
    _check(p.cargo.get(5, 0) == 4, "cargo not restored")
    _check(ast.get_voxel(5, 5, 5) == 2, "voxel edit not restored")

    # Terminal sell (offline path)
    p.cargo = {5: 5}
    p.cargo_units = 5
    p.credits = 0
    p._sell_units(5, 2)
    _check(p.credits == 10, "sell credits wrong")
    _check(p.cargo_units == 3, "sell cargo wrong")

    # Charter contract (offline path)
    p.cargo = {7: 6}
    p.cargo_units = 6
    p.contract_delivered = 0
    p.contract_complete = false
    p._on_deliver_contract()
    _check(p.contract_delivered == 6, "charter delivered wrong")
    _check(p.contract_complete, "charter not complete")
    _check(p.credits == 410, "charter reward wrong")

    # Machine deposit/collect round trip
    var Furnace = load("res://game/factory/furnace.gd")
    var f = Furnace.new()
    get_root().add_child(f)
    f.add_to_group("machine")
    f.global_position = Vector3(5, 20, 6)
    for m in get_nodes_in_group("machine"):
        if m != f:
            m.remove_from_group("machine")
    p.global_position = f.global_position + Vector3(0, 0, 2)
    if p.camera != null:
        p.camera.global_position = p.global_position + Vector3(0, 1.6, 0)
        p.camera.look_at(f.global_position)
    p.cargo = {2: 3}
    p.cargo_units = 3
    p._try_deposit()
    _check(f.get_input_items().get(2, 0) == 13, "deposit input wrong (%d)" % f.get_input_items().get(2, 0))
    _check(p.cargo_units == 0, "deposit did not empty cargo")
    f.output_items = {5: 2}
    p._try_deposit()
    _check(p.cargo.get(5, 0) == 2, "collect output wrong")

    _finish()

func _finish() -> void:
    if _failures.is_empty():
        print("SINGLEPLAYER_OK")
    else:
        for f in _failures:
            print("FAIL: " + f)
    quit(0)