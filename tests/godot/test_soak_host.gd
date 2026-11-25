extends SceneTree

func _init() -> void:
    var inst = load("res://game/main.tscn").instantiate()
    get_root().add_child(inst)
    for i in range(3): await process_frame
    var net = get_root().get_node("NetworkManager")
    var p = inst.get_node("Player")
    p.credits = 100000
    net.host_game(7838)
    for i in range(300):
        await create_timer(0.1).timeout
        if net.remotes.size() >= 4: break
    await create_timer(1.0).timeout
    var Furnace = load("res://game/factory/furnace.gd")
    var count := 0
    for x in range(-4, 6):
        for z in range(-4, 6):
            if count >= 50: break
            var f = Furnace.new()
            get_root().add_child(f)
            f.add_to_group("machine")
            f.global_position = Vector3(x * 3.0, 20.0, z * 3.0)
            net.register_machine(f)
            count += 1
        if count >= 50: break
    await create_timer(10.0).timeout
    print("SOAK_HOST_OK machines=" + str(count) + " clients=" + str(net.remotes.size()) + " fps=" + str(Engine.get_frames_per_second()))
    quit(0)