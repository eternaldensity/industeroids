extends RefCounted
class_name ContractPanel

const Materials = preload("res://game/factory/materials.gd")

var player: Node
var ui: PanelContainer
var list: VBoxContainer
var open: bool = false

func _init(p: Node) -> void:
    player = p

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
    ui.offset_left = -340.0
    ui.offset_top = -400.0
    ui.offset_right = 340.0
    ui.offset_bottom = 400.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.06, 0.05, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.4, 0.9, 0.6, 0.9)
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
    title.text = tr("UI_CONTRACTS")
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.45, 0.95, 0.65))
    vb.add_child(title)
    var hint := Label.new()
    hint.text = "Deliver converted cargo for credits. L / Esc closes."
    hint.add_theme_font_size_override("font_size", 12)
    hint.add_theme_color_override("font_color", Color(0.5, 0.65, 0.6))
    vb.add_child(hint)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    vb.add_child(scroll)
    list = VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 6)
    scroll.add_child(list)
    ui.visible = false

func toggle() -> void:
    if open:
        close()
    else:
        show_panel()

func show_panel() -> void:
    open = true
    ui.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    refresh()

func close() -> void:
    open = false
    if ui != null:
        ui.visible = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func refresh() -> void:
    for c in list.get_children():
        c.queue_free()
    var cm := player.get_node_or_null("/root/ContractManager")
    if cm == null:
        return
    var net: Node = player._network()
    var online: bool = net != null and net.is_online()
    for id in cm.contracts:
        var c: Dictionary = cm.contracts[id]
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 8)
        var col := VBoxContainer.new()
        col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        col.add_theme_constant_override("separation", 0)
        row.add_child(col)
        var name_lbl := Label.new()
        name_lbl.text = str(c.get("name", id))
        name_lbl.add_theme_font_size_override("font_size", 15)
        name_lbl.add_theme_color_override("font_color", Color(0.6, 0.95, 0.7))
        col.add_child(name_lbl)
        var desc := Label.new()
        desc.text = str(c.get("description", ""))
        desc.add_theme_font_size_override("font_size", 11)
        desc.add_theme_color_override("font_color", Color(0.55, 0.65, 0.6))
        desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        col.add_child(desc)
        var req := Label.new()
        req.text = "Deliver: " + _fmt_items(c.get("deliverables", {})) + "   ·   +%d cr" % int(c.get("reward", 0))
        req.add_theme_font_size_override("font_size", 11)
        req.add_theme_color_override("font_color", Color(0.9, 0.82, 0.45))
        col.add_child(req)
        var btn := Button.new()
        btn.custom_minimum_size = Vector2(110, 30)
        btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        if online:
            btn.text = tr("UI_COOP_LOCKED")
            btn.disabled = true
        elif not cm.can_deliver(id, player):
            btn.text = tr("UI_MISSING_CARGO")
            btn.disabled = true
        else:
            btn.text = tr("UI_DELIVER")
            btn.pressed.connect(_on_deliver.bind(id))
        row.add_child(btn)
        list.add_child(row)

func _on_deliver(id: String) -> void:
    var cm := player.get_node_or_null("/root/ContractManager")
    if cm != null and cm.deliver(id, player):
        refresh()

func _fmt_items(items: Dictionary) -> String:
    var parts := PackedStringArray()
    for key in items:
        var mat := int(ContentDB.MATERIAL_KEYS.get(str(key), -1))
        parts.append("%d %s" % [int(items[key]), Materials.name_of(mat) if mat >= 0 else str(key)])
    return ", ".join(parts)
