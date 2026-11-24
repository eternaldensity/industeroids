extends SceneTree
func _init() -> void:
    var scene = load("res://game/main.tscn")
    var inst = scene.instantiate()
    get_root().add_child(inst)
    await process_frame
    var ast = inst.get_node("Asteroid")
    var player = inst.get_node("Player")
    var cam = player.get_node("Camera3D")
    print("player pos:", player.global_position)
    print("camera pos:", cam.global_position)
    print("camera forward:", -cam.global_transform.basis.z)
    # raycast manually
    var space = inst.get_world_3d().direct_space_state
    var from = cam.global_position
    var to = from + (-cam.global_transform.basis.z) * 30.0
    var q = PhysicsRayQueryParameters3D.create(from, to)
    var hit = space.intersect_ray(q)
    print("hit:", hit)
    if not hit.is_empty():
        print("drilling...")
        var removed = ast.drill_sphere(hit.position, 1.0)
        print("removed:", removed, " mass:", ast.get_mass_t())
    quit(0)
