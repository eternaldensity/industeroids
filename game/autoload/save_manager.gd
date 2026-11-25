extends Node

# Minimal save/load for the vertical slice.
# Saves voxel edits, every placed machine (furnace/fabricator/rig/storage/
# generator) and belts, plus player progression and charter contract state.

const SAVE_PATH := "user://vs_save.json"

const MACHINE_SCENES := {
    "furnace": "res://game/factory/furnace.gd",
    "fabricator": "res://game/factory/fabricator.gd",
    "mining_rig": "res://game/factory/mining_rig.gd",
    "storage": "res://game/factory/storage.gd",
    "generator": "res://game/factory/generator.gd",
    "belt": "res://game/factory/belt.gd",
    "crusher": "res://game/factory/crusher.gd",
    "arc_furnace": "res://game/factory/arc_furnace.gd",
    "assembler": "res://game/factory/assembler.gd",
    "sinter_press": "res://game/factory/sinter_press.gd",
}

func save_game(asteroid: Node, player: Node) -> void:
    var data := {}
    data["version"] = 2
    data["seed"] = asteroid.seed if "seed" in asteroid else 12345
    data["radius"] = asteroid.radius_m if "radius_m" in asteroid else 25.0
    # Save voxel edits: list of [x, y, z, material]
    var edits := []
    var bricks = asteroid.bricks if "bricks" in asteroid else {}
    for b in bricks:
        var brick = bricks[b]
        var bc = b
        for lz in range(16):
            for ly in range(16):
                for lx in range(16):
                    var mat = brick[lx + ly*16 + lz*16*16]
                    if mat != 0:
                        var vx = bc.x * 16 + lx
                        var vy = bc.y * 16 + ly
                        var vz = bc.z * 16 + lz
                        edits.append([vx, vy, vz, mat])
    data["voxel_edits"] = edits
    # Save placed machines and belts
    var machines := []
    for group in ["machine", "belt"]:
        for m in get_tree().get_nodes_in_group(group):
            var rec := {
                "type": str(m.get("machine_type")) if m.get("machine_type") != null else group,
                "xform": _xform_to_array(m.global_transform),
            }
            if m.has_method("serialize"):
                rec["state"] = m.serialize()
            machines.append(rec)
    data["machines"] = machines
    # Save player position and progression
    if player != null:
        data["player_pos"] = [player.global_position.x, player.global_position.y, player.global_position.z]
        data["cargo"] = player.cargo
        data["cargo_units"] = player.cargo_units
        data["credits"] = player.credits
        data["credits_earned"] = player.credits_earned
        data["charges"] = player.charges
        data["drill_level"] = player.drill_level
        data["drill_power"] = player.drill_power
        data["drill_range"] = player.drill_range
        data["contract_delivered"] = player.contract_delivered
        data["contract_complete"] = player.contract_complete
        data["ores_deposited"] = player.ores_deposited
        data["forge_complete"] = player.forge_complete
    var tutorial := get_node_or_null("/root/Tutorial")
    if tutorial != null:
        data["tutorial_step"] = tutorial.current_step
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
        file.close()
        print("Saved: %d edits, %d machines" % [edits.size(), machines.size()])
    else:
        print("Save failed")

func load_game(asteroid: Node, player: Node) -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        print("No save file")
        return false
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        print("Could not open save file")
        return false
    var text := file.get_as_text()
    file.close()
    var json := JSON.new()
    var err := json.parse(text)
    if err != OK:
        print("Save parse error: %s" % json.get_error_message())
        return false
    var data: Dictionary = json.data
    # Regenerate base asteroid
    asteroid.seed = data.get("seed", 12345)
    asteroid.radius_m = data.get("radius", 25.0)
    asteroid.bricks.clear()
    var counts: Dictionary = asteroid.material_counts
    counts.clear()
    asteroid.solid_voxels = 0
    asteroid._generate()
    var edits: Array = data.get("voxel_edits", [])
    for e in edits:
        asteroid.set_voxel(e[0], e[1], e[2], e[3])
    asteroid._recompute_mass()
    asteroid._rebuild_mesh()
    # Remove existing machines/belts, then restore saved ones
    for group in ["machine", "belt"]:
        for m in get_tree().get_nodes_in_group(group):
            var parent := m.get_parent()
            if parent != null:
                parent.remove_child(m)
            m.queue_free()
    var machines: Array = data.get("machines", [])
    for md in machines:
        var mtype: String = md.get("type", "furnace")
        var path: String = MACHINE_SCENES.get(mtype, MACHINE_SCENES["furnace"])
        var Script = load(path)
        if Script == null:
            continue
        var machine: Node3D = Script.new()
        if get_tree().current_scene != null:
            get_tree().current_scene.add_child(machine)
        else:
            get_tree().root.add_child(machine)
        var xf: Array = md.get("xform", [])
        if xf.size() == 12:
            machine.global_transform = _array_to_xform(xf)
        if machine.has_method("restore"):
            machine.restore(md.get("state", {}))
    # Restore player position and progression
    if player != null and data.has("player_pos"):
        var pp: Array = data["player_pos"]
        player.global_position = Vector3(pp[0], pp[1], pp[2])
        if data.has("cargo"):
            player.cargo = _int_keys(data["cargo"])
            player.cargo_units = int(data.get("cargo_units", 0))
            player._update_cargo_label()
        if data.has("credits"):
            player.credits = int(data["credits"])
        player.credits_earned = int(data.get("credits_earned", 0))
        if data.has("charges"):
            player.charges = int(data["charges"])
        if data.has("drill_level"):
            player.drill_level = int(data["drill_level"])
            player.drill_power = float(data.get("drill_power", 1.0))
            player.drill_range = float(data.get("drill_range", 3.5))
        player.contract_delivered = int(data.get("contract_delivered", 0))
        player.contract_complete = bool(data.get("contract_complete", false))
        player.forge_complete = bool(data.get("forge_complete", false))
        player.ores_deposited = int(data.get("ores_deposited", 0))
        player._update_progression_hud()
    var tutorial := get_node_or_null("/root/Tutorial")
    if tutorial != null and data.has("tutorial_step"):
        tutorial.current_step = int(data["tutorial_step"])
        tutorial._update_label()
    print("Loaded: %d edits, %d machines" % [edits.size(), machines.size()])
    return true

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

func _int_keys(d: Dictionary) -> Dictionary:
    var out := {}
    for k in d:
        out[int(k)] = int(d[k])
    return out
