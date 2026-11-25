extends CharacterBody3D

# Vertical-slice player controller.
# Mouse look, WASD relative to camera, jetpack with brake, mag-boots.
# Hold LMB: drill.  Hold Q: scan.  G: place charge.  H: detonate.
# B: build mode.  R: rotate hologram.  1-9/0: select machine.  F5/F9: save/load.

const Materials = preload("res://game/factory/materials.gd")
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
const INVENTORY_MATS: Array[int] = [MAT_INGOT, MAT_STEEL, MAT_BEAM, MAT_FRAME, MAT_CONCENTRATE, MAT_BRICK, MAT_COPPER_INGOT, MAT_WAFER, MAT_WIRE, MAT_CIRCUIT, MAT_CONTROL_UNIT, MAT_IRON, MAT_ICE, MAT_COPPER_ORE, MAT_SILICON_ORE, MAT_BASALT, MAT_REGOLITH]
const SELLABLE_MATS: Array[int] = [MAT_INGOT, MAT_STEEL, MAT_BEAM, MAT_CONCENTRATE, MAT_FRAME, MAT_BRICK, MAT_COPPER_INGOT, MAT_WAFER, MAT_WIRE, MAT_CIRCUIT, MAT_CONTROL_UNIT]
const CONTRACT_TARGET: int = 6
const CONTRACT_REWARD: int = 400
const FORGE_FRAME_TARGET: int = 4
const FORGE_BEAM_TARGET: int = 6
const FORGE_REWARD: int = 900
const ELECTRONICS_CONTROL_TARGET: int = 2
const ELECTRONICS_CIRCUIT_TARGET: int = 6
const ELECTRONICS_REWARD: int = 1200
const VOXEL_VOLUME: float = 1.0
const CHARGE_BLAST: float = 4.0
const CHARGE_COST: int = 10
const DRILL_UPGRADE_COST: int = 50

const BUILD_PAGE_SIZE: int = 10
const MACHINE_ORDER: Array[String] = [
    "furnace", "mining_rig", "belt", "storage", "generator",
    "fabricator", "crusher", "arc_furnace", "assembler", "sinter_press",
    "wire_mill", "circuit_assembler", "control_assembler",
]
const MACHINE_COSTS := {
    "furnace": 40, "mining_rig": 70, "belt": 10, "storage": 20, "generator": 80,
    "fabricator": 90, "crusher": 60, "arc_furnace": 150, "assembler": 120, "sinter_press": 50,
    "wire_mill": 70, "circuit_assembler": 110, "control_assembler": 160,
}
const MACHINE_SCENES := {
    "furnace": "res://game/factory/furnace.gd",
    "mining_rig": "res://game/factory/mining_rig.gd",
    "belt": "res://game/factory/belt.gd",
    "storage": "res://game/factory/storage.gd",
    "generator": "res://game/factory/generator.gd",
    "fabricator": "res://game/factory/fabricator.gd",
    "crusher": "res://game/factory/crusher.gd",
    "arc_furnace": "res://game/factory/arc_furnace.gd",
    "assembler": "res://game/factory/assembler.gd",
    "sinter_press": "res://game/factory/sinter_press.gd",
    "wire_mill": "res://game/factory/wire_mill.gd",
    "circuit_assembler": "res://game/factory/circuit_assembler.gd",
    "control_assembler": "res://game/factory/control_assembler.gd",
}
const MACHINE_SIZES := {
    "furnace": Vector3(2, 2, 2),
    "mining_rig": Vector3(2, 2, 2),
    "belt": Vector3(0.6, 0.2, 4.0),
    "storage": Vector3(1, 1, 1),
    "generator": Vector3(2, 2, 2),
    "fabricator": Vector3(2, 1.6, 2),
    "crusher": Vector3(2, 1.8, 2),
    "arc_furnace": Vector3(2, 2, 2),
    "assembler": Vector3(2, 1.8, 2),
    "sinter_press": Vector3(2, 1.6, 2),
    "wire_mill": Vector3(2, 1.8, 2),
    "circuit_assembler": Vector3(2, 1.8, 2),
    "control_assembler": Vector3(2, 2, 2),
}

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
var placed_charges: Array[Node3D] = []
var terminal_ui: PanelContainer
var terminal_info: Label
var terminal_contract_button: Button
var terminal_forge_button: Button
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
var terminal_sell_rows: Dictionary = {}
var claim_board_ui: PanelContainer
var claim_open: bool = false
var claim_rows: Dictionary = {}
var claim_credits_label: Label
var coop_ui: PanelContainer
var coop_open: bool = false
var coop_status_label: Label
var coop_ip: LineEdit
var coop_host_button: Button
var coop_join_button: Button
var coop_leave_button: Button
var welcome_panel: PanelContainer
var welcome_open: bool = true
var contract_label: Label
var forge_label: Label
var electronics_label: Label
var terminal_electronics_button: Button
var contract_delivered: int = 0
var contract_complete: bool = false
var forge_complete: bool = false
var electronics_complete: bool = false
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
var drill_bar: ProgressBar

var initial_mass: float = 0.0
var initial_spin: float = 0.5
var flash_timer: float = 0.0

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
    # make HUD labels ignore mouse so clicks reach _unhandled_input
    for child in $HUD.get_children():
        if child is Control:
            child.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _update_hud()
    _update_progression_hud()
    _update_scan_hud()
    _update_drill_bar()
    _create_hologram()
    _create_terminal_ui()
    _create_inventory_ui()
    _create_claim_board_ui()
    _create_coop_ui()
    welcome_panel = $HUD/WelcomePanel if has_node("HUD/WelcomePanel") else null
    if welcome_panel != null:
        welcome_panel.visible = true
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

func _input(event: InputEvent) -> void:
    if welcome_open:
        if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
            _dismiss_welcome()
            get_viewport().set_input_as_handled()
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        var up := body_basis.y
        body_basis = body_basis.rotated(up, -event.relative.x * MOUSE_SENS).orthonormalized()
        pitch -= event.relative.y * MOUSE_SENS
        pitch = clampf(pitch, -1.35, 1.35)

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
    _update_suit(delta)
    _update_flash(delta)
    if build_mode:
        _update_hologram()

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

    # parallel-transport the body basis so its Y follows the local gravity up
    # (incremental rotation avoids the reference-vector singularity at the poles)
    var old_up := body_basis.y
    if old_up.dot(up) < 0.999999:
        var q := Quaternion(old_up, up)
        body_basis = (Basis(q) * body_basis).orthonormalized()
    global_transform = Transform3D(body_basis, global_position)
    camera.position = Vector3(0, 1.6, 0)
    camera.rotation = Vector3(pitch, 0, 0)

    var ui_open := inventory_open or terminal_open or claim_open or coop_open or welcome_open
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

    # spherical gravity toward the centre
    if near_asteroid:
        velocity += -up * 9.8 * delta

    # jetpack: Space = away from the local centre of gravity, Ctrl = toward it
    var thrust := 0.0
    if not ui_open and Input.is_action_pressed("jetpack") and jetpack_fuel > 0.0:
        thrust += 1.0
    if not ui_open and Input.is_action_pressed("jetpack_down") and jetpack_fuel > 0.0:
        thrust -= 1.0
    if thrust != 0.0:
        velocity += up * thrust * JETPACK_THRUST * delta
        jetpack_fuel -= 10.0 * delta
    else:
        jetpack_fuel = minf(100.0, jetpack_fuel + 6.0 * delta)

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
    _update_crosshair()
    _update_interact_prompt()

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
    if inventory_open or terminal_open or claim_open or coop_open or welcome_open:
        interact_panel.visible = false
        return
    if build_mode:
        var cost: int = MACHINE_COSTS.get(selected_machine, 0)
        var affordable := credits >= cost
        var suffix := "" if affordable else "  ·  need %d more cr" % (cost - credits)
        var pages := int(ceil(float(MACHINE_ORDER.size()) / BUILD_PAGE_SIZE))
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
    if inventory_open or terminal_open or claim_open or coop_open or welcome_open:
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
            if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            else:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        if event.keycode == KEY_B:
            build_mode = not build_mode
            hologram.visible = build_mode
            return
        if build_mode:
            if event.keycode == KEY_R:
                hologram_rotation = fmod(hologram_rotation + 90.0, 360.0)
                return
            if event.keycode == KEY_TAB:
                var pages := int(ceil(float(MACHINE_ORDER.size()) / BUILD_PAGE_SIZE))
                build_page = (build_page + 1) % pages
                machine_index = build_page * BUILD_PAGE_SIZE
                selected_machine = MACHINE_ORDER[machine_index]
                _update_hologram_size()
                return
            var slot := -1
            if event.keycode >= KEY_1 and event.keycode <= KEY_9:
                slot = event.keycode - KEY_1
            elif event.keycode == KEY_0:
                slot = 9
            var idx := build_page * BUILD_PAGE_SIZE + slot if slot >= 0 else -1
            if idx >= 0 and idx < MACHINE_ORDER.size():
                machine_index = idx
                selected_machine = MACHINE_ORDER[idx]
                _update_hologram_size()
                return
        if event.keycode == KEY_F5:
            var net := _network()
            if net != null and net.is_online():
                _flash("Save is disabled in co-op sessions")
                return
            var sm = get_node_or_null("/root/SaveManager")
            if sm != null:
                sm.save_game(asteroid, self)
            return
        if event.keycode == KEY_F9:
            var net := _network()
            if net != null and net.is_online():
                _flash("Load is disabled in co-op sessions")
                return
            var sm = get_node_or_null("/root/SaveManager")
            if sm != null:
                sm.load_game(asteroid, self)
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
        # X: dismantle the aimed machine for a 50% refund
        if event.keycode == KEY_X:
            _dismantle_machine()
            return
    if event is InputEventMouseButton and event.pressed:
        if inventory_open or terminal_open or claim_open or coop_open:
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
        if not hologram_valid:
            mat.albedo_color = Color(0.9, 0.2, 0.2, 0.45)
        elif credits < cost:
            mat.albedo_color = Color(1.0, 0.55, 0.15, 0.45)
        else:
            mat.albedo_color = Color(0.2, 0.9, 0.3, 0.45)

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
    placed_machines.append(machine)
    if net != null and net.is_host():
        net.register_machine(machine)

# ---- Timed drill ---------------------------------------------------------
func _update_drill(delta: float) -> void:
    if build_mode or inventory_open or terminal_open or claim_open or coop_open or welcome_open or asteroid == null:
        drill_progress = 0.0
        _update_drill_bar()
        if audio != null:
            audio.set_drill(false)
        return
    if not (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or debug_drill_hold):
        if drill_progress > 0.0:
            drill_progress = 0.0
            _update_drill_bar()
        if audio != null:
            audio.set_drill(false)
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * drill_range
    var hit: Dictionary = asteroid.raycast_voxel(from, to)
    if hit.is_empty():
        drill_progress = 0.0
        _update_drill_bar()
        if audio != null:
            audio.set_drill(false)
        return
    var v: Vector3i = hit["voxel"]
    if v != drill_target:
        drill_target = v
        drill_progress = 0.0
    var mat: int = asteroid.get_voxel(v.x, v.y, v.z)
    var hardness: float = asteroid.hardness_of(mat)
    if audio != null:
        audio.set_drill(true, hardness)
    drill_progress += (drill_power / hardness) * delta
    _update_drill_bar()
    if drill_progress >= 1.0:
        drill_progress = 0.0
        drill_target = Vector3i(9999, 9999, 9999)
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
    if cargo_units + units > CARGO_CAP:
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
        var removed: int = asteroid.drill_sphere(pos, CHARGE_BLAST)
        var dt := Time.get_ticks_msec() - t0
        if audio != null:
            audio.play_explosion(pos)
        VFX.blast(asteroid, pos, CHARGE_BLAST)
        var net_fx := _network()
        if net_fx != null and net_fx.is_host():
            net_fx.broadcast_blast_fx(pos, CHARGE_BLAST)
        if removed > 0:
            _scatter_drops(pos, asteroid.last_removed_materials)
            _update_hud()
            _flash_mass(removed, dt, spin_before)
        c.queue_free()

func _scatter_drops(pos: Vector3, materials: Dictionary) -> void:
    for mat in materials:
        var count: int = materials[mat]
        var pickups: int = clampi(int(ceil(count / 8.0)), 1, 8)
        var per: int = int(ceil(float(count) / pickups))
        for i in range(pickups):
            _spawn_pickup(pos + Vector3(randf_range(-2, 2), randf_range(-1, 2), randf_range(-2, 2)), mat, per)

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

func _create_claim_board_ui() -> void:
    var cm := _claim_manager()
    if cm == null:
        return
    var canvas := CanvasLayer.new()
    canvas.layer = 13
    add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    claim_board_ui = PanelContainer.new()
    claim_board_ui.anchor_left = 0.5
    claim_board_ui.anchor_top = 0.5
    claim_board_ui.anchor_right = 0.5
    claim_board_ui.anchor_bottom = 0.5
    claim_board_ui.offset_left = -400.0
    claim_board_ui.offset_top = -270.0
    claim_board_ui.offset_right = 400.0
    claim_board_ui.offset_bottom = 270.0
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
    claim_board_ui.add_theme_stylebox_override("panel", style)
    root.add_child(claim_board_ui)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 10)
    claim_board_ui.add_child(vb)

    var head := HBoxContainer.new()
    vb.add_child(head)
    var title := Label.new()
    title.text = "BELT CLAIM BOARD"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.95, 0.78, 0.35))
    head.add_child(title)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(spacer)
    claim_credits_label = Label.new()
    claim_credits_label.add_theme_font_size_override("font_size", 16)
    claim_credits_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
    head.add_child(claim_credits_label)

    var subtitle := Label.new()
    subtitle.text = "Persistent claims: voxel edits, machines, and your return point survive travel."
    subtitle.add_theme_font_size_override("font_size", 12)
    subtitle.add_theme_color_override("font_color", Color(0.55, 0.65, 0.75))
    vb.add_child(subtitle)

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
        var action := Button.new()
        action.custom_minimum_size = Vector2(150, 36)
        action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        action.pressed.connect(_on_claim_action.bind(id))
        hb.add_child(action)
        vb.add_child(row)
        claim_rows[id] = {
            "name": name_label,
            "tag": tag_label,
            "desc": desc_label,
            "status": status_label,
            "action": action,
            "row": row,
        }

    var foot := Label.new()
    foot.text = "M / Esc close  ·  Unlock a license, then travel. Each claim keeps its own rock, machines, and return point."
    foot.add_theme_font_size_override("font_size", 12)
    foot.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
    vb.add_child(foot)
    claim_board_ui.visible = false
    _refresh_claim_board()

func _refresh_claim_board() -> void:
    if claim_board_ui == null:
        return
    var cm := _claim_manager()
    if cm == null:
        return
    claim_credits_label.text = "Credits: %d" % credits
    for id in cm.get_order():
        var row: Dictionary = claim_rows.get(id, {})
        if row.is_empty():
            continue
        var info: Dictionary = cm.get_claim_info(id)
        var def: Dictionary = info["def"]
        var name_label: Label = row["name"]
        name_label.text = str(def.get("name", id))
        var tag_label: Label = row["tag"]
        tag_label.text = "%s  ·  %s" % [def.get("sector", "?"), def.get("tag", "")]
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
            status += "  ·  LICENSE LOCKED"
        var status_label: Label = row["status"]
        status_label.text = status
        var action: Button = row["action"]
        if info["current"]:
            action.text = "CURRENT"
            action.disabled = true
        elif not info["unlocked"]:
            action.text = "Unlock %d cr" % int(def.get("unlock_cost", 0))
            action.disabled = false
        else:
            action.text = "Travel"
            action.disabled = false
        var row_panel: PanelContainer = row["row"]
        row_panel.modulate = Color(1, 1, 1, 1) if info["unlocked"] or info["current"] else Color(0.7, 0.72, 0.75, 0.75)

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
        _flash("Claim travel is disabled in co-op sessions")
        return
    var info: Dictionary = cm.get_claim_info(id)
    if info["current"]:
        return
    if not info["unlocked"]:
        var def: Dictionary = info["def"]
        var cost := int(def.get("unlock_cost", 0))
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

func _create_coop_ui() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 14
    add_child(canvas)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    coop_ui = PanelContainer.new()
    coop_ui.anchor_left = 0.5
    coop_ui.anchor_top = 0.5
    coop_ui.anchor_right = 0.5
    coop_ui.anchor_bottom = 0.5
    coop_ui.offset_left = -290.0
    coop_ui.offset_top = -170.0
    coop_ui.offset_right = 290.0
    coop_ui.offset_bottom = 170.0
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
    coop_ui.add_theme_stylebox_override("panel", style)
    root.add_child(coop_ui)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 10)
    coop_ui.add_child(vb)
    var title := Label.new()
    title.text = "CO-OP SESSION"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
    vb.add_child(title)
    coop_status_label = Label.new()
    coop_status_label.add_theme_font_size_override("font_size", 15)
    coop_status_label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.55))
    vb.add_child(coop_status_label)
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
    coop_ip = LineEdit.new()
    coop_ip.text = "127.0.0.1"
    coop_ip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ip_row.add_child(coop_ip)
    var port_label := Label.new()
    port_label.text = "7777"
    port_label.add_theme_color_override("font_color", Color(0.6, 0.7, 0.8))
    ip_row.add_child(port_label)

    var buttons := HBoxContainer.new()
    buttons.add_theme_constant_override("separation", 8)
    vb.add_child(buttons)
    coop_host_button = Button.new()
    coop_host_button.text = "Host"
    coop_host_button.custom_minimum_size = Vector2(100, 34)
    coop_host_button.pressed.connect(_on_host_pressed)
    buttons.add_child(coop_host_button)
    coop_join_button = Button.new()
    coop_join_button.text = "Join"
    coop_join_button.custom_minimum_size = Vector2(100, 34)
    coop_join_button.pressed.connect(_on_join_pressed)
    buttons.add_child(coop_join_button)
    coop_leave_button = Button.new()
    coop_leave_button.text = "Leave"
    coop_leave_button.custom_minimum_size = Vector2(100, 34)
    coop_leave_button.pressed.connect(_on_leave_pressed)
    buttons.add_child(coop_leave_button)
    var close := Button.new()
    close.text = "Close (C)"
    close.custom_minimum_size = Vector2(100, 34)
    close.pressed.connect(_close_coop_panel)
    buttons.add_child(close)
    var foot := Label.new()
    foot.text = "Remote players are shown as colored prospectors. Press C / Esc to close."
    foot.add_theme_font_size_override("font_size", 12)
    foot.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
    vb.add_child(foot)
    coop_ui.visible = false
    _refresh_coop_panel()

func _refresh_coop_panel() -> void:
    if coop_ui == null:
        return
    var net := _network()
    if net == null:
        coop_status_label.text = "Network manager unavailable"
        return
    coop_status_label.text = net.status
    var online: bool = net.is_online()
    coop_host_button.disabled = online
    coop_join_button.disabled = online
    coop_leave_button.disabled = not online
    coop_ip.editable = not online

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

func _create_terminal_ui() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 10
    add_child(canvas)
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
    title.text = "BELT ASSAY TERMINAL"
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.3, 0.95, 0.75))
    vb.add_child(title)
    terminal_info = Label.new()
    terminal_info.add_theme_font_size_override("font_size", 14)
    vb.add_child(terminal_info)
    var sell_header := Label.new()
    sell_header.text = "SELL CARGO"
    sell_header.add_theme_font_size_override("font_size", 12)
    sell_header.add_theme_color_override("font_color", Color(0.5, 0.7, 0.8))
    vb.add_child(sell_header)
    for mat in SELLABLE_MATS:
        vb.add_child(_make_terminal_sell_row(mat))
    var buy_note := Label.new()
    buy_note.text = "Raw ore and rock have no buyer. Use the suit manifest (I) to jettison rock."
    buy_note.add_theme_font_size_override("font_size", 11)
    buy_note.add_theme_color_override("font_color", Color(0.5, 0.6, 0.68))
    vb.add_child(buy_note)
    terminal_contract_button = Button.new()
    terminal_contract_button.text = "Deliver charter contract"
    terminal_contract_button.pressed.connect(_on_deliver_contract)
    vb.add_child(terminal_contract_button)
    terminal_forge_button = Button.new()
    terminal_forge_button.text = "Cold Forge contract"
    terminal_forge_button.pressed.connect(_on_deliver_forge_contract)
    vb.add_child(terminal_forge_button)
    terminal_electronics_button = Button.new()
    terminal_electronics_button.text = "Electronics contract"
    terminal_electronics_button.pressed.connect(_on_deliver_electronics_contract)
    vb.add_child(terminal_electronics_button)
    var buy := Button.new()
    buy.text = "Buy demolition charge  (%d cr)" % CHARGE_COST
    buy.pressed.connect(_on_buy_charge)
    vb.add_child(buy)
    var up := Button.new()
    up.text = "Upgrade drill  (%d cr)" % DRILL_UPGRADE_COST
    up.pressed.connect(_on_upgrade)
    vb.add_child(up)
    var close := Button.new()
    close.text = "Close  (T)"
    close.pressed.connect(_close_terminal)
    vb.add_child(close)
    terminal_ui.visible = false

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
    sell.pressed.connect(_on_sell_material.bind(mat, spin))
    row.add_child(sell)
    var all := Button.new()
    all.text = "All"
    all.custom_minimum_size = Vector2(44, 26)
    all.pressed.connect(_on_sell_all.bind(mat, spin))
    row.add_child(all)
    terminal_sell_rows[mat] = {
        "row": row,
        "units": units_label,
        "spin": spin,
        "sell": sell,
        "all": all,
    }
    return row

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
    var tint := Materials.color_of(mat)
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
    if mat == MAT_BASALT or mat == MAT_REGOLITH:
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

func _create_inventory_ui() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 12
    add_child(canvas)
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
    title.text = "SUIT CARGO"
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
    inv_capacity_bar.max_value = CARGO_CAP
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
    manifest.text = "MANIFEST"
    manifest.add_theme_font_size_override("font_size", 12)
    manifest.add_theme_color_override("font_color", Color(0.5, 0.62, 0.72))
    vb.add_child(manifest)

    var grid := GridContainer.new()
    grid.columns = 3
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    vb.add_child(grid)
    for mat in INVENTORY_MATS:
        grid.add_child(_make_inventory_slot(mat))

    var action_row := HBoxContainer.new()
    action_row.add_theme_constant_override("separation", 6)
    inv_selection_label = Label.new()
    inv_selection_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inv_selection_label.add_theme_font_size_override("font_size", 12)
    inv_selection_label.add_theme_color_override("font_color", Color(0.78, 0.84, 0.9))
    action_row.add_child(inv_selection_label)
    inv_jettison_one = Button.new()
    inv_jettison_one.text = "Jettison 1"
    inv_jettison_one.tooltip_text = "Permanently vent one unit of the selected cargo"
    inv_jettison_one.custom_minimum_size = Vector2(94, 28)
    inv_jettison_one.pressed.connect(_on_jettison_one)
    action_row.add_child(inv_jettison_one)
    inv_jettison_stack = Button.new()
    inv_jettison_stack.text = "Jettison stack"
    inv_jettison_stack.tooltip_text = "Permanently vent the selected stack"
    inv_jettison_stack.custom_minimum_size = Vector2(118, 28)
    inv_jettison_stack.pressed.connect(_on_jettison_stack)
    action_row.add_child(inv_jettison_stack)
    inv_vent_rock = Button.new()
    inv_vent_rock.text = "Vent all rock"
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
    inv_capacity_bar.max_value = CARGO_CAP
    inv_capacity_bar.value = cargo_units
    var full := cargo_units >= CARGO_CAP
    inv_capacity_label.text = "%d / %d u%s" % [cargo_units, CARGO_CAP, "  FULL" if full else ""]
    var value := 0
    var types := 0
    for mat in INVENTORY_MATS:
        var n: int = int(cargo.get(mat, 0))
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
    var ratio := float(cargo_units) / float(CARGO_CAP)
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
        var tint := Materials.color_of(int(mat))
        style.border_color = Color(tint.r, tint.g, tint.b, 0.95 if selected else 0.35)

func _update_inv_actions() -> void:
    if inv_selection_label == null:
        return
    var n: int = int(cargo.get(inv_selected_mat, 0)) if inv_selected_mat >= 0 else 0
    if inv_selected_mat < 0:
        inv_selection_label.text = "Select a cargo slot to jettison units."
    elif n <= 0:
        inv_selection_label.text = "Selected: %s (empty)" % Materials.name_of(inv_selected_mat)
    else:
        inv_selection_label.text = "Selected: %d %s" % [n, Materials.name_of(inv_selected_mat)]
    inv_jettison_one.disabled = n <= 0
    inv_jettison_stack.disabled = n <= 0
    inv_vent_rock.disabled = int(cargo.get(MAT_BASALT, 0)) + int(cargo.get(MAT_REGOLITH, 0)) <= 0

func _jettison_selected(amount: int) -> void:
    if inv_selected_mat < 0:
        return
    var have: int = int(cargo.get(inv_selected_mat, 0))
    if have <= 0:
        _flash("Nothing to jettison")
        return
    amount = clampi(amount, 1, have)
    cargo[inv_selected_mat] = have - amount
    if cargo[inv_selected_mat] <= 0:
        cargo.erase(inv_selected_mat)
    cargo_units -= amount
    _update_cargo_label()
    _flash("Jettisoned %d %s" % [amount, Materials.name_of(inv_selected_mat)])

func _on_jettison_one() -> void:
    _jettison_selected(1)

func _on_jettison_stack() -> void:
    _jettison_selected(int(cargo.get(inv_selected_mat, 0)))

func _on_vent_rock() -> void:
    var removed := 0
    for mat in [MAT_BASALT, MAT_REGOLITH]:
        var n: int = int(cargo.get(mat, 0))
        if n > 0:
            cargo.erase(mat)
            cargo_units -= n
            removed += n
    if removed <= 0:
        _flash("No rock to vent")
        return
    _update_cargo_label()
    _flash("Vented %d units of rock" % removed)

func _toggle_inventory() -> void:
    if inventory_open:
        _close_inventory()
    else:
        _open_inventory()

func _open_inventory() -> void:
    if coop_open:
        _close_coop_panel()
    if claim_open:
        _close_claim_board()
    if terminal_open:
        _close_terminal()
    if build_mode:
        build_mode = false
        if hologram != null:
            hologram.visible = false
    inventory_open = true
    velocity = Vector3.ZERO
    inventory_ui.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    _refresh_inventory()

func _close_inventory() -> void:
    inventory_open = false
    if inventory_ui != null:
        inventory_ui.visible = false
    if not terminal_open:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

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
            terminal_ui.visible = true
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            _refresh_terminal()
            return
    _flash("No terminal nearby")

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
        net.request_forge_delivery(FORGE_FRAME_TARGET, FORGE_BEAM_TARGET, frames, beams, cargo.duplicate(), cargo_units)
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
        net.request_electronics_delivery(ELECTRONICS_CONTROL_TARGET, ELECTRONICS_CIRCUIT_TARGET, units, circuits, cargo.duplicate(), cargo_units)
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
    if audio != null:
        audio.play_success()
    _update_cargo_label()
    _update_progression_hud()
    _refresh_terminal()
    _flash("ELECTRONICS CONTRACT COMPLETE  +%d cr" % ELECTRONICS_REWARD)

func _sell_units(mat: int, amount: int) -> void:
    var have: int = int(cargo.get(mat, 0))
    if have <= 0:
        _flash("No %s to sell" % Materials.name_of(mat))
        return
    amount = clampi(amount, 1, have)
    var net := _network()
    if net != null and net.is_client():
        net.request_sell(mat, amount, have, cargo.duplicate(), cargo_units)
        cargo[mat] = have - amount
        if cargo[mat] <= 0:
            cargo.erase(mat)
        cargo_units -= amount
        _update_cargo_label()
        _flash("Sold %d %s to crew market" % [amount, Materials.name_of(mat)])
        return
    var value: int = amount * Materials.sell_price(mat)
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
        net.request_charter_delivery(ctake, cbeams, cargo.duplicate(), cargo_units)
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
        credits_label.text = "Credits: %d" % credits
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
            var space: int = CARGO_CAP - cargo_units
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
        var space: int = CARGO_CAP - cargo_units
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
        var space: int = CARGO_CAP - cargo_units
        if space <= 0:
            _flash("Cargo full")
            return true
        net.request_machine_collect(net_id, space)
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
    var suffix := "  FULL" if cargo_units >= CARGO_CAP else ""
    cargo_label.text = "Cargo: %d/%d u  ·  %d cr  ·  [I] inventory%s" % [
        cargo_units, CARGO_CAP, _cargo_value(), suffix]
    _update_progression_hud()

func _flash(text: String) -> void:
    if mass_flash != null:
        mass_flash.text = text
        mass_flash.modulate.a = 1.0
        flash_timer = 1.2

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
    flash_timer = 1.5
    if spin_label != null:
        spin_label.modulate = Color(1.0, 0.85, 0.3)
    if beep_player != null:
        beep_player.play()

func _update_flash(delta: float) -> void:
    if flash_timer <= 0.0:
        mass_flash.modulate.a = 0.0
        return
    flash_timer -= delta
    mass_flash.modulate.a = clampf(flash_timer / 1.5, 0.0, 1.0)
    if flash_timer <= 0.0:
        mass_flash.text = ""
        if spin_label != null:
            spin_label.modulate = Color(1, 1, 1)