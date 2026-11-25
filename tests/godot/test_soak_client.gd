extends SceneTree

func _init() -> void:
    var inst = load("res://game/main.tscn").instantiate()
    get_root().add_child(inst)
    for i in range(3): await process_frame
    var net = get_root().get_node("NetworkManager")
    var p = inst.get_node("Player")
    net.join_game("127.0.0.1", 7838)
    for i in range(120):
        await create_timer(0.1).timeout
        if net.is_online() and net.remotes.size() > 0: break
    await create_timer(16.0).timeout
    print("SOAK_CLIENT_OK machines=" + str(get_nodes_in_group("machine").size()) + " fps=" + str(Engine.get_frames_per_second()))
    quit(0)