extends SceneTree
# Logistics machine smoke test. Run with:
#   godot --headless --path <repo> --script res://tests/godot/test_logistics.gd
# Prints LOGISTICS_OK on success or FAIL: <reason> on failure.

const Materials = preload("res://game/factory/materials.gd")
const NetworkInterest = preload("res://game/autoload/network_interest.gd")

var _failures: Array[String] = []

func _check(cond: bool, reason: String) -> void:
    if not cond:
        _failures.append(reason)

func _init() -> void:
    # Boot the main scene like the single-player harness so the tree and
    # autoloads are fully initialized before adding test machines.
    var inst = load("res://game/main.tscn").instantiate()
    get_root().add_child(inst)
    for _i in range(5):
        await process_frame
    _test_splitter()
    _test_splitter_ratio()
    _test_fast_belt()
    _test_merger()
    _test_filter()
    _test_serialize()
    _test_belt_ports()
    _test_belt_backpressure()
    _test_build_palette()
    _test_recipe_book()
    _test_interest()
    _test_registry_complete()
    _test_drone_carrier()
    _finish()

func _test_splitter() -> void:
    var Splitter = load("res://game/factory/splitter.gd")
    var s = Splitter.new()
    print("splitter new")
    get_root().add_child(s)
    print("splitter added, queues=", s.queues.size())
    _check(s.add_input(Materials.IRON, 4), "splitter rejected input")
    print("splitter input")
    _check(s.queues[0].get(Materials.IRON, 0) == 2, "splitter A not 2")
    _check(s.queues[1].get(Materials.IRON, 0) == 2, "splitter B not 2")
    var left: Vector3 = s.global_position + Vector3(-1.35, 0.1, 0)
    var right: Vector3 = s.global_position + Vector3(1.35, 0.1, 0)
    _check(s.pull_one_for(left) == Materials.IRON, "splitter left pull wrong")
    _check(s.queues[0].get(Materials.IRON, 0) == 1, "splitter left drained wrong port")
    _check(s.queues[1].get(Materials.IRON, 0) == 2, "splitter left touched port B")
    _check(s.pull_one_for(right) == Materials.IRON, "splitter right pull wrong")
    _check(s.queues[1].get(Materials.IRON, 0) == 1, "splitter right drained wrong port")
    s.queue_free()

func _test_splitter_ratio() -> void:
    var Splitter = load("res://game/factory/splitter.gd")
    var s = Splitter.new()
    get_root().add_child(s)
    s.ratio_a = 2
    s.ratio_b = 1
    s._ratio_count = 0
    s.add_input(Materials.IRON, 6)
    _check(s.queues[0].get(Materials.IRON, 0) == 4, "2:1 splitter A not 4")
    _check(s.queues[1].get(Materials.IRON, 0) == 2, "2:1 splitter B not 2")
    s.cycle_ratio()
    _check(s.ratio_text() == "1:2", "splitter ratio cycle wrong (%s)" % s.ratio_text())
    s.queue_free()

func _test_fast_belt() -> void:
    var FastBelt = load("res://game/factory/fast_belt.gd")
    var b = FastBelt.new()
    get_root().add_child(b)
    _check(absf(b.spawn_interval - 0.125) < 0.001, "fast belt interval not 0.125")
    _check(b.rate_u_min == 480.0, "fast belt rate not 480")
    _check(b.item_speed_base == 4.0, "fast belt item speed not 4")
    b.queue_free()

func _test_merger() -> void:
    var Merger = load("res://game/factory/merger.gd")
    var m = Merger.new()
    get_root().add_child(m)
    _check(m.add_input(Materials.IRON, 2), "merger rejected iron")
    _check(m.add_input(Materials.ICE, 1), "merger rejected ice")
    _check(m.get_output() == 3, "merger total wrong")
    _check(m.pull_one() == Materials.IRON, "merger did not drain FIFO")
    _check(m.pull_one() == Materials.IRON, "merger second iron pull wrong")
    _check(m.pull_one() == Materials.ICE, "merger ice pull wrong")
    _check(m.pull_one() == -1, "merger drained empty")
    m.queue_free()

func _test_filter() -> void:
    var Filter = load("res://game/factory/filter.gd")
    var f = Filter.new()
    get_root().add_child(f)
    f.filter_mat = Materials.IRON
    f.add_input(Materials.IRON, 3)
    f.add_input(Materials.ICE, 2)
    _check(f.queues[0].get(Materials.IRON, 0) == 3, "filter pass queue wrong")
    _check(f.queues[1].get(Materials.ICE, 0) == 2, "filter rest queue wrong")
    var left: Vector3 = f.global_position + Vector3(-1.35, 0.1, 0)
    var right: Vector3 = f.global_position + Vector3(1.35, 0.1, 0)
    _check(f.pull_one_for(left) == Materials.IRON, "filter pass port wrong")
    _check(f.pull_one_for(right) == Materials.ICE, "filter rest port wrong")
    var before: int = f.filter_mat
    f.cycle_filter()
    _check(f.filter_mat != before, "filter cycle did not change material")
    f.queue_free()

func _test_serialize() -> void:
    var Splitter = load("res://game/factory/splitter.gd")
    var a = Splitter.new()
    get_root().add_child(a)
    a.add_input(Materials.IRON, 2)
    a.add_input(Materials.ICE, 3)
    var data: Dictionary = a.serialize()
    var b = Splitter.new()
    get_root().add_child(b)
    b.restore(data)
    _check(b.get_output() == a.get_output(), "serialize round trip total mismatch")
    _check(b.get_output_items().get(Materials.ICE, 0) == 3, "serialize round trip material mismatch")
    a.queue_free()
    b.queue_free()

func _test_belt_ports() -> void:
    var Splitter = load("res://game/factory/splitter.gd")
    var Belt = load("res://game/factory/belt.gd")
    var s = Splitter.new()
    get_root().add_child(s)
    # Far from any claim machine so the belt can only see this splitter.
    s.global_position = Vector3(2000, 0, 0)
    s.add_input(Materials.IRON, 4)
    var belt = Belt.new()
    get_root().add_child(belt)
    # Belt intake (start_pos is (0,0,-2) local) sits on the splitter's left port.
    var left: Vector3 = s.global_position + Vector3(-1.35, 0.1, 0)
    belt.global_position = left + Vector3(0, 0, 2)
    belt._process(0.26)
    _check(belt.items.size() == 1, "belt did not pull from splitter")
    _check(s.queues[0].get(Materials.IRON, 0) == 1, "belt pulled from wrong splitter port")
    _check(s.queues[1].get(Materials.IRON, 0) == 2, "belt disturbed other splitter port")
    s.queue_free()
    belt.queue_free()

func _test_belt_backpressure() -> void:
    var Belt = load("res://game/factory/belt.gd")
    var Storage = load("res://game/factory/storage.gd")
    var belt = Belt.new()
    get_root().add_child(belt)
    belt.global_position = Vector3(4000, 0, 0)
    _check(belt.receive_item(Materials.IRON), "belt refused first item")
    belt._process(5.0)
    _check(belt.items.size() == 1, "belt dropped an undeliverable item")
    _check(absf(float(belt.items[0]["pos"]) - belt.length) < 0.01, "belt item did not reach the end")
    _check(belt.receive_item(Materials.ICE), "belt refused item with space behind")
    _check(not belt.receive_item(Materials.IRON), "belt accepted item at a blocked intake")
    var st = Storage.new()
    get_root().add_child(st)
    st.global_position = belt.global_position + belt.end_pos + Vector3(0, 0, 0.2)
    for _i in range(6):
        belt._process(1.0)
    _check(belt.items.size() == 0, "belt did not deliver into storage")
    _check(st.get_output() == 2, "storage did not receive both belt items")
    belt.queue_free()
    st.queue_free()

func _test_build_palette() -> void:
    var p = get_first_node_in_group("player")
    _check(p != null, "no player for palette test")
    if p == null:
        return
    p.build_page = 0
    p._refresh_build_palette()
    _check(p.build_palette != null, "build palette not created")
    var found := false
    for c in p.build_palette_list.get_children():
        if c is Label and "Splitter" in c.text:
            found = true
    _check(found, "splitter missing from build palette")

func _test_drone_carrier() -> void:
    var Carrier = load("res://game/factory/drone_carrier.gd")
    var Generator = load("res://game/factory/generator.gd")
    var Pickup = load("res://game/world/pickup.gd")
    var c = Carrier.new()
    get_root().add_child(c)
    c.global_position = Vector3(3000, 0, 0)
    var g = Generator.new()
    get_root().add_child(g)
    g.global_position = Vector3(3000, 0, 0)
    var pk = Pickup.new()
    pk.setup(Materials.IRON, 3)
    get_root().add_child(pk)
    pk.global_position = Vector3(3004, 0, 0)
    c.launch_timer = 0.0
    c._process(0.1)
    _check(c.drones.size() == 1, "carrier did not launch a drone")
    c._process(1.0)
    c._process(1.0)
    _check(c.items.get(Materials.IRON, 0) == 3, "carrier did not collect the pickup")
    c.queue_free()
    g.queue_free()

func _test_registry_complete() -> void:
    var R = preload("res://game/factory/machine_registry.gd")
    var missing := []
    for m in R.ORDER:
        if not R.COSTS.has(m) or not R.SIZES.has(m) or not R.SCENES.has(m):
            missing.append(m)
        elif not ResourceLoader.exists(str(R.SCENES[m])):
            missing.append(m + " (no scene file)")
    _check(missing.is_empty(), "registry incomplete: %s" % str(missing))
    var tt = get_root().get_node_or_null("TechTree")
    var locked := []
    if tt != null:
        for m in R.ORDER:
            if tt.machine_tech(m) == "":
                locked.append(m)
    _check(locked.is_empty(), "machines with no unlocking tech: %s" % str(locked))

func _test_recipe_book() -> void:
    var p = get_first_node_in_group("player")
    _check(p != null, "no player for recipe book test")
    if p == null:
        return
    var rb = p.recipe_book_panel
    _check(rb != null, "no recipe book panel")
    if rb == null:
        return
    rb._populate_filter()
    var cdb = get_root().get_node_or_null("ContentDB")
    var checked := 0
    for id in cdb.recipes:
        var m := str(cdb.recipes[id].get("machine", ""))
        if m.is_empty():
            continue
        rb._set_filter_machine(m)
        _check(rb._filter_machine == m, "recipe filter did not select " + m)
        checked += 1
    _check(checked > 0, "no recipe machines checked")
    rb._set_filter_machine("furnace")
    _check(rb._filter_machine == "furnace", "furnace builtin filter not selectable")
    rb._set_filter_machine("mining_rig")
    _check(rb._filter_machine == "all", "machine without recipes should fall back to all")

func _test_interest() -> void:
    _check(NetworkInterest.in_range(Vector3.ZERO, Vector3.ZERO, 10.0), "interest zero target should pass")
    _check(NetworkInterest.in_range(Vector3.ZERO, Vector3(5, 0, 0), 10.0), "interest in range failed")
    _check(not NetworkInterest.in_range(Vector3.ZERO, Vector3(50, 0, 0), 10.0), "interest out of range failed")

func _finish() -> void:
    if _failures.is_empty():
        print("LOGISTICS_OK")
    else:
        for f in _failures:
            print("FAIL: " + f)
    quit(0)
