extends RefCounted
class_name ClaimBoardPanel

var player: Node

func _init(p: Node) -> void:
    player = p

func setup() -> void:
    _create_claim_board_ui_inner()

func _create_claim_board_ui_inner() -> void:
    var cm: Node = player._claim_manager()
    if cm == null:
        return
    var canvas := CanvasLayer.new()
    canvas.layer = 13
    player.add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    player.claim_board_ui = PanelContainer.new()
    player.claim_board_ui.anchor_left = 0.5
    player.claim_board_ui.anchor_top = 0.5
    player.claim_board_ui.anchor_right = 0.5
    player.claim_board_ui.anchor_bottom = 0.5
    player.claim_board_ui.offset_left = -400.0
    player.claim_board_ui.offset_top = -270.0
    player.claim_board_ui.offset_right = 400.0
    player.claim_board_ui.offset_bottom = 270.0
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.04, 0.06, 0.985)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.85, 0.65, 0.25, 0.9)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 20
    style.content_margin_top = 16
    style.content_margin_right = 20
    style.content_margin_bottom = 16
    player.claim_board_ui.add_theme_stylebox_override("panel", style)
    root.add_child(player.claim_board_ui)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 10)
    player.claim_board_ui.add_child(vb)

    var head := HBoxContainer.new()
    vb.add_child(head)
    var title := Label.new()
    title.text = tr("UI_CLAIM_BOARD")
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.95, 0.78, 0.35))
    head.add_child(title)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(spacer)
    player.claim_credits_label = Label.new()
    player.claim_credits_label.add_theme_font_size_override("font_size", 16)
    player.claim_credits_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
    head.add_child(player.claim_credits_label)

    var subtitle := Label.new()
    subtitle.text = "Persistent claims: voxel edits, machines, and your return point survive travel."
    subtitle.add_theme_font_size_override("font_size", 12)
    subtitle.add_theme_color_override("font_color", Color(0.55, 0.65, 0.75))
    vb.add_child(subtitle)

    player.claim_license_button = Button.new()
    player.claim_license_button.custom_minimum_size = Vector2(0, 32)
    player.claim_license_button.pressed.connect(player._on_upgrade_license)
    vb.add_child(player.claim_license_button)

    for id in cm.get_order():
        var row := PanelContainer.new()
        var row_style := StyleBoxFlat.new()
        row_style.bg_color = Color(0.05, 0.075, 0.105, 0.92)
        row_style.border_width_left = 1
        row_style.border_width_top = 1
        row_style.border_width_right = 1
        row_style.border_width_bottom = 1
        row_style.border_color = Color(0.35, 0.45, 0.55, 0.5)
        row_style.corner_radius_top_left = 6
        row_style.corner_radius_top_right = 6
        row_style.corner_radius_bottom_left = 6
        row_style.corner_radius_bottom_right = 6
        row_style.content_margin_left = 12
        row_style.content_margin_top = 8
        row_style.content_margin_right = 12
        row_style.content_margin_bottom = 8
        row.add_theme_stylebox_override("panel", row_style)
        var hb := HBoxContainer.new()
        hb.add_theme_constant_override("separation", 12)
        row.add_child(hb)
        var info := VBoxContainer.new()
        info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        info.add_theme_constant_override("separation", 2)
        hb.add_child(info)
        var name_label := Label.new()
        name_label.add_theme_font_size_override("font_size", 17)
        name_label.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
        info.add_child(name_label)
        var tag_label := Label.new()
        tag_label.add_theme_font_size_override("font_size", 12)
        tag_label.add_theme_color_override("font_color", Color(0.6, 0.75, 0.85))
        info.add_child(tag_label)
        var desc_label := Label.new()
        desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        desc_label.add_theme_font_size_override("font_size", 12)
        desc_label.add_theme_color_override("font_color", Color(0.55, 0.62, 0.7))
        info.add_child(desc_label)
        var status_label := Label.new()
        status_label.add_theme_font_size_override("font_size", 12)
        status_label.add_theme_color_override("font_color", Color(0.9, 0.78, 0.45))
        info.add_child(status_label)
        var actions := VBoxContainer.new()
        actions.add_theme_constant_override("separation", 4)
        actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        hb.add_child(actions)
        var action := Button.new()
        action.custom_minimum_size = Vector2(150, 36)
        action.pressed.connect(player._on_claim_action.bind(id))
        actions.add_child(action)
        var holding_action := Button.new()
        holding_action.custom_minimum_size = Vector2(150, 28)
        holding_action.pressed.connect(player._on_holding_action.bind(id))
        actions.add_child(holding_action)
        vb.add_child(row)
        player.claim_rows[id] = {
            "name": name_label,
            "tag": tag_label,
            "desc": desc_label,
            "status": status_label,
            "action": action,
            "holding": holding_action,
            "row": row,
        }

    var foot := Label.new()
    foot.text = "M / Esc close  ·  Unlock a license, then travel. Each claim keeps its own rock, machines, and return point."
    foot.add_theme_font_size_override("font_size", 12)
    foot.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
    vb.add_child(foot)
    player.claim_board_ui.visible = false
    refresh()

func refresh() -> void:
    if player.claim_board_ui == null:
        return
    var cm: Node = player._claim_manager()
    if cm == null:
        return
    player.claim_credits_label.text = "Credits: %d  ·  Marks: %d  ·  License: %s" % [
        player.credits, player.charter_marks, player.sector_license]
    var license_btn: Button = player.claim_license_button
    if license_btn != null:
        var next: String = cm.next_license_for(player)
        if next.is_empty():
            license_btn.text = "Sector License A  ·  highest tier"
            license_btn.disabled = true
        else:
            var cost: Dictionary = cm.license_cost(next)
            license_btn.text = "Upgrade Sector License → %s   (%d marks + %d cr)" % [
                next, int(cost.get("marks", 0)), int(cost.get("credits", 0))]
            license_btn.disabled = player.charter_marks < int(cost.get("marks", 0)) \
                or player.credits < int(cost.get("credits", 0))
    for id in cm.get_order():
        var row: Dictionary = player.claim_rows.get(id, {})
        if row.is_empty():
            continue
        var info: Dictionary = cm.get_claim_info(id)
        var def: Dictionary = info["def"]
        var name_label: Label = row["name"]
        name_label.text = str(def.get("name", id))
        var tag_label: Label = row["tag"]
        tag_label.text = "%s  ·  %s  ·  %s" % [def.get("sector", "?"), def.get("archetype", "stony"), def.get("tag", "")]
        var desc_label: Label = row["desc"]
        desc_label.text = str(def.get("description", ""))
        var status := ""
        if info["current"]:
            status = "CURRENT CLAIM"
        elif info["visited"]:
            status = "VISITED  ·  return point saved"
        else:
            status = "UNVISITED"
        var comp: Dictionary = info["composition"]
        if info["visited"] or info["current"]:
            var iron := float(comp.get(2, comp.get("2", 0.0)))
            var ice := float(comp.get(3, comp.get("3", 0.0)))
            var copper := float(comp.get(11, comp.get("11", 0.0)))
            var silicon := float(comp.get(12, comp.get("12", 0.0)))
            status += "  ·  Fe %.1f%%  Ice %.1f%%  Cu %.1f%%  Si %.1f%%  ·  %.0f t" % [iron, ice, copper, silicon, info["mass_t"]]
        if not info["unlocked"]:
            if not info["license_ok"]:
                status += "  ·  LICENSE %s REQUIRED" % info["license"]
            else:
                status += "  ·  ready to license"
        var holding: Dictionary = info.get("holding", {})
        if not holding.is_empty():
            var hbuf := 0
            var hb_items: Dictionary = holding.get("buffer", {})
            for k in hb_items:
                hbuf += int(hb_items[k])
            status += "  ·  HOLDING %d%%  ·  upkeep %d cr/30s  ·  %d u waiting" % [
                int(round(float(holding.get("condition", 1.0)) * 100.0)),
                int(holding.get("upkeep", 0)), hbuf]
        var status_label: Label = row["status"]
        status_label.text = status
        var action: Button = row["action"]
        if info["current"]:
            action.text = tr("UI_CURRENT")
            action.disabled = true
        elif not info["unlocked"] and not info["license_ok"]:
            action.text = "License %s" % info["license"]
            action.disabled = true
        elif not info["unlocked"]:
            action.text = "%s %d cr" % [tr("UI_UNLOCK"), int(def.get("unlock_cost", 0))]
            action.disabled = false
        else:
            action.text = tr("UI_TRAVEL")
            action.disabled = false
        var holding_btn: Button = row.get("holding")
        if holding_btn != null:
            if holding.is_empty():
                holding_btn.visible = cm.holding_eligible(id)
                holding_btn.text = "Establish Holding (1 mark + 300 cr)"
                holding_btn.disabled = false
            else:
                holding_btn.visible = true
                var cond := float(holding.get("condition", 1.0))
                var hbuf2 := 0
                var hb2: Dictionary = holding.get("buffer", {})
                for k in hb2:
                    hbuf2 += int(hb2[k])
                if cond < 1.0:
                    holding_btn.text = "Repair Holding (%d cr)" % int(round((1.0 - cond) * 300.0))
                    holding_btn.disabled = false
                elif hbuf2 > 0:
                    holding_btn.text = "Collect %d units" % hbuf2
                    holding_btn.disabled = false
                else:
                    holding_btn.text = "Holding active"
                    holding_btn.disabled = true
        var row_panel: PanelContainer = row["row"]
        row_panel.modulate = Color(1, 1, 1, 1) if info["unlocked"] or info["current"] else Color(0.7, 0.72, 0.75, 0.75)

