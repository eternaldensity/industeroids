extends RefCounted
class_name InventoryPanel

const Materials = preload("res://game/factory/materials.gd")

var player: Node
var inventory_ui: PanelContainer
var inventory_open: bool = false
var inv_capacity_bar: ProgressBar
var inv_capacity_label: Label
var inv_value_label: Label
var inv_slots: Dictionary = {}
var inv_fill_style: StyleBoxFlat
var inv_selected_mat: int = -1
var inv_selection_label: Label
var inv_jettison_one: Button
var inv_jettison_stack: Button
var inv_vent_rock: Button

func _init(p: Node) -> void:
    player = p

func setup() -> void:
    _create()
func _make_inventory_slot(mat: int) -> PanelContainer:
    var slot := PanelContainer.new()
    slot.custom_minimum_size = Vector2(190, 92)
    slot.tooltip_text = Materials.description_of(mat)
    var slot_style := StyleBoxFlat.new()
    slot_style.bg_color = Color(0.05, 0.075, 0.105, 0.92)
    slot_style.border_width_left = 1
    slot_style.border_width_top = 1
    slot_style.border_width_right = 1
    slot_style.border_width_bottom = 1
    var tint: Color = Materials.color_of(mat)
    slot_style.border_color = Color(tint.r, tint.g, tint.b, 0.35)
    slot_style.corner_radius_top_left = 6
    slot_style.corner_radius_top_right = 6
    slot_style.corner_radius_bottom_left = 6
    slot_style.corner_radius_bottom_right = 6
    slot_style.content_margin_left = 9
    slot_style.content_margin_top = 7
    slot_style.content_margin_right = 9
    slot_style.content_margin_bottom = 7
    slot.add_theme_stylebox_override("panel", slot_style)

    var hb := HBoxContainer.new()
    hb.add_theme_constant_override("separation", 9)
    slot.add_child(hb)

    var chip := Panel.new()
    chip.custom_minimum_size = Vector2(38, 38)
    chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    var chip_style := StyleBoxFlat.new()
    chip_style.bg_color = tint
    chip_style.corner_radius_top_left = 5
    chip_style.corner_radius_top_right = 5
    chip_style.corner_radius_bottom_left = 5
    chip_style.corner_radius_bottom_right = 5
    chip.add_theme_stylebox_override("panel", chip_style)
    hb.add_child(chip)

    var col := VBoxContainer.new()
    col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    col.add_theme_constant_override("separation", 0)
    hb.add_child(col)

    var name_label := Label.new()
    name_label.text = Materials.name_of(mat)
    name_label.add_theme_font_size_override("font_size", 13)
    name_label.add_theme_color_override("font_color", Color(0.78, 0.84, 0.9))
    col.add_child(name_label)

    var count_label := Label.new()
    count_label.text = "0 u"
    count_label.add_theme_font_size_override("font_size", 21)
    count_label.add_theme_color_override("font_color", tint.lightened(0.35))
    col.add_child(count_label)

    var value_label := Label.new()
    var price: int = Materials.sell_price(mat)
    if mat == player.MAT_BASALT or mat == player.MAT_REGOLITH:
        value_label.text = "inert · jettison"
    elif price > 0:
        value_label.text = "%d cr / u" % price
    else:
        value_label.text = "raw material"
    value_label.add_theme_font_size_override("font_size", 11)
    value_label.add_theme_color_override("font_color", Color(0.55, 0.64, 0.72))
    col.add_child(value_label)

    for child in [hb, chip, col, name_label, count_label, value_label]:
        child.mouse_filter = Control.MOUSE_FILTER_IGNORE
    slot.mouse_filter = Control.MOUSE_FILTER_STOP
    slot.gui_input.connect(_on_inv_slot_input.bind(mat))
    inv_slots[mat] = {"slot": slot, "count": count_label, "style": slot_style}
    return slot

func _create() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 12
    player.add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    inventory_ui = PanelContainer.new()
    inventory_ui.anchor_left = 0.5
    inventory_ui.anchor_top = 0.5
    inventory_ui.anchor_right = 0.5
    inventory_ui.anchor_bottom = 0.5
    inventory_ui.offset_left = -320.0
    inventory_ui.offset_top = -430.0
    inventory_ui.offset_right = 320.0
    inventory_ui.offset_bottom = 430.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.04, 0.06, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.35, 0.7, 0.9, 0.9)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 18
    style.content_margin_top = 14
    style.content_margin_right = 18
    style.content_margin_bottom = 14
    inventory_ui.add_theme_stylebox_override("panel", style)
    root.add_child(inventory_ui)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 9)
    inventory_ui.add_child(vb)

    var head := HBoxContainer.new()
    vb.add_child(head)
    var title := Label.new()
    title.text = tr("UI_INVENTORY")
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.72, 0.9, 1.0))
    head.add_child(title)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(spacer)
    inv_capacity_label = Label.new()
    inv_capacity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    inv_capacity_label.add_theme_font_size_override("font_size", 17)
    inv_capacity_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
    head.add_child(inv_capacity_label)
    var close_button := Button.new()
    close_button.text = "✕"
    close_button.tooltip_text = "Close inventory (I / Esc)"
    close_button.custom_minimum_size = Vector2(30, 26)
    close_button.pressed.connect(_close_inventory)
    head.add_child(close_button)

    inv_capacity_bar = ProgressBar.new()
    inv_capacity_bar.custom_minimum_size = Vector2(0, 18)
    inv_capacity_bar.max_value = player.cargo_cap()
    inv_capacity_bar.show_percentage = false
    var bar_bg := StyleBoxFlat.new()
    bar_bg.bg_color = Color(0.06, 0.09, 0.12, 0.95)
    bar_bg.corner_radius_top_left = 4
    bar_bg.corner_radius_top_right = 4
    bar_bg.corner_radius_bottom_left = 4
    bar_bg.corner_radius_bottom_right = 4
    inv_capacity_bar.add_theme_stylebox_override("background", bar_bg)
    inv_fill_style = StyleBoxFlat.new()
    inv_fill_style.bg_color = Color(0.25, 0.75, 0.95)
    inv_fill_style.corner_radius_top_left = 4
    inv_fill_style.corner_radius_top_right = 4
    inv_fill_style.corner_radius_bottom_left = 4
    inv_fill_style.corner_radius_bottom_right = 4
    inv_capacity_bar.add_theme_stylebox_override("fill", inv_fill_style)
    vb.add_child(inv_capacity_bar)

    inv_value_label = Label.new()
    inv_value_label.add_theme_font_size_override("font_size", 13)
    inv_value_label.add_theme_color_override("font_color", Color(0.95, 0.8, 0.42))
    vb.add_child(inv_value_label)

    var manifest := Label.new()
    manifest.text = tr("UI_MANIFEST")
    manifest.add_theme_font_size_override("font_size", 12)
    manifest.add_theme_color_override("font_color", Color(0.5, 0.62, 0.72))
    vb.add_child(manifest)

    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(0, 360)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    vb.add_child(scroll)
    var grid := GridContainer.new()
    grid.columns = 3
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    scroll.add_child(grid)
    for mat in player.INVENTORY_MATS:
        grid.add_child(_make_inventory_slot(mat))

    var action_row := HBoxContainer.new()
    action_row.add_theme_constant_override("separation", 6)
    inv_selection_label = Label.new()
    inv_selection_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inv_selection_label.add_theme_font_size_override("font_size", 12)
    inv_selection_label.add_theme_color_override("font_color", Color(0.78, 0.84, 0.9))
    action_row.add_child(inv_selection_label)
    inv_jettison_one = Button.new()
    inv_jettison_one.text = tr("UI_JETTISON_1")
    inv_jettison_one.tooltip_text = "Permanently vent one unit of the selected cargo"
    inv_jettison_one.custom_minimum_size = Vector2(94, 28)
    inv_jettison_one.pressed.connect(_on_jettison_one)
    action_row.add_child(inv_jettison_one)
    inv_jettison_stack = Button.new()
    inv_jettison_stack.text = tr("UI_JETTISON_STACK")
    inv_jettison_stack.tooltip_text = "Permanently vent the selected stack"
    inv_jettison_stack.custom_minimum_size = Vector2(118, 28)
    inv_jettison_stack.pressed.connect(_on_jettison_stack)
    action_row.add_child(inv_jettison_stack)
    inv_vent_rock = Button.new()
    inv_vent_rock.text = tr("UI_VENT_ROCK")
    inv_vent_rock.tooltip_text = "Dump all basalt and regolith to free cargo space"
    inv_vent_rock.custom_minimum_size = Vector2(108, 28)
    inv_vent_rock.pressed.connect(_on_vent_rock)
    action_row.add_child(inv_vent_rock)
    vb.add_child(action_row)

    var foot := Label.new()
    foot.text = "Click a slot to select  ·  I / Esc close  ·  E at a machine deposits / collects"
    foot.add_theme_font_size_override("font_size", 12)
    foot.add_theme_color_override("font_color", Color(0.52, 0.62, 0.7))
    vb.add_child(foot)

    inventory_ui.visible = false
    _refresh_inventory()

func _refresh_inventory() -> void:
    if inventory_ui == null:
        return
    inv_capacity_bar.max_value = player.cargo_cap()
    inv_capacity_bar.value = player.cargo_units
    var full: bool = player.cargo_units >= player.cargo_cap()
    inv_capacity_label.text = "%d / %d u%s" % [player.cargo_units, player.cargo_cap(), "  FULL" if full else ""]
    var value := 0
    var types := 0
    for mat in player.INVENTORY_MATS:
        var n: int = int(player.cargo.get(mat, 0))
        if n > 0:
            types += 1
        value += n * Materials.sell_price(mat)
        var slot: Dictionary = inv_slots.get(mat, {})
        if slot.is_empty():
            continue
        var count_label: Label = slot["count"]
        count_label.text = "%d u" % n
        var panel: PanelContainer = slot["slot"]
        panel.modulate = Color(1, 1, 1, 1) if n > 0 else Color(0.62, 0.68, 0.74, 0.55)
    inv_value_label.text = "Manifest value: %d cr   ·   %d item types" % [value, types]
    var ratio := float(player.cargo_units) / float(player.cargo_cap())
    if ratio >= 0.999:
        inv_fill_style.bg_color = Color(0.9, 0.3, 0.25)
    elif ratio >= 0.8:
        inv_fill_style.bg_color = Color(0.95, 0.7, 0.25)
    else:
        inv_fill_style.bg_color = Color(0.25, 0.75, 0.95)
    _update_inv_selection_style()
    _update_inv_actions()

func _on_inv_slot_input(event: InputEvent, mat: int) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        inv_selected_mat = mat
        _update_inv_selection_style()
        _update_inv_actions()

func _update_inv_selection_style() -> void:
    for mat in inv_slots:
        var slot: Dictionary = inv_slots[mat]
        var style: StyleBoxFlat = slot.get("style")
        if style == null:
            continue
        var selected := int(mat) == inv_selected_mat
        var width := 2 if selected else 1
        style.border_width_left = width
        style.border_width_top = width
        style.border_width_right = width
        style.border_width_bottom = width
        var tint: Color = Materials.color_of(int(mat))
        style.border_color = Color(tint.r, tint.g, tint.b, 0.95 if selected else 0.35)

func _update_inv_actions() -> void:
    if inv_selection_label == null:
        return
    var n: int = int(player.cargo.get(inv_selected_mat, 0)) if inv_selected_mat >= 0 else 0
    if inv_selected_mat < 0:
        inv_selection_label.text = "Select a cargo slot to jettison units."
    elif n <= 0:
        inv_selection_label.text = "Selected: %s (empty)" % Materials.name_of(inv_selected_mat)
    else:
        inv_selection_label.text = "Selected: %d %s" % [n, Materials.name_of(inv_selected_mat)]
    inv_jettison_one.disabled = n <= 0
    inv_jettison_stack.disabled = n <= 0
    inv_vent_rock.disabled = int(player.cargo.get(player.MAT_BASALT, 0)) + int(player.cargo.get(player.MAT_REGOLITH, 0)) <= 0

func _jettison_selected(amount: int) -> void:
    if inv_selected_mat < 0:
        return
    var have: int = int(player.cargo.get(inv_selected_mat, 0))
    if have <= 0:
        player._flash("Nothing to jettison")
        return
    amount = clampi(amount, 1, have)
    var net: Node = player._network()
    if net != null and net.is_client():
        net.request_jettison({inv_selected_mat: amount}, player.cargo.duplicate(), player.cargo_units)
    player.cargo[inv_selected_mat] = have - amount
    if player.cargo[inv_selected_mat] <= 0:
        player.cargo.erase(inv_selected_mat)
    player.cargo_units -= amount
    player._update_player.cargo_label()
    player._flash("Jettisoned %d %s" % [amount, Materials.name_of(inv_selected_mat)])

func _on_jettison_one() -> void:
    _jettison_selected(1)

func _on_jettison_stack() -> void:
    _jettison_selected(int(player.cargo.get(inv_selected_mat, 0)))

func _on_vent_rock() -> void:
    var items := {}
    var before: Dictionary = player.cargo.duplicate()
    var units_before: int = player.cargo_units
    var removed := 0
    for mat in [player.MAT_BASALT, player.MAT_REGOLITH]:
        var n: int = int(player.cargo.get(mat, 0))
        if n > 0:
            items[mat] = n
            player.cargo.erase(mat)
            player.cargo_units -= n
            removed += n
    if removed <= 0:
        player._flash("No rock to vent")
        return
    var net: Node = player._network()
    if net != null and net.is_client():
        net.request_jettison(items, before, units_before)
    player._update_player.cargo_label()
    player._flash("Vented %d units of rock" % removed)

func _toggle_inventory() -> void:
    if player.inventory_open:
        _close_inventory()
    else:
        _open_inventory()

func _open_inventory() -> void:
    if player.coop_open:
        player._close_coop_panel()
    if player.claim_open:
        player._close_claim_board()
    if player.terminal_open:
        player._close_terminal()
    if player.build_mode:
        player.build_mode = false
        if player.hologram != null:
            player.hologram.visible = false
    player.inventory_open = true
    player.velocity = Vector3.ZERO
    inventory_ui.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    _refresh_inventory()

func _close_inventory() -> void:
    player.inventory_open = false
    if inventory_ui != null:
        inventory_ui.visible = false
    if not player.terminal_open:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
