extends Node
# Menu -> game load integration test. Run with:
#   godot --headless --path <repo> res://tests/godot/menu_flow.tscn
# Prints MENU_FLOW_OK on success or FAIL: <reason> on failure.

func _ready() -> void:
    var game = load("res://game/main.tscn").instantiate()
    get_tree().root.add_child.call_deferred(game)
    for _i in range(6):
        await get_tree().process_frame
    var p = get_tree().get_first_node_in_group("player")
    var ast = get_tree().get_first_node_in_group("asteroid")
    var sm = get_node("/root/SaveManager")
    var cm = get_node("/root/ClaimManager")
    if p == null or ast == null:
        print("FAIL: game did not boot")
        get_tree().quit(0)
        return

    # Make a distinctive save in slot 3.
    p.credits = 424242
    sm.save_game(ast, p, 3)

    # Tear the session down back to menu-like state.
    cm._despawn_current(p)
    game.queue_free()
    for _i in range(3):
        await get_tree().process_frame
    cm.current_id = "cinder_shelf"
    cm.states = {}
    cm.unlocked = {"cinder_shelf": true}

    # Simulate the menu choosing "Load slot 3".
    sm.pending_action = {"type": "load", "slot": 3}
    sm.current_slot = 3
    cm.suppress_autostart = true
    var game2 = load("res://game/main.tscn").instantiate()
    get_tree().root.add_child.call_deferred(game2)
    for _i in range(12):
        await get_tree().process_frame
    var p2 = get_tree().get_first_node_in_group("player")
    var ok := p2 != null and int(p2.credits) == 424242
    print("MENU_FLOW_OK" if ok else "FAIL: credits=%s" % (str(p2.credits) if p2 != null else "no player"))
    sm.delete_slot(3)
    game2.queue_free()
    await get_tree().process_frame
    get_tree().quit(0)
