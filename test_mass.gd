extends SceneTree
func _init() -> void:
    var scene = load("res://game/main.tscn")
    var inst = scene.instantiate()
    get_root().add_child(inst)
    await process_frame
    var ast = inst.get_node("Asteroid")
    print("initial: mass=%.0f spin=%.4f" % [ast.get_mass_t(), ast.get_spin_rpm()])
    var r = ast.drill_sphere(Vector3(24.0, 0, 0), 5.0)
    print("drilled %d voxels" % r)
    print("after 5m: mass=%.0f spin=%.4f removed=%.1f (%.2f%%)" % [ast.get_mass_t(), ast.get_spin_rpm(), ast.get_removed_mass_t(), ast.get_removed_mass_t()/ast.get_mass_t()*100.0])
    quit(0)
