extends Node

# Minimal save/load for the vertical slice.
# Saves voxel edits (non-air voxels) and furnace state to a JSON file.
# Load regenerates the base asteroid, applies edits, rebuilds mesh.

const SAVE_PATH := "user://vs_save.json"

func save_game(asteroid: Node, player: Node) -> void:
    var data := {}
    data["version"] = 1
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
    # Save placed machines (furnaces)
    var machines := []
    for m in get_tree().get_nodes_in_group("furnace"):
        machines.append({
            "type": "furnace",
            "pos": [m.global_position.x, m.global_position.y, m.global_position.z],
            "rot": m.rotation_degrees.y,
            "input": m.get_input() if m.has_method("get_input") else 0,
            "output": m.get_output() if m.has_method("get_output") else 0,
        })
    data["machines"] = machines
    # Save player position and progression
    if player != null:
        data["player_pos"] = [player.global_position.x, player.global_position.y, player.global_position.z]
        data["cargo"] = player.cargo
        data["cargo_units"] = player.cargo_units
        data["credits"] = player.credits
        data["charges"] = player.charges
        data["drill_level"] = player.drill_level
        data["drill_power"] = player.drill_power
        data["drill_range"] = player.drill_range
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
    # Clear existing bricks
    asteroid.bricks.clear()
    # Regenerate
    asteroid._generate()
    # Apply edits
    var edits: Array = data.get("voxel_edits", [])
    for e in edits:
        asteroid.set_voxel(e[0], e[1], e[2], e[3])
    asteroid._recompute_mass()
    asteroid._rebuild_mesh()
    # Restore machines
    for m in get_tree().get_nodes_in_group("furnace"):
        if m != asteroid:
            m.queue_free()
    var machines: Array = data.get("machines", [])
    for md in machines:
        var FurnaceScript = load("res://game/factory/furnace.gd")
        if FurnaceScript == null:
            continue
        var machine: Node3D = FurnaceScript.new()
        if machine.has_method("add_input"):
            machine.add_input(md["input"])
        if get_tree().current_scene != null:
            get_tree().current_scene.add_child(machine)
        else:
            get_tree().root.add_child(machine)
        machine.global_position = Vector3(md["pos"][0], md["pos"][1], md["pos"][2])
        machine.rotation_degrees.y = md["rot"]
    # Restore player position and progression
    if player != null and data.has("player_pos"):
        var pp: Array = data["player_pos"]
        player.global_position = Vector3(pp[0], pp[1], pp[2])
        if data.has("cargo"):
            player.cargo = data["cargo"]
            player.cargo_units = data.get("cargo_units", 0)
            player._update_cargo_label()
        if data.has("credits"):
            player.credits = data["credits"]
        if data.has("charges"):
            player.charges = data["charges"]
        if data.has("drill_level"):
            player.drill_level = data["drill_level"]
            player.drill_power = data.get("drill_power", 1.0)
            player.drill_range = data.get("drill_range", 3.5)
        player._update_progression_hud()
    print("Loaded: %d edits, %d machines" % [edits.size(), machines.size()])
    return true