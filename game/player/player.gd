extends CharacterBody3D

# Vertical-slice player controller.
# Mouse look, WASD relative to camera, jetpack with brake, mag-boots.
# Hold LMB: drill.  Hold Q: scan.  G: place charge.  H: detonate.
# B: build mode.  R: rotate hologram.  1-9/0: select machine.  F5/F9: save/load.

const Materials = preload("res://game/factory/materials.gd")
const MachineRegistry = preload("res://game/factory/machine_registry.gd")
const InventoryPanelScript = preload("res://game/ui/inventory_panel.gd")
const TerminalPanelScript = preload("res://game/ui/terminal_panel.gd")
const TechPanelScript = preload("res://game/ui/tech_panel.gd")
const RecipeBookPanelScript = preload("res://game/ui/recipe_book_panel.gd")
const ClaimBoardPanelScript = preload("res://game/ui/claim_board_panel.gd")
const CoopPanelScript = preload("res://game/ui/coop_panel.gd")
const AchievementsPanelScript = preload("res://game/ui/achievements_panel.gd")
const BlueprintPanelScript = preload("res://game/ui/blueprint_panel.gd")
const ContractPanelScript = preload("res://game/ui/contract_panel.gd")
const ToolViewmodelScript = preload("res://game/player/tool_viewmodel.gd")
const BlueprintControllerScript = preload("res://game/player/blueprint_controller.gd")
const VFX = preload("res://game/world/vfx.gd")

const WALK_SPEED: float = 3.6
const SPRINT_SPEED: float = 5.5
const JETPACK_THRUST: float = 26.0
const GRAVITY: float = -0.02  # very light microgravity drift
const MOUSE_SENS: float = 0.002
const MAT_AIR: int = 0
const MAT_IRON: int = 2
const MAT_ICE: int = 3
const MAT_BASALT: int = 1
const MAT_REGOLITH: int = 4
const MAT_INGOT: int = 5
const MAT_STEEL: int = 6
const MAT_BEAM: int = 7
const MAT_CONCENTRATE: int = 8
const MAT_FRAME: int = 9
const MAT_BRICK: int = 10
const MAT_COPPER_ORE: int = 11
const MAT_SILICON_ORE: int = 12
const MAT_COPPER_INGOT: int = 13
const MAT_WAFER: int = 14
const MAT_WIRE: int = 15
const MAT_CIRCUIT: int = 16
const MAT_CONTROL_UNIT: int = 17
const CARGO_CAP: int = 200
const INVENTORY_MATS: Array[int] = [
    Materials.INGOT, Materials.STEEL, Materials.BEAM, Materials.FRAME, Materials.CONCENTRATE, Materials.BRICK,
    Materials.COPPER_INGOT, Materials.NICKEL_INGOT, Materials.ALUMINUM_INGOT, Materials.GLASS, Materials.POLYMER,
    Materials.CARBON_POWDER, Materials.WATER, Materials.OXYGEN, Materials.ACID, Materials.WAFER, Materials.WIRE,
    Materials.CIRCUIT, Materials.CONTROL_UNIT, Materials.PLATE, Materials.PIPE, Materials.ROD, Materials.SHEET,
    Materials.GEAR, Materials.BEARING, Materials.MOTOR, Materials.BATTERY, Materials.SENSOR, Materials.SERVO,
    Materials.COMPUTER, Materials.RADIATOR_PANEL, Materials.SOLAR_CELL, Materials.HEAT_PIPE, Materials.TANK,
    Materials.DRILL_HEAD, Materials.MINING_HEAD, Materials.FABRICATOR_HEAD, Materials.SHIP_ENGINE, Materials.THRUSTER,
    Materials.AI_CORE, Materials.REACTOR_CORE,
    Materials.DRONE_FRAME, Materials.DRONE_BRAIN, Materials.NAV_COMPUTER, Materials.COMMS_ARRAY,
    Materials.SHIELD_EMITTER, Materials.DEFENSE_TURRET, Materials.HAB_PANEL, Materials.MEDBAY_MODULE,
    Materials.SOLAR_ARRAY, Materials.FUSION_CORE, Materials.QUANTUM_PROCESSOR, Materials.ANTIMATTER_CELL,
    Materials.IRON, Materials.ICE, Materials.COPPER_ORE, Materials.SILICON_ORE, Materials.NICKEL_ORE,
    Materials.BAUXITE, Materials.QUARTZ, Materials.CARBON, Materials.BASALT, Materials.REGOLITH,
]
const SELLABLE_MATS: Array[int] = [
    Materials.INGOT, Materials.STEEL, Materials.BEAM, Materials.CONCENTRATE, Materials.FRAME, Materials.BRICK,
    Materials.COPPER_INGOT, Materials.NICKEL_INGOT, Materials.ALUMINUM_INGOT, Materials.GLASS, Materials.POLYMER,
    Materials.CARBON_POWDER, Materials.WATER, Materials.OXYGEN, Materials.ACID, Materials.WAFER, Materials.WIRE,
    Materials.CIRCUIT, Materials.CONTROL_UNIT, Materials.PLATE, Materials.PIPE, Materials.ROD, Materials.SHEET,
    Materials.GEAR, Materials.BEARING, Materials.MOTOR, Materials.BATTERY, Materials.SENSOR, Materials.SERVO,
    Materials.COMPUTER, Materials.RADIATOR_PANEL, Materials.SOLAR_CELL, Materials.HEAT_PIPE, Materials.TANK,
    Materials.DRILL_HEAD, Materials.MINING_HEAD, Materials.FABRICATOR_HEAD, Materials.SHIP_ENGINE, Materials.THRUSTER,
    Materials.AI_CORE, Materials.REACTOR_CORE,
    Materials.DRONE_FRAME, Materials.DRONE_BRAIN, Materials.NAV_COMPUTER, Materials.COMMS_ARRAY,
    Materials.SHIELD_EMITTER, Materials.DEFENSE_TURRET, Materials.HAB_PANEL, Materials.MEDBAY_MODULE,
    Materials.SOLAR_ARRAY, Materials.FUSION_CORE, Materials.QUANTUM_PROCESSOR, Materials.ANTIMATTER_CELL,
]
const CONTRACT_TARGET: int = 6
const CONTRACT_REWARD: int = 400
const FORGE_FRAME_TARGET: int = 4
const FORGE_BEAM_TARGET: int = 6
const FORGE_REWARD: int = 900
const ELECTRONICS_CONTROL_TARGET: int = 2
const ELECTRONICS_CIRCUIT_TARGET: int = 6
const ELECTRONICS_REWARD: int = 1200
const ALLOY_NICKEL_TARGET: int = 4
const ALLOY_ALUMINUM_TARGET: int = 4
const ALLOY_PLATE_TARGET: int = 4
const ALLOY_REWARD: int = 1600
const SYSTEMS_COMPUTER_TARGET: int = 2
const SYSTEMS_SENSOR_TARGET: int = 2
const SYSTEMS_SERVO_TARGET: int = 2
const SYSTEMS_REWARD: int = 2400
const RESEARCH_DATA_TARGET: int = 2
const RESEARCH_SCIENCE_TARGET: int = 2
const RESEARCH_REWARD: int = 3200
const ENERGY_SOLAR_TARGET: int = 2
const ENERGY_FUSION_TARGET: int = 2
const ENERGY_REWARD: int = 4000
const VOXEL_VOLUME: float = 1.0
const CHARGE_BLAST: float = 4.0
const CHARGE_COST: int = 10
const DRILL_UPGRADE_COST: int = 50

const BUILD_PAGE_SIZE: int = 10
const MACHINE_ORDER := MachineRegistry.ORDER
const MACHINE_COSTS := MachineRegistry.COSTS
const MACHINE_SCENES := MachineRegistry.SCENES
const MACHINE_SIZES := MachineRegistry.SIZES

# Drill / progression state
var drill_level: int = 1
var drill_range: float = 3.5
var drill_power: float = 1.0
var drill_target: Vector3i = Vector3i(9999, 9999, 9999)
var drill_progress: float = 0.0
var debug_drill_hold: bool = false
var charges: int = 2
var credits: int = 60  # charter advance
var credits_earned: int = 0
var sector_license: String = "D"
var charter_marks: int = 0
var placed_charges: Array[Node3D] = []
var terminal_ui: PanelContainer
var terminal_info: Label
var terminal_contract_button: Button
var terminal_forge_button: Button
var inventory_panel: InventoryPanelScript
var terminal_panel: TerminalPanelScript
var tech_panel: TechPanelScript
var recipe_book_panel: RecipeBookPanelScript
var recipe_book_open: bool = false
var claim_board_panel: ClaimBoardPanelScript
var coop_panel: CoopPanelScript
var achievements_panel: AchievementsPanelScript
var blueprint_panel: BlueprintPanelScript
var blueprint_panel_open: bool = false
var contract_panel: ContractPanelScript
var contract_open: bool = false
var achievements_open: bool = false
var tool_viewmodel: ToolViewmodelScript = null
var blueprint_ctrl: BlueprintControllerScript = null
var tech_open: bool = false
var inventory_open: bool = false
var terminal_sell_rows: Dictionary = {}
var claim_board_ui: PanelContainer
var claim_open: bool = false
var claim_rows: Dictionary = {}
var claim_license_button: Button
var hint_label: Label
var controls_panel: PanelContainer
var controls_open: bool = false
var is_near_asteroid: bool = true
var _last_hint: String = ""
var claim_credits_label: Label
var coop_ui: PanelContainer
var coop_open: bool = false
var coop_status_label: Label
var coop_ip: LineEdit
var coop_host_button: Button
var coop_join_button: Button
var coop_leave_button: Button
var welcome_panel: PanelContainer
var welcome_open: bool = false
var arrival_active: bool = false
var arrival_timer: float = 0.0
var arrival_label: Label = null
var arrival_skip_hint: Label = null
var arrival_start_pos: Vector3 = Vector3.ZERO
var arrival_end_pos: Vector3 = Vector3.ZERO
var arrival_start_basis: Basis = Basis.IDENTITY
var contract_label: Label
var forge_label: Label
var electronics_label: Label
var terminal_electronics_button: Button
var terminal_alloy_button: Button
var terminal_systems_button: Button
var terminal_research_button: Button
var terminal_energy_button: Button
var contract_delivered: int = 0
var contract_complete: bool = false
var forge_complete: bool = false
var electronics_complete: bool = false
var alloy_complete: bool = false
var systems_complete: bool = false
var research_complete: bool = false
var energy_complete: bool = false
var ores_deposited: int = 0
var terminal_open: bool = false
var scan_strength: float = 0.0
var scan_label: Label

var cargo_mass_kg: float = 0.0
var cargo: Dictionary = {}  # material id -> units
var cargo_units: int = 0
var cargo_capacity_kg: float = 5000.0
var suit_oxygen_s: float = 1200.0
var suit_power_s: float = 1800.0
var jetpack_fuel: float = 100.0

var asteroid: Node = null
var mass_label: Label
var mass_bar: ProgressBar
var spin_label: Label
var removed_label: Label
var mass_flash: Label
var beep_player: AudioStreamPlayer
var audio: Node = null
var crosshair: Label
var cargo_label: Label
var interact_panel: PanelContainer
var interact_label: Label
var charges_label: Label
var credits_label: Label
var machine_count_label: Label
var drill_bar: ProgressBar

var initial_mass: float = 0.0
var initial_spin: float = 0.5
var flash_timer: float = 0.0
var flash_duration: float = 1.5

# Build mode
var build_mode: bool = false
var hologram: MeshInstance3D = null
var selected_machine: String = "furnace"
var machine_options: Array[String] = MACHINE_ORDER
var machine_index: int = 0
var hologram_rotation: float = 0.0
var placed_machines: Array[Node3D] = []
var hologram_valid: bool = false
var foundation_depth: float = 0.0
var placement_normal: Vector3 = Vector3.UP
var hologram_visible_size: Vector3 = Vector3(2, 2, 2)
var build_page: int = 0
var build_palette: PanelContainer
var build_palette_list: VBoxContainer

var yaw: float = 0.0
var body_basis: Basis = Basis.IDENTITY
var pitch: float = 0.0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    add_to_group("player")
    asteroid = get_tree().get_first_node_in_group("asteroid")
    mass_label = $HUD/StatsPanel/VBox/MassLabel
    mass_bar = $HUD/StatsPanel/VBox/MassBar
    spin_label = $HUD/StatsPanel/VBox/SpinLabel
    removed_label = $HUD/StatsPanel/VBox/RemovedLabel
    mass_flash = $HUD/MassFlash
    beep_player = $BeepPlayer if has_node("BeepPlayer") else null
    audio = get_node_or_null("/root/AudioManager")
    crosshair = $HUD/Crosshair if has_node("HUD/Crosshair") else null
    cargo_label = $HUD/StatsPanel/VBox/CargoLabel if has_node("HUD/StatsPanel/VBox/CargoLabel") else null
    interact_panel = $HUD/InteractPanel if has_node("HUD/InteractPanel") else null
    interact_label = $HUD/InteractPanel/InteractLabel if has_node("HUD/InteractPanel/InteractLabel") else null
    charges_label = $HUD/StatsPanel/VBox/ChargesLabel if has_node("HUD/StatsPanel/VBox/ChargesLabel") else null
    credits_label = $HUD/StatsPanel/VBox/CreditsLabel if has_node("HUD/StatsPanel/VBox/CreditsLabel") else null
    machine_count_label = $HUD/StatsPanel/VBox/MachineCountLabel if has_node("HUD/StatsPanel/VBox/MachineCountLabel") else null
    drill_bar = $HUD/DrillBar if has_node("HUD/DrillBar") else null
    scan_label = $HUD/StatsPanel/VBox/ScanLabel if has_node("HUD/StatsPanel/VBox/ScanLabel") else null
    contract_label = $HUD/StatsPanel/VBox/ContractLabel if has_node("HUD/StatsPanel/VBox/ContractLabel") else null
    forge_label = $HUD/StatsPanel/VBox/ForgeLabel if has_node("HUD/StatsPanel/VBox/ForgeLabel") else null
    electronics_label = $HUD/StatsPanel/VBox/ElectronicsLabel if has_node("HUD/StatsPanel/VBox/ElectronicsLabel") else null
    if asteroid != null:
        initial_mass = asteroid.get_mass_t()
        initial_spin = asteroid.get_spin_rpm()
        mass_bar.max_value = initial_mass
        var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
        global_position = Vector3(0, r + 2.0, 0)
        pitch = -0.5  # look down at the surface
        var spawn_up: Vector3 = (global_position - asteroid.global_position).normalized()
        body_basis = _surface_basis(spawn_up, yaw)
        global_transform = Transform3D(body_basis, global_position)
        camera.rotation = Vector3(pitch, 0, 0)
    hint_label = $HUD/HintPanel/Hint if has_node("HUD/HintPanel/Hint") else null
    _create_controls_overlay()
    _create_build_palette()
    # make HUD labels ignore mouse so clicks reach _unhandled_input
    for child in $HUD.get_children():
        if child is Control:
            child.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _update_hud()
    _update_progression_hud()
    _update_scan_hud()
    _update_drill_bar()
    _create_hologram()
    if camera != null:
        tool_viewmodel = ToolViewmodelScript.new()
        tool_viewmodel.setup(self)
        camera.add_child(tool_viewmodel)
    blueprint_ctrl = BlueprintControllerScript.new(self)
    blueprint_ctrl.setup()
    terminal_panel = TerminalPanelScript.new(self)
    terminal_panel.setup()
    # Alias the extracted panel's UI nodes onto the player so the legacy
    # terminal code paths (and network_manager refresh calls) keep working.
    terminal_ui = terminal_panel.terminal_ui
    terminal_info = terminal_panel.terminal_info
    terminal_contract_button = terminal_panel.terminal_contract_button
    terminal_forge_button = terminal_panel.terminal_forge_button
    terminal_electronics_button = terminal_panel.terminal_electronics_button
    terminal_alloy_button = terminal_panel.terminal_alloy_button
    terminal_systems_button = terminal_panel.terminal_systems_button
    terminal_research_button = terminal_panel.terminal_research_button
    terminal_energy_button = terminal_panel.terminal_energy_button
    terminal_sell_rows = terminal_panel.terminal_sell_rows
    tech_panel = TechPanelScript.new(self)
    tech_panel.setup()
    recipe_book_panel = RecipeBookPanelScript.new(self)
    recipe_book_panel.setup()
    inventory_panel = InventoryPanelScript.new(self)
    inventory_panel.setup()
    claim_board_panel = ClaimBoardPanelScript.new(self)
    claim_board_panel.setup()
    coop_panel = CoopPanelScript.new(self)
    coop_panel.setup()
    achievements_panel = AchievementsPanelScript.new(self)
    achievements_panel.setup()
    blueprint_panel = BlueprintPanelScript.new(self)
    blueprint_panel.setup()
    contract_panel = ContractPanelScript.new(self)
    contract_panel.setup()
    welcome_panel = $HUD/WelcomePanel if has_node("HUD/WelcomePanel") else null
    # A menu-chosen load skips the arrival cinematic; a new game plays it.
    var sm := get_node_or_null("/root/SaveManager")
    var loading := false
    if sm != null:
        loading = str(sm.peek_pending_action().get("type", "")) == "load"
    call_deferred("_try_start_arrival", loading)
    var net := _network()
    if net != null:
        net.status_changed.connect(_on_net_status_changed)
        net.players_changed.connect(_on_net_players_changed)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _machine_size(name: String) -> Vector3:
    return MACHINE_SIZES.get(name, Vector3(2, 2, 2))

func _update_hologram_size() -> void:
    if hologram == null:
        return
    var box := BoxMesh.new()
    box.size = _machine_size(selected_machine)
    hologram.mesh = box
    hologram_visible_size = _machine_size(selected_machine)
    _update_hologram_arrow()

func _update_hologram_arrow() -> void:
    var old := hologram.get_node_or_null("Arrow")
    if old != null:
        old.free()
    if selected_machine != "belt":
        return
    var arrow := MeshInstance3D.new()
    arrow.name = "Arrow"
    var cone := CylinderMesh.new()
    cone.top_radius = 0.0
    cone.bottom_radius = 0.18
    cone.height = 0.5
    arrow.mesh = cone
    var amat := StandardMaterial3D.new()
    amat.albedo_color = Color(0.2, 0.9, 0.3, 0.8)
    amat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    amat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    arrow.material_override = amat
    arrow.position = Vector3(0, 0.2, 1.6)
    arrow.rotation_degrees.x = 90.0
    hologram.add_child(arrow)

func _create_hologram() -> void:
    hologram = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = _machine_size(selected_machine)
    hologram.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2, 0.9, 0.3, 0.45)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    hologram.material_override = mat
    hologram.visible = false
    add_child(hologram)
    _update_hologram_arrow()

func _create_controls_overlay() -> void:
    var hud := get_node_or_null("HUD")
    if hud == null:
        return
    controls_panel = PanelContainer.new()
    controls_panel.anchor_left = 0.5
    controls_panel.anchor_top = 0.5
    controls_panel.anchor_right = 0.5
    controls_panel.anchor_bottom = 0.5
    controls_panel.offset_left = -400.0
    controls_panel.offset_top = -220.0
    controls_panel.offset_right = 400.0
    controls_panel.offset_bottom = 220.0
    controls_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.03, 0.05, 0.08, 0.97)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.45, 0.65, 0.85, 0.9)
    style.corner_radius_top_left = 8
    style.corner_radius_top_right = 8
    style.corner_radius_bottom_left = 8
    style.corner_radius_bottom_right = 8
    style.content_margin_left = 18
    style.content_margin_top = 12
    style.content_margin_right = 18
    style.content_margin_bottom = 12
    controls_panel.add_theme_stylebox_override("panel", style)
    controls_panel.visible = false
    hud.add_child(controls_panel)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 6)
    controls_panel.add_child(vb)
    var title := Label.new()
    title.text = "CONTROLS"
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
    vb.add_child(title)
    for line in [
        "MOVE   WASD walk · Shift sprint · Space jetpack up · Ctrl jetpack down",
        "MINE   LMB drill · Q scan · G place charge · H detonate charges",
        "SUIT   E deposit / collect · F configure filter or splitter · T terminal",
        "BUILD  B build mode · 1-9/0 pick · Tab page · R rotate · LMB place · RMB cancel · X dismantle",
        "CLAIMS M claim board · C crew / co-op · P capture blueprint · Y blueprints",
        "LAB    J research · K achievements · L contracts · R recipe book",
        "DATA   F5 save · F9 load · Esc close panel / release mouse · F1 controls",
    ]:
        var l := Label.new()
        l.text = line
        l.add_theme_font_size_override("font_size", 14)
        l.add_theme_color_override("font_color", Color(0.8, 0.86, 0.92))
        vb.add_child(l)

func _update_hint_bar() -> void:
    if hint_label == null:
        return
    var text := ""
    if controls_open:
        text = "F1 / Esc closes controls"
    elif not is_near_asteroid:
        text = "DRIFTING FROM ASTEROID  ·  Ctrl = jetpack down / descend  ·  Space = up  ·  F1 controls"
    elif build_mode:
        if selected_machine == "belt" or selected_machine == "fast_belt":
            text = "BUILD  ·  belt intake pulls from machines within 3.5 m behind it · its front end deposits within 3 m ahead  ·  R rotate · Tab page"
        else:
            text = "BUILD  ·  1-9/0 pick · Tab page · R rotate · LMB place · RMB exit build  ·  F1 controls"
    else:
        text = "WASD move · Space/Ctrl jetpack · LMB drill · Q scan · E interact · I cargo · B build · M claims · R recipes · F1 controls"
    if text != _last_hint:
        _last_hint = text
        hint_label.text = text

func _create_build_palette() -> void:
    var hud := get_node_or_null("HUD")
    if hud == null:
        return
    build_palette = PanelContainer.new()
    build_palette.anchor_left = 0.0
    build_palette.anchor_top = 1.0
    build_palette.anchor_right = 0.0
    build_palette.anchor_bottom = 1.0
    build_palette.offset_left = 12.0
    build_palette.offset_top = -300.0
    build_palette.offset_right = 340.0
    build_palette.offset_bottom = -12.0
    build_palette.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.06, 0.09, 0.82)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color(0.3, 0.55, 0.65, 0.7)
    style.corner_radius_top_left = 6
    style.corner_radius_top_right = 6
    style.corner_radius_bottom_left = 6
    style.corner_radius_bottom_right = 6
    style.content_margin_left = 10
    style.content_margin_top = 8
    style.content_margin_right = 10
    style.content_margin_bottom = 8
    build_palette.add_theme_stylebox_override("panel", style)
    build_palette.visible = false
    hud.add_child(build_palette)
    build_palette_list = VBoxContainer.new()
    build_palette_list.add_theme_constant_override("separation", 2)
    build_palette_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
    build_palette.add_child(build_palette_list)

func _refresh_build_palette() -> void:
    if build_palette_list == null:
        return
    for c in build_palette_list.get_children():
        build_palette_list.remove_child(c)
        c.free()
    var buildable := _buildable_machines()
    var pages := maxi(int(ceil(float(buildable.size()) / BUILD_PAGE_SIZE)), 1)
    var header := Label.new()
    header.text = "BUILD  ·  page %d/%d  ·  TAB next  ·  1-9/0 pick" % [build_page + 1, pages]
    header.add_theme_font_size_override("font_size", 12)
    header.add_theme_color_override("font_color", Color(0.55, 0.8, 0.9))
    header.mouse_filter = Control.MOUSE_FILTER_IGNORE
    build_palette_list.add_child(header)
    var start := build_page * BUILD_PAGE_SIZE
    if buildable.is_empty():
        var empty := Label.new()
        empty.text = "No machines unlocked"
        empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
        build_palette_list.add_child(empty)
        return
    for i in range(start, mini(start + BUILD_PAGE_SIZE, buildable.size())):
        var m: String = buildable[i]
        var key := "0" if i - start == 9 else str(i - start + 1)
        var row := Label.new()
        row.text = "%s [%s] %s  ·  %d cr" % [
            "▶" if m == selected_machine else " ", key, m.capitalize(), MACHINE_COSTS.get(m, 0)]
        row.add_theme_font_size_override("font_size", 13)
        row.add_theme_color_override("font_color",
            Color(0.55, 1.0, 0.7) if m == selected_machine else Color(0.75, 0.8, 0.85))
        row.mouse_filter = Control.MOUSE_FILTER_IGNORE
        build_palette_list.add_child(row)

func _input(event: InputEvent) -> void:
    if arrival_active:
        if event is InputEventKey and event.pressed:
            if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
                _skip_arrival()
                get_viewport().set_input_as_handled()
        elif event is InputEventMouseButton and event.pressed:
            _skip_arrival()
            get_viewport().set_input_as_handled()
        return
    if welcome_open:
        if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
            _dismiss_welcome()
            get_viewport().set_input_as_handled()
        return
    if blueprint_ctrl != null and blueprint_ctrl.is_active():
        if blueprint_ctrl.handle_input(event):
            get_viewport().set_input_as_handled()
            return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        var up := body_basis.y
        body_basis = body_basis.rotated(up, -event.relative.x * MOUSE_SENS).orthonormalized()
        pitch -= event.relative.y * MOUSE_SENS
        pitch = clampf(pitch, -1.35, 1.35)
        if tool_viewmodel != null:
            tool_viewmodel.add_look_sway(event.relative.x, event.relative.y)

# Rebind the player to a newly loaded claim asteroid.
func bind_asteroid(ast: Node, pristine_mass: float = -1.0) -> void:
    asteroid = ast
    var tut := get_node_or_null("/root/Tutorial")
    if tut != null:
        tut.asteroid = ast
    placed_machines.clear()
    placed_charges.clear()
    initial_mass = pristine_mass if pristine_mass > 0.0 else asteroid.get_mass_t()
    initial_spin = 0.5
    if mass_bar != null:
        mass_bar.max_value = maxf(initial_mass, 1.0)
    scan_strength = 0.0
    drill_progress = 0.0
    drill_target = Vector3i(9999, 9999, 9999)
    _update_hud()
    _update_progression_hud()
    _update_scan_hud()
    _update_drill_bar()

# Place the player on a claim surface with radial-up orientation.
func spawn_on_claim(pos: Vector3, up: Vector3) -> void:
    velocity = Vector3.ZERO
    global_position = pos
    yaw = 0.0
    body_basis = _surface_basis(up.normalized(), yaw)
    pitch = -0.5
    global_transform = Transform3D(body_basis, global_position)
    if camera != null:
        camera.position = Vector3(0, 1.6, 0)
        camera.rotation = Vector3(pitch, 0, 0)

# Build a basis whose local Y is the given surface normal, rotated by yaw around it.
func _surface_basis(normal: Vector3, yaw_offset: float = 0.0) -> Basis:
    var up := normal.normalized()
    var ref := Vector3.FORWARD - up * up.dot(Vector3.FORWARD)
    if ref.length() < 0.01:
        ref = Vector3.RIGHT - up * up.dot(Vector3.RIGHT)
    ref = ref.normalized()
    var fwd := ref.rotated(up, yaw_offset)
    var right := fwd.cross(up).normalized()
    return Basis(right, up, -fwd)

func _physics_process(delta: float) -> void:
    if arrival_active:
        _update_arrival(delta)
        return
    _update_suit(delta)
    _update_flash(delta)
    if build_mode:
        _update_hologram()
    if build_palette != null and build_palette.visible != build_mode:
        build_palette.visible = build_mode
        if build_mode:
            _refresh_build_palette()

    # local "up" is away from the asteroid centre; on the underside it points down
    var up := Vector3.UP
    var near_asteroid := false
    if asteroid != null:
        var to_center: Vector3 = asteroid.global_position - global_position
        var dist := to_center.length()
        var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
        up = -to_center.normalized()
        near_asteroid = dist < r + 15.0
    up_direction = up
    is_near_asteroid = near_asteroid
    _update_hint_bar()

    # parallel-transport the body basis so its Y follows the local gravity up
    # (incremental rotation avoids the reference-vector singularity at the poles)
    var old_up := body_basis.y
    if old_up.dot(up) < 0.999999:
        var q := Quaternion(old_up, up)
        body_basis = (Basis(q) * body_basis).orthonormalized()
    global_transform = Transform3D(body_basis, global_position)
    camera.position = Vector3(0, 1.6, 0)
    camera.rotation = Vector3(pitch, 0, 0)

    var ui_open := _any_ui_open()
    var input_dir := Vector2.ZERO
    if not ui_open:
        input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var cam_fwd := -camera.global_transform.basis.z
    var cam_right := camera.global_transform.basis.x
    var wish := cam_fwd * (-input_dir.y) + cam_right * input_dir.x
    wish = wish - up * wish.dot(up)  # project onto the tangent plane
    if wish.length() > 0.001:
        wish = wish.normalized()

    var speed := WALK_SPEED
    if not ui_open and Input.is_action_pressed("sprint") and cargo_mass_kg < cargo_capacity_kg * 0.8:
        speed = SPRINT_SPEED
    var load_factor := 1.0 - 0.3 * (cargo_mass_kg / cargo_capacity_kg)
    speed *= load_factor

    # tangential steering (does not wipe out jetpack/vertical velocity)
    var normal_vel := up * velocity.dot(up)
    var tangent_vel := velocity - normal_vel
    tangent_vel = tangent_vel.move_toward(wish * speed, 30.0 * delta)
    velocity = tangent_vel + normal_vel

    # spherical gravity toward the centre; a gentle recall pull beyond the
    # local field keeps jetpack overshoot from becoming a one-way trip
    if near_asteroid:
        velocity += -up * 9.8 * delta
    elif asteroid != null:
        velocity += -up * 3.5 * delta

    # jetpack: Space = away from the local centre of gravity, Ctrl = toward it
    var thrust := 0.0
    if not ui_open and Input.is_action_pressed("jetpack") and jetpack_fuel > 0.0:
        thrust += 1.0
    if not ui_open and Input.is_action_pressed("jetpack_down") and jetpack_fuel > 0.0:
        thrust -= 1.25
    var eff_jet := jetpack_efficiency()
    if thrust != 0.0:
        velocity += up * thrust * JETPACK_THRUST * (1.0 + eff_jet * 0.25) * delta
        jetpack_fuel -= (10.0 / (1.0 + eff_jet)) * delta
    else:
        jetpack_fuel = minf(100.0, jetpack_fuel + 6.0 * (1.0 + eff_jet * 0.5) * delta)

    velocity = velocity.limit_length(20.0)

    # scanner: hold Q to pulse; ore glows inside the scan radius
    var was_scanning := scan_strength > 0.2
    var scanning := not ui_open and Input.is_physical_key_pressed(KEY_Q)
    var scan_target := 1.0 if scanning else 0.0
    scan_strength = move_toward(scan_strength, scan_target, delta * (3.0 if scanning else 1.5))
    if scanning and not was_scanning:
        if audio != null:
            audio.play_scan()
            VFX.scan_pulse(asteroid, global_position)
        elif beep_player != null:
            beep_player.play()
    if asteroid != null and asteroid.has_method("set_scan"):
        asteroid.set_scan(scan_strength, global_position, 30.0)
    _update_scan_hud()

    # ground contact: cancel motion into the surface
    var space := get_world_3d().direct_space_state
    if space != null:
        var q := PhysicsRayQueryParameters3D.create(global_position - up * 0.45, global_position - up * 0.95)
        var hit := space.intersect_ray(q)
        if not hit.is_empty():
            var vn := velocity.dot(up)
            if vn < 0.0:
                velocity -= up * vn

    move_and_slide()
    _update_drill(delta)
    if blueprint_ctrl != null:
        blueprint_ctrl._update(delta)
    _update_crosshair()
    _update_interact_prompt()

func _any_ui_open() -> bool:
    return inventory_open or terminal_open or claim_open or coop_open or welcome_open \
        or tech_open or achievements_open or contract_open or recipe_book_open \
        or blueprint_panel_open or arrival_active or controls_open \
        or (blueprint_ctrl != null and blueprint_ctrl.is_active())

func _nearest_machine(max_dist: float = 5.0) -> Node:
    var near: Node = null
    var best := max_dist
    for m in get_tree().get_nodes_in_group("machine"):
        if not m.has_method("accepts") and not m.has_method("get_output"):
            continue
        var d: float = m.global_position.distance_to(global_position)
        if d < best:
            best = d
            near = m
    return near

func _machine_title(m: Node) -> String:
    var t = m.get("machine_type")
    if t == null:
        return "Machine"
    return str(t).capitalize()

func _update_interact_prompt() -> void:
    if interact_panel == null:
        return
    if _any_ui_open():
        interact_panel.visible = false
        return
    if build_mode:
        var cost: int = MACHINE_COSTS.get(selected_machine, 0)
        var affordable := credits >= cost
        var suffix := "" if affordable else "  ·  need %d more cr" % (cost - credits)
        var pages := int(ceil(float(_buildable_machines().size()) / BUILD_PAGE_SIZE))
        interact_label.text = "BUILD %s (%d cr)  ·  TAB page %d/%d  ·  1-9/0 select  ·  LMB place  ·  R rotate  ·  %d cr%s" % [
            selected_machine.to_upper(), cost, build_page + 1, pages, credits, suffix]
        interact_label.modulate = Color(0.6, 0.95, 0.7) if affordable else Color(1.0, 0.6, 0.45)
        interact_panel.visible = true
        return
    var near := _nearest_machine(5.0)
    if near != null:
        var parts := PackedStringArray()
        if near.has_method("accepts"):
            var mats: Array = near.accepted_materials() if near.has_method("accepted_materials") else cargo.keys()
            for mat in mats:
                var n: int = cargo.get(mat, 0)
                if n > 0 and near.accepts(mat):
                    parts.append("%d %s" % [n, Materials.name_of(mat)])
        if parts.size() > 0:
            interact_label.text = "[E]  Deposit %s into %s" % [", ".join(parts), _machine_title(near)]
            interact_label.modulate = Color(0.6, 0.95, 0.7)
        elif near.has_method("get_output") and near.get_output() > 0:
            interact_label.text = "[E]  Collect %d from %s" % [near.get_output(), _machine_title(near)]
            interact_label.modulate = Color(0.95, 0.85, 0.5)
        else:
            interact_label.text = "%s  ·  idle  ·  E to interact" % _machine_title(near)
            interact_label.modulate = Color(0.8, 0.85, 0.9)
        if near.has_method("cycle_filter"):
            interact_label.text += "  ·  [F] keep %s" % Materials.name_of(near.filter_mat)
        elif near.has_method("cycle_ratio"):
            interact_label.text += "  ·  [F] ratio %s" % near.ratio_text()
        if str(near.get("machine_type")) == "mining_rig":
            interact_label.text += "  ·  bore %.1f/7.0 m  ·  r 2.2 m" % float(near.get("last_depth_m"))
        interact_panel.visible = true
        return
    for t in get_tree().get_nodes_in_group("terminal"):
        if t.global_position.distance_to(global_position) < 6.0:
            var extra := "  ·  contract ready" if cargo.get(MAT_BEAM, 0) > 0 and not contract_complete else ""
            interact_label.text = "[T]  Trade / upgrade  ·  %d cr%s" % [credits, extra]
            interact_label.modulate = Color(0.4, 0.95, 0.8)
            interact_panel.visible = true
            return
    interact_panel.visible = false

func _update_crosshair() -> void:
    if crosshair == null or asteroid == null:
        return
    if _any_ui_open():
        crosshair.visible = false
        return
    crosshair.visible = true
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        crosshair.modulate = Color(1, 1, 1, 0.6)
        crosshair.text = "+"
    else:
        crosshair.modulate = Color(1, 0.3, 0.2, 1.0)
        crosshair.text = "◉"

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_F1:
            controls_open = not controls_open
            if controls_panel != null:
                controls_panel.visible = controls_open
            return
        if controls_open:
            if event.keycode == KEY_ESCAPE:
                controls_open = false
                if controls_panel != null:
                    controls_panel.visible = false
            return
        if event.keycode == KEY_C:
            _toggle_coop_panel()
            return
        if coop_open:
            if event.keycode == KEY_ESCAPE:
                _close_coop_panel()
            return
        if event.keycode == KEY_M:
            _toggle_claim_board()
            return
        if tech_open:
            if event.keycode == KEY_ESCAPE or event.keycode == KEY_J:
                _toggle_tech_panel()
            return
        if recipe_book_open:
            if event.keycode == KEY_ESCAPE or event.keycode == KEY_R:
                _toggle_recipe_book()
            return
        if achievements_open:
            if event.keycode == KEY_ESCAPE or event.keycode == KEY_K:
                _toggle_achievements_panel()
            return
        if contract_open:
            if event.keycode == KEY_ESCAPE or event.keycode == KEY_L:
                _toggle_contract_panel()
            return
        if blueprint_panel_open:
            if event.keycode == KEY_ESCAPE or event.keycode == KEY_Y:
                _toggle_blueprint_panel()
            return
        if claim_open:
            if event.keycode == KEY_ESCAPE:
                _close_claim_board()
            return
        if event.keycode == KEY_I:
            _toggle_inventory()
            return
        if inventory_open:
            if event.keycode == KEY_ESCAPE:
                _close_inventory()
            return
        if terminal_open:
            if event.keycode == KEY_T:
                _try_terminal()
            elif event.keycode == KEY_ESCAPE:
                _close_terminal()
            return
        if event.keycode == KEY_ESCAPE:
            if controls_open:
                controls_open = false
                if controls_panel != null:
                    controls_panel.visible = false
                return
            if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            else:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        if event.keycode == KEY_B:
            build_mode = not build_mode
            hologram.visible = build_mode
            return
        if event.keycode == KEY_P and not build_mode:
            if blueprint_ctrl != null:
                if blueprint_ctrl.capture_mode:
                    blueprint_ctrl.exit_capture_mode()
                else:
                    blueprint_ctrl.enter_capture_mode()
            return
        if event.keycode == KEY_R and not build_mode:
            _toggle_recipe_book()
            return
        if build_mode:
            if event.keycode == KEY_R:
                hologram_rotation = fmod(hologram_rotation + 90.0, 360.0)
                return
            if event.keycode == KEY_TAB:
                var buildable := _buildable_machines()
                var pages := int(ceil(float(buildable.size()) / BUILD_PAGE_SIZE))
                build_page = (build_page + 1) % maxi(pages, 1)
                machine_index = build_page * BUILD_PAGE_SIZE
                if machine_index < buildable.size():
                    selected_machine = buildable[machine_index]
                _update_hologram_size()
                _refresh_build_palette()
                return
            var slot := -1
            if event.keycode >= KEY_1 and event.keycode <= KEY_9:
                slot = event.keycode - KEY_1
            elif event.keycode == KEY_0:
                slot = 9
            var buildable := _buildable_machines()
            var idx := build_page * BUILD_PAGE_SIZE + slot if slot >= 0 else -1
            if idx >= 0 and idx < buildable.size():
                machine_index = idx
                selected_machine = buildable[idx]
                _update_hologram_size()
                _refresh_build_palette()
                return
        if event.keycode == KEY_F5:
            var net := _network()
            if net != null and net.is_online():
                _flash("Save is disabled in co-op sessions")
                return
            var sm = get_node_or_null("/root/SaveManager")
            if sm != null:
                sm.save_game(asteroid, self)
                _flash("Saved to slot %d" % sm.current_slot)
            return
        if event.keycode == KEY_F9:
            var net := _network()
            if net != null and net.is_online():
                _flash("Load is disabled in co-op sessions")
                return
            var sm = get_node_or_null("/root/SaveManager")
            if sm != null:
                if sm.load_game(asteroid, self):
                    _flash("Loaded slot %d" % sm.current_slot)
                else:
                    _flash("No save in slot %d" % sm.current_slot)
            return
        # E: deposit into furnace (or, if not near one, context prompt)
        if event.keycode == KEY_E:
            _try_deposit()
            return
        # G: place a demolition charge on the targeted surface
        if event.keycode == KEY_G:
            _place_charge()
            return
        # H: remote detonate all placed charges
        if event.keycode == KEY_H:
            _detonate_charges()
            return
        # T: open the trade/upgrade terminal if near one
        if event.keycode == KEY_T:
            _try_terminal()
            return
        # F: cycle a nearby machine's configuration (filter material, splitter ratio)
        if event.keycode == KEY_F:
            _try_cycle_config()
            return
        if event.keycode == KEY_J:
            _toggle_tech_panel()
            return
        if event.keycode == KEY_K:
            _toggle_achievements_panel()
            return
        if event.keycode == KEY_L:
            _toggle_contract_panel()
            return
        if event.keycode == KEY_Y:
            _toggle_blueprint_panel()
            return
        # X: dismantle the aimed machine for a 50% refund
        if event.keycode == KEY_X:
            _dismantle_machine()
            return
    if event is InputEventMouseButton and event.pressed:
        if _any_ui_open():
            return
        # Always capture mouse on first click
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        if build_mode:
            if event.button_index == MOUSE_BUTTON_LEFT:
                if hologram_valid:
                    _place_machine()
            elif event.button_index == MOUSE_BUTTON_RIGHT:
                build_mode = false
                hologram.visible = false

func _dismantle_machine() -> void:
    var from := camera.global_position
    var fwd := -camera.global_transform.basis.z
    var best: Node = null
    var best_score := 0.0
    for m in get_tree().get_nodes_in_group("machine"):
        var to: Vector3 = m.global_position - from
        var dist := to.length()
        if dist < 1.0 or dist > 9.0:
            continue
        var score := fwd.dot(to / dist)
        if score > 0.9 and score > best_score:
            best_score = score
            best = m
    if best == null:
        _flash("Aim at a machine to dismantle it (X)")
        return
    var type := str(best.get("machine_type"))
    var refund: int = int(MACHINE_COSTS.get(type, 0) * 0.5)
    var net := _network()
    var net_id := int(best.get_meta("net_id", 0))
    if net != null and net.is_client() and net_id > 0:
        net.request_machine_remove(net_id)
        _flash("Dismantle requested for %s" % type.capitalize())
        return
    elif net != null and net.is_host():
        net.unregister_machine(best)
    var parent := best.get_parent()
    if parent != null:
        parent.remove_child(best)
    placed_machines.erase(best)
    best.queue_free()
    credits += refund
    _update_progression_hud()
    _flash("Dismantled %s  (+%d cr)" % [type.capitalize(), refund])

func _compute_placement(v: Vector3i, n: Vector3, size: Vector3) -> Dictionary:
    if asteroid == null:
        return {}
    var fw: int = maxi(1, int(ceil(size.x)))
    var fd: int = maxi(1, int(ceil(size.z)))
    var half := Vector3(maxf(size.x * 0.5 - 0.1, 0.05), maxf(size.y * 0.5 - 0.1, 0.05), maxf(size.z * 0.5 - 0.1, 0.05))
    if n.y > 0.5:
        var x0: int = v.x
        var z0: int = v.z
        var min_top: int = 9999
        var max_top: int = -9999
        for dx in range(fw):
            for dz in range(fd):
                for y in range(v.y + 4, v.y - 12, -1):
                    if asteroid.get_voxel(x0 + dx, y, z0 + dz) != MAT_AIR:
                        min_top = mini(min_top, y)
                        max_top = maxi(max_top, y)
                        break
        if max_top == -9999:
            return {}
        var base_y: float = float(max_top + 1)
        var candidate := Vector3(x0 + fw * 0.5, base_y + size.y * 0.5, z0 + fd * 0.5)
        var ok: bool = asteroid.is_area_clear(candidate, half)
        return {"position": candidate, "valid": ok, "foundation_depth": base_y - float(min_top + 1)}
    else:
        var vc := Vector3(v.x + 0.5, v.y + 0.5, v.z + 0.5)
        var candidate := vc + n * (size.y * 0.5)
        var ok: bool = asteroid.is_area_clear(candidate, half)
        return {"position": candidate, "valid": ok, "foundation_depth": 0.0}

func _update_hologram() -> void:
    if asteroid == null:
        asteroid = get_tree().get_first_node_in_group("asteroid")
    if asteroid == null:
        hologram.visible = false
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 30.0
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        hologram.visible = false
        return
    hologram.visible = true
    var placement: Dictionary = _compute_placement(hit["voxel"], hit["normal"], _machine_size(selected_machine))
    if placement.is_empty():
        hologram.visible = false
        return
    placement_normal = hit["normal"]
    var pb := _surface_basis(placement_normal, deg_to_rad(hologram_rotation))
    hologram.global_transform = Transform3D(pb, placement["position"])
    hologram_valid = placement["valid"]
    foundation_depth = placement["foundation_depth"]
    var mat: StandardMaterial3D = hologram.material_override as StandardMaterial3D
    if mat != null:
        var cost: int = MACHINE_COSTS.get(selected_machine, 0)
        var alpha := 0.38 + 0.14 * sin(float(Time.get_ticks_msec()) * 0.008)
        if not hologram_valid:
            mat.albedo_color = Color(0.9, 0.2, 0.2, alpha)
        elif credits < cost:
            mat.albedo_color = Color(1.0, 0.55, 0.15, alpha)
        else:
            mat.albedo_color = Color(0.2, 0.9, 0.3, alpha)

func _place_machine() -> void:
    if hologram == null or not hologram.visible or not hologram_valid:
        return
    var cost: int = MACHINE_COSTS.get(selected_machine, 0)
    if credits < cost:
        _flash("Need %d cr for %s" % [cost, selected_machine])
        return
    var mb := _surface_basis(placement_normal, deg_to_rad(hologram_rotation))
    var pos: Vector3 = hologram.global_position
    var net := _network()
    if net != null and net.is_client():
        net.request_machine_place(selected_machine, Transform3D(mb, pos))
        _flash("Requested %s from host crew bank" % selected_machine)
        return
    var path: String = MACHINE_SCENES.get(selected_machine, "")
    var Script = load(path)
    if Script == null:
        return
    var machine: Node3D = Script.new()
    if machine == null:
        return
    var parent: Node = get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(machine)
    machine.global_transform = Transform3D(mb, pos)
    var size := _machine_size(selected_machine)
    if foundation_depth > 0.05:
        var plate := MeshInstance3D.new()
        var box := BoxMesh.new()
        box.size = Vector3(size.x, foundation_depth, size.z)
        plate.mesh = box
        plate.position = Vector3(0, -size.y * 0.5 - foundation_depth * 0.5, 0)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.35, 0.33, 0.30)
        mat.roughness = 0.95
        plate.material_override = mat
        machine.add_child(plate)
    credits -= cost
    _update_progression_hud()
    _flash("Placed %s  (-%d cr)" % [selected_machine, cost])
    if tool_viewmodel != null:
        tool_viewmodel.trigger_kick(0.9)
    placed_machines.append(machine)
    if net != null and net.is_host():
        net.register_machine(machine)

# ---- Timed drill ---------------------------------------------------------
func _update_drill(delta: float) -> void:
    if build_mode or _any_ui_open() or asteroid == null:
        drill_progress = 0.0
        _update_drill_bar()
        if tool_viewmodel != null:
            tool_viewmodel.set_drill_beam(false)
        if audio != null:
            audio.set_drill(false)
        return
    if not (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or debug_drill_hold):
        if drill_progress > 0.0:
            drill_progress = 0.0
            _update_drill_bar()
        if tool_viewmodel != null:
            tool_viewmodel.set_drill_beam(false)
        if audio != null:
            audio.set_drill(false)
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * effective_drill_range()
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        drill_progress = 0.0
        _update_drill_bar()
        if tool_viewmodel != null:
            tool_viewmodel.set_drill_beam(false)
        if audio != null:
            audio.set_drill(false)
        return
    var v: Vector3i = hit["voxel"]
    if v != drill_target:
        drill_target = v
        drill_progress = 0.0
    var mat: int = asteroid.get_voxel(v.x, v.y, v.z)
    var hardness: float = asteroid.hardness_of(mat)
    if tool_viewmodel != null:
        tool_viewmodel.set_drill_beam(true, hit["position"], Materials.color_of(mat))
    if audio != null:
        audio.set_drill(true, hardness)
    drill_progress += (effective_drill_power() / hardness) * delta
    _update_drill_bar()
    if drill_progress >= 1.0:
        drill_progress = 0.0
        drill_target = Vector3i(9999, 9999, 9999)
        if tool_viewmodel != null:
            tool_viewmodel.trigger_kick(1.1)
        _break_voxel(v, mat)

func _break_voxel(v: Vector3i, mat: int) -> void:
    var spin_before: float = asteroid.get_spin_rpm()
    var center := Vector3(v.x + 0.5, v.y + 0.5, v.z + 0.5)
    var t0 := Time.get_ticks_msec()
    var removed: int = asteroid.drill_sphere(center, 0.6)
    var dt := Time.get_ticks_msec() - t0
    if removed > 0:
        _spawn_pickup(center, mat, 1)
        if audio != null:
            audio.play_break(center, 0.9 + float(mat) * 0.04)
        VFX.drill_chips(asteroid, center, Materials.color_of(mat))
        _update_hud()
        _flash_mass(removed, dt, spin_before)

func _spawn_pickup(pos: Vector3, mat: int, units: int) -> void:
    var net := _network()
    if net != null and net.is_online():
        net.spawn_pickup(mat, units, pos)
        return
    var PickupScript = load("res://game/world/pickup.gd")
    if PickupScript == null:
        return
    var pk = PickupScript.new()
    pk.setup(mat, units)
    var parent: Node = get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(pk)
    pk.global_position = pos + Vector3(randf_range(-0.3, 0.3), 0.6, randf_range(-0.3, 0.3))

func try_collect(mat: int, units: int) -> bool:
    if cargo_units + units > cargo_cap():
        _flash("Cargo full — sell at terminal (T)")
        return false
    cargo[mat] = cargo.get(mat, 0) + units
    cargo_units += units
    _update_cargo_label()
    if audio != null:
        audio.play_pickup()
    _flash("+%d %s" % [units, _mat_name(mat)])
    return true

func _mat_name(mat: int) -> String:
    return Materials.name_of(mat)

# ---- Demolition charges --------------------------------------------------
func _place_charge() -> void:
    if asteroid == null:
        return
    if charges <= 0:
        _flash("No charges — buy one at the terminal (T)")
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 8.0
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        _flash("No surface in range")
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_place_charge(hit["position"] + hit["normal"] * 0.3)
        _flash("Charge requested from crew bank")
        return
    var ChargeScript = load("res://game/factory/charge.gd")
    if ChargeScript == null:
        return
    var c = ChargeScript.new()
    var parent: Node = get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(c)
    c.global_position = hit["position"] + hit["normal"] * 0.3
    placed_charges.append(c)
    charges -= 1
    _update_progression_hud()
    if audio != null:
        audio.play_charge_arm(c.global_position)
    if net != null and net.is_host():
        net.register_charge(c)
    _flash("Charge placed (%d left) — H to detonate" % charges)

func _detonate_charges() -> void:
    var net := _network()
    if net != null and net.is_client():
        if placed_charges.is_empty():
            _flash("No charges placed")
            return
        net.request_detonate_charges()
        _flash("Detonation requested")
        return
    _detonate_charges_host()
    if net != null and net.is_host():
        net.broadcast_charges_clear()

func _detonate_charges_host() -> void:
    if placed_charges.is_empty():
        _flash("No charges placed")
        return
    var list := placed_charges.duplicate()
    placed_charges.clear()
    for c in list:
        if not is_instance_valid(c):
            continue
        var pos: Vector3 = c.global_position
        var spin_before: float = asteroid.get_spin_rpm()
        var t0 := Time.get_ticks_msec()
        var blast_r := effective_blast_radius()
        var removed: int = asteroid.drill_sphere(pos, blast_r)
        var dt := Time.get_ticks_msec() - t0
        if audio != null:
            audio.play_explosion(pos)
        VFX.blast(asteroid, pos, blast_r)
        var net_fx := _network()
        if net_fx != null and net_fx.is_host():
            net_fx.broadcast_blast_fx(pos, blast_r)
        if removed > 0:
            _scatter_drops(pos, asteroid.last_removed_materials)
            _update_hud()
            _flash_mass(removed, dt, spin_before)
        c.queue_free()
    if tool_viewmodel != null:
        tool_viewmodel.trigger_kick(1.4)

func _scatter_drops(pos: Vector3, materials: Dictionary) -> void:
    for mat in materials:
        var count: int = materials[mat]
        var pickups: int = clampi(int(ceil(count / 8.0)), 1, 8)
        var per: int = int(ceil(float(count) / pickups))
        for i in range(pickups):
            _spawn_pickup(pos + Vector3(randf_range(-2, 2), randf_range(-1, 2), randf_range(-2, 2)), mat, per)

func _try_start_arrival(skip: bool) -> void:
    if arrival_active or skip:
        return
    asteroid = get_tree().get_first_node_in_group("asteroid")
    if asteroid == null:
        call_deferred("_try_start_arrival", skip)
        return
    _start_arrival_sequence()

func _start_arrival_sequence() -> void:
    arrival_active = true
    arrival_timer = 0.0
    welcome_open = false
    if welcome_panel != null:
        welcome_panel.visible = false
    # Place the player far from the asteroid, looking at it
    var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
    var away := Vector3(0, r + 40.0, 0)
    arrival_start_pos = away
    arrival_end_pos = Vector3(0, r + 2.0, 0)
    global_position = arrival_start_pos
    var spawn_up: Vector3 = (global_position - asteroid.global_position).normalized()
    body_basis = _surface_basis(spawn_up, yaw)
    global_transform = Transform3D(body_basis, global_position)
    pitch = -0.35
    if camera != null:
        camera.rotation = Vector3(pitch, 0, 0)
    # Create arrival subtitle label
    arrival_label = Label.new()
    arrival_label.position = Vector2(40, 600)
    arrival_label.size = Vector2(600, 60)
    arrival_label.add_theme_font_size_override("font_size", 18)
    arrival_label.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
    arrival_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    $HUD.add_child(arrival_label)
    arrival_skip_hint = Label.new()
    arrival_skip_hint.position = Vector2(40, 670)
    arrival_skip_hint.size = Vector2(600, 30)
    arrival_skip_hint.add_theme_font_size_override("font_size", 13)
    arrival_skip_hint.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
    arrival_skip_hint.text = "SPACE / ENTER to skip"
    $HUD.add_child(arrival_skip_hint)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _update_arrival(delta: float) -> void:
    if not arrival_active:
        return
    arrival_timer += delta
    var total := 10.0
    var t := clampf(arrival_timer / total, 0.0, 1.0)
    # Camera slowly approaches
    global_position = arrival_start_pos.lerp(arrival_end_pos, t * t)
    var up: Vector3 = (global_position - asteroid.global_position).normalized()
    if up.length() < 0.1:
        up = Vector3.UP
    body_basis = _surface_basis(up, yaw)
    global_transform = Transform3D(body_basis, global_position)
    pitch = lerpf(-0.35, -0.5, t)
    if camera != null:
        camera.rotation = Vector3(pitch, 0, 0)
    # Radio chatter
    var messages := [
        [0.0, "MAGS (charter operator): Rockhound, you're cleared for approach. Cinder Shelf 7 is on the scope."],
        [1.5, "MAGS: Spin is light, mass is nominal. Watch your cargo — 200 u cap, no exceptions."],
        [3.0, "MAGS: Drill the iron, smelt the steel, build the beams. Six beams and the charter is yours."],
        [4.5, "MAGS: Newer claims need licenses. Rustline and Glass Belt are on the board if you survive this one."],
        [6.0, "MAGS: Co-op is available — press C to host or join. Crew shares a bank, you keep your own cargo."],
        [7.5, "MAGS: Deploy when ready. Good luck, prospector."],
        [9.0, "DEPLOYING — mag-boots armed, drill online, scanner warm."],
    ]
    var current_msg := ""
    for m in messages:
        if arrival_timer >= float(m[0]):
            current_msg = str(m[1])
    if arrival_label != null:
        arrival_label.text = current_msg
    # Deploy
    if arrival_timer >= total:
        _finish_arrival()

func _finish_arrival() -> void:
    arrival_active = false
    if arrival_label != null:
        arrival_label.queue_free()
        arrival_label = null
    if arrival_skip_hint != null:
        arrival_skip_hint.queue_free()
        arrival_skip_hint = null
    # Place on surface
    var r: float = asteroid.radius_m if "radius_m" in asteroid else 25.0
    global_position = Vector3(0, r + 2.0, 0)
    pitch = -0.5
    var spawn_up: Vector3 = (global_position - asteroid.global_position).normalized()
    body_basis = _surface_basis(spawn_up, yaw)
    global_transform = Transform3D(body_basis, global_position)
    if camera != null:
        camera.rotation = Vector3(pitch, 0, 0)
    welcome_open = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _flash("Welcome to Cinder Shelf 7 — hold Q to scan, F1 for controls.")

func _skip_arrival() -> void:
    if not arrival_active:
        return
    arrival_timer = 9.5
    _update_arrival(0.5)

func _dismiss_welcome() -> void:
    if not welcome_open:
        return
    welcome_open = false
    if welcome_panel != null:
        welcome_panel.visible = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if audio != null:
        audio.play_click()
    _flash("Welcome to Cinder Shelf 7 — hold Q to scan.")

func _claim_manager() -> Node:
    return get_node_or_null("/root/ClaimManager")

func _network() -> Node:
    return get_node_or_null("/root/NetworkManager")

func _tech() -> Node:
    return get_node_or_null("/root/TechTree")

func cargo_cap() -> int:
    var t := _tech()
    return CARGO_CAP + (int(t.get_bonus("cargo_cap")) if t != null else 0)

func effective_drill_power() -> float:
    var t := _tech()
    return drill_power * (1.0 + (t.get_bonus("drill_power") if t != null else 0.0))

func effective_drill_range() -> float:
    var t := _tech()
    return drill_range + (t.get_bonus("drill_range") if t != null else 0.0)

func sell_multiplier() -> float:
    var t := _tech()
    return 1.0 + (t.get_bonus("sell_bonus") if t != null else 0.0)

func effective_blast_radius() -> float:
    var t := _tech()
    return CHARGE_BLAST + (t.get_bonus("blast_radius") if t != null else 0.0)

func jetpack_efficiency() -> float:
    var t := _tech()
    return t.get_bonus("jetpack_efficiency") if t != null else 0.0

func _buildable_machines() -> Array:
    var tt := get_node_or_null("/root/TechTree")
    if tt == null:
        return MACHINE_ORDER
    var out := []
    for m in MACHINE_ORDER:
        if tt.is_machine_unlocked(m):
            out.append(m)
    return out

func _toggle_claim_board() -> void:
    if claim_open:
        _close_claim_board()
    else:
        _open_claim_board()

func _open_claim_board() -> void:
    if coop_open:
        _close_coop_panel()
    if terminal_open:
        _close_terminal()
    if inventory_open:
        _close_inventory()
    if build_mode:
        build_mode = false
        if hologram != null:
            hologram.visible = false
    claim_open = true
    velocity = Vector3.ZERO
    claim_board_ui.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    _refresh_claim_board()

func _close_claim_board() -> void:
    claim_open = false
    if claim_board_ui != null:
        claim_board_ui.visible = false
    if not terminal_open and not inventory_open:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_claim_action(id: String) -> void:
    var cm := _claim_manager()
    if cm == null or cm.busy:
        return
    var net := _network()
    if net != null and net.is_online() and id != cm.current_id:
        _flash("Claim licenses and travel are disabled in co-op sessions")
        return
    var info: Dictionary = cm.get_claim_info(id)
    if info["current"]:
        return
    if not info["unlocked"]:
        var def: Dictionary = info["def"]
        var cost := int(def.get("unlock_cost", 0))
        if not cm.has_license(id, self):
            _flash("Requires Sector License %s (open the claim board to upgrade)" % cm.required_license(id))
            return
        if cm.unlock_claim(id, self):
            _flash("Claim license acquired: %s" % def.get("name", id))
            _refresh_claim_board()
        else:
            _flash("Need %d cr for %s" % [cost, def.get("name", id)])
        return
    if cm.travel_to(id, self):
        _close_claim_board()
    else:
        _flash("Cannot travel to %s" % id)

func _on_holding_action(id: String) -> void:
    var cm := _claim_manager()
    if cm == null:
        return
    var net := _network()
    if net != null and net.is_online():
        _flash("Holdings are managed by the host in co-op")
        return
    var info: Dictionary = cm.get_claim_info(id)
    var holding: Dictionary = info.get("holding", {})
    var claim_name := str(info["def"].get("name", id))
    if holding.is_empty():
        if cm.establish_holding(id, self):
            _flash("Holding established at %s" % claim_name)
        else:
            _flash("Need 1 mark + 300 cr, and the claim must be visited")
        _refresh_claim_board()
        return
    var cond := float(holding.get("condition", 1.0))
    if cond < 1.0:
        if cm.repair_holding(id, self):
            _flash("Holding repaired at %s" % claim_name)
        else:
            _flash("Need %d cr to repair" % int(round((1.0 - cond) * 300.0)))
    else:
        var got: int = cm.collect_holding(id, self)
        if got > 0:
            _flash("Collected %d units from %s" % [got, claim_name])
        else:
            _flash("Nothing to collect (or cargo full)")
    _refresh_claim_board()

func _on_upgrade_license() -> void:
    var cm := _claim_manager()
    if cm == null:
        return
    var net := _network()
    if net != null and net.is_online():
        _flash("Sector licenses are managed by the host in co-op")
        return
    var next: String = cm.next_license_for(self)
    if next.is_empty():
        _flash("Sector License A is the highest tier")
        return
    if cm.try_upgrade_license(self):
        _flash("Sector License upgraded to %s" % next)
        _refresh_claim_board()
    else:
        var cost: Dictionary = cm.license_cost(next)
        _flash("Need %d marks + %d cr for License %s" % [
            int(cost.get("marks", 0)), int(cost.get("credits", 0)), next])

func _toggle_coop_panel() -> void:
    if coop_open:
        _close_coop_panel()
    else:
        _open_coop_panel()

func _open_coop_panel() -> void:
    if terminal_open:
        _close_terminal()
    if inventory_open:
        _close_inventory()
    if claim_open:
        _close_claim_board()
    if build_mode:
        build_mode = false
        if hologram != null:
            hologram.visible = false
    coop_open = true
    velocity = Vector3.ZERO
    coop_ui.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    _refresh_coop_panel()

func _close_coop_panel() -> void:
    coop_open = false
    if coop_ui != null:
        coop_ui.visible = false
    if not terminal_open and not inventory_open and not claim_open:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_host_pressed() -> void:
    var net := _network()
    if net != null:
        net.host_game(7777)
    _refresh_coop_panel()

func _on_join_pressed() -> void:
    var net := _network()
    if net != null:
        net.join_game(coop_ip.text, 7777)
    _refresh_coop_panel()

func _on_leave_pressed() -> void:
    var net := _network()
    if net != null:
        net.disconnect_network()
    _refresh_coop_panel()

func _on_net_status_changed(_text: String) -> void:
    _refresh_coop_panel()

func _on_net_players_changed(_count: int) -> void:
    _refresh_coop_panel()

func _make_inventory_slot(mat: int) -> PanelContainer:
    return inventory_panel._make_inventory_slot(mat)

func _create_inventory_ui() -> void:
    inventory_panel = InventoryPanelScript.new(self)
    inventory_panel.setup()

func _refresh_inventory() -> void:
    if inventory_panel != null:
        inventory_panel._refresh_inventory()

func _toggle_blueprint_panel() -> void:
    if blueprint_panel == null:
        return
    blueprint_panel_open = not blueprint_panel_open
    if blueprint_panel_open:
        blueprint_panel.show_panel()
    else:
        blueprint_panel.close()

func _toggle_contract_panel() -> void:
    if contract_panel == null:
        return
    contract_open = not contract_open
    if contract_open:
        contract_panel.show_panel()
    else:
        contract_panel.close()

func _toggle_achievements_panel() -> void:
    if achievements_panel == null:
        return
    achievements_open = not achievements_open
    if achievements_open:
        if tech_panel != null:
            tech_panel.close()
        achievements_panel.show_panel()
    else:
        achievements_panel.close()

func _toggle_recipe_book() -> void:
    if recipe_book_panel == null:
        return
    recipe_book_open = not recipe_book_open
    if recipe_book_open:
        var looked := ""
        var mp = get_tree().get_first_node_in_group("machine_panel")
        if mp != null and mp.has_method("get_target_machine_type"):
            looked = mp.get_target_machine_type()
        recipe_book_panel.show_panel(looked)
    else:
        recipe_book_panel.close()

func _toggle_tech_panel() -> void:
    if tech_panel == null:
        return
    tech_open = not tech_open
    if tech_open:
        if inventory_panel != null:
            inventory_panel._close_inventory()
        if terminal_panel != null:
            terminal_panel._close_terminal()
        tech_panel.show_panel()
    else:
        tech_panel.close()

func _toggle_inventory() -> void:
    if inventory_panel != null:
        inventory_panel._toggle_inventory()

func _open_inventory() -> void:
    if inventory_panel != null:
        inventory_panel._open_inventory()

func _close_inventory() -> void:
    if inventory_panel != null:
        inventory_panel._close_inventory()

func _on_jettison_one() -> void:
    if inventory_panel != null:
        inventory_panel._on_jettison_one()

func _on_jettison_stack() -> void:
    if inventory_panel != null:
        inventory_panel._on_jettison_stack()

func _on_vent_rock() -> void:
    if inventory_panel != null:
        inventory_panel._on_vent_rock()

func _try_cycle_config() -> void:
    var near := _nearest_machine(5.0)
    if near == null:
        _flash("No configurable machine nearby")
        return
    if near.has_method("cycle_filter"):
        near.cycle_filter()
        _flash("Filter material: %s" % Materials.name_of(near.filter_mat))
    elif near.has_method("cycle_ratio"):
        near.cycle_ratio()
        _flash("Splitter ratio: %s" % near.ratio_text())
    else:
        _flash("No configurable machine nearby")

func _try_terminal() -> void:
    if terminal_open:
        _close_terminal()
        return
    if coop_open:
        _close_coop_panel()
    if claim_open:
        _close_claim_board()
    if inventory_open:
        _close_inventory()
    if build_mode:
        build_mode = false
        if hologram != null:
            hologram.visible = false
    for t in get_tree().get_nodes_in_group("terminal"):
        if t.global_position.distance_to(global_position) < 6.0:
            terminal_open = true
            if terminal_panel != null:
                terminal_panel.terminal_open = true
            terminal_ui.visible = true
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            _refresh_terminal()
            return
    _flash("No terminal nearby")

func _refresh_claim_board() -> void:
    if claim_board_panel != null:
        claim_board_panel.refresh()

func _refresh_coop_panel() -> void:
    if coop_panel != null:
        coop_panel.refresh()

func _refresh_terminal() -> void:
    if terminal_info == null:
        return
    var charter := "COMPLETE  (+%d cr)" % CONTRACT_REWARD if contract_complete else "%d/%d beams delivered" % [contract_delivered, CONTRACT_TARGET]
    terminal_info.text = "Credits: %d   ·   Charges: %d   ·   Drill Mk %d (%.1f m)\nCharter: %s" % [
        credits, charges, drill_level, drill_range, charter]
    for mat in SELLABLE_MATS:
        var n: int = int(cargo.get(mat, 0))
        var row: Dictionary = terminal_sell_rows.get(mat, {})
        if row.is_empty():
            continue
        var units: Label = row["units"]
        units.text = "%d u" % n
        var spin: SpinBox = row["spin"]
        spin.max_value = maxi(n, 1)
        spin.get_line_edit().editable = n > 0
        spin.value = clampf(spin.value, 1, maxi(n, 1)) if n > 0 else 1
        var sell: Button = row["sell"]
        var all: Button = row["all"]
        sell.disabled = n <= 0
        all.disabled = n <= 0
        var row_control: HBoxContainer = row["row"]
        row_control.modulate = Color(1, 1, 1, 1) if n > 0 else Color(0.62, 0.67, 0.72, 0.55)
    if terminal_contract_button != null:
        if contract_complete:
            terminal_contract_button.text = "Charter complete  (+%d cr paid)" % CONTRACT_REWARD
            terminal_contract_button.disabled = true
        else:
            var beams: int = int(cargo.get(MAT_BEAM, 0))
            terminal_contract_button.text = "Deliver beams to charter  (%d/%d, +%d cr)" % [
                contract_delivered + mini(beams, CONTRACT_TARGET - contract_delivered), CONTRACT_TARGET, CONTRACT_REWARD]
            terminal_contract_button.disabled = beams <= 0
    if terminal_forge_button != null:
        if not contract_complete:
            terminal_forge_button.text = "Cold Forge contract  (locked — finish charter)"
            terminal_forge_button.disabled = true
        elif forge_complete:
            terminal_forge_button.text = "Cold Forge complete  (+%d cr paid)" % FORGE_REWARD
            terminal_forge_button.disabled = true
        else:
            var frames: int = int(cargo.get(MAT_FRAME, 0))
            var beams: int = int(cargo.get(MAT_BEAM, 0))
            terminal_forge_button.text = "Cold Forge: %d/%d frames · %d/%d beams  (+%d cr)" % [
                mini(frames, FORGE_FRAME_TARGET), FORGE_FRAME_TARGET,
                mini(beams, FORGE_BEAM_TARGET), FORGE_BEAM_TARGET, FORGE_REWARD]
            terminal_forge_button.disabled = frames < FORGE_FRAME_TARGET or beams < FORGE_BEAM_TARGET
    if terminal_electronics_button != null:
        if not forge_complete:
            terminal_electronics_button.text = "Electronics contract  (locked — finish Cold Forge)"
            terminal_electronics_button.disabled = true
        elif electronics_complete:
            terminal_electronics_button.text = "Electronics complete  (+%d cr paid)" % ELECTRONICS_REWARD
            terminal_electronics_button.disabled = true
        else:
            var units: int = int(cargo.get(MAT_CONTROL_UNIT, 0))
            var circuits: int = int(cargo.get(MAT_CIRCUIT, 0))
            terminal_electronics_button.text = "Electronics: %d/%d control units · %d/%d circuits  (+%d cr)" % [
                mini(units, ELECTRONICS_CONTROL_TARGET), ELECTRONICS_CONTROL_TARGET,
                mini(circuits, ELECTRONICS_CIRCUIT_TARGET), ELECTRONICS_CIRCUIT_TARGET, ELECTRONICS_REWARD]
            terminal_electronics_button.disabled = units < ELECTRONICS_CONTROL_TARGET or circuits < ELECTRONICS_CIRCUIT_TARGET
    if terminal_alloy_button != null:
        if not electronics_complete:
            terminal_alloy_button.text = "Alloy contract  (locked — finish Electronics)"
            terminal_alloy_button.disabled = true
        elif alloy_complete:
            terminal_alloy_button.text = "Alloy complete  (+%d cr paid)" % ALLOY_REWARD
            terminal_alloy_button.disabled = true
        else:
            var ni: int = int(cargo.get(Materials.NICKEL_INGOT, 0))
            var al: int = int(cargo.get(Materials.ALUMINUM_INGOT, 0))
            var pl: int = int(cargo.get(Materials.PLATE, 0))
            terminal_alloy_button.text = "Alloy: %d/%d nickel · %d/%d aluminum · %d/%d plate  (+%d cr)" % [
                mini(ni, ALLOY_NICKEL_TARGET), ALLOY_NICKEL_TARGET,
                mini(al, ALLOY_ALUMINUM_TARGET), ALLOY_ALUMINUM_TARGET,
                mini(pl, ALLOY_PLATE_TARGET), ALLOY_PLATE_TARGET, ALLOY_REWARD]
            terminal_alloy_button.disabled = ni < ALLOY_NICKEL_TARGET or al < ALLOY_ALUMINUM_TARGET or pl < ALLOY_PLATE_TARGET
    if terminal_systems_button != null:
        if not alloy_complete:
            terminal_systems_button.text = "Systems contract  (locked — finish Alloy)"
            terminal_systems_button.disabled = true
        elif systems_complete:
            terminal_systems_button.text = "Systems complete  (+%d cr paid)" % SYSTEMS_REWARD
            terminal_systems_button.disabled = true
        else:
            var cpu: int = int(cargo.get(Materials.COMPUTER, 0))
            var sen: int = int(cargo.get(Materials.SENSOR, 0))
            var srv: int = int(cargo.get(Materials.SERVO, 0))
            terminal_systems_button.text = "Systems: %d/%d computers · %d/%d sensors · %d/%d servos  (+%d cr)" % [
                mini(cpu, SYSTEMS_COMPUTER_TARGET), SYSTEMS_COMPUTER_TARGET,
                mini(sen, SYSTEMS_SENSOR_TARGET), SYSTEMS_SENSOR_TARGET,
                mini(srv, SYSTEMS_SERVO_TARGET), SYSTEMS_SERVO_TARGET, SYSTEMS_REWARD]
            terminal_systems_button.disabled = cpu < SYSTEMS_COMPUTER_TARGET or sen < SYSTEMS_SENSOR_TARGET or srv < SYSTEMS_SERVO_TARGET
    if terminal_research_button != null:
        if not systems_complete:
            terminal_research_button.text = "Research contract  (locked — finish Systems)"
            terminal_research_button.disabled = true
        elif research_complete:
            terminal_research_button.text = "Research complete  (+%d cr paid)" % RESEARCH_REWARD
            terminal_research_button.disabled = true
        else:
            var rd: int = int(cargo.get(Materials.RESEARCH_DATA, 0))
            var sp: int = int(cargo.get(Materials.SCIENCE_PACK, 0))
            terminal_research_button.text = "Research: %d/%d data · %d/%d science  (+%d cr)" % [
                mini(rd, RESEARCH_DATA_TARGET), RESEARCH_DATA_TARGET,
                mini(sp, RESEARCH_SCIENCE_TARGET), RESEARCH_SCIENCE_TARGET, RESEARCH_REWARD]
            terminal_research_button.disabled = rd < RESEARCH_DATA_TARGET or sp < RESEARCH_SCIENCE_TARGET
    if terminal_energy_button != null:
        if not research_complete:
            terminal_energy_button.text = "Energy contract  (locked — finish Research)"
            terminal_energy_button.disabled = true
        elif energy_complete:
            terminal_energy_button.text = "Energy complete  (+%d cr paid)" % ENERGY_REWARD
            terminal_energy_button.disabled = true
        else:
            var sa: int = int(cargo.get(Materials.SOLAR_ARRAY, 0))
            var fc: int = int(cargo.get(Materials.FUSION_CORE, 0))
            terminal_energy_button.text = "Energy: %d/%d solar arrays · %d/%d fusion cores  (+%d cr)" % [
                mini(sa, ENERGY_SOLAR_TARGET), ENERGY_SOLAR_TARGET,
                mini(fc, ENERGY_FUSION_TARGET), ENERGY_FUSION_TARGET, ENERGY_REWARD]
            terminal_energy_button.disabled = sa < ENERGY_SOLAR_TARGET or fc < ENERGY_FUSION_TARGET

func _on_deliver_forge_contract() -> void:
    if not contract_complete:
        _flash("Finish the charter contract first")
        return
    if forge_complete:
        _flash("Cold Forge already complete")
        return
    var frames: int = int(cargo.get(MAT_FRAME, 0))
    var beams: int = int(cargo.get(MAT_BEAM, 0))
    if frames < FORGE_FRAME_TARGET or beams < FORGE_BEAM_TARGET:
        _flash("Need %d machine frames + %d steel beams" % [FORGE_FRAME_TARGET, FORGE_BEAM_TARGET])
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_forge_delivery(cargo.duplicate(), cargo_units)
        cargo[MAT_FRAME] = frames - FORGE_FRAME_TARGET
        if cargo[MAT_FRAME] <= 0:
            cargo.erase(MAT_FRAME)
        cargo[MAT_BEAM] = beams - FORGE_BEAM_TARGET
        if cargo[MAT_BEAM] <= 0:
            cargo.erase(MAT_BEAM)
        cargo_units -= FORGE_FRAME_TARGET + FORGE_BEAM_TARGET
        _update_cargo_label()
        _flash("Delivered Cold Forge components to crew")
        return
    cargo[MAT_FRAME] = frames - FORGE_FRAME_TARGET
    if cargo[MAT_FRAME] <= 0:
        cargo.erase(MAT_FRAME)
    cargo[MAT_BEAM] = beams - FORGE_BEAM_TARGET
    if cargo[MAT_BEAM] <= 0:
        cargo.erase(MAT_BEAM)
    cargo_units -= FORGE_FRAME_TARGET + FORGE_BEAM_TARGET
    forge_complete = true
    credits += FORGE_REWARD
    credits_earned += FORGE_REWARD
    charter_marks += 1
    if beep_player != null:
        beep_player.play()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("COLD FORGE COMPLETE  +%d cr" % FORGE_REWARD)

func _on_deliver_electronics_contract() -> void:
    if not forge_complete:
        _flash("Finish the Cold Forge contract first")
        return
    if electronics_complete:
        _flash("Electronics contract already complete")
        return
    var units: int = int(cargo.get(MAT_CONTROL_UNIT, 0))
    var circuits: int = int(cargo.get(MAT_CIRCUIT, 0))
    if units < ELECTRONICS_CONTROL_TARGET or circuits < ELECTRONICS_CIRCUIT_TARGET:
        _flash("Need %d control units + %d circuits" % [ELECTRONICS_CONTROL_TARGET, ELECTRONICS_CIRCUIT_TARGET])
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_electronics_delivery(cargo.duplicate(), cargo_units)
        cargo[MAT_CONTROL_UNIT] = units - ELECTRONICS_CONTROL_TARGET
        if cargo[MAT_CONTROL_UNIT] <= 0:
            cargo.erase(MAT_CONTROL_UNIT)
        cargo[MAT_CIRCUIT] = circuits - ELECTRONICS_CIRCUIT_TARGET
        if cargo[MAT_CIRCUIT] <= 0:
            cargo.erase(MAT_CIRCUIT)
        cargo_units -= ELECTRONICS_CONTROL_TARGET + ELECTRONICS_CIRCUIT_TARGET
        _update_cargo_label()
        _flash("Delivered electronics to crew contract")
        return
    cargo[MAT_CONTROL_UNIT] = units - ELECTRONICS_CONTROL_TARGET
    if cargo[MAT_CONTROL_UNIT] <= 0:
        cargo.erase(MAT_CONTROL_UNIT)
    cargo[MAT_CIRCUIT] = circuits - ELECTRONICS_CIRCUIT_TARGET
    if cargo[MAT_CIRCUIT] <= 0:
        cargo.erase(MAT_CIRCUIT)
    cargo_units -= ELECTRONICS_CONTROL_TARGET + ELECTRONICS_CIRCUIT_TARGET
    electronics_complete = true
    credits += ELECTRONICS_REWARD
    credits_earned += ELECTRONICS_REWARD
    charter_marks += 1
    if audio != null:
        audio.play_success()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("ELECTRONICS CONTRACT COMPLETE  +%d cr" % ELECTRONICS_REWARD)

func _on_deliver_alloy_contract() -> void:
    if not electronics_complete:
        _flash("Finish the Electronics contract first")
        return
    if alloy_complete:
        _flash("Alloy contract already complete")
        return
    var ni: int = int(cargo.get(Materials.NICKEL_INGOT, 0))
    var al: int = int(cargo.get(Materials.ALUMINUM_INGOT, 0))
    var pl: int = int(cargo.get(Materials.PLATE, 0))
    if ni < ALLOY_NICKEL_TARGET or al < ALLOY_ALUMINUM_TARGET or pl < ALLOY_PLATE_TARGET:
        _flash("Need %d nickel + %d aluminum + %d plate" % [ALLOY_NICKEL_TARGET, ALLOY_ALUMINUM_TARGET, ALLOY_PLATE_TARGET])
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_alloy_delivery(cargo.duplicate(), cargo_units)
        _consume_alloy()
        _update_cargo_label()
        _flash("Delivered alloy to crew contract")
        return
    _consume_alloy()
    alloy_complete = true
    credits += ALLOY_REWARD
    credits_earned += ALLOY_REWARD
    charter_marks += 1
    if audio != null:
        audio.play_success()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("ALLOY CONTRACT COMPLETE  +%d cr" % ALLOY_REWARD)

func _consume_alloy() -> void:
    cargo[Materials.NICKEL_INGOT] = int(cargo.get(Materials.NICKEL_INGOT, 0)) - ALLOY_NICKEL_TARGET
    if cargo[Materials.NICKEL_INGOT] <= 0:
        cargo.erase(Materials.NICKEL_INGOT)
    cargo[Materials.ALUMINUM_INGOT] = int(cargo.get(Materials.ALUMINUM_INGOT, 0)) - ALLOY_ALUMINUM_TARGET
    if cargo[Materials.ALUMINUM_INGOT] <= 0:
        cargo.erase(Materials.ALUMINUM_INGOT)
    cargo[Materials.PLATE] = int(cargo.get(Materials.PLATE, 0)) - ALLOY_PLATE_TARGET
    if cargo[Materials.PLATE] <= 0:
        cargo.erase(Materials.PLATE)
    cargo_units -= ALLOY_NICKEL_TARGET + ALLOY_ALUMINUM_TARGET + ALLOY_PLATE_TARGET

func _on_deliver_systems_contract() -> void:
    if not alloy_complete:
        _flash("Finish the Alloy contract first")
        return
    if systems_complete:
        _flash("Systems contract already complete")
        return
    var cpu: int = int(cargo.get(Materials.COMPUTER, 0))
    var sen: int = int(cargo.get(Materials.SENSOR, 0))
    var srv: int = int(cargo.get(Materials.SERVO, 0))
    if cpu < SYSTEMS_COMPUTER_TARGET or sen < SYSTEMS_SENSOR_TARGET or srv < SYSTEMS_SERVO_TARGET:
        _flash("Need %d computers + %d sensors + %d servos" % [SYSTEMS_COMPUTER_TARGET, SYSTEMS_SENSOR_TARGET, SYSTEMS_SERVO_TARGET])
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_systems_delivery(cargo.duplicate(), cargo_units)
        _consume_systems()
        _update_cargo_label()
        _flash("Delivered systems to crew contract")
        return
    _consume_systems()
    systems_complete = true
    credits += SYSTEMS_REWARD
    credits_earned += SYSTEMS_REWARD
    charter_marks += 1
    if audio != null:
        audio.play_success()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("SYSTEMS CONTRACT COMPLETE  +%d cr" % SYSTEMS_REWARD)

func _consume_systems() -> void:
    for pair in [[Materials.COMPUTER, SYSTEMS_COMPUTER_TARGET], [Materials.SENSOR, SYSTEMS_SENSOR_TARGET], [Materials.SERVO, SYSTEMS_SERVO_TARGET]]:
        var mat: int = pair[0]
        var qty: int = pair[1]
        cargo[mat] = int(cargo.get(mat, 0)) - qty
        if cargo[mat] <= 0:
            cargo.erase(mat)
        cargo_units -= qty

func _on_deliver_research_contract() -> void:
    if not systems_complete:
        _flash("Finish the Systems contract first")
        return
    if research_complete:
        _flash("Research contract already complete")
        return
    var rd: int = int(cargo.get(Materials.RESEARCH_DATA, 0))
    var sp: int = int(cargo.get(Materials.SCIENCE_PACK, 0))
    if rd < RESEARCH_DATA_TARGET or sp < RESEARCH_SCIENCE_TARGET:
        _flash("Need %d research data + %d science packs" % [RESEARCH_DATA_TARGET, RESEARCH_SCIENCE_TARGET])
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_research_delivery(cargo.duplicate(), cargo_units)
        _consume_two(Materials.RESEARCH_DATA, RESEARCH_DATA_TARGET, Materials.SCIENCE_PACK, RESEARCH_SCIENCE_TARGET)
        _update_cargo_label()
        _flash("Delivered research to crew contract")
        return
    _consume_two(Materials.RESEARCH_DATA, RESEARCH_DATA_TARGET, Materials.SCIENCE_PACK, RESEARCH_SCIENCE_TARGET)
    research_complete = true
    credits += RESEARCH_REWARD
    credits_earned += RESEARCH_REWARD
    charter_marks += 1
    if audio != null:
        audio.play_success()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("RESEARCH CONTRACT COMPLETE  +%d cr" % RESEARCH_REWARD)

func _on_deliver_energy_contract() -> void:
    if not research_complete:
        _flash("Finish the Research contract first")
        return
    if energy_complete:
        _flash("Energy contract already complete")
        return
    var sa: int = int(cargo.get(Materials.SOLAR_ARRAY, 0))
    var fc: int = int(cargo.get(Materials.FUSION_CORE, 0))
    if sa < ENERGY_SOLAR_TARGET or fc < ENERGY_FUSION_TARGET:
        _flash("Need %d solar arrays + %d fusion cores" % [ENERGY_SOLAR_TARGET, ENERGY_FUSION_TARGET])
        return
    var net := _network()
    if net != null and net.is_client():
        net.request_energy_delivery(cargo.duplicate(), cargo_units)
        _consume_two(Materials.SOLAR_ARRAY, ENERGY_SOLAR_TARGET, Materials.FUSION_CORE, ENERGY_FUSION_TARGET)
        _update_cargo_label()
        _flash("Delivered energy systems to crew contract")
        return
    _consume_two(Materials.SOLAR_ARRAY, ENERGY_SOLAR_TARGET, Materials.FUSION_CORE, ENERGY_FUSION_TARGET)
    energy_complete = true
    credits += ENERGY_REWARD
    credits_earned += ENERGY_REWARD
    charter_marks += 1
    if audio != null:
        audio.play_success()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("ENERGY CONTRACT COMPLETE  +%d cr" % ENERGY_REWARD)

func _consume_two(mat_a: int, qty_a: int, mat_b: int, qty_b: int) -> void:
    cargo[mat_a] = int(cargo.get(mat_a, 0)) - qty_a
    if cargo[mat_a] <= 0:
        cargo.erase(mat_a)
    cargo[mat_b] = int(cargo.get(mat_b, 0)) - qty_b
    if cargo[mat_b] <= 0:
        cargo.erase(mat_b)
    cargo_units -= qty_a + qty_b

func _sell_units(mat: int, amount: int) -> void:
    var have: int = int(cargo.get(mat, 0))
    if have <= 0:
        _flash("No %s to sell" % Materials.name_of(mat))
        return
    amount = clampi(amount, 1, have)
    var net := _network()
    if net != null and net.is_client():
        net.request_sell(mat, amount, cargo.duplicate(), cargo_units)
        cargo[mat] = have - amount
        if cargo[mat] <= 0:
            cargo.erase(mat)
        cargo_units -= amount
        _update_cargo_label()
        _flash("Sold %d %s to crew market" % [amount, Materials.name_of(mat)])
        return
    var value: int = int(round(amount * Materials.sell_price(mat) * sell_multiplier()))
    cargo[mat] = have - amount
    if cargo[mat] <= 0:
        cargo.erase(mat)
    cargo_units -= amount
    credits += value
    credits_earned += value
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("Sold %d %s  (+%d cr)" % [amount, Materials.name_of(mat), value])

func _on_sell_material(mat: int, spin: SpinBox) -> void:
    _sell_units(mat, int(round(spin.value)))

func _on_sell_all(mat: int, _spin: SpinBox) -> void:
    _sell_units(mat, int(cargo.get(mat, 0)))

func _on_deliver_contract() -> void:
    var net := _network()
    if net != null and net.is_client():
        if contract_complete:
            _flash("Charter already complete")
            return
        var cbeams: int = cargo.get(MAT_BEAM, 0)
        if cbeams <= 0:
            _flash("No steel beams")
            return
        var cneed: int = CONTRACT_TARGET - contract_delivered
        var ctake: int = mini(cbeams, cneed)
        net.request_charter_delivery(ctake, cargo.duplicate(), cargo_units)
        cargo[MAT_BEAM] = cbeams - ctake
        if cargo[MAT_BEAM] <= 0:
            cargo.erase(MAT_BEAM)
        cargo_units -= ctake
        _update_cargo_label()
        _flash("Delivered %d beams to crew charter" % ctake)
        return
    if contract_complete:
        _flash("Charter already complete")
        return
    var beams: int = cargo.get(MAT_BEAM, 0)
    if beams <= 0:
        _flash("No steel beams — build a fabricator")
        return
    var need: int = CONTRACT_TARGET - contract_delivered
    var take: int = mini(beams, need)
    cargo[MAT_BEAM] = beams - take
    if cargo[MAT_BEAM] <= 0:
        cargo.erase(MAT_BEAM)
    cargo_units -= take
    contract_delivered += take
    if contract_delivered >= CONTRACT_TARGET:
        contract_complete = true
        credits += CONTRACT_REWARD
        credits_earned += CONTRACT_REWARD
        charter_marks += 1
        if audio != null:
            audio.play_success()
        elif beep_player != null:
            beep_player.play()
        _flash("CHARTER COMPLETE  +%d cr" % CONTRACT_REWARD)
    else:
        _flash("Charter delivery %d/%d beams" % [contract_delivered, CONTRACT_TARGET])
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()

func _on_buy_charge() -> void:
    var net := _network()
    if net != null and net.is_client():
        net.request_buy_charge()
        _flash("Requested crew charge purchase")
        return
    if credits < CHARGE_COST:
        _flash("Need %d cr" % CHARGE_COST)
        return
    credits -= CHARGE_COST
    charges += 1
    _update_progression_hud()
    _refresh_terminal()
    _flash("Bought a charge")

func _on_upgrade() -> void:
    var net := _network()
    if net != null and net.is_client():
        net.request_upgrade_drill()
        _flash("Requested crew drill upgrade")
        return
    if drill_level >= 3:
        _flash("Drill already maxed")
        return
    if credits < DRILL_UPGRADE_COST:
        _flash("Need %d cr" % DRILL_UPGRADE_COST)
        return
    credits -= DRILL_UPGRADE_COST
    drill_level += 1
    drill_power *= 2.0
    drill_range += 1.5
    _update_progression_hud()
    _refresh_terminal()
    _flash("Drill upgraded to Mk %d" % drill_level)

func _close_terminal() -> void:
    terminal_open = false
    if terminal_panel != null:
        terminal_panel.terminal_open = false
    if terminal_ui != null:
        terminal_ui.visible = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ---- Progression HUD -----------------------------------------------------
func _update_scan_hud() -> void:
    if scan_label == null or asteroid == null:
        return
    if not asteroid.has_method("get_composition"):
        return
    var comp: Dictionary = asteroid.get_composition()
    var iron: float = comp.get(2, 0.0)
    var ice: float = comp.get(3, 0.0)
    var copper: float = comp.get(11, 0.0)
    var silicon: float = comp.get(12, 0.0)
    var rock: float = comp.get(1, 0.0) + comp.get(4, 0.0)
    scan_label.text = "Scan%s  Fe %.1f%% · Ice %.1f%% · Cu %.1f%% · Si %.1f%% · Rock %.1f%%" % [
        " ●" if scan_strength > 0.2 else " ○", iron, ice, copper, silicon, rock]

func _update_progression_hud() -> void:
    if charges_label != null:
        charges_label.text = "Charges: %d   Drill Mk %d (%.1f m)" % [charges, drill_level, drill_range]
    if credits_label != null:
        credits_label.text = "Credits: %d   Marks: %d   License: %s" % [credits, charter_marks, sector_license]
    if contract_label != null:
        if contract_complete:
            contract_label.text = "Charter: COMPLETE  ·  +%d cr paid" % CONTRACT_REWARD
            contract_label.modulate = Color(0.5, 1.0, 0.6)
        else:
            contract_label.text = "Charter: deliver %d/%d steel beams" % [contract_delivered, CONTRACT_TARGET]
            contract_label.modulate = Color(0.95, 0.85, 0.45)
    if forge_label != null:
        if not contract_complete:
            forge_label.text = "Cold Forge: locked (finish charter)"
            forge_label.modulate = Color(0.55, 0.65, 0.75)
        elif forge_complete:
            forge_label.text = "Cold Forge: COMPLETE  ·  +%d cr" % FORGE_REWARD
            forge_label.modulate = Color(0.5, 1.0, 0.6)
        else:
            var frames: int = int(cargo.get(MAT_FRAME, 0))
            var beams: int = int(cargo.get(MAT_BEAM, 0))
            forge_label.text = "Cold Forge: %d/%d frames · %d/%d beams" % [
                mini(frames, FORGE_FRAME_TARGET), FORGE_FRAME_TARGET,
                mini(beams, FORGE_BEAM_TARGET), FORGE_BEAM_TARGET]
            forge_label.modulate = Color(0.55, 0.8, 0.95)
    if electronics_label != null:
        if not forge_complete:
            electronics_label.text = "Electronics: locked (finish Cold Forge)"
            electronics_label.modulate = Color(0.55, 0.65, 0.75)
        elif electronics_complete:
            electronics_label.text = "Electronics: COMPLETE  ·  +%d cr" % ELECTRONICS_REWARD
            electronics_label.modulate = Color(0.5, 1.0, 0.6)
        else:
            var units: int = int(cargo.get(MAT_CONTROL_UNIT, 0))
            var circuits: int = int(cargo.get(MAT_CIRCUIT, 0))
            electronics_label.text = "Electronics: %d/%d units · %d/%d circuits" % [
                mini(units, ELECTRONICS_CONTROL_TARGET), ELECTRONICS_CONTROL_TARGET,
                mini(circuits, ELECTRONICS_CIRCUIT_TARGET), ELECTRONICS_CIRCUIT_TARGET]
            electronics_label.modulate = Color(0.7, 0.65, 1.0)

func _update_drill_bar() -> void:
    if drill_bar == null:
        return
    drill_bar.value = drill_progress * 100.0
    drill_bar.visible = drill_progress > 0.001

func _collect_materials(materials: Dictionary) -> void:
    for mat in materials:
        if mat == MAT_IRON or mat == MAT_ICE:
            var add: int = materials[mat]
            var space: int = cargo_cap() - cargo_units
            add = mini(add, space)
            if add > 0:
                cargo[mat] = cargo.get(mat, 0) + add
                cargo_units += add
    _update_cargo_label()

func _try_deposit() -> bool:
    var near := _nearest_machine(5.0)
    if near == null:
        return false
    var net := _network()
    if net != null and net.is_client():
        return _try_deposit_client(near, net)
    # 1) deposit anything the machine accepts
    if near.has_method("accepts"):
        var moved := 0
        var mats := PackedStringArray()
        for mat in cargo.keys():
            if not near.accepts(mat):
                continue
            var n: int = cargo.get(mat, 0)
            if n <= 0:
                continue
            if near.add_input(mat, n):
                cargo_units -= n
                cargo.erase(mat)
                moved += n
                mats.append("%d %s" % [n, Materials.name_of(mat)])
        if moved > 0:
            ores_deposited += moved
            _update_cargo_label()
            _update_drill_bar()
            _flash("%s -> %s" % [", ".join(mats), _machine_title(near)])
            return true
    # 2) otherwise collect whatever it has produced
    if near.has_method("pull_one"):
        var space: int = cargo_cap() - cargo_units
        if space <= 0:
            _flash("Cargo full")
            return true
        var taken := {}
        while space > 0:
            var mat: int = near.pull_one()
            if mat < 0:
                break
            cargo[mat] = cargo.get(mat, 0) + 1
            cargo_units += 1
            space -= 1
            taken[mat] = taken.get(mat, 0) + 1
        if taken.size() > 0:
            var parts := PackedStringArray()
            for mat in taken:
                parts.append("+%d %s" % [taken[mat], Materials.name_of(mat)])
            _update_cargo_label()
            _flash(", ".join(parts))
            return true
    return true

func _try_deposit_client(near: Node, net: Node) -> bool:
    var net_id := int(near.get_meta("net_id", 0))
    if net_id <= 0:
        _flash("Machine is not networked yet")
        return false
    var deposits := {}
    if near.has_method("accepts"):
        for mat in cargo.keys():
            if near.accepts(mat) and int(cargo.get(mat, 0)) > 0:
                deposits[mat] = int(cargo[mat])
    if not deposits.is_empty():
        net.request_machine_deposit(net_id, deposits, cargo.duplicate(), cargo_units)
        var moved := 0
        for mat in deposits:
            moved += int(deposits[mat])
            cargo_units -= int(deposits[mat])
            cargo.erase(mat)
        ores_deposited += moved
        _update_cargo_label()
        _flash("Deposited to host machine")
        return true
    if near.has_method("get_output") and near.get_output() > 0:
        var space: int = cargo_cap() - cargo_units
        if space <= 0:
            _flash("Cargo full")
            return true
        net.request_machine_collect(net_id, space, cargo.duplicate(), cargo_units)
        _flash("Requesting output from host…")
        return true
    _flash("Machine idle")
    return true

func _cargo_value() -> int:
    var total := 0
    for mat in INVENTORY_MATS:
        total += int(cargo.get(mat, 0)) * Materials.sell_price(mat)
    return total

func _update_cargo_label() -> void:
    cargo_mass_kg = cargo_units * 10.0
    if inventory_open:
        _refresh_inventory()
    if cargo_label == null:
        return
    var suffix := "  FULL" if cargo_units >= cargo_cap() else ""
    cargo_label.text = "Cargo: %d/%d u  ·  %d cr  ·  [I] inventory%s" % [
        cargo_units, cargo_cap(), _cargo_value(), suffix]
    _update_progression_hud()

func _flash(text: String) -> void:
    if mass_flash != null:
        mass_flash.text = text
        mass_flash.modulate.a = 1.0
        flash_duration = 2.0
        flash_timer = flash_duration

func _update_suit(delta: float) -> void:
    suit_oxygen_s = maxf(0.0, suit_oxygen_s - delta)
    suit_power_s = maxf(0.0, suit_power_s - delta * 0.5)

func _raycast_down() -> Dictionary:
    var space := get_world_3d().direct_space_state
    if space == null:
        return {}
    var from := global_position
    var to := from + Vector3(0, -2.0, 0)
    var q := PhysicsRayQueryParameters3D.create(from, to)
    return space.intersect_ray(q)

func _update_hud() -> void:
    if asteroid == null:
        return
    if machine_count_label != null:
        var mc := get_tree().get_nodes_in_group("machine").size()
        machine_count_label.text = "Machines: %d" % mc
    var mass: float = asteroid.get_mass_t()
    var spin: float = asteroid.get_spin_rpm()
    var removed: float = asteroid.get_removed_mass_t()
    mass_label.text = "Mass: %.0f t" % mass
    mass_bar.value = mass
    var spin_pct: float = ((spin - initial_spin) / initial_spin) * 100.0 if initial_spin > 0 else 0.0
    spin_label.text = "Spin: %.4f rpm  (%+.1f%% vs start)" % [spin, spin_pct]
    removed_label.text = "Removed: %.1f t (%.2f%%)" % [removed, (removed / initial_mass) * 100.0 if initial_mass > 0 else 0.0]
    _update_cargo_label()

func _flash_mass(removed_voxels: int, dt_ms: int, spin_before: float = 0.0) -> void:
    if mass_flash == null:
        return
    var removed_t: float = removed_voxels * VOXEL_VOLUME * 2.5
    var pct: float = (removed_t / initial_mass) * 100.0 if initial_mass > 0 else 0.0
    var spin_after: float = asteroid.get_spin_rpm() if asteroid != null else 0.0
    var spin_pct: float = ((spin_after - spin_before) / spin_before) * 100.0 if spin_before > 0 else 0.0
    mass_flash.text = "-%.0f t  (%.2f%%)  spin %+.2f%%  %d ms" % [removed_t, pct, spin_pct, dt_ms]
    mass_flash.modulate.a = 1.0
    flash_duration = 1.5
    flash_timer = flash_duration
    if spin_label != null:
        spin_label.modulate = Color(1.0, 0.85, 0.3)
    if beep_player != null:
        beep_player.play()

func _update_flash(delta: float) -> void:
    if mass_flash == null:
        return
    if flash_timer <= 0.0:
        mass_flash.modulate.a = 0.0
        return
    flash_timer -= delta
    mass_flash.modulate.a = clampf(flash_timer / maxf(flash_duration, 0.01), 0.0, 1.0)
    if flash_timer <= 0.0:
        mass_flash.text = ""
        if spin_label != null:
            spin_label.modulate = Color(1, 1, 1)
