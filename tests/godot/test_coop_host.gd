extends SceneTree
func _init() -> void:
    var inst = load("res://game/main.tscn").instantiate()
    get_root().add_child(inst)
    for i in range(3): await process_frame
    var net = get_root().get_node("NetworkManager")
    var p = inst.get_node("Player")
    p.credits = 500
    net.host_game(7836)
    for i in range(100):
        await create_timer(0.1).timeout
        if net.remotes.size() > 0: break
    var Crusher = load("res://game/factory/crusher.gd")
    var c = Crusher.new()
    get_root().add_child(c)
    c.add_to_group("machine")
    c.global_position = Vector3(5, 20, 6)
    net.register_machine(c)
    c.output_items = {8: 2}
    await create_timer(8.0).timeout
    print("COOP_HOST_OK machines=" + str(get_nodes_in_group("machine").size()) + " clients=" + str(net.remotes.size()))
    quit(0)