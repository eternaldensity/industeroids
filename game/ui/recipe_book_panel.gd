extends RefCounted
class_name RecipeBookPanel

const Materials = preload("res://game/factory/materials.gd")

var player: Node
var ui: PanelContainer
var scroll: ScrollContainer
var list: VBoxContainer
var filter_btn: OptionButton
var search_box: LineEdit
var sort_btn: OptionButton
var open: bool = false
var _filter_machine: String = "all"
var _sort_mode: int = 0

# Code-defined machines whose recipes are not in recipes.json. Shown so the
# book is complete when filtered to them.
const BUILTIN_RECIPES := [
    {"id": "builtin_furnace_iron", "name": "Smelt iron ore", "machine": "furnace",
        "inputs": {"iron_ore": 10}, "outputs": {"iron_ingot": 10}, "time_s": 6.0, "power_kw": 0.0},
    {"id": "builtin_furnace_conc", "name": "Smelt concentrate", "machine": "furnace",
        "inputs": {"iron_concentrate": 10}, "outputs": {"iron_ingot": 14}, "time_s": 6.0, "power_kw": 0.0},
    {"id": "builtin_furnace_steel", "name": "Flux iron into steel", "machine": "furnace",
        "inputs": {"iron_ore": 10, "ice": 5}, "outputs": {"steel": 8}, "time_s": 6.0, "power_kw": 0.0},
    {"id": "builtin_furnace_steel2", "name": "Flux concentrate into steel", "machine": "furnace",
        "inputs": {"iron_concentrate": 10, "ice": 5}, "outputs": {"steel": 10}, "time_s": 6.0, "power_kw": 0.0},
    {"id": "builtin_fabricator_beam", "name": "Fabricate steel beam", "machine": "fabricator",
        "inputs": {"steel": 4}, "outputs": {"steel_beam": 2}, "time_s": 4.0, "power_kw": 0.0},
]

func _init(p: Node) -> void:
    player = p

func _cdb() -> Node:
    return player.get_node_or_null("/root/ContentDB")

func setup() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 13
    player.add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    ui = PanelContainer.new()
    ui.anchor_left = 0.5
    ui.anchor_top = 0.5
    ui.anchor_right = 0.5
    ui.anchor_bottom = 0.5
    ui.offset_left = -420.0
    ui.offset_top = -460.0
    ui.offset_right = 420.0
    ui.offset_bottom = 460.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.05, 0.08, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.6, 0.85, 1.0, 0.9)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 16
    style.content_margin_top = 12
    style.content_margin_right = 16
    style.content_margin_bottom = 12
    ui.add_theme_stylebox_override("panel", style)
    root.add_child(ui)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 8)
    ui.add_child(vb)

    var title := Label.new()
    title.text = "RECIPE BOOK"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
    vb.add_child(title)

    var hint := Label.new()
    hint.text = "R / Esc closes  ·  Filter by machine  ·  Search by name or material"
    hint.add_theme_font_size_override("font_size", 12)
    hint.add_theme_color_override("font_color", Color(0.5, 0.62, 0.72))
    vb.add_child(hint)

    var filter_row := HBoxContainer.new()
    filter_row.add_theme_constant_override("separation", 8)
    vb.add_child(filter_row)
    var flabel := Label.new()
    flabel.text = "Machine:"
    flabel.add_theme_font_size_override("font_size", 13)
    filter_row.add_child(flabel)
    filter_btn = OptionButton.new()
    filter_btn.custom_minimum_size = Vector2(220, 28)
    filter_btn.item_selected.connect(_on_filter_changed)
    filter_row.add_child(filter_btn)
    search_box = LineEdit.new()
    search_box.placeholder_text = "search..."
    search_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    search_box.text_changed.connect(_on_search_changed)
    filter_row.add_child(search_box)
    sort_btn = OptionButton.new()
    sort_btn.custom_minimum_size = Vector2(150, 28)
    sort_btn.add_item("Sort: machine")
    sort_btn.add_item("Sort: name")
    sort_btn.add_item("Sort: time")
    sort_btn.item_selected.connect(_on_sort_changed)
    filter_row.add_child(sort_btn)

    scroll = ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    vb.add_child(scroll)
    list = VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 4)
    scroll.add_child(list)

    ui.visible = false
    _populate_filter()

func toggle() -> void:
    if open:
        close()
    else:
        show_panel()

func show_panel(filtered_machine: String = "") -> void:
    open = true
    ui.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if not filtered_machine.is_empty():
        _set_filter_machine(filtered_machine)
    refresh()

func close() -> void:
    open = false
    if ui != null:
        ui.visible = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _pretty_machine(m: String) -> String:
    return m.replace("_", " ").capitalize()

func _populate_filter() -> void:
    if filter_btn == null:
        return
    filter_btn.clear()
    filter_btn.add_item("All machines")
    filter_btn.set_item_metadata(0, "all")
    var machines: Dictionary = {}
    for id in _cdb().recipes:
        var m := str(_cdb().recipes[id].get("machine", ""))
        if not m.is_empty():
            machines[m] = true
    for r in BUILTIN_RECIPES:
        machines[str(r["machine"])] = true
    var ms := machines.keys()
    ms.sort_custom(func(a, b): return _pretty_machine(a) < _pretty_machine(b))
    for m in ms:
        filter_btn.add_item(_pretty_machine(m))
        filter_btn.set_item_metadata(filter_btn.item_count - 1, m)

func _set_filter_machine(machine: String) -> void:
    if filter_btn != null and filter_btn.item_count == 0:
        _populate_filter()
    _filter_machine = "all"
    if filter_btn != null:
        for i in range(filter_btn.item_count):
            if str(filter_btn.get_item_metadata(i)) == machine:
                filter_btn.select(i)
                _filter_machine = machine
                return
        filter_btn.select(0)

func _on_filter_changed(idx: int) -> void:
    _filter_machine = "all" if idx == 0 else str(filter_btn.get_item_metadata(idx))
    refresh()

func _on_sort_changed(idx: int) -> void:
    _sort_mode = idx
    refresh()

func _on_search_changed(_text: String) -> void:
    refresh()

func _matches(r: Dictionary, machine: String, id: String, search: String) -> bool:
    if _filter_machine != "all" and machine != _filter_machine:
        return false
    if search.is_empty():
        return true
    var hay: String = (str(r.get("name", id)) + " " + id + " " + machine).to_lower()
    for k in r.get("inputs", {}):
        hay += " " + str(k)
    for k in r.get("outputs", {}):
        hay += " " + str(k)
    return search in hay

func _sort_entries(a: Dictionary, b: Dictionary) -> bool:
    var ra: Dictionary = a["r"]
    var rb: Dictionary = b["r"]
    if _sort_mode == 1:
        return str(ra.get("name", "")).to_lower() < str(rb.get("name", "")).to_lower()
    if _sort_mode == 2:
        return float(ra.get("time_s", 0.0)) < float(rb.get("time_s", 0.0))
    var ma := _pretty_machine(str(ra.get("machine", "")))
    var mb := _pretty_machine(str(rb.get("machine", "")))
    if ma != mb:
        return ma < mb
    return str(ra.get("name", "")).to_lower() < str(rb.get("name", "")).to_lower()

func refresh() -> void:
    if list == null:
        return
    for c in list.get_children():
        list.remove_child(c)
        c.free()
    var search := search_box.text.strip_edges().to_lower() if search_box != null else ""
    var entries := []
    for id in _cdb().recipes:
        var r: Dictionary = _cdb().recipes[id]
        if _matches(r, str(r.get("machine", "")), id, search):
            entries.append({"id": id, "r": r})
    for r in BUILTIN_RECIPES:
        if _matches(r, str(r["machine"]), str(r["id"]), search):
            entries.append({"id": str(r["id"]), "r": r})
    entries.sort_custom(_sort_entries)
    if entries.is_empty():
        var empty := Label.new()
        empty.text = "No recipes for this machine yet." if _filter_machine != "all" else "No recipes match the search."
        empty.add_theme_font_size_override("font_size", 13)
        empty.add_theme_color_override("font_color", Color(0.6, 0.65, 0.72))
        list.add_child(empty)
    for e in entries:
        _add_recipe_row(str(e["id"]), e["r"])
    var footer := Label.new()
    footer.text = "%d recipes shown" % entries.size()
    footer.add_theme_font_size_override("font_size", 11)
    footer.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
    list.add_child(footer)

func _add_recipe_row(id: String, r: Dictionary) -> void:
    var row := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.06, 0.09, 0.12, 0.9)
    style.border_width_left = 1
    style.border_width_top = 1
    style.border_width_right = 1
    style.border_width_bottom = 1
    style.border_color = Color(0.3, 0.55, 0.7, 0.6)
    style.corner_radius_top_left = 6
    style.corner_radius_top_right = 6
    style.corner_radius_bottom_left = 6
    style.corner_radius_bottom_right = 6
    style.content_margin_left = 10
    style.content_margin_top = 6
    style.content_margin_right = 10
    style.content_margin_bottom = 6
    row.add_theme_stylebox_override("panel", style)
    row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 2)
    row.add_child(vb)

    var head := HBoxContainer.new()
    head.add_theme_constant_override("separation", 8)
    vb.add_child(head)
    var name_lbl := Label.new()
    name_lbl.text = str(r.get("name", id))
    name_lbl.add_theme_font_size_override("font_size", 14)
    name_lbl.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
    name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(name_lbl)
    var machine_lbl := Label.new()
    machine_lbl.text = str(r.get("machine", "")).replace("_", " ").capitalize()
    machine_lbl.add_theme_font_size_override("font_size", 11)
    machine_lbl.add_theme_color_override("font_color", Color(0.55, 0.75, 0.9))
    head.add_child(machine_lbl)

    var io := Label.new()
    var inputs := _fmt_items(r.get("inputs", {}))
    var outputs := _fmt_items(r.get("outputs", {}))
    io.text = "%s  →  %s" % [inputs, outputs]
    io.add_theme_font_size_override("font_size", 12)
    io.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
    io.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    vb.add_child(io)

    var meta := Label.new()
    meta.text = "time %.1fs  ·  %.0f kW" % [float(r.get("time_s", 0)), float(r.get("power_kw", 0))]
    meta.add_theme_font_size_override("font_size", 10)
    meta.add_theme_color_override("font_color", Color(0.5, 0.58, 0.66))
    vb.add_child(meta)

    list.add_child(row)

func _fmt_items(items: Dictionary) -> String:
    var parts := PackedStringArray()
    for mat in items:
        var mat_id := int(_cdb().MATERIAL_KEYS.get(str(mat), -1))
        var name := Materials.name_of(mat_id) if mat_id >= 0 else str(mat)
        parts.append("%d %s" % [int(items[mat]), name])
    return " + ".join(parts)
