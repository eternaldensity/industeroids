extends Node

# Alpha Phase 3 co-op foundation.
# Host-authoritative world: clients request voxel edits, machine placement and
# machine interactions; the host applies/relays them and broadcasts machine
# state. Remote players are lightweight interpolated proxies.

signal status_changed(text: String)
signal players_changed(count: int)

const RemotePlayerScript = preload("res://game/player/remote_player.gd")
const MachineRegistry = preload("res://game/factory/machine_registry.gd")
const Materials = preload("res://game/factory/materials.gd")
const PickupScript = preload("res://game/world/pickup.gd")
const ChargeScript = preload("res://game/factory/charge.gd")
const VFX = preload("res://game/world/vfx.gd")

const DEFAULT_PORT: int = 7777
const MAX_PLAYERS: int = 4

var mode: String = "offline"  # offline / host / client
var peer_id: int = 1
var status: String = "Offline"
var port: int = DEFAULT_PORT

var remotes: Dictionary = {}
var machine_map: Dictionary = {}
var next_machine_id: int = 1
var peer_cargo: Dictionary = {}
var peer_cargo_units: Dictionary = {}
var pickup_map: Dictionary = {}
var next_pickup_id: int = 1
var charge_map: Dictionary = {}
var next_charge_id: int = 1

var bound_asteroid: Node = null
var pending_edits: Array = []
var _pending_edit_batches: Array = []
var _next_edit_batch_id: int = 1
var _transform_timer: float = 0.0
var _edit_timer: float = 0.0
var _state_timer: float = 0.0
var _crew_timer: float = 0.0
var _cargo_timer: float = 0.0
var _reconnect_ip: String = ""
var _reconnect_port: int = DEFAULT_PORT
var _reconnect_attempts: int = 0
var _reconnect_timer: float = 0.0
var _manual_disconnect: bool = false
var _last_join_ip: String = ""
var _last_credits: int = -999999
var _last_crew_sig: Array = []
var _crew_synced: bool = false

func _ready() -> void:
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    multiplayer.connected_to_server.connect(_on_connected_to_server)
    multiplayer.connection_failed.connect(_on_connection_failed)
    multiplayer.server_disconnected.connect(_on_server_disconnected)
    call_deferred("_deferred_bind")
    call_deferred("_autostart_from_cli")

func _deferred_bind() -> void:
    var ast := get_tree().get_first_node_in_group("asteroid")
    if ast != null:
        on_claim_loaded(ast)

func _autostart_from_cli() -> void:
    var host_arg := ""
    var join_arg := ""
    for arg in OS.get_cmdline_user_args():
        if arg == "--host" or arg.begins_with("--host="):
            host_arg = arg
        elif arg.begins_with("--join="):
            join_arg = arg
    if host_arg.is_empty() and join_arg.is_empty():
        return
    await get_tree().process_frame
    await get_tree().process_frame
    if not host_arg.is_empty():
        var p := DEFAULT_PORT
        if host_arg.contains("="):
            p = int(host_arg.split("=", true, 1)[1])
        if host_game(p):
            print("NetworkManager: dedicated host started on %d" % p)
    elif not join_arg.is_empty():
        var ip := join_arg.split("=", true, 1)[1]
        join_game(ip)

func is_online() -> bool:
    return mode == "host" or mode == "client"

func is_host() -> bool:
    return mode == "host"

func is_client() -> bool:
    return mode == "client"

func local_player() -> Node:
    return get_tree().get_first_node_in_group("player")

func _set_status(text: String) -> void:
    if status == text:
        return
    status = text
    status_changed.emit(text)

func host_game(p: int = DEFAULT_PORT) -> bool:
    if is_online():
        return false
    port = p
    var peer := ENetMultiplayerPeer.new()
    var err := peer.create_server(port, MAX_PLAYERS)
    if err != OK:
        _set_status("Host failed (port %d)" % port)
        return false
    multiplayer.multiplayer_peer = peer
    mode = "host"
    peer_id = 1
    _set_status("Hosting on port %d" % port)
    _crew_synced = true
    _last_crew_sig.clear()
    on_claim_loaded(get_tree().get_first_node_in_group("asteroid"))
    _assign_existing_net_ids()
    return true

func join_game(ip: String = "127.0.0.1", p: int = DEFAULT_PORT) -> bool:
    if is_online():
        return false
    port = p
    _last_join_ip = ip.strip_edges()
    _reconnect_ip = ""
    _reconnect_attempts = 0
    _manual_disconnect = false
    var peer := ENetMultiplayerPeer.new()
    var err := peer.create_client(ip.strip_edges(), port)
    if err != OK:
        _set_status("Join failed (%s:%d)" % [ip, port])
        return false
    multiplayer.multiplayer_peer = peer
    mode = "client"
    _set_status("Connecting to %s:%d…" % [ip, port])
    return true

func disconnect_network() -> void:
    for id in remotes:
        var r = remotes[id]
        if is_instance_valid(r):
            r.queue_free()
    remotes.clear()
    machine_map.clear()
    pickup_map.clear()
    charge_map.clear()
    pending_edits.clear()
    _pending_edit_batches.clear()
    mode = "offline"
    _crew_synced = false
    _last_credits = -999999
    _last_crew_sig.clear()
    multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
    _manual_disconnect = false
    for m in get_tree().get_nodes_in_group("machine"):
        m.set_process(true)
    for b in get_tree().get_nodes_in_group("belt"):
        if b.has_method("clear_sync_items"):
            b.clear_sync_items()
        b.set_process(true)
    _set_status("Offline")
    players_changed.emit(0)

func _on_connected_to_server() -> void:
    mode = "client"
    peer_id = multiplayer.get_unique_id()
    _reconnect_ip = ""
    _reconnect_attempts = 0
    _set_status("Connected — loading host claim…")
    rpc_id(1, "_hello")

func _on_connection_failed() -> void:
    mode = "offline"
    _crew_synced = false
    _last_credits = -999999
    _last_crew_sig.clear()
    multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
    _manual_disconnect = false
    _set_status("Connection failed")

func _on_server_disconnected() -> void:
    for id in remotes:
        var r = remotes[id]
        if is_instance_valid(r):
            r.queue_free()
    remotes.clear()
    machine_map.clear()
    pickup_map.clear()
    charge_map.clear()
    pending_edits.clear()
    _pending_edit_batches.clear()
    mode = "offline"
    multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
    for m in get_tree().get_nodes_in_group("machine"):
        m.set_process(true)
    for b in get_tree().get_nodes_in_group("belt"):
        if b.has_method("clear_sync_items"):
            b.clear_sync_items()
        b.set_process(true)
    if not _manual_disconnect:
        _reconnect_ip = _last_join_ip
        _reconnect_port = port
        _reconnect_attempts = 0
        _reconnect_timer = 1.0
        _set_status("Host disconnected — reconnecting…")
    else:
        _set_status("Host disconnected")

func _on_peer_connected(id: int) -> void:
    if is_host():
        _ensure_remote(id)
        for other in multiplayer.get_peers():
            if other != id:
                rpc_id(other, "_peer_joined", id)
    elif is_client():
        _ensure_remote(id)

func _on_peer_disconnected(id: int) -> void:
    _remove_remote(id)
    if is_host():
        for other in multiplayer.get_peers():
            rpc_id(other, "_peer_left", id)
    _refresh_players_signal()

@rpc("any_peer", "reliable")
func _hello() -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    _ensure_remote(sender)
    var host_player := local_player()
    var snapshot := _make_join_snapshot(host_player)
    var ids: Array = [1]
    for id in multiplayer.get_peers():
        ids.append(id)
    var hp := Vector3.ZERO
    var hb := Basis.IDENTITY
    if host_player != null:
        hp = host_player.global_position
        hb = host_player.global_transform.basis
    rpc_id(sender, "_welcome", ids, snapshot, hp, hb)
    rpc_id(sender, "_crew_state", host_player.credits if host_player != null else 0,
        host_player.contract_delivered if host_player != null else 0,
        host_player.contract_complete if host_player != null else false,
        host_player.forge_complete if host_player != null else false,
        host_player.electronics_complete if host_player != null else false,
        host_player.charges if host_player != null else 0,
        host_player.drill_level if host_player != null else 1,
        host_player.drill_power if host_player != null else 1.0,
        host_player.drill_range if host_player != null else 3.5,
        host_player.credits_earned if host_player != null else 0)
    for other in multiplayer.get_peers():
        if other != sender:
            rpc_id(other, "_peer_joined", sender)
    _refresh_players_signal()

@rpc("authority", "reliable")
func _welcome(ids: Array, snapshot: Dictionary, host_pos: Vector3, host_basis: Basis) -> void:
    for id in ids:
        _ensure_remote(int(id))
    var cm := get_node_or_null("/root/ClaimManager")
    if cm != null and not snapshot.is_empty():
        cm.load_save_state(snapshot, local_player())
    if remotes.has(1):
        remotes[1].set_remote_transform(host_pos, host_basis)
    on_claim_loaded(get_tree().get_first_node_in_group("asteroid"))
    pending_edits.clear()
    _pending_edit_batches.clear()
    _refresh_players_signal()

@rpc("authority", "reliable")
func _peer_joined(id: int) -> void:
    _ensure_remote(id)
    _refresh_players_signal()

@rpc("authority", "reliable")
func _peer_left(id: int) -> void:
    _remove_remote(id)
    _refresh_players_signal()

func _refresh_players_signal() -> void:
    var count := remotes.size() + (1 if is_online() else 0)
    players_changed.emit(count)
    if is_client():
        _set_status("Connected — %d player(s)" % count)
    elif is_host():
        _set_status("Hosting on port %d — %d player(s)" % [port, count])

func _ensure_remote(id: int) -> void:
    if id == peer_id:
        return
    if remotes.has(id) and is_instance_valid(remotes[id]):
        return
    var rp := RemotePlayerScript.new()
    rp.setup(id)
    var parent := get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(rp)
    remotes[id] = rp
    _refresh_players_signal()

func _remove_remote(id: int) -> void:
    if remotes.has(id):
        var r = remotes[id]
        if is_instance_valid(r):
            r.queue_free()
        remotes.erase(id)

func _make_join_snapshot(host_player: Node) -> Dictionary:
    var cm := get_node_or_null("/root/ClaimManager")
    if cm == null:
        return {}
    _assign_existing_net_ids()
    cm.snapshot_current(host_player)
    var state: Dictionary = cm.states.get(cm.current_id, {}).duplicate(true)
    if host_player != null:
        var hp: Vector3 = host_player.global_position
        state["player_pos"] = [hp.x + 2.0, hp.y + 1.5, hp.z + 2.0]
    return {
        "current_claim": cm.current_id,
        "unlocked_claims": {cm.current_id: true},
        "claims": {cm.current_id: state},
    }

func _process(delta: float) -> void:
    if not is_online():
        return
    if is_client():
        var mp := multiplayer.multiplayer_peer
        if mp == null or mp.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
            if not _manual_disconnect and not _reconnect_ip.is_empty() and _reconnect_attempts < 5:
                _reconnect_timer -= delta
                if _reconnect_timer <= 0.0:
                    _reconnect_timer = 2.0
                    _reconnect_attempts += 1
                    var peer := ENetMultiplayerPeer.new()
                    var err := peer.create_client(_reconnect_ip, _reconnect_port)
                    if err == OK:
                        multiplayer.multiplayer_peer = peer
                        mode = "client"
                        _set_status("Reconnecting… (%d/5)" % _reconnect_attempts)
            return
        _cargo_timer += delta
        if _cargo_timer >= 0.5:
            _cargo_timer = 0.0
            var cp := local_player()
            if cp != null:
                rpc_id(1, "_client_cargo", cp.cargo, cp.cargo_units)
    _transform_timer += delta
    if _transform_timer >= 0.05:
        _transform_timer = 0.0
        _send_local_transform()
    _edit_timer += delta
    if _edit_timer >= 0.10:
        _edit_timer = 0.0
        _flush_edits()
    if is_host():
        _state_timer += delta
        if _state_timer >= 0.25:
            _state_timer = 0.0
            _broadcast_machine_states()
    _crew_timer += delta
    if _crew_timer >= 0.20:
        _crew_timer = 0.0
        _sync_crew_state()

# ---- player replication --------------------------------------------------
func _send_local_transform() -> void:
    var p := local_player()
    if p == null:
        return
    var pos: Vector3 = p.global_position
    var basis: Basis = p.global_transform.basis
    if is_host():
        if not multiplayer.get_peers().is_empty():
            rpc("_remote_transform", 1, pos, basis)
    else:
        rpc_id(1, "_client_transform", pos, basis)

@rpc("any_peer", "unreliable_ordered")
func _client_transform(pos: Vector3, basis: Basis) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    _ensure_remote(sender)
    if remotes.has(sender):
        remotes[sender].set_remote_transform(pos, basis)
    for other in multiplayer.get_peers():
        if other != sender:
            rpc_id(other, "_remote_transform", sender, pos, basis)

@rpc("authority", "unreliable_ordered")
func _remote_transform(pid: int, pos: Vector3, basis: Basis) -> void:
    if pid == peer_id:
        return
    _ensure_remote(pid)
    if remotes.has(pid):
        remotes[pid].set_remote_transform(pos, basis)

# ---- voxel edits ---------------------------------------------------------
func on_claim_loaded(ast: Node) -> void:
    if ast == null:
        return
    pickup_map.clear()
    charge_map.clear()
    bind_asteroid(ast)
    _rebuild_machine_map()
    if is_client():
        for m in get_tree().get_nodes_in_group("machine"):
            m.set_process(false)
        for b in get_tree().get_nodes_in_group("belt"):
            b.set_process(false)

func bind_asteroid(ast: Node) -> void:
    if bound_asteroid == ast:
        return
    if bound_asteroid != null and is_instance_valid(bound_asteroid):
        if bound_asteroid.voxel_changed.is_connected(_on_voxel_changed):
            bound_asteroid.voxel_changed.disconnect(_on_voxel_changed)
    bound_asteroid = ast
    if bound_asteroid != null and not bound_asteroid.voxel_changed.is_connected(_on_voxel_changed):
        bound_asteroid.voxel_changed.connect(_on_voxel_changed)

func _on_voxel_changed(vx: int, vy: int, vz: int, mat: int, old_mat: int) -> void:
    if not is_online():
        return
    pending_edits.append([vx, vy, vz, mat, old_mat])

func _flush_edits() -> void:
    if pending_edits.is_empty():
        return
    var send_edits := []
    var old_values := []
    for e in pending_edits:
        send_edits.append([int(e[0]), int(e[1]), int(e[2]), int(e[3])])
        old_values.append(int(e[4]))
    var batch := {
        "id": _next_edit_batch_id,
        "edits": send_edits.duplicate(),
        "old": old_values,
        "time": Time.get_ticks_msec(),
    }
    _next_edit_batch_id += 1
    _pending_edit_batches.append(batch)
    pending_edits.clear()
    if is_host():
        if not multiplayer.get_peers().is_empty():
            rpc("_remote_edits", batch["edits"])
    else:
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_client_edits", batch["edits"], pos, batch["id"])

@rpc("any_peer", "reliable")
func _client_edits(edits: Array, client_pos: Vector3, batch_id: int) -> void:
    if not is_host() or edits.size() > 512:
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "edits", 20):
        return
    var valid := []
    var rejected := []
    for e in edits:
        if e.size() < 4:
            rejected.append(e)
            continue
        if int(e[3]) != 0:
            rejected.append(e)
            continue
        var v := Vector3(float(e[0]) + 0.5, float(e[1]) + 0.5, float(e[2]) + 0.5)
        if v.distance_to(client_pos) <= 16.0:
            valid.append(e)
        else:
            rejected.append(e)
    if not valid.is_empty():
        if bound_asteroid != null and is_instance_valid(bound_asteroid):
            bound_asteroid.apply_network_edits(valid)
        for other in multiplayer.get_peers():
            if other != sender:
                rpc_id(other, "_remote_edits", valid)
    rpc_id(sender, "_edit_ack", batch_id, valid, rejected)

@rpc("authority", "reliable")
func _edit_ack(batch_id: int, accepted: Array, rejected: Array) -> void:
    for i in range(_pending_edit_batches.size() - 1, -1, -1):
        var batch: Dictionary = _pending_edit_batches[i]
        if int(batch["id"]) != batch_id:
            continue
        if not rejected.is_empty():
            var old_map := {}
            var edits: Array = batch["edits"]
            var old_values: Array = batch["old"]
            for j in range(edits.size()):
                var e: Array = edits[j]
                old_map["%d,%d,%d" % [e[0], e[1], e[2]]] = int(old_values[j])
            var rejected_old := []
            for e in rejected:
                rejected_old.append(int(old_map.get("%d,%d,%d" % [e[0], e[1], e[2]], 0)))
            if bound_asteroid != null and is_instance_valid(bound_asteroid):
                bound_asteroid.revert_network_edits(rejected, rejected_old)
            var p := local_player()
            if p != null:
                p._flash("Host rejected %d edit(s)" % rejected.size())
        _pending_edit_batches.remove_at(i)
        return
    # ack timeout fallback
    for i in range(_pending_edit_batches.size() - 1, -1, -1):
        var batch: Dictionary = _pending_edit_batches[i]
        if Time.get_ticks_msec() - int(batch["time"]) > 500:
            if bound_asteroid != null and is_instance_valid(bound_asteroid):
                bound_asteroid.revert_network_edits(batch["edits"], batch["old"])
            _pending_edit_batches.remove_at(i)
            var p := local_player()
            if p != null:
                p._flash("Edit request timed out")

@rpc("authority", "reliable")
func _remote_edits(edits: Array) -> void:
    if bound_asteroid != null and is_instance_valid(bound_asteroid):
        bound_asteroid.apply_network_edits(edits)

# ---- shared crew bank / contracts --------------------------------------
var _peer_rate: Dictionary = {}

func _rate_ok(peer: int, key: String, interval_ms: int) -> bool:
    var now := Time.get_ticks_msec()
    var k := "%d:%s" % [peer, key]
    var last := int(_peer_rate.get(k, -999999))
    if now - last < interval_ms:
        return false
    _peer_rate[k] = now
    return true

func _sync_crew_state() -> void:
    var p := local_player()
    if p == null:
        return
    if is_host():
        var sig := [p.credits, p.contract_delivered, p.contract_complete, p.forge_complete,
            p.electronics_complete, p.charges, p.drill_level, p.drill_power, p.drill_range, p.credits_earned]
        if sig != _last_crew_sig:
            _last_crew_sig = sig.duplicate()
            if not multiplayer.get_peers().is_empty():
                rpc("_crew_state", p.credits, p.contract_delivered, p.contract_complete,
                    p.forge_complete, p.electronics_complete, p.charges,
                    p.drill_level, p.drill_power, p.drill_range, p.credits_earned)

@rpc("authority", "reliable")
func _crew_state(credits: int, delivered: int, complete: bool, forge: bool, electronics: bool,
        charges: int, drill_level: int, drill_power: float, drill_range: float, earned: int) -> void:
    var p := local_player()
    if p == null:
        return
    _crew_synced = true
    p.credits = credits
    p.contract_delivered = delivered
    p.contract_complete = complete
    p.forge_complete = forge
    p.electronics_complete = electronics
    p.charges = charges
    p.drill_level = drill_level
    p.drill_power = drill_power
    p.drill_range = drill_range
    p.credits_earned = earned
    p._update_progression_hud()
    if p.terminal_open:
        p._refresh_terminal()

@rpc("any_peer", "reliable")
func _client_cargo(cargo: Dictionary, units: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    peer_cargo[sender] = _int_keys(cargo)
    peer_cargo_units[sender] = int(units)

@rpc("any_peer", "reliable")
func _request_sell(mat: int, amount: int, have: int, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "sell", 100):
        return
    var p := local_player()
    if p == null or not Materials.SELL_PRICE.has(mat):
        return
    amount = clampi(amount, 1, 200)
    var stored_have := int(peer_cargo[sender].get(mat, 0)) if peer_cargo.has(sender) else have
    var allowed_have := mini(have, stored_have if stored_have > 0 else have)
    amount = clampi(amount, 1, allowed_have)
    if amount <= 0:
        if peer_cargo.has(sender):
            rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units.get(sender, 0))
        rpc_id(sender, "_crew_notice", "No %s to sell" % Materials.name_of(mat))
        return
    if not peer_cargo.has(sender):
        peer_cargo[sender] = _int_keys(cargo_before)
        peer_cargo_units[sender] = int(units_before)
    peer_cargo[sender][mat] = int(peer_cargo[sender].get(mat, 0)) - amount
    if peer_cargo[sender].get(mat, 0) <= 0:
        peer_cargo[sender].erase(mat)
    peer_cargo_units[sender] = maxi(0, peer_cargo_units.get(sender, 0) - amount)
    var value := amount * int(Materials.SELL_PRICE[mat])
    p.credits += value
    p.credits_earned += value
    p._update_progression_hud()
    if p.terminal_open:
        p._refresh_terminal()
    if peer_cargo.has(sender):
        rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
    _sync_crew_state()

func request_sell(mat: int, amount: int, have: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_sell", mat, amount, have, cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_buy_charge() -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "buy_charge", 250):
        return
    var p := local_player()
    if p == null or p.credits < p.CHARGE_COST:
        return
    p.credits -= p.CHARGE_COST
    p.charges += 1
    p._update_progression_hud()
    if p.terminal_open:
        p._refresh_terminal()
    _sync_crew_state()

func request_buy_charge() -> void:
    if is_client():
        rpc_id(1, "_request_buy_charge")

@rpc("any_peer", "reliable")
func _request_upgrade_drill() -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "upgrade_drill", 500):
        return
    var p := local_player()
    if p == null or p.drill_level >= 3 or p.credits < p.DRILL_UPGRADE_COST:
        return
    p.credits -= p.DRILL_UPGRADE_COST
    p.drill_level += 1
    p.drill_power *= 2.0
    p.drill_range += 1.5
    p._update_progression_hud()
    if p.terminal_open:
        p._refresh_terminal()
    _sync_crew_state()

func request_upgrade_drill() -> void:
    if is_client():
        rpc_id(1, "_request_upgrade_drill")

@rpc("any_peer", "reliable")
func _request_charter_delivery(amount: int, have: int, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "charter", 500):
        return
    var p := local_player()
    if p == null or p.contract_complete:
        return
    var stored_have := int(peer_cargo[sender].get(Materials.BEAM, 0)) if peer_cargo.has(sender) else have
    var allowed_have := mini(have, stored_have if stored_have > 0 else have)
    amount = clampi(amount, 1, mini(allowed_have, p.CONTRACT_TARGET - p.contract_delivered))
    if amount <= 0:
        if peer_cargo.has(sender):
            rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units.get(sender, 0))
        rpc_id(sender, "_crew_notice", "No steel beams to deliver")
        return
    if not peer_cargo.has(sender):
        peer_cargo[sender] = _int_keys(cargo_before)
        peer_cargo_units[sender] = int(units_before)
    peer_cargo[sender][Materials.BEAM] = maxi(0, peer_cargo[sender].get(Materials.BEAM, 0) - amount)
    peer_cargo_units[sender] = maxi(0, peer_cargo_units.get(sender, 0) - amount)
    rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
    var take := amount
    p.contract_delivered += take
    p.contract_delivered += take
    if p.contract_delivered >= p.CONTRACT_TARGET:
        p.contract_complete = true
        p.credits += p.CONTRACT_REWARD
        p.credits_earned += p.CONTRACT_REWARD
        p._update_progression_hud()
        p._flash("Crew charter complete  +%d cr" % p.CONTRACT_REWARD)
    _sync_crew_state()

@rpc("any_peer", "reliable")
func _request_forge_delivery(frames: int, beams: int, frame_have: int, beam_have: int, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "forge", 1000):
        return
    var p := local_player()
    if p == null or not p.contract_complete or p.forge_complete:
        return
    if not peer_cargo.has(sender):
        peer_cargo[sender] = _int_keys(cargo_before)
        peer_cargo_units[sender] = int(units_before)
    var stored_frames := int(peer_cargo[sender].get(Materials.FRAME, 0))
    var stored_beams := int(peer_cargo[sender].get(Materials.BEAM, 0))
    var allowed_frames := mini(frame_have, stored_frames if stored_frames > 0 else frame_have)
    var allowed_beams := mini(beam_have, stored_beams if stored_beams > 0 else beam_have)
    if allowed_frames < p.FORGE_FRAME_TARGET or allowed_beams < p.FORGE_BEAM_TARGET:
        rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
        rpc_id(sender, "_crew_notice", "Forge rejected: insufficient cargo")
        return
    peer_cargo[sender][Materials.FRAME] = maxi(0, peer_cargo[sender].get(Materials.FRAME, 0) - p.FORGE_FRAME_TARGET)
    peer_cargo[sender][Materials.BEAM] = maxi(0, peer_cargo[sender].get(Materials.BEAM, 0) - p.FORGE_BEAM_TARGET)
    peer_cargo_units[sender] = maxi(0, peer_cargo_units.get(sender, 0) - p.FORGE_FRAME_TARGET - p.FORGE_BEAM_TARGET)
    rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
    if frames < p.FORGE_FRAME_TARGET or beams < p.FORGE_BEAM_TARGET:
        return
    p.forge_complete = true
    p.credits += p.FORGE_REWARD
    p.credits_earned += p.FORGE_REWARD
    p._update_progression_hud()
    p._flash("Crew Cold Forge complete  +%d cr" % p.FORGE_REWARD)
    _sync_crew_state()

func request_charter_delivery(amount: int, have: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_charter_delivery", amount, have, cargo_before, units_before)

func request_forge_delivery(frames: int, beams: int, frame_have: int, beam_have: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_forge_delivery", frames, beams, frame_have, beam_have, cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_electronics_delivery(units: int, circuits: int, unit_have: int, circuit_have: int, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "electronics", 1000):
        return
    var p := local_player()
    if p == null or not p.forge_complete or p.electronics_complete:
        return
    if not peer_cargo.has(sender):
        peer_cargo[sender] = _int_keys(cargo_before)
        peer_cargo_units[sender] = int(units_before)
    var stored_units := int(peer_cargo[sender].get(Materials.CONTROL_UNIT, 0))
    var stored_circuits := int(peer_cargo[sender].get(Materials.CIRCUIT, 0))
    var allowed_units := mini(unit_have, stored_units if stored_units > 0 else unit_have)
    var allowed_circuits := mini(circuit_have, stored_circuits if stored_circuits > 0 else circuit_have)
    if allowed_units < p.ELECTRONICS_CONTROL_TARGET or allowed_circuits < p.ELECTRONICS_CIRCUIT_TARGET:
        rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
        rpc_id(sender, "_crew_notice", "Electronics rejected: insufficient cargo")
        return
    peer_cargo[sender][Materials.CONTROL_UNIT] = maxi(0, peer_cargo[sender].get(Materials.CONTROL_UNIT, 0) - p.ELECTRONICS_CONTROL_TARGET)
    peer_cargo[sender][Materials.CIRCUIT] = maxi(0, peer_cargo[sender].get(Materials.CIRCUIT, 0) - p.ELECTRONICS_CIRCUIT_TARGET)
    peer_cargo_units[sender] = maxi(0, peer_cargo_units.get(sender, 0) - p.ELECTRONICS_CONTROL_TARGET - p.ELECTRONICS_CIRCUIT_TARGET)
    rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
    if units < p.ELECTRONICS_CONTROL_TARGET or circuits < p.ELECTRONICS_CIRCUIT_TARGET:
        return
    p.electronics_complete = true
    p.credits += p.ELECTRONICS_REWARD
    p.credits_earned += p.ELECTRONICS_REWARD
    p._update_progression_hud()
    p._flash("Crew electronics contract complete  +%d cr" % p.ELECTRONICS_REWARD)
    _sync_crew_state()

func request_electronics_delivery(units: int, circuits: int, unit_have: int, circuit_have: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_electronics_delivery", units, circuits, unit_have, circuit_have, cargo_before, units_before)

@rpc("authority", "reliable")
func _crew_notice(text: String) -> void:
    var p := local_player()
    if p != null:
        p._flash(text)

# ---- pickups ------------------------------------------------------------
func spawn_pickup(mat: int, units: int, pos: Vector3) -> void:
    if is_host():
        _host_spawn_pickup(mat, units, pos)
    elif is_client():
        rpc_id(1, "_request_pickup_spawn", mat, units, pos)

func _host_spawn_pickup(mat: int, units: int, pos: Vector3) -> void:
    var pk = PickupScript.new()
    pk.setup(mat, units)
    var parent := get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(pk)
    pk.global_position = pos
    var id := next_pickup_id
    next_pickup_id += 1
    pk.set_meta("net_id", id)
    pickup_map[id] = pk
    rpc("_pickup_spawned", id, mat, units, pos)

@rpc("any_peer", "reliable")
func _request_pickup_spawn(mat: int, units: int, pos: Vector3) -> void:
    if not is_host():
        return
    _host_spawn_pickup(mat, units, pos)

@rpc("authority", "reliable")
func _pickup_spawned(id: int, mat: int, units: int, pos: Vector3) -> void:
    if is_host():
        return
    var pk = PickupScript.new()
    pk.setup(mat, units)
    var parent := get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(pk)
    pk.global_position = pos
    pk.set_meta("net_id", id)
    pickup_map[id] = pk

func collect_pickup_host(pk: Node, player: Node) -> bool:
    if not is_host() or pk == null or not is_instance_valid(pk):
        return false
    var id := int(pk.get_meta("net_id", 0))
    if id <= 0:
        return false
    if player.try_collect(pk.material_id, pk.units):
        pickup_map.erase(id)
        pk.queue_free()
        rpc("_pickup_removed", id)
        return true
    return false

func request_pickup_collect(id: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_pickup_collect", id, pos)

@rpc("any_peer", "reliable")
func _request_pickup_collect(id: int, client_pos: Vector3) -> void:
    if not is_host() or not pickup_map.has(id):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "pickup_collect", 100):
        return
    var pk = pickup_map[id]
    if not is_instance_valid(pk) or pk.global_position.distance_to(client_pos) > 6.0:
        return
    pickup_map.erase(id)
    var mat: int = pk.material_id
    var units: int = pk.units
    pk.queue_free()
    rpc("_pickup_removed", id)
    if peer_cargo.has(sender):
        peer_cargo[sender][mat] = peer_cargo[sender].get(mat, 0) + units
        peer_cargo_units[sender] = peer_cargo_units.get(sender, 0) + units
        rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
    rpc_id(sender, "_receive_pickup", mat, units)

@rpc("authority", "reliable")
func _pickup_removed(id: int) -> void:
    if pickup_map.has(id):
        var pk = pickup_map[id]
        if is_instance_valid(pk):
            pk.queue_free()
        pickup_map.erase(id)

@rpc("authority", "reliable")
func _receive_pickup(mat: int, units: int) -> void:
    var p := local_player()
    if p == null:
        return
    var space: int = p.CARGO_CAP - p.cargo_units
    var add := mini(units, space)
    if add > 0:
        p.cargo[mat] = p.cargo.get(mat, 0) + add
        p.cargo_units += add
        p._update_cargo_label()
        p._flash("+%d %s" % [add, p._mat_name(mat)])

# ---- charges ------------------------------------------------------------
func register_charge(c: Node) -> void:
    if not is_host() or c == null:
        return
    var id := next_charge_id
    next_charge_id += 1
    c.set_meta("net_id", id)
    charge_map[id] = c
    rpc("_charge_spawned", id, c.global_position)

func request_place_charge(pos: Vector3) -> void:
    if is_client():
        var p := local_player()
        var client_pos: Vector3 = p.global_position if p != null else pos
        rpc_id(1, "_request_place_charge", pos, client_pos)

@rpc("any_peer", "reliable")
func _request_place_charge(pos: Vector3, client_pos: Vector3) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "place_charge", 150):
        return
    var p := local_player()
    if p == null or p.charges <= 0 or pos.distance_to(client_pos) > 10.0:
        return
    p.charges -= 1
    p._update_progression_hud()
    var c = _create_charge(pos)
    if c == null:
        return
    if p != null:
        p.placed_charges.append(c)
    register_charge(c)
    _sync_crew_state()

func _create_charge(pos: Vector3) -> Node3D:
    var c = ChargeScript.new()
    var parent := get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(c)
    c.global_position = pos
    return c

@rpc("authority", "reliable")
func _charge_spawned(id: int, pos: Vector3) -> void:
    if is_host():
        return
    var c = _create_charge(pos)
    if c == null:
        return
    c.set_meta("net_id", id)
    charge_map[id] = c
    var p := local_player()
    if p != null:
        p.placed_charges.append(c)

func request_detonate_charges() -> void:
    if is_client():
        rpc_id(1, "_request_detonate_charges")

@rpc("any_peer", "reliable")
func _request_detonate_charges() -> void:
    if not is_host():
        return
    if not _rate_ok(multiplayer.get_remote_sender_id(), "detonate", 500):
        return
    var p := local_player()
    if p != null and p.has_method("_detonate_charges_host"):
        p._detonate_charges_host()
    broadcast_charges_clear()

func broadcast_blast_fx(pos: Vector3, radius: float) -> void:
    if is_host() and not multiplayer.get_peers().is_empty():
        rpc("_blast_fx", pos, radius)

@rpc("authority", "reliable")
func _blast_fx(pos: Vector3, radius: float) -> void:
    var ast := get_tree().get_first_node_in_group("asteroid")
    if ast != null:
        VFX.blast(ast, pos, radius)
    var audio := get_node_or_null("/root/AudioManager")
    if audio != null:
        audio.play_explosion(pos)

func broadcast_charges_clear() -> void:
    charge_map.clear()
    if is_host() and not multiplayer.get_peers().is_empty():
        rpc("_charges_clear")

@rpc("authority", "reliable")
func _charges_clear() -> void:
    charge_map.clear()
    var p := local_player()
    if p != null:
        for c in p.placed_charges:
            if is_instance_valid(c):
                c.queue_free()
        p.placed_charges.clear()

# ---- machines ------------------------------------------------------------
func _assign_existing_net_ids() -> void:
    if not is_host():
        return
    for group in ["machine", "belt"]:
        for m in get_tree().get_nodes_in_group(group):
            if int(m.get_meta("net_id", 0)) == 0:
                _assign_net_id(m)
            else:
                machine_map[int(m.get_meta("net_id", 0))] = m

func _assign_net_id(m: Node) -> int:
    var id := next_machine_id
    next_machine_id += 1
    m.set_meta("net_id", id)
    machine_map[id] = m
    return id

func _rebuild_machine_map() -> void:
    machine_map.clear()
    for group in ["machine", "belt"]:
        for m in get_tree().get_nodes_in_group(group):
            var id := int(m.get_meta("net_id", 0))
            if id > 0:
                machine_map[id] = m
                next_machine_id = maxi(next_machine_id, id + 1)

func register_machine(machine: Node, broadcast: bool = true) -> void:
    if not is_host():
        return
    var id := int(machine.get_meta("net_id", 0))
    if id == 0:
        id = _assign_net_id(machine)
    machine_map[id] = machine
    if broadcast and is_online():
        var mtype := str(machine.get("machine_type")) if machine.get("machine_type") != null else "machine"
        rpc("_machine_spawned", id, mtype, machine.global_transform)

func unregister_machine(machine: Node, broadcast: bool = true) -> void:
    if not is_host():
        return
    var id := int(machine.get_meta("net_id", 0))
    if id > 0 and machine_map.get(id) == machine:
        machine_map.erase(id)
        if broadcast and is_online():
            rpc("_machine_removed", id)

func request_machine_place(mtype: String, xf: Transform3D) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else xf.origin
        rpc_id(1, "_request_machine_place", mtype, xf, pos)

func request_machine_remove(net_id: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_machine_remove", net_id, pos)

@rpc("any_peer", "reliable")
func _request_machine_place(mtype: String, xf: Transform3D, client_pos: Vector3) -> void:
    if not is_host():
        return
    if not MachineRegistry.SCENES.has(mtype):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "place_machine", 200):
        return
    var cost := int(MachineRegistry.COSTS.get(mtype, 0))
    var p := local_player()
    if p == null:
        return
    if p.credits < cost:
        rpc_id(sender, "_crew_notice", "Crew bank needs %d cr for %s" % [cost, mtype])
        return
    if xf.origin.distance_to(client_pos) > 14.0:
        rpc_id(sender, "_crew_notice", "Build request out of range")
        return
    p.credits -= cost
    p._update_progression_hud()
    _host_spawn_machine(mtype, xf)
    _sync_crew_state()

@rpc("any_peer", "reliable")
func _request_machine_remove(net_id: int, client_pos: Vector3) -> void:
    if not is_host() or not machine_map.has(net_id):
        return
    if not _rate_ok(multiplayer.get_remote_sender_id(), "remove_machine", 300):
        return
    var m = machine_map[net_id]
    if not is_instance_valid(m) or m.global_position.distance_to(client_pos) > 14.0:
        return
    var mtype := str(m.get("machine_type")) if is_instance_valid(m) else "furnace"
    var refund := int(MachineRegistry.COSTS.get(mtype, 0) * 0.5)
    var p := local_player()
    if p != null:
        p.credits += refund
        p._update_progression_hud()
    _remove_machine_by_id(net_id)
    rpc("_machine_removed", net_id)
    _sync_crew_state()

@rpc("authority", "reliable")
func _machine_spawned(net_id: int, mtype: String, xf: Transform3D) -> void:
    if is_host():
        return
    var m := _create_machine(mtype, xf)
    if m == null:
        return
    m.set_meta("net_id", net_id)
    machine_map[net_id] = m
    m.set_process(false)

@rpc("authority", "reliable")
func _machine_removed(net_id: int) -> void:
    _remove_machine_by_id(net_id)

func _remove_machine_by_id(net_id: int) -> void:
    if not machine_map.has(net_id):
        return
    var m = machine_map[net_id]
    machine_map.erase(net_id)
    if is_instance_valid(m):
        var parent: Node = m.get_parent()
        if parent != null:
            parent.remove_child(m)
        m.queue_free()

func _host_spawn_machine(mtype: String, xf: Transform3D) -> void:
    var m := _create_machine(mtype, xf)
    if m == null:
        return
    m.set_meta("net_id", _assign_net_id(m))
    machine_map[int(m.get_meta("net_id", 0))] = m
    var id := int(m.get_meta("net_id", 0))
    rpc("_machine_spawned", id, mtype, xf)

func _create_machine(mtype: String, xf: Transform3D) -> Node3D:
    var path := str(MachineRegistry.SCENES.get(mtype, MachineRegistry.SCENES["furnace"]))
    var Script = load(path)
    if Script == null:
        return null
    var machine: Node3D = Script.new()
    var parent := get_tree().current_scene
    if parent == null:
        parent = get_tree().root
    parent.add_child(machine)
    machine.global_transform = xf
    return machine

@rpc("authority", "reliable")
func _machine_states(states: Array) -> void:
    for rec in states:
        var id := int(rec.get("id", 0))
        if not machine_map.has(id):
            continue
        var m = machine_map[id]
        if not is_instance_valid(m):
            continue
        if rec.has("belt_items") and m.has_method("sync_items"):
            m.sync_items(rec["belt_items"])
            continue
        if rec.has("powered") and "powered" in m:
            m.set("powered", bool(rec["powered"]))
        if m.has_method("restore"):
            m.restore(rec.get("state", {}))

func _broadcast_machine_states() -> void:
    if not is_host() or multiplayer.get_peers().is_empty():
        return
    for peer in multiplayer.get_peers():
        var target_pos := Vector3.ZERO
        if remotes.has(peer) and is_instance_valid(remotes[peer]):
            target_pos = remotes[peer].target_pos
        var states := []
        for id in machine_map:
            var m = machine_map[id]
            if not is_instance_valid(m):
                continue
            if target_pos != Vector3.ZERO and m.global_position.distance_to(target_pos) > 120.0:
                continue
            if m.has_method("get_sync_items"):
                states.append({"id": id, "belt_items": m.get_sync_items()})
                continue
            if not m.has_method("serialize"):
                continue
            var rec := {"id": id, "state": m.serialize()}
            if "powered" in m:
                rec["powered"] = m.powered
            states.append(rec)
        if not states.is_empty():
            rpc_id(peer, "_machine_states", states)

# ---- client machine interaction requests ---------------------------------
func request_machine_deposit(net_id: int, deposits: Dictionary, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_machine_deposit", net_id, deposits, cargo_before, units_before, pos)

func request_machine_collect(net_id: int, space: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_machine_collect", net_id, space, pos)

@rpc("any_peer", "reliable")
func _request_machine_deposit(net_id: int, deposits: Dictionary, cargo_before: Dictionary, units_before: int, client_pos: Vector3) -> void:
    if not is_host() or not machine_map.has(net_id):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "machine_deposit", 150):
        return
    var m = machine_map[net_id]
    if not is_instance_valid(m) or not m.has_method("add_input") or m.global_position.distance_to(client_pos) > 8.0:
        return
    var before := _int_keys(cargo_before)
    if peer_cargo.has(sender):
        for mat in deposits:
            var stored := int(peer_cargo[sender].get(int(mat), 0))
            var have := mini(int(before.get(int(mat), 0)), stored if stored > 0 else int(before.get(int(mat), 0)))
            if int(deposits[mat]) > have:
                rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units.get(sender, 0))
                rpc_id(sender, "_crew_notice", "Deposit rejected: insufficient cargo")
                return
    if not peer_cargo.has(sender):
        peer_cargo[sender] = before.duplicate()
        peer_cargo_units[sender] = int(units_before)
    var moved := 0
    for mat in deposits:
        moved += int(deposits[mat])
        peer_cargo[sender][int(mat)] = int(peer_cargo[sender].get(int(mat), 0)) - int(deposits[mat])
        if peer_cargo[sender].get(int(mat), 0) <= 0:
            peer_cargo[sender].erase(int(mat))
    peer_cargo_units[sender] = maxi(0, peer_cargo_units.get(sender, 0) - moved)
    for mat in deposits:
        m.add_input(int(mat), int(deposits[mat]))
    rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
    _broadcast_machine_states()

@rpc("any_peer", "reliable")
func _request_machine_collect(net_id: int, space: int, client_pos: Vector3) -> void:
    if not is_host() or not machine_map.has(net_id):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not _rate_ok(sender, "machine_collect", 150):
        return
    var m = machine_map[net_id]
    if not is_instance_valid(m) or not m.has_method("pull_one") or m.global_position.distance_to(client_pos) > 8.0:
        return
    var taken := {}
    var left: int = space
    while left > 0:
        var mat: int = m.pull_one()
        if mat < 0:
            break
        taken[mat] = taken.get(mat, 0) + 1
        left -= 1
    if not taken.is_empty():
        if peer_cargo.has(sender):
            for mat in taken:
                peer_cargo[sender][int(mat)] = peer_cargo[sender].get(int(mat), 0) + int(taken[mat])
            peer_cargo_units[sender] = peer_cargo_units.get(sender, 0) + int(taken.values().reduce(func(a, b): return a + b, 0))
            rpc_id(sender, "_peer_cargo", peer_cargo[sender], peer_cargo_units[sender])
        rpc_id(sender, "_receive_items", taken)
    _broadcast_machine_states()

@rpc("authority", "reliable")
func _receive_items(items: Dictionary) -> void:
    var p := local_player()
    if p == null:
        return
    p._flash("Received %d items from host" % items.size())

func _int_keys(d: Dictionary) -> Dictionary:
    var out := {}
    for k in d:
        out[int(k)] = int(d[k])
    return out

@rpc("authority", "reliable")
func _peer_cargo(cargo: Dictionary, units: int) -> void:
    var p := local_player()
    if p == null:
        return
    p.cargo = _int_keys(cargo)
    p.cargo_units = int(units)
    p._update_cargo_label()
