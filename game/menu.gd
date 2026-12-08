extends Control

# Title menu with save-slot management. Sets SaveManager.pending_action and
# switches to the game scene; Boot applies the action once the world is ready.

const SLOT_COUNT := 3

var slots_box: VBoxContainer
var new_game_btn: Button
var slots: Array = []
var confirm_new: bool = false
var confirm_delete: int = -1

func _ready() -> void:
    # Dedicated host/join runs skip the menu.
    for arg in OS.get_cmdline_user_args():
        if arg == "--host" or arg.begins_with("--host=") or arg.begins_with("--join="):
            get_tree().call_deferred("change_scene_to_file", "res://game/main.tscn")
            return
    _build_ui()
    _refresh()

func _build_ui() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.02, 0.03, 0.05)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(bg)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(760, 0)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.06, 0.09, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.85, 0.65, 0.25, 0.9)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 32
    style.content_margin_top = 24
    style.content_margin_right = 32
    style.content_margin_bottom = 24
    panel.add_theme_stylebox_override("panel", style)
    center.add_child(panel)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 12)
    panel.add_child(vb)

    var title := Label.new()
    title.text = "INDUSTEROIDS"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 52)
    title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.38))
    vb.add_child(title)

    var tagline := Label.new()
    tagline.text = "A finite rock. An infinite factory."
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_font_size_override("font_size", 18)
    tagline.add_theme_color_override("font_color", Color(0.72, 0.88, 1.0))
    vb.add_child(tagline)

    var premise := Label.new()
    premise.text = "Charter work in the Nyx Belt: hollow a finite asteroid, anchor machines into the rock, and turn ore into something worth shipping. Every tonne you cut changes its mass and spin. File your charter, keep the claim running, and move on to richer rock."
    premise.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    premise.add_theme_font_size_override("font_size", 14)
    premise.add_theme_color_override("font_color", Color(0.68, 0.74, 0.82))
    vb.add_child(premise)

    vb.add_child(HSeparator.new())

    var slots_title := Label.new()
    slots_title.text = "SAVE SLOTS"
    slots_title.add_theme_font_size_override("font_size", 12)
    slots_title.add_theme_color_override("font_color", Color(0.55, 0.7, 0.82))
    vb.add_child(slots_title)

    slots_box = VBoxContainer.new()
    slots_box.add_theme_constant_override("separation", 6)
    vb.add_child(slots_box)

    vb.add_child(HSeparator.new())

    var buttons := HBoxContainer.new()
    buttons.add_theme_constant_override("separation", 10)
    vb.add_child(buttons)
    new_game_btn = Button.new()
    new_game_btn.custom_minimum_size = Vector2(240, 42)
    new_game_btn.text = "NEW GAME"
    new_game_btn.pressed.connect(_new_game)
    buttons.add_child(new_game_btn)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    buttons.add_child(spacer)
    var quit := Button.new()
    quit.custom_minimum_size = Vector2(140, 42)
    quit.text = "QUIT"
    quit.pressed.connect(func(): get_tree().quit())
    buttons.add_child(quit)

    var foot := Label.new()
    foot.text = "In game: F1 controls · M claims · R recipes · F5/F9 save/load"
    foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    foot.add_theme_font_size_override("font_size", 11)
    foot.add_theme_color_override("font_color", Color(0.45, 0.55, 0.65))
    vb.add_child(foot)

func _refresh() -> void:
    confirm_delete = -1
    confirm_new = false
    new_game_btn.text = "NEW GAME"
    var sm := get_node_or_null("/root/SaveManager")
    slots = sm.get_slots() if sm != null else []
    for c in slots_box.get_children():
        slots_box.remove_child(c)
        c.free()
    for entry in slots:
        var s: Dictionary = entry
        slots_box.add_child(_make_slot_row(s))

func _make_slot_row(s: Dictionary) -> Control:
    var row := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.05, 0.075, 0.105, 0.92)
    style.border_width_left = 1
    style.border_width_top = 1
    style.border_width_right = 1
    style.border_width_bottom = 1
    style.border_color = Color(0.3, 0.4, 0.5, 0.6)
    style.corner_radius_top_left = 6
    style.corner_radius_top_right = 6
    style.corner_radius_bottom_left = 6
    style.corner_radius_bottom_right = 6
    style.content_margin_left = 10
    style.content_margin_top = 6
    style.content_margin_right = 10
    style.content_margin_bottom = 6
    row.add_theme_stylebox_override("panel", style)
    var hb := HBoxContainer.new()
    hb.add_theme_constant_override("separation", 10)
    row.add_child(hb)
    var info := VBoxContainer.new()
    info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    info.add_theme_constant_override("separation", 0)
    hb.add_child(info)
    var slot := int(s.get("slot", 1))
    var head := Label.new()
    head.text = "SLOT %d" % slot
    head.add_theme_font_size_override("font_size", 15)
    head.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
    info.add_child(head)
    var meta := Label.new()
    meta.text = _meta_text(s.get("meta", {}))
    meta.add_theme_font_size_override("font_size", 12)
    meta.add_theme_color_override("font_color", Color(0.6, 0.72, 0.82) if s.get("exists") else Color(0.42, 0.48, 0.55))
    info.add_child(meta)
    var exists := bool(s.get("exists", false))
    var load_btn := Button.new()
    load_btn.text = "Load"
    load_btn.custom_minimum_size = Vector2(90, 32)
    load_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    load_btn.disabled = not exists
    load_btn.pressed.connect(_load_slot.bind(slot))
    hb.add_child(load_btn)
    var del_btn := Button.new()
    del_btn.text = "Delete"
    del_btn.custom_minimum_size = Vector2(90, 32)
    del_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    del_btn.disabled = not exists
    del_btn.pressed.connect(_delete_slot.bind(slot, del_btn))
    hb.add_child(del_btn)
    return row

func _meta_text(meta: Dictionary) -> String:
    if meta.is_empty():
        return "Empty"
    var when := str(meta.get("saved_at", "")).replace("T", " ")
    if when.length() > 16:
        when = when.substr(0, 16)
    return "%s  ·  %d cr  ·  License %s  ·  %d marks  ·  %s" % [
        str(meta.get("claim", "?")), int(meta.get("credits", 0)),
        str(meta.get("license", "D")), int(meta.get("marks", 0)), when]

func _new_game() -> void:
    var target := 1
    var occupied := false
    for entry in slots:
        var s: Dictionary = entry
        if not bool(s.get("exists", false)):
            target = int(s.get("slot", 1))
            occupied = false
            break
        occupied = true
    if occupied:
        target = 1
        if not confirm_new:
            confirm_new = true
            new_game_btn.text = "SLOT 1 IS FULL - CLICK AGAIN TO OVERWRITE"
            return
    _start_game({"type": "new", "slot": target})

func _load_slot(slot: int) -> void:
    _start_game({"type": "load", "slot": slot})

func _delete_slot(slot: int, btn: Button) -> void:
    if confirm_delete != slot:
        confirm_delete = slot
        btn.text = "Confirm"
        return
    var sm := get_node_or_null("/root/SaveManager")
    if sm != null:
        sm.delete_slot(slot)
    _refresh()

func _start_game(action: Dictionary) -> void:
    var sm := get_node_or_null("/root/SaveManager")
    if sm != null:
        sm.current_slot = int(action.get("slot", 1))
        sm.pending_action = action
    var cm := get_node_or_null("/root/ClaimManager")
    if cm != null:
        cm.suppress_autostart = str(action.get("type", "")) == "load"
    get_tree().change_scene_to_file("res://game/main.tscn")
