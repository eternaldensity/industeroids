extends RefCounted
class_name BlueprintPanel

var player: Node
var list: VBoxContainer
var ui: PanelContainer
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
    ui.offset_top = -400.0
    ui.offset_right = 360.0
    ui.offset_bottom = 400.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.05, 0.08, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.4, 0.9, 0.5, 0.9)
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
    title.text = "BLUEPRINTS"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.5, 0.95, 0.6))
    vb.add_child(title)
    var hint := Label.new()
    hint.text = "P in build mode captures. Place from inventory. L? no — P toggles capture. Esc closes."
    hint.add_theme_font_size_override("font_size", 11)
    hint.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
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
    var bm := player.get_node_or_null("/root/BlueprintManager")
    if bm == null:
        return
    for bp in bm.get_all():
        var row := PanelContainer.new()
        var style := StyleBoxFlat.new()
        style.bg_color = Color(0.06, 0.09, 0.12, 0.9)
        style.border_width_left = 1
        style.border_width_top = 1
        style.border_width_right = 1
        style.border_width_bottom = 1
        style.border_color = Color(0.35, 0.7, 0.45, 0.6)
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
        name_lbl.text = str(bp.get("name", "?"))
        name_lbl.add_theme_font_size_override("font_size", 15)
        name_lbl.add_theme_color_override("font_color", Color(0.6, 0.95, 0.7))
        name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        head.add_child(name_lbl)
        var ver_lbl := Label.new()
        ver_lbl.text = "v%d" % int(bp.get("current_version", 1))
        ver_lbl.add_theme_font_size_override("font_size", 12)
        ver_lbl.add_theme_color_override("font_color", Color(0.5, 0.7, 0.9))
        head.add_child(ver_lbl)
        var machines: Array = bm.current_machines(bp)
        var types := {}
        for m in machines:
            var t := str(m.get("type", "machine"))
            types[t] = int(types.get(t, 0)) + 1
        var parts := PackedStringArray()
        for t in types:
            parts.append("%d× %s" % [types[t], t.capitalize()])
        var info := Label.new()
        info.text = "%d machines  ·  %d cr  ·  %s" % [machines.size(), int(bp.get("versions", [{}])[0].get("cost", 0)), ", ".join(parts)]
        info.add_theme_font_size_override("font_size", 11)
        info.add_theme_color_override("font_color", Color(0.7, 0.78, 0.85))
        info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        vb.add_child(info)
        # Version history
        var versions: Array = bp.get("versions", [])
        if versions.size() > 1:
            var vh := Label.new()
            var vparts := PackedStringArray()
            for v in versions:
                vparts.append("v%d" % int(v.get("version", 0)))
            vh.text = "Versions: " + " → ".join(vparts)
            vh.add_theme_font_size_override("font_size", 10)
            vh.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
            vb.add_child(vh)
        # Instances
        var insts: Array = bm.get_instances(str(bp.get("id", "")))
        if insts.size() > 0:
            var il := Label.new()
            il.text = "%d instance(s) placed" % insts.size()
            il.add_theme_font_size_override("font_size", 10)
            il.add_theme_color_override("font_color", Color(0.55, 0.7, 0.6))
            vb.add_child(il)
            var upgrade_btn := Button.new()
            upgrade_btn.text = "Upgrade all to v%d" % int(bp.get("current_version", 1))
            upgrade_btn.custom_minimum_size = Vector2(160, 26)
            upgrade_btn.pressed.connect(_on_upgrade_all.bind(str(bp.get("id", "")), int(bp.get("current_version", 1))))
            row.add_child(upgrade_btn)
        var place_btn := Button.new()
        place_btn.text = "Place"
        place_btn.custom_minimum_size = Vector2(80, 26)
        place_btn.pressed.connect(_on_place.bind(str(bp.get("id", ""))))
        row.add_child(place_btn)
        list.add_child(row)

func _on_place(bp_id: String) -> void:
    if player.blueprint_ctrl != null:
        player.blueprint_ctrl.enter_placement_mode(bp_id)
        close()

func _on_upgrade_all(bp_id: String, version: int) -> void:
    var bm := player.get_node_or_null("/root/BlueprintManager")
    if bm == null:
        return
    var insts: Array = bm.get_instances(bp_id)
    var total_added := 0
    for inst in insts:
        var iid := int(inst.get("instance_id", -1))
        var res: Dictionary = bm.upgrade_instance(iid, version)
        total_added += int(res.get("added", 0))
    player._flash("Upgraded %d instance(s), +%d machines" % [insts.size(), total_added])
    refresh()
