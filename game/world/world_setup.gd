extends Node

# Place the starting furnace and terminal on flat spots near the spawn so the
# ore loop is reachable on foot. Replaces the old hand-positioned scene props.

func _ready() -> void:
    call_deferred("_setup")

func _top_at(ast: Node, x: int, z: int) -> int:
    for y in range(22, 4, -1):
        if ast.get_voxel(x, y, z) != 0:
            return y
    return -9999

func _is_flat(ast: Node, x: int, z: int) -> bool:
    var t := _top_at(ast, x, z)
    if t == -9999:
        return false
    return _top_at(ast, x + 1, z) == t and _top_at(ast, x, z + 1) == t and _top_at(ast, x + 1, z + 1) == t

func _setup() -> void:
    var ast = get_tree().get_first_node_in_group("asteroid")
    if ast == null:
        return
    var spots := [
        Vector2i(4, 2), Vector2i(-4, 2), Vector2i(2, 4), Vector2i(-2, -4),
        Vector2i(4, -2), Vector2i(-4, -2), Vector2i(2, -4), Vector2i(-2, 4),
        Vector2i(5, 5), Vector2i(-5, 5), Vector2i(5, -5), Vector2i(-5, -5),
    ]
    var chosen := Vector2i(9999, 9999)
    for s in spots:
        if _is_flat(ast, s.x, s.y):
            chosen = s
            break
    if chosen.x == 9999:
        chosen = Vector2i(0, 0)
    var top: int = _top_at(ast, chosen.x, chosen.y)
    if top == -9999:
        top = 18

    # furnace: 2 m tall, centred one metre above the surface top
    var parent: Node = get_parent()
    if parent == null:
        parent = get_tree().root
    var FurnaceScript = load("res://game/factory/furnace.gd")
    var furnace = FurnaceScript.new()
    parent.add_child(furnace)
    furnace.global_position = Vector3(chosen.x + 1.0, top + 2.0, chosen.y + 1.0)

    # starter generator: powers the furnace until the player builds a grid
    var GeneratorScript = load("res://game/factory/generator.gd")
    var generator = GeneratorScript.new()
    generator.is_starter = true
    parent.add_child(generator)
    var gx: int = chosen.x - 3
    var gz: int = chosen.y + 1
    var g_top: int = _top_at(ast, gx, gz)
    if g_top == -9999:
        g_top = top
    generator.global_position = Vector3(gx + 0.5, g_top + 2.0, gz + 0.5)

    # terminal a couple of metres away on the same flat-ish shelf
    var TerminalScript = load("res://game/factory/terminal.gd")
    var terminal = TerminalScript.new()
    parent.add_child(terminal)
    var t_top: int = _top_at(ast, chosen.x + 4, chosen.y)
    if t_top == -9999:
        t_top = top
    terminal.global_position = Vector3(chosen.x + 4.5, t_top + 1.9, chosen.y + 0.5)
    print("World setup: furnace at %s, terminal at %s, starter generator at %s" % [
        str(furnace.global_position), str(terminal.global_position), str(generator.global_position)])