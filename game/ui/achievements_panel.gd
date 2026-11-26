extends RefCounted
class_name AchievementsPanel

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
    ui.offset_left = -320.0
    ui.offset_top = -380.0
    ui.offset_right = 320.0
    ui.offset_bottom = 380.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.04, 0.07, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.9, 0.75, 0.35, 0.9)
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
    title.text = tr("UI_ACHIEVEMENTS")
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
    vb.add_child(title)
    var hint := Label.new()
    hint.text = "K / Esc closes."
    hint.add_theme_font_size_override("font_size", 12)
    hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.68))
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
    var ach := player.get_node_or_null("/root/Achievements")
    if ach == null:
        return
    for id in ach.definitions:
        var def: Dictionary = ach.definitions[id]
        var row := HBoxContainer.new()
        var mark := Label.new()
        mark.text = "★" if ach.unlocked.has(id) else "☆"
        mark.add_theme_font_size_override("font_size", 18)
        mark.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35) if ach.unlocked.has(id) else Color(0.4, 0.45, 0.52))
        row.add_child(mark)
        var col := VBoxContainer.new()
        col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        col.add_theme_constant_override("separation", 0)
        row.add_child(col)
        var name_lbl := Label.new()
        name_lbl.text = str(def.get("name", id))
        name_lbl.add_theme_font_size_override("font_size", 15)
        name_lbl.add_theme_color_override("font_color", Color(0.9, 0.9, 0.95) if ach.unlocked.has(id) else Color(0.7, 0.72, 0.78))
        col.add_child(name_lbl)
        var desc := Label.new()
        desc.text = str(def.get("description", ""))
        desc.add_theme_font_size_override("font_size", 11)
        desc.add_theme_color_override("font_color", Color(0.55, 0.6, 0.68))
        col.add_child(desc)
        list.add_child(row)
