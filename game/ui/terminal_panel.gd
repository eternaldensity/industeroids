extends RefCounted
class_name TerminalPanel

var player: Node
var terminal_ui: PanelContainer
var terminal_info: Label
var terminal_contract_button: Button
var terminal_forge_button: Button
var terminal_sell_rows: Dictionary = {}
var terminal_electronics_button: Button
var terminal_alloy_button: Button
var terminal_systems_button: Button
var terminal_research_button: Button
var terminal_energy_button: Button
var terminal_open: bool = false

func _init(p: Node) -> void:
    player = p

func setup() -> void:
    _create_terminal_ui()

const Materials = preload("res://game/factory/materials.gd")

func _create_terminal_ui() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 10
    player.add_child(canvas)
    terminal_ui = PanelContainer.new()
    terminal_ui.anchor_left = 0.5
    terminal_ui.anchor_top = 0.5
    terminal_ui.anchor_right = 0.5
    terminal_ui.anchor_bottom = 0.5
    terminal_ui.offset_left = -300.0
    terminal_ui.offset_top = -400.0
    terminal_ui.offset_right = 300.0
    terminal_ui.offset_bottom = 400.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.05, 0.08, 0.985)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.2, 0.9, 0.7, 0.9)
    style.corner_radius_top_left = 8
    style.corner_radius_top_right = 8
    style.corner_radius_bottom_left = 8
    style.corner_radius_bottom_right = 8
    style.content_margin_left = 16
    style.content_margin_top = 12
    style.content_margin_right = 16
    style.content_margin_bottom = 12
    terminal_ui.add_theme_stylebox_override("panel", style)
    canvas.add_child(terminal_ui)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 8)
    terminal_ui.add_child(vb)
    var title := Label.new()
    title.text = tr("UI_TERMINAL")
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.3, 0.95, 0.75))
    vb.add_child(title)
    terminal_info = Label.new()
    terminal_info.add_theme_font_size_override("font_size", 14)
    vb.add_child(terminal_info)
    var sell_header := Label.new()
    sell_header.text = tr("UI_SELL_CARGO")
    sell_header.add_theme_font_size_override("font_size", 12)
    sell_header.add_theme_color_override("font_color", Color(0.5, 0.7, 0.8))
    vb.add_child(sell_header)
    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(0, 250)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    vb.add_child(scroll)
    var sell_list := VBoxContainer.new()
    sell_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(sell_list)
    for mat in player.SELLABLE_MATS:
        sell_list.add_child(_make_terminal_sell_row(mat))
    var buy_note := Label.new()
    buy_note.text = "Raw ore and rock have no buyer. Use the suit manifest (I) to jettison rock."
    buy_note.add_theme_font_size_override("font_size", 11)
    buy_note.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
    vb.add_child(buy_note)
    terminal_contract_button = Button.new()
    terminal_contract_button.text = "Deliver charter contract"
    terminal_contract_button.pressed.connect(player._on_deliver_contract)
    vb.add_child(terminal_contract_button)
    terminal_forge_button = Button.new()
    terminal_forge_button.text = "Cold Forge contract"
    terminal_forge_button.pressed.connect(player._on_deliver_forge_contract)
    vb.add_child(terminal_forge_button)
    terminal_electronics_button = Button.new()
    terminal_electronics_button.text = "Electronics contract"
    terminal_electronics_button.pressed.connect(player._on_deliver_electronics_contract)
    vb.add_child(terminal_electronics_button)
    terminal_alloy_button = Button.new()
    terminal_alloy_button.text = "Alloy contract"
    terminal_alloy_button.pressed.connect(player._on_deliver_alloy_contract)
    vb.add_child(terminal_alloy_button)
    terminal_systems_button = Button.new()
    terminal_systems_button.text = "Systems contract"
    terminal_systems_button.pressed.connect(player._on_deliver_systems_contract)
    vb.add_child(terminal_systems_button)
    terminal_research_button = Button.new()
    terminal_research_button.text = "Research contract"
    terminal_research_button.pressed.connect(player._on_deliver_research_contract)
    vb.add_child(terminal_research_button)
    terminal_energy_button = Button.new()
    terminal_energy_button.text = "Energy contract"
    terminal_energy_button.pressed.connect(player._on_deliver_energy_contract)
    vb.add_child(terminal_energy_button)
    var buy := Button.new()
    buy.text = "Buy demolition charge  (%d cr)" % player.CHARGE_COST
    buy.pressed.connect(player._on_buy_charge)
    vb.add_child(buy)
    var up := Button.new()
    up.text = "Upgrade drill  (%d cr)" % player.DRILL_UPGRADE_COST
    up.pressed.connect(player._on_upgrade)
    vb.add_child(up)
    var close := Button.new()
    close.text = "Close  (T)"
    close.pressed.connect(player._close_terminal)
    vb.add_child(close)
    terminal_ui.visible = false

func _close_terminal() -> void:
    terminal_open = false
    if terminal_ui != null:
        terminal_ui.visible = false
    if player != null:
        player.terminal_open = false
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _make_terminal_sell_row(mat: int) -> HBoxContainer:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 6)
    var name_label := Label.new()
    name_label.text = Materials.name_of(mat).capitalize()
    name_label.custom_minimum_size = Vector2(132, 0)
    name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name_label.add_theme_font_size_override("font_size", 14)
    row.add_child(name_label)
    var units_label := Label.new()
    units_label.custom_minimum_size = Vector2(52, 0)
    units_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    units_label.add_theme_font_size_override("font_size", 14)
    row.add_child(units_label)
    var price_label := Label.new()
    price_label.text = "%d cr/u" % Materials.sell_price(mat)
    price_label.custom_minimum_size = Vector2(62, 0)
    price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    price_label.add_theme_font_size_override("font_size", 12)
    price_label.add_theme_color_override("font_color", Color(0.85, 0.75, 0.4))
    row.add_child(price_label)
    var spin := SpinBox.new()
    spin.min_value = 1
    spin.max_value = 1
    spin.step = 1
    spin.value = 1
    spin.custom_minimum_size = Vector2(78, 26)
    spin.tooltip_text = "Quantity to sell"
    row.add_child(spin)
    var sell := Button.new()
    sell.text = "Sell"
    sell.custom_minimum_size = Vector2(58, 26)
    sell.pressed.connect(player._on_sell_material.bind(mat, spin))
    row.add_child(sell)
    var all := Button.new()
    all.text = "All"
    all.custom_minimum_size = Vector2(44, 26)
    all.pressed.connect(player._on_sell_all.bind(mat, spin))
    row.add_child(all)
    terminal_sell_rows[mat] = {
        "row": row,
        "units": units_label,
        "spin": spin,
        "sell": sell,
        "all": all,
    }
    return row

