extends SceneTree
func _init() -> void:
    var inst = load("res://game/main.tscn").instantiate()
    get_root().add_child(inst)
    for i in range(3): await process_frame
    var net = get_root().get_node("NetworkManager")
    var p = inst.get_node("Player")
    net.join_game("127.0.0.1", 7836)
    for i in range(120):
        await create_timer(0.1).timeout
        if net.is_online() and net.remotes.size() > 0: break
    await create_timer(2.5).timeout
    var c = get_first_node_in_group("crusher")
    _check(c != null, "no crusher")
    p.global_position = c.global_position + Vector3(0, 0, 2)
    if p.camera != null:
        p.camera.global_position = p.global_position + Vector3(0, 1.6, 0)
        p.camera.look_at(c.global_position)
    p._try_deposit()
    await create_timer(2.0).timeout
    print("COOP_CLIENT_OK cargo=" + str(p.cargo) + " units=" + str(p.cargo_units) + " credits=" + str(p.credits))
    quit(0)

func _check(cond: bool, msg: String) -> void:
    if not cond:
        print("FAIL: " + msg)
        quit(1)