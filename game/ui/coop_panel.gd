extends RefCounted
class_name CoopPanel

var player: Node

func _init(p: Node) -> void:
    player = p

func setup() -> void:
    _create_coop_ui_inner()

func _create_coop_ui_inner() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 14
    player.add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    player.coop_ui = PanelContainer.new()
    player.coop_ui.anchor_left = 0.5
    player.coop_ui.anchor_top = 0.5
    player.coop_ui.anchor_right = 0.5
    player.coop_ui.anchor_bottom = 0.5
    player.coop_ui.offset_left = -290.0
    player.coop_ui.offset_top = -170.0
    player.coop_ui.offset_right = 290.0
    player.coop_ui.offset_bottom = 170.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.04, 0.06, 0.985)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.35, 0.75, 0.95, 0.9)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 18
    style.content_margin_top = 14
    style.content_margin_right = 18
    style.content_margin_bottom = 14
    player.coop_ui.add_theme_stylebox_override("panel", style)
    root.add_child(player.coop_ui)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 10)
    player.coop_ui.add_child(vb)
    var title := Label.new()
    title.text = tr("UI_CREW")
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
    vb.add_child(title)
    player.coop_status_label = Label.new()
    player.coop_status_label.add_theme_font_size_override("font_size", 15)
    player.coop_status_label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.55))
    vb.add_child(player.coop_status_label)
    var info := Label.new()
    info.text = "Host a session or join a LAN/loopback host. World edits and machines are host-authoritative; players keep their own cargo and credits."
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info.add_theme_font_size_override("font_size", 12)
    info.add_theme_color_override("font_color", Color(0.55, 0.65, 0.75))
    vb.add_child(info)
    var ip_row := HBoxContainer.new()
    ip_row.add_theme_constant_override("separation", 8)
    vb.add_child(ip_row)
    var ip_label := Label.new()
    ip_label.text = "Host IP"
    ip_label.custom_minimum_size = Vector2(70, 0)
    ip_row.add_child(ip_label)
    player.coop_ip = LineEdit.new()
    player.coop_ip.text = "127.0.0.1"
    player.coop_ip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ip_row.add_child(player.coop_ip)
    var port_label := Label.new()
    port_label.text = "7777"
    port_label.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
    ip_row.add_child(port_label)

    var buttons := HBoxContainer.new()
    buttons.add_theme_constant_override("separation", 8)
    vb.add_child(buttons)
    player.coop_host_button = Button.new()
    player.coop_host_button.text = tr("UI_HOST")
    player.coop_host_button.custom_minimum_size = Vector2(100, 34)
    player.coop_host_button.pressed.connect(player._on_host_pressed)
    buttons.add_child(player.coop_host_button)
    player.coop_join_button = Button.new()
    player.coop_join_button.text = tr("UI_JOIN")
    player.coop_join_button.custom_minimum_size = Vector2(100, 34)
    player.coop_join_button.pressed.connect(player._on_join_pressed)
    buttons.add_child(player.coop_join_button)
    player.coop_leave_button = Button.new()
    player.coop_leave_button.text = tr("UI_LEAVE")
    player.coop_leave_button.custom_minimum_size = Vector2(100, 34)
    player.coop_leave_button.pressed.connect(player._on_leave_pressed)
    buttons.add_child(player.coop_leave_button)
    var close := Button.new()
    close.text = tr("UI_CLOSE")
    close.custom_minimum_size = Vector2(100, 34)
    close.pressed.connect(player._close_coop_panel)
    buttons.add_child(close)
    var foot := Label.new()
    foot.text = "Remote players are shown as colored prospectors. Press C / Esc to close."
    foot.add_theme_font_size_override("font_size", 12)
    foot.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
    vb.add_child(foot)
    player.coop_ui.visible = false
    refresh()

func refresh() -> void:
    if player.coop_ui == null:
        return
    var net: Node = player._network()
    if net == null:
        player.coop_status_label.text = "Network manager unavailable"
        return
    player.coop_status_label.text = net.status
    var online: bool = net.is_online()
    player.coop_host_button.disabled = online
    player.coop_join_button.disabled = online
    player.coop_leave_button.disabled = not online
    player.coop_ip.editable = not online

