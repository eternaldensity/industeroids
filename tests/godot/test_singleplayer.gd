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

    # Save slots
    p.credits = 777
    sm.save_game(ast, p, 2)
    p.credits = 0
    _check(sm.load_game(ast, p, 2), "slot 2 load failed")
    ast = get_first_node_in_group("asteroid")
    _check(p.credits == 777, "slot 2 credits not restored")
    _check(bool(sm.get_slots()[1]["exists"]), "slot 2 not listed")
    _check(sm.current_slot == 2, "current slot not tracked")
    sm.delete_slot(2)
    _check(not bool(sm.get_slots()[1]["exists"]), "slot 2 not deleted")

    # Sector licenses gate claim unlocks
    var cm2 = get_root().get_node("ClaimManager")
    p.credits = 100000
    p.charter_marks = 0
    p.sector_license = "D"
    _check(not cm2.unlock_claim("glass_cryo", p), "C-license claim unlocked without license")
    _check(not cm2.try_upgrade_license(p), "license upgraded without marks")
    p.charter_marks = 2
    _check(cm2.try_upgrade_license(p), "C license upgrade failed with 2 marks")
    _check(p.sector_license == "C", "license did not become C")
    _check(p.charter_marks == 0, "marks not deducted")
    _check(cm2.unlock_claim("glass_cryo", p), "C-license claim failed to unlock")
    _check(cm2.is_unlocked("glass_cryo"), "glass_cryo not marked unlocked")

    # AI Holdings: establish, produce with upkeep, collect, degrade, repair
    cm2.states["storm_rim"] = {
        "visited": true,
        "composition": {2: 30.0, 3: 10.0, 11: 5.0},
        "machines": [{}, {}, {}],
    }
    cm2.unlocked["storm_rim"] = true
    p.credits = 5000
    p.charter_marks = 1
    _check(cm2.establish_holding("storm_rim", p), "holding not established")
    var holding: Dictionary = cm2.states["storm_rim"]["holding"]
    _check(bool(holding["active"]), "holding not active")
    var credits_before: int = p.credits
    cm2.tick_holdings(p)
    _check(p.credits == credits_before - int(holding["upkeep"]), "holding upkeep not charged")
    var buffered := 0
    for k in cm2.states["storm_rim"]["holding"]["buffer"]:
        buffered += int(cm2.states["storm_rim"]["holding"]["buffer"][k])
    _check(buffered > 0, "holding produced nothing")
    p.cargo = {}
    p.cargo_units = 0
    var collected: int = cm2.collect_holding("storm_rim", p)
    _check(collected > 0, "holding collect returned nothing")
    _check(p.cargo_units == collected, "holding collect cargo mismatch")
    p.credits = 0
    cm2.tick_holdings(p)
    _check(float(cm2.states["storm_rim"]["holding"]["condition"]) < 1.0, "holding did not degrade when unpaid")
    p.credits = 1000
    _check(cm2.repair_holding("storm_rim", p), "holding repair failed")
    _check(float(cm2.states["storm_rim"]["holding"]["condition"]) == 1.0, "holding not repaired")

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