extends RefCounted
class_name TechPanel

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
    ui.offset_left = -360.0
    ui.offset_top = -420.0
    ui.offset_right = 360.0
    ui.offset_bottom = 420.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.05, 0.08, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.55, 0.55, 0.9, 0.9)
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
    title.text = tr("UI_RESEARCH")
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.65, 0.75, 1.0))
    vb.add_child(title)
    var hint := Label.new()
    hint.text = "Spend research data / science packs to unlock machine tiers. J / Esc closes."
    hint.add_theme_font_size_override("font_size", 12)
    hint.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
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
    if list == null:
        return
    for c in list.get_children():
        c.queue_free()
    var tt := player.get_node_or_null("/root/TechTree")
    if tt == null:
        return
    var net: Node = player._network()
    var online: bool = net != null and net.is_online()
    for id in tt.techs:
        var t: Dictionary = tt.techs[id]
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 8)
        var col := VBoxContainer.new()
        col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        col.add_theme_constant_override("separation", 0)
        row.add_child(col)
        var name_lbl := Label.new()
        name_lbl.text = str(t.get("name", id))
        name_lbl.add_theme_font_size_override("font_size", 15)
        name_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0) if tt.is_unlocked(id) else Color(0.85, 0.85, 0.85))
        col.add_child(name_lbl)
        var desc := Label.new()
        desc.text = str(t.get("description", ""))
        desc.add_theme_font_size_override("font_size", 11)
        desc.add_theme_color_override("font_color", Color(0.55, 0.62, 0.7))
        desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        col.add_child(desc)
        var cost := _cost_text(t.get("cost", {}))
        if not cost.is_empty():
            var cost_lbl := Label.new()
            cost_lbl.text = "Cost: " + cost
            cost_lbl.add_theme_font_size_override("font_size", 11)
            cost_lbl.add_theme_color_override("font_color", Color(0.95, 0.8, 0.42))
            col.add_child(cost_lbl)
        var btn := Button.new()
        btn.custom_minimum_size = Vector2(110, 30)
        btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        if tt.is_unlocked(id):
            btn.text = tr("UI_UNLOCKED")
            btn.disabled = true
        elif online:
            btn.text = tr("UI_COOP_LOCKED")
            btn.disabled = true
        elif tt.can_research(id, player):
            btn.text = tr("UI_RESEARCH_BTN")
            btn.pressed.connect(_on_research.bind(id))
        else:
            btn.text = tr("UI_LOCKED")
            btn.disabled = true
        row.add_child(btn)
        list.add_child(row)

func _on_research(id: String) -> void:
    var tt := player.get_node_or_null("/root/TechTree")
    if tt == null:
        return
    if tt.research(id, player):
        refresh()

func _cost_text(cost: Dictionary) -> String:
    var parts := PackedStringArray()
    for key in cost:
        parts.append("%d %s" % [int(cost[key]), Materials.name_of(64 if str(key) == "research_data" else 65)])
    return ", ".join(parts)
