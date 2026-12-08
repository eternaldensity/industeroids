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
const CoopValidationScript = preload("res://game/autoload/coop_validation.gd")
const NetworkInterest = preload("res://game/autoload/network_interest.gd")

const DEFAULT_PORT: int = 7777
# ENet's server limit excludes the host: host + up to 4 clients.
const MAX_CLIENTS: int = 4
const MAX_RECONNECT_ATTEMPTS: int = 5
const RECONNECT_DELAY_S: float = 2.5
const CONNECT_TIMEOUT_MS: int = 8000
const MAX_PROXY_SPEED_MPS: float = 30.0
const INTEREST_RADIUS_M: float = 120.0
const MIGRATE_DISCOVERY_PORT: int = 7890
const MIGRATE_BROADCAST_INTERVAL: float = 1.0
const EDIT_ACK_TIMEOUT_MS: int = 3000
const MAX_EDIT_BATCH: int = 512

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
var _reconnect_ip: String = ""
var _reconnect_port: int = DEFAULT_PORT
var _reconnect_attempts: int = 0
var _reconnect_timer: float = 0.0
var _connect_deadline_ms: int = 0
var _manual_disconnect: bool = false
var _last_join_ip: String = ""
var _last_crew_sig: Array = []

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
    var err := peer.create_server(port, MAX_CLIENTS)
    if err != OK:
        _set_status("Host failed (port %d)" % port)
        return false
    multiplayer.multiplayer_peer = peer
    mode = "host"
    peer_id = 1
    _last_session_snapshot = {}
    _migration_last_ms = 0
    _migrate_pending_snap = {}
    _migrate_delay_timer = 0.0
    _migrate_attempted = false
    _migration_priority = 0
    _migration_priority_counter = 0
    _set_status("Hosting on port %d" % port)
    _manual_disconnect = false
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
    _connect_deadline_ms = Time.get_ticks_msec() + CONNECT_TIMEOUT_MS
    _set_status("Connecting to %s:%d…" % [ip, port])
    return true

func disconnect_network() -> void:
    _manual_disconnect = true
    _reconnect_ip = ""
    _reconnect_attempts = 0
    _last_session_snapshot = {}
    _migrate_pending_snap = {}
    _migrate_delay_timer = 0.0
    _migrate_attempted = false
    _migration_priority = 0
    _reset_session()
    _set_status("Offline")
    players_changed.emit(0)

func _reset_session(clear_peer: bool = true) -> void:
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
    peer_cargo.clear()
    peer_cargo_units.clear()
    validation.peer_rate.clear()
    _last_crew_sig.clear()
    _connect_deadline_ms = 0
    _peer_last_pos.clear()
    _peer_last_time.clear()
    _peer_last_vel.clear()
    _peer_last_sync_pos.clear()
    _peer_move_history.clear()
    mode = "offline"
    if clear_peer:
        multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
    for m in get_tree().get_nodes_in_group("machine"):
        m.set_process(true)
    for b in get_tree().get_nodes_in_group("belt"):
        if b.has_method("clear_sync_items"):
            b.clear_sync_items()
        b.set_process(true)

func _on_connected_to_server() -> void:
    mode = "client"
    peer_id = multiplayer.get_unique_id()
    _reconnect_ip = ""
    _reconnect_attempts = 0
    _connect_deadline_ms = 0
    _manual_disconnect = false
    _migrate_pending_snap = {}
    _migrate_delay_timer = 0.0
    _migrate_attempted = false
    _migration_priority = 0
    _set_status("Connected — loading host claim…")
    rpc_id(1, "_hello")

func _on_connection_failed() -> void:
    var mp := multiplayer.multiplayer_peer
    if mp != null and mp.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
        return  # stale signal from a peer we already replaced
    var retrying := not _reconnect_ip.is_empty()
    _reset_session(false)
    if retrying:
        _reconnect_timer = RECONNECT_DELAY_S
    else:
        _set_status("Connection failed")

func _on_server_disconnected() -> void:
    var mp := multiplayer.multiplayer_peer
    if mp != null and mp.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
        return  # stale signal from a peer we already replaced
    var snap := _last_session_snapshot.duplicate(true)
    var my_peer_id := peer_id
    _reset_session(false)
    if _manual_disconnect:
        _set_status("Host disconnected")
        return
    if not snap.is_empty():
        # Schedule migration attempt after a delay based on peer id (lowest first)
        var delay := float(_migration_priority + 1) * 2.0
        if delay < 2.0:
            delay = 2.0
        _migrate_delay_timer = delay
        _migrate_pending_snap = snap
        _set_status("Host disconnected — waiting to migrate…")
        return
    if _last_join_ip.is_empty():
        _set_status("Host disconnected")
        return
    _reconnect_ip = _last_join_ip
    _reconnect_port = port
    _reconnect_attempts = 0
    _reconnect_timer = 1.0
    _start_migrate_listener()
    _set_status("Host disconnected — reconnecting…")

func _on_peer_connected(id: int) -> void:
    if _migrate_broadcasting:
        _stop_migrate_broadcast()
    if is_host():
        _migration_priority_counter += 1
        rpc_id(id, "_migration_priority_assigned", _migration_priority_counter)
        _ensure_remote(id)
        for other in multiplayer.get_peers():
            if other != id:
                rpc_id(other, "_peer_joined", id)
    elif is_client():
        _ensure_remote(id)

func _on_peer_disconnected(id: int) -> void:
    _remove_remote(id)
    peer_cargo.erase(id)
    peer_cargo_units.erase(id)
    validation.peer_rate.erase(id)
    _peer_last_pos.erase(id)
    _peer_last_time.erase(id)
    _peer_last_vel.erase(id)
    _peer_last_sync_pos.erase(id)
    _peer_move_history.erase(id)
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
        host_player.credits_earned if host_player != null else 0,
        host_player.alloy_complete if host_player != null else false,
        host_player.systems_complete if host_player != null else false,
        host_player.research_complete if host_player != null else false,
        host_player.energy_complete if host_player != null else false,
        host_player.charter_marks if host_player != null else 0,
        host_player.sector_license if host_player != null else "D")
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
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and snapshot.get("techs") is Array:
        tt.load_state(snapshot["techs"])
    if remotes.has(1):
        remotes[1].set_remote_transform(host_pos, host_basis)
    on_claim_loaded(get_tree().get_first_node_in_group("asteroid"))
    pending_edits.clear()
    _pending_edit_batches.clear()
    _refresh_players_signal()

@rpc("authority", "reliable")
func _peer_joined(id: int) -> void:
    _ensure_remote(id)
    if is_host():
        for pid in pickup_map:
            var pk = pickup_map[pid]
            if is_instance_valid(pk):
                rpc_id(id, "_pickup_spawned", pid, pk.material_id, pk.units, pk.global_position)
        for cid in charge_map:
            var ch = charge_map[cid]
            if is_instance_valid(ch):
                rpc_id(id, "_charge_spawned", cid, ch.global_position)
    _refresh_players_signal()

@rpc("authority", "reliable")
func _session_snapshot(snap: Dictionary) -> void:
    _last_session_snapshot = snap.duplicate(true)

@rpc("authority", "reliable")
func _migration_priority_assigned(priority: int) -> void:
    _migration_priority = priority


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
    var tt := get_node_or_null("/root/TechTree")
    return {
        "current_claim": cm.current_id,
        "unlocked_claims": cm.unlocked.duplicate(true),
        "claims": {cm.current_id: state},
        "techs": tt.get_state() if tt != null else [],
    }

func _try_migrate_host(snap: Dictionary) -> void:
    var local_ip := "127.0.0.1"
    for ip in IP.get_local_addresses():
        if ip != "127.0.0.1" and not ip.begins_with("fe80") and not ip.contains(":"):
            local_ip = ip
            break
    bound_asteroid = null
    pending_edits.clear()
    _pending_edit_batches.clear()
    var cm := get_node_or_null("/root/ClaimManager")
    if cm != null and snap.has("claims"):
        cm.load_save_state(snap, local_player())
    var tt := get_node_or_null("/root/TechTree")
    if tt != null and snap.get("techs") is Array:
        tt.load_state(snap["techs"])
    var crew: Dictionary = snap.get("crew", {})
    var p := local_player()
    if p != null and not crew.is_empty():
        p.credits = int(crew.get("credits", p.credits))
        p.credits_earned = int(crew.get("earned", p.credits_earned))
        p.charges = int(crew.get("charges", p.charges))
        p.drill_level = int(crew.get("drill_level", p.drill_level))
        p.drill_power = float(crew.get("drill_power", p.drill_power))
        p.drill_range = float(crew.get("drill_range", p.drill_range))
        p.contract_delivered = int(crew.get("delivered", p.contract_delivered))
        p.contract_complete = bool(crew.get("complete", p.contract_complete))
        p.forge_complete = bool(crew.get("forge", p.forge_complete))
        p.electronics_complete = bool(crew.get("electronics", p.electronics_complete))
        p.alloy_complete = bool(crew.get("alloy", p.alloy_complete))
        p.systems_complete = bool(crew.get("systems", p.systems_complete))
        p.research_complete = bool(crew.get("research", p.research_complete))
        p.energy_complete = bool(crew.get("energy", p.energy_complete))
        p.charter_marks = int(crew.get("marks", p.charter_marks))
        p.sector_license = str(crew.get("license", p.sector_license))
        p._update_progression_hud()
    if host_game(port):
        _start_migrate_broadcast(local_ip, port)
        print("MIGRATED_HOST ip=%s port=%d" % [local_ip, port])
    elif host_game(DEFAULT_PORT):
        _start_migrate_broadcast(local_ip, DEFAULT_PORT)
        print("MIGRATED_HOST ip=%s port=%d" % [local_ip, DEFAULT_PORT])
    else:
        # Could not host; listen for another migrated host
        _start_migrate_listener()
        _set_status("Host lost — listening for migrated host…")

func _start_migrate_broadcast(ip: String, port: int) -> void:
    _migrate_target_ip = ip
    _migrate_target_port = port
    _migrate_broadcasting = true
    _migrate_broadcast_timer = 0.0
    if _udp_peer == null:
        _udp_peer = PacketPeerUDP.new()
    _udp_peer.set_broadcast_enabled(true)
    _udp_peer.bind(MIGRATE_DISCOVERY_PORT)

func _stop_migrate_broadcast() -> void:
    _migrate_broadcasting = false
    if _udp_peer != null:
        _udp_peer.close()
        _udp_peer = null

func _start_migrate_listener() -> void:
    if _udp_peer != null:
        return
    _udp_peer = PacketPeerUDP.new()
    _udp_peer.set_broadcast_enabled(true)
    var err := _udp_peer.bind(MIGRATE_DISCOVERY_PORT)
    if err != OK:
        _udp_peer = null
        return
    _migrate_listen_timer = 0.0

func _stop_migrate_listener() -> void:
    if _udp_peer != null and not _migrate_broadcasting:
        _udp_peer.close()
        _udp_peer = null

func _sync_interest_state(peer: int, pos: Vector3) -> void:
    if not is_host():
        return
    # Send pickups within interest radius that this peer may not have
    for pid in pickup_map:
        var pk = pickup_map[pid]
        if is_instance_valid(pk) and NetworkInterest.in_range(pk.global_position, pos, INTEREST_RADIUS_M):
            rpc_id(peer, "_pickup_spawned", pid, pk.material_id, pk.units, pk.global_position)
    # Send charges within interest radius
    for cid in charge_map:
        var ch = charge_map[cid]
        if is_instance_valid(ch) and NetworkInterest.in_range(ch.global_position, pos, INTEREST_RADIUS_M):
            rpc_id(peer, "_charge_spawned", cid, ch.global_position)

func _service_reconnect(delta: float) -> void:
    # Migration attempt (client side)
    if not _migrate_pending_snap.is_empty() and not _migrate_attempted:
        _migrate_delay_timer -= delta
        if _migrate_delay_timer <= 0.0:
            _migrate_attempted = true
            var snap := _migrate_pending_snap.duplicate(true)
            _migrate_pending_snap = {}
            # Try to become host
            call_deferred("_try_migrate_host", snap)
            return
    # UDP migration broadcast (host side)
    if _migrate_broadcasting and _udp_peer != null:
        _migrate_broadcast_timer -= delta
        if _migrate_broadcast_timer <= 0.0:
            _migrate_broadcast_timer = MIGRATE_BROADCAST_INTERVAL
            var msg := "MIGRATE %s %d" % [_migrate_target_ip, _migrate_target_port]
            _udp_peer.set_dest_address("255.255.255.255", MIGRATE_DISCOVERY_PORT)
            _udp_peer.put_packet(msg.to_utf8_buffer())
    # UDP migration listen (client side)
    if _udp_peer != null and not _migrate_broadcasting and not _manual_disconnect:
        _migrate_listen_timer -= delta
        if _migrate_listen_timer <= 0.0:
            _migrate_listen_timer = 0.5
            while _udp_peer.get_available_packet_count() > 0:
                var pkt := _udp_peer.get_packet()
                var text := pkt.get_string_from_utf8()
                if text.begins_with("MIGRATE "):
                    var parts := text.split(" ", false)
                    if parts.size() >= 3:
                        var new_ip := parts[1]
                        var new_port := int(parts[2])
                        _stop_migrate_listener()
                        _reconnect_ip = new_ip
                        _reconnect_port = new_port
                        _reconnect_attempts = 0
                        _reconnect_timer = 0.5
                        _set_status("Migrated host found — reconnecting…")
                        return
    if _manual_disconnect or _reconnect_ip.is_empty():
        return
    if _reconnect_attempts >= MAX_RECONNECT_ATTEMPTS:
        _reconnect_ip = ""
        _set_status("Host lost — leave and rejoin to retry")
        return
    if mode == "client":
        return  # attempt in flight; wait for connected/failed callback
    _reconnect_timer -= delta
    if _reconnect_timer > 0.0:
        return
    _reconnect_timer = RECONNECT_DELAY_S
    _reconnect_attempts += 1
    var peer := ENetMultiplayerPeer.new()
    if peer.create_client(_reconnect_ip, _reconnect_port) != OK:
        return
    multiplayer.multiplayer_peer = peer
    mode = "client"
    _connect_deadline_ms = Time.get_ticks_msec() + CONNECT_TIMEOUT_MS
    _set_status("Reconnecting… (%d/%d)" % [_reconnect_attempts, MAX_RECONNECT_ATTEMPTS])

func _process(delta: float) -> void:
    _service_reconnect(delta)
    if not is_online():
        return
    if is_client():
        var mp := multiplayer.multiplayer_peer
        if mp == null or mp.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
            if _connect_deadline_ms > 0 and Time.get_ticks_msec() > _connect_deadline_ms:
                _connect_deadline_ms = 0
                _on_connection_failed()
            return
    _transform_timer += delta
    if _transform_timer >= 0.05:
        _transform_timer = 0.0
        _send_local_transform()
    _edit_timer += delta
    if _edit_timer >= 0.10:
        _edit_timer = 0.0
        _flush_edits()
        _sweep_edit_batches()
    if is_host():
        _state_timer += delta
        if _state_timer >= 0.25:
            _state_timer = 0.0
            _broadcast_machine_states()
        # Send session snapshot to ALL clients every 10 s
        var now_ms := Time.get_ticks_msec()
        if _migration_last_ms == 0 or now_ms - _migration_last_ms >= 10000:
            _migration_last_ms = now_ms
            var snap := _make_join_snapshot(local_player())
            var p := local_player()
            if p != null:
                snap["crew"] = {
                    "credits": p.credits, "earned": p.credits_earned,
                    "charges": p.charges, "drill_level": p.drill_level,
                    "drill_power": p.drill_power, "drill_range": p.drill_range,
                    "delivered": p.contract_delivered, "complete": p.contract_complete,
                    "forge": p.forge_complete, "electronics": p.electronics_complete,
                    "alloy": p.alloy_complete, "systems": p.systems_complete,
                    "research": p.research_complete, "energy": p.energy_complete,
                    "marks": p.charter_marks, "license": p.sector_license,
                }
            if not multiplayer.get_peers().is_empty():
                rpc("_session_snapshot", snap)
        if multiplayer.get_peers().size() > 0:
            var now_ms2 := Time.get_ticks_msec()
            if _net_stats_last_ms == 0:
                _net_stats_last_ms = now_ms2
            if now_ms2 - _net_stats_last_ms >= 5000:
                var peers := multiplayer.get_peers().size()
                print("NETSTAT peers=%d calls_5s=%d states_5s=%d avg_states_per_call=%.1f" % [
                    peers, _net_stats_calls, _net_stats_states,
                    float(_net_stats_states) / maxf(float(_net_stats_calls), 1.0)])
                _net_stats_calls = 0
                _net_stats_states = 0
                _net_stats_last_ms = now_ms2
            if _rejection_counts.size() > 0 and now_ms2 - _telemetry_last_ms >= 30000:
                _telemetry_last_ms = now_ms2
                print("TELEMETRY rejections=%s" % str(_rejection_counts))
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
    var now := Time.get_ticks_msec()
    var last_pos: Vector3 = _peer_last_pos.get(sender, Vector3.ZERO)
    var last_time: int = int(_peer_last_time.get(sender, now))
    var last_vel: Vector3 = _peer_last_vel.get(sender, Vector3.ZERO)
    if last_pos != Vector3.ZERO:
        var dt := maxf(float(now - last_time) / 1000.0, 0.05)
        # Speed clamp
        var max_dist := MAX_PROXY_SPEED_MPS * dt
        if pos.distance_to(last_pos) > max_dist:
            pos = last_pos + (pos - last_pos).normalized() * max_dist
        # Acceleration clamp: speed change can't exceed 60 m/s^2
        var new_vel := (pos - last_pos) / dt
        var accel := (new_vel - last_vel).length()
        if accel > 60.0 and last_vel.length() > 0.1:
            var clamped_vel := last_vel + (new_vel - last_vel).normalized() * (60.0 * dt)
            pos = last_pos + clamped_vel * dt
            new_vel = clamped_vel
        # Bounds check: must be within claim radius + 10m margin
        var ast := bound_asteroid
        if ast != null and is_instance_valid(ast):
            var r: float = float(ast.get("radius_m")) if ast.get("radius_m") != null else 30.0
            if pos.distance_to(ast.global_position) > r + 10.0:
                # Clamp to boundary sphere
                var dir: Vector3 = (pos - ast.global_position).normalized()
                pos = ast.global_position + dir * (r + 9.0)
        # Collision check: can't be inside solid voxel
        if ast != null and is_instance_valid(ast) and ast.has_method("get_voxel"):
            var vx := int(floor(pos.x))
            var vy := int(floor(pos.y))
            var vz := int(floor(pos.z))
            if ast.get_voxel(vx, vy, vz) != 0:
                # Push up to nearest air
                for i in range(5):
                    if ast.get_voxel(vx, vy + i, vz) == 0:
                        pos.y = vy + i + 0.5
                        break
        last_vel = (pos - last_pos) / maxf(dt, 0.05)
    _peer_last_pos[sender] = pos
    _peer_last_time[sender] = now
    _peer_last_vel[sender] = last_vel
    _ensure_remote(sender)
    if remotes.has(sender):
        remotes[sender].set_remote_transform(pos, basis)
    # Interest sync: send pickups/charges in range if peer moved significantly
    if remotes.has(sender) and is_instance_valid(remotes[sender]):
        var sync_pos: Vector3 = _peer_last_sync_pos.get(sender, Vector3.ZERO)
        if sync_pos == Vector3.ZERO or sync_pos.distance_to(pos) > 30.0:
            _peer_last_sync_pos[sender] = pos
            _sync_interest_state(sender, pos)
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
    pending_edits.clear()
    if is_host():
        if not multiplayer.get_peers().is_empty():
            rpc("_remote_edits", send_edits)
        return
    var batch := {
        "id": _next_edit_batch_id,
        "edits": send_edits,
        "old": old_values,
        "time": Time.get_ticks_msec(),
    }
    _next_edit_batch_id += 1
    _pending_edit_batches.append(batch)
    var p := local_player()
    var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
    rpc_id(1, "_client_edits", send_edits, pos, int(batch["id"]))

@rpc("any_peer", "reliable")
func _client_edits(edits: Array, client_pos: Vector3, batch_id: int) -> void:
    if not is_host() or edits.size() > MAX_EDIT_BATCH:
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "edits", 20):
        return
    var origin := _peer_position(sender, client_pos)
    var valid := []
    var rejected := []
    for e in edits:
        if e.size() < 4 or int(e[3]) != 0:
            rejected.append(e)
            continue
        var v := Vector3(float(e[0]) + 0.5, float(e[1]) + 0.5, float(e[2]) + 0.5)
        if v.distance_to(origin) <= 16.0:
            valid.append(e)
        else:
            rejected.append(e)
    if not valid.is_empty():
        if bound_asteroid != null and is_instance_valid(bound_asteroid):
            bound_asteroid.apply_network_edits(valid)
        for other in multiplayer.get_peers():
            if other != sender:
                rpc_id(other, "_remote_edits", valid)
    if not rejected.is_empty():
        _log_rejection(sender, "edit", "%d rejected" % rejected.size())
    rpc_id(sender, "_edit_ack", batch_id, rejected)

@rpc("authority", "reliable")
func _edit_ack(batch_id: int, rejected: Array) -> void:
    for i in range(_pending_edit_batches.size() - 1, -1, -1):
        var batch: Dictionary = _pending_edit_batches[i]
        if int(batch["id"]) != batch_id:
            continue
        if not rejected.is_empty():
            var old_map := {}
            var edits: Array = batch["edits"]
            var old_values: Array = batch["old"]
            for j in range(mini(edits.size(), old_values.size())):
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

func _sweep_edit_batches() -> void:
    if _pending_edit_batches.is_empty():
        return
    var now := Time.get_ticks_msec()
    for i in range(_pending_edit_batches.size() - 1, -1, -1):
        var batch: Dictionary = _pending_edit_batches[i]
        if now - int(batch["time"]) <= EDIT_ACK_TIMEOUT_MS:
            continue
        if bound_asteroid != null and is_instance_valid(bound_asteroid):
            bound_asteroid.revert_network_edits(batch["edits"], batch["old"])
        _pending_edit_batches.remove_at(i)
        var p := local_player()
        if p != null:
            p._flash("%d edit(s) not acknowledged — reverted" % (batch["edits"] as Array).size())

@rpc("authority", "reliable")
func _remote_edits(edits: Array) -> void:
    if bound_asteroid != null and is_instance_valid(bound_asteroid):
        bound_asteroid.apply_network_edits(edits)

# ---- shared crew bank / contracts --------------------------------------
var validation := CoopValidationScript.new()
var _rejection_counts: Dictionary = {}
var _telemetry_last_ms: int = 0
var _peer_last_pos: Dictionary = {}
var _peer_last_time: Dictionary = {}
var _peer_last_vel: Dictionary = {}
var _peer_last_sync_pos: Dictionary = {}
var _peer_move_history: Dictionary = {}
var _udp_peer: PacketPeerUDP = null
var _migrate_listen_timer: float = 0.0
var _migrate_broadcast_timer: float = 0.0
var _migrate_broadcasting: bool = false
var _migrate_target_ip: String = ""
var _migrate_pending_snap: Dictionary = {}
var _migration_priority: int = 0
var _migration_priority_counter: int = 0
var _migrate_delay_timer: float = 0.0
var _migrate_attempted: bool = false
var _migrate_target_port: int = 0
var _net_stats_calls: int = 0
var _last_session_snapshot: Dictionary = {}
var _migration_last_ms: int = 0
var _net_stats_states: int = 0
var _net_stats_last_ms: int = 0

func _log_rejection(sender: int, action: String, reason: String) -> void:
    _rejection_counts[action] = int(_rejection_counts.get(action, 0)) + 1
    print("REJECT peer=%d action=%s reason=%s (total=%d)" % [sender, action, reason, _rejection_counts[action]])

func _peer_position(peer: int, fallback: Vector3) -> Vector3:
    if remotes.has(peer) and is_instance_valid(remotes[peer]):
        var pos: Vector3 = remotes[peer].target_pos
        if pos != Vector3.ZERO:
            return pos
    return fallback

func _cargo_cap() -> int:
    var p := local_player()
    return int(p.cargo_cap()) if p != null else 200
func _peer_in_interest(peer: int, pos: Vector3) -> bool:
    if not remotes.has(peer) or not is_instance_valid(remotes[peer]):
        return true
    return NetworkInterest.in_range(pos, remotes[peer].target_pos, INTEREST_RADIUS_M)


func _send_peer_cargo(peer: int) -> void:
    if peer_cargo.has(peer):
        rpc_id(peer, "_peer_cargo", peer_cargo[peer], int(peer_cargo_units.get(peer, 0)))

func _sync_crew_state() -> void:
    var p := local_player()
    if p == null:
        return
    if is_host():
        var sig := [p.credits, p.contract_delivered, p.contract_complete, p.forge_complete,
            p.electronics_complete, p.charges, p.drill_level, p.drill_power, p.drill_range, p.credits_earned,
            p.alloy_complete, p.systems_complete, p.research_complete, p.energy_complete,
            p.charter_marks, p.sector_license]
        if sig != _last_crew_sig:
            _last_crew_sig = sig.duplicate()
            if not multiplayer.get_peers().is_empty():
                rpc("_crew_state", p.credits, p.contract_delivered, p.contract_complete,
                    p.forge_complete, p.electronics_complete, p.charges,
                    p.drill_level, p.drill_power, p.drill_range, p.credits_earned,
                    p.alloy_complete, p.systems_complete, p.research_complete, p.energy_complete,
                    p.charter_marks, p.sector_license)

@rpc("authority", "reliable")
func _crew_state(credits: int, delivered: int, complete: bool, forge: bool, electronics: bool,
        charges: int, drill_level: int, drill_power: float, drill_range: float, earned: int,
        alloy: bool = false, systems: bool = false, research: bool = false, energy: bool = false,
        marks: int = 0, license: String = "D") -> void:
    var p := local_player()
    if p == null:
        return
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
    p.alloy_complete = alloy
    p.systems_complete = systems
    p.research_complete = research
    p.energy_complete = energy
    p.charter_marks = marks
    p.sector_license = license
    p._update_progression_hud()
    if p.terminal_open:
        p._refresh_terminal()

@rpc("any_peer", "reliable")
func _request_sell(mat: int, amount: int, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "sell", 100):
        return
    var p := local_player()
    if p == null or not Materials.SELL_PRICE.has(mat):
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    amount = clampi(amount, 0, mini(200, validation.peer_has(peer_cargo, sender, mat)))
    if amount <= 0:
        _send_peer_cargo(sender)
        _log_rejection(sender, "sell", "no cargo")
        rpc_id(sender, "_crew_notice", "No %s to sell" % Materials.name_of(mat))
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, mat, amount)
    var mult := 1.0
    if p.has_method("sell_multiplier"):
        mult = p.sell_multiplier()
    var value := int(round(amount * int(Materials.SELL_PRICE[mat]) * mult))
    p.credits += value
    p.credits_earned += value
    p._update_progression_hud()
    if p.terminal_open:
        p._refresh_terminal()
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_sell(mat: int, amount: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_sell", mat, amount, cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_buy_charge() -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "buy_charge", 250):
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
    if not validation.rate_ok(sender, "upgrade_drill", 500):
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
func _request_charter_delivery(amount: int, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "charter", 500):
        return
    var p := local_player()
    if p == null or p.contract_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    var remaining: int = p.CONTRACT_TARGET - p.contract_delivered
    if remaining <= 0:
        return
    amount = clampi(amount, 0, mini(remaining, validation.peer_has(peer_cargo, sender, Materials.BEAM)))
    if amount <= 0:
        _send_peer_cargo(sender)
        _log_rejection(sender, "charter", "no beams")
        rpc_id(sender, "_crew_notice", "No steel beams to deliver")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.BEAM, amount)
    p.contract_delivered += amount
    if p.contract_delivered >= p.CONTRACT_TARGET:
        p.contract_complete = true
        p.credits += p.CONTRACT_REWARD
        p.credits_earned += p.CONTRACT_REWARD
        p.charter_marks += 1
        p._update_progression_hud()
        p._flash("Crew charter complete  +%d cr" % p.CONTRACT_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_charter_delivery(amount: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_charter_delivery", amount, cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_forge_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "forge", 1000):
        return
    var p := local_player()
    if p == null or not p.contract_complete or p.forge_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    if validation.peer_has(peer_cargo, sender, Materials.FRAME) < p.FORGE_FRAME_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.BEAM) < p.FORGE_BEAM_TARGET:
        _send_peer_cargo(sender)
        _log_rejection(sender, "forge", "insufficient cargo")
        rpc_id(sender, "_crew_notice", "Forge rejected: insufficient cargo")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.FRAME, p.FORGE_FRAME_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.BEAM, p.FORGE_BEAM_TARGET)
    p.forge_complete = true
    p.credits += p.FORGE_REWARD
    p.credits_earned += p.FORGE_REWARD
    p.charter_marks += 1
    p._update_progression_hud()
    p._flash("Crew Cold Forge complete  +%d cr" % p.FORGE_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_forge_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_forge_delivery", cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_electronics_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "electronics", 1000):
        return
    var p := local_player()
    if p == null or not p.forge_complete or p.electronics_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    if validation.peer_has(peer_cargo, sender, Materials.CONTROL_UNIT) < p.ELECTRONICS_CONTROL_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.CIRCUIT) < p.ELECTRONICS_CIRCUIT_TARGET:
        _send_peer_cargo(sender)
        _log_rejection(sender, "electronics", "insufficient cargo")
        rpc_id(sender, "_crew_notice", "Electronics rejected: insufficient cargo")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.CONTROL_UNIT, p.ELECTRONICS_CONTROL_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.CIRCUIT, p.ELECTRONICS_CIRCUIT_TARGET)
    p.electronics_complete = true
    p.credits += p.ELECTRONICS_REWARD
    p.credits_earned += p.ELECTRONICS_REWARD
    p.charter_marks += 1
    p._update_progression_hud()
    p._flash("Crew electronics contract complete  +%d cr" % p.ELECTRONICS_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_electronics_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_electronics_delivery", cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_alloy_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "alloy", 1000):
        return
    var p := local_player()
    if p == null or not p.electronics_complete or p.alloy_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    if validation.peer_has(peer_cargo, sender, Materials.NICKEL_INGOT) < p.ALLOY_NICKEL_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.ALUMINUM_INGOT) < p.ALLOY_ALUMINUM_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.PLATE) < p.ALLOY_PLATE_TARGET:
        _send_peer_cargo(sender)
        _log_rejection(sender, "alloy", "insufficient cargo")
        rpc_id(sender, "_crew_notice", "Alloy rejected: insufficient cargo")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.NICKEL_INGOT, p.ALLOY_NICKEL_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.ALUMINUM_INGOT, p.ALLOY_ALUMINUM_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.PLATE, p.ALLOY_PLATE_TARGET)
    p.alloy_complete = true
    p.credits += p.ALLOY_REWARD
    p.credits_earned += p.ALLOY_REWARD
    p.charter_marks += 1
    p._update_progression_hud()
    p._flash("Crew alloy contract complete  +%d cr" % p.ALLOY_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_alloy_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_alloy_delivery", cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_systems_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "systems", 1000):
        return
    var p := local_player()
    if p == null or not p.alloy_complete or p.systems_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    if validation.peer_has(peer_cargo, sender, Materials.COMPUTER) < p.SYSTEMS_COMPUTER_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.SENSOR) < p.SYSTEMS_SENSOR_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.SERVO) < p.SYSTEMS_SERVO_TARGET:
        _send_peer_cargo(sender)
        _log_rejection(sender, "systems", "insufficient cargo")
        rpc_id(sender, "_crew_notice", "Systems rejected: insufficient cargo")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.COMPUTER, p.SYSTEMS_COMPUTER_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.SENSOR, p.SYSTEMS_SENSOR_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.SERVO, p.SYSTEMS_SERVO_TARGET)
    p.systems_complete = true
    p.credits += p.SYSTEMS_REWARD
    p.credits_earned += p.SYSTEMS_REWARD
    p.charter_marks += 1
    p._update_progression_hud()
    p._flash("Crew systems contract complete  +%d cr" % p.SYSTEMS_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_systems_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_systems_delivery", cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_research_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "research", 1000):
        return
    var p := local_player()
    if p == null or not p.systems_complete or p.research_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    if validation.peer_has(peer_cargo, sender, Materials.RESEARCH_DATA) < p.RESEARCH_DATA_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.SCIENCE_PACK) < p.RESEARCH_SCIENCE_TARGET:
        _send_peer_cargo(sender)
        _log_rejection(sender, "research", "insufficient cargo")
        rpc_id(sender, "_crew_notice", "Research rejected: insufficient cargo")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.RESEARCH_DATA, p.RESEARCH_DATA_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.SCIENCE_PACK, p.RESEARCH_SCIENCE_TARGET)
    p.research_complete = true
    p.credits += p.RESEARCH_REWARD
    p.credits_earned += p.RESEARCH_REWARD
    p.charter_marks += 1
    p._update_progression_hud()
    p._flash("Crew research contract complete  +%d cr" % p.RESEARCH_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_research_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_research_delivery", cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_energy_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "energy", 1000):
        return
    var p := local_player()
    if p == null or not p.research_complete or p.energy_complete:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    if validation.peer_has(peer_cargo, sender, Materials.SOLAR_ARRAY) < p.ENERGY_SOLAR_TARGET \
            or validation.peer_has(peer_cargo, sender, Materials.FUSION_CORE) < p.ENERGY_FUSION_TARGET:
        _send_peer_cargo(sender)
        _log_rejection(sender, "energy", "insufficient cargo")
        rpc_id(sender, "_crew_notice", "Energy rejected: insufficient cargo")
        return
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.SOLAR_ARRAY, p.ENERGY_SOLAR_TARGET)
    validation.deduct(peer_cargo, peer_cargo_units, sender, Materials.FUSION_CORE, p.ENERGY_FUSION_TARGET)
    p.energy_complete = true
    p.credits += p.ENERGY_REWARD
    p.credits_earned += p.ENERGY_REWARD
    p.charter_marks += 1
    p._update_progression_hud()
    p._flash("Crew energy contract complete  +%d cr" % p.ENERGY_REWARD)
    _send_peer_cargo(sender)
    _sync_crew_state()

func request_energy_delivery(cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_energy_delivery", cargo_before, units_before)

func broadcast_tech_state() -> void:
    if not is_host() or multiplayer.get_peers().is_empty():
        return
    var tt := get_node_or_null("/root/TechTree")
    if tt != null:
        rpc("_tech_state", tt.get_state())

@rpc("authority", "reliable")
func _tech_state(ids: Array) -> void:
    var tt := get_node_or_null("/root/TechTree")
    if tt != null:
        tt.load_state(ids)
    var p := local_player()
    if p != null:
        p._update_cargo_label()
        if "tech_panel" in p and p.tech_panel != null and p.tech_panel.open:
            p.tech_panel.refresh()

func request_research(tech_id: String, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_research", tech_id, cargo_before, units_before)

@rpc("any_peer", "reliable")
func _request_research(tech_id: String, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "research_tech", 300):
        return
    var tt := get_node_or_null("/root/TechTree")
    if tt == null or not tt.techs.has(tech_id) or tt.is_unlocked(tech_id) or not tt.prereqs_met(tech_id):
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    var t: Dictionary = tt.techs[tech_id]
    var cost: Dictionary = t.get("cost", {})
    for key in cost:
        var mat := Materials.RESEARCH_DATA if str(key) == "research_data" else Materials.SCIENCE_PACK
        if validation.peer_has(peer_cargo, sender, mat) < int(cost[key]):
            _send_peer_cargo(sender)
            _log_rejection(sender, "research_tech", "insufficient cargo")
            rpc_id(sender, "_crew_notice", "Research rejected: insufficient cargo")
            return
    for key in cost:
        var mat := Materials.RESEARCH_DATA if str(key) == "research_data" else Materials.SCIENCE_PACK
        validation.deduct(peer_cargo, peer_cargo_units, sender, mat, int(cost[key]))
    tt.unlocked[tech_id] = true
    var p := local_player()
    if p != null:
        p._update_cargo_label()
        p._flash("Crew researched: %s" % t.get("name", tech_id))
    _send_peer_cargo(sender)
    broadcast_tech_state()

@rpc("any_peer", "reliable")
func _request_jettison(items: Dictionary, cargo_before: Dictionary, units_before: int) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "jettison", 200):
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    var removed := 0
    for k in items:
        var mat := int(k)
        var qty := int(items[k])
        if mat <= 0 or qty <= 0:
            continue
        var take := mini(qty, validation.peer_has(peer_cargo, sender, mat))
        if take <= 0:
            continue
        validation.deduct(peer_cargo, peer_cargo_units, sender, mat, take)
        removed += take
    _send_peer_cargo(sender)
    if removed <= 0:
        rpc_id(sender, "_crew_notice", "Nothing to jettison")

func request_jettison(items: Dictionary, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        rpc_id(1, "_request_jettison", items, cargo_before, units_before)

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
    for peer in multiplayer.get_peers():
        if _peer_in_interest(peer, pos):
            rpc_id(peer, "_pickup_spawned", id, mat, units, pos)

@rpc("any_peer", "reliable")
func _request_pickup_spawn(mat: int, units: int, pos: Vector3) -> void:
    if not is_host():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "pickup_spawn", 100):
        return
    if mat <= 0 or not Materials.NAMES.has(mat) or units <= 0 or units > 32:
        return
    if pos.distance_to(_peer_position(sender, pos)) > 25.0:
        return
    _host_spawn_pickup(mat, units, pos)

@rpc("authority", "reliable")
func _pickup_spawned(id: int, mat: int, units: int, pos: Vector3) -> void:
    if is_host():
        return
    if pickup_map.has(id):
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

func request_pickup_collect(id: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_pickup_collect", id, cargo_before, units_before, pos)

@rpc("any_peer", "reliable")
func _request_pickup_collect(id: int, cargo_before: Dictionary, units_before: int, client_pos: Vector3) -> void:
    if not is_host() or not pickup_map.has(id):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "pickup_collect", 50):
        return
    var pk = pickup_map[id]
    if not is_instance_valid(pk) or pk.global_position.distance_to(_peer_position(sender, client_pos)) > 6.0:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        _log_rejection(sender, "pickup_collect", "range")
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    var units: int = pk.units
    if int(peer_cargo_units[sender]) + units > _cargo_cap():
        _send_peer_cargo(sender)
        _log_rejection(sender, "collect", "cargo full")
        rpc_id(sender, "_crew_notice", "Cargo full")
        return
    pickup_map.erase(id)
    var mat: int = pk.material_id
    pk.queue_free()
    rpc("_pickup_removed", id)
    peer_cargo[sender][mat] = validation.peer_has(peer_cargo, sender, mat) + units
    peer_cargo_units[sender] = int(peer_cargo_units[sender]) + units
    _send_peer_cargo(sender)
    rpc_id(sender, "_receive_pickup", mat, units)

func release_pickup(id: int) -> void:
    if id <= 0 or not pickup_map.has(id):
        return
    pickup_map.erase(id)
    if is_host() and is_inside_tree() and not multiplayer.get_peers().is_empty():
        rpc("_pickup_removed", id)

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
    if p != null:
        p._flash("+%d %s" % [units, Materials.name_of(mat)])

# ---- charges ------------------------------------------------------------
func register_charge(c: Node) -> void:
    if not is_host() or c == null:
        return
    var id := next_charge_id
    next_charge_id += 1
    c.set_meta("net_id", id)
    charge_map[id] = c
    var cpos: Vector3 = c.global_position
    for peer in multiplayer.get_peers():
        if _peer_in_interest(peer, cpos):
            rpc_id(peer, "_charge_spawned", id, cpos)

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
    if not validation.rate_ok(sender, "place_charge", 150):
        return
    var p := local_player()
    if p == null or p.charges <= 0 or pos.distance_to(_peer_position(sender, client_pos)) > 10.0:
        if p == null or p.charges <= 0:
            _log_rejection(sender, "place_charge", "no charges")
        else:
            _log_rejection(sender, "place_charge", "range")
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
    if charge_map.has(id):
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
    if not validation.rate_ok(multiplayer.get_remote_sender_id(), "detonate", 500):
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
    if not validation.rate_ok(sender, "place_machine", 200):
        return
    var cost := int(MachineRegistry.COSTS.get(mtype, 0))
    var p := local_player()
    if p == null:
        return
    if p.credits < cost:
        _log_rejection(sender, "place_machine", "insufficient credits")
        rpc_id(sender, "_crew_notice", "Crew bank needs %d cr for %s" % [cost, mtype])
        return
    if xf.origin.distance_to(_peer_position(sender, client_pos)) > 14.0:
        _log_rejection(sender, "place_machine", "range")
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
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "remove_machine", 300):
        return
    var m = machine_map[net_id]
    if not is_instance_valid(m) or m.global_position.distance_to(_peer_position(sender, client_pos)) > 14.0:
        return
    var mtype := str(m.get("machine_type")) if is_instance_valid(m) else "furnace"
    var refund := int(MachineRegistry.COSTS.get(mtype, 0) * 0.5)
    var p := local_player()
    if p != null:
        p.credits += refund
        p._update_progression_hud()
        if p.terminal_open:
            p._refresh_terminal()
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
        var states := NetworkInterest.machine_states(machine_map, target_pos, INTEREST_RADIUS_M)
        if not states.is_empty():
            _net_stats_calls += 1
            _net_stats_states += states.size()
            rpc_id(peer, "_machine_states", states)

# ---- client machine interaction requests ---------------------------------
func request_machine_deposit(net_id: int, deposits: Dictionary, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_machine_deposit", net_id, deposits, cargo_before, units_before, pos)

func request_machine_collect(net_id: int, space: int, cargo_before: Dictionary, units_before: int) -> void:
    if is_client():
        var p := local_player()
        var pos: Vector3 = p.global_position if p != null else Vector3.ZERO
        rpc_id(1, "_request_machine_collect", net_id, space, cargo_before, units_before, pos)

@rpc("any_peer", "reliable")
func _request_machine_deposit(net_id: int, deposits: Dictionary, cargo_before: Dictionary, units_before: int, client_pos: Vector3) -> void:
    if not is_host() or not machine_map.has(net_id):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "machine_deposit", 150):
        return
    var m = machine_map[net_id]
    var origin := _peer_position(sender, client_pos)
    if not is_instance_valid(m) or not m.has_method("add_input") \
            or m.global_position.distance_to(origin) > 8.0:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    if deposits.size() > 32:
        return
    var total := 0
    for k in deposits:
        var mat := int(k)
        var qty := int(deposits[k])
        if mat <= 0 or qty <= 0:
            return
        total += qty
    if total <= 0 or total > _cargo_cap():
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    for k in deposits:
        if int(deposits[k]) > validation.peer_has(peer_cargo, sender, int(k)):
            _send_peer_cargo(sender)
            _log_rejection(sender, "deposit", "insufficient cargo")
            rpc_id(sender, "_crew_notice", "Deposit rejected: insufficient cargo")
            return
    if m.has_method("accepts"):
        for k in deposits:
            if not m.accepts(int(k)):
                _send_peer_cargo(sender)
                _log_rejection(sender, "deposit", "wrong material")
                rpc_id(sender, "_crew_notice", "Deposit rejected: wrong material")
                return
    for k in deposits:
        var mat := int(k)
        var qty := int(deposits[k])
        validation.deduct(peer_cargo, peer_cargo_units, sender, mat, qty)
        m.add_input(mat, qty)
    _send_peer_cargo(sender)
    _broadcast_machine_states()

@rpc("any_peer", "reliable")
func _request_machine_collect(net_id: int, space: int, cargo_before: Dictionary, units_before: int, client_pos: Vector3) -> void:
    if not is_host() or not machine_map.has(net_id):
        return
    var sender := multiplayer.get_remote_sender_id()
    if not validation.rate_ok(sender, "machine_collect", 150):
        return
    var m = machine_map[net_id]
    var origin := _peer_position(sender, client_pos)
    if not is_instance_valid(m) or not m.has_method("pull_one") \
            or m.global_position.distance_to(origin) > 8.0:
        if peer_cargo.has(sender):
            _send_peer_cargo(sender)
        return
    validation.ensure_peer_cargo(peer_cargo, peer_cargo_units, sender, cargo_before, units_before, _cargo_cap())
    var capacity := _cargo_cap() - int(peer_cargo_units[sender])
    if capacity <= 0:
        _send_peer_cargo(sender)
        _log_rejection(sender, "pickup_collect", "cargo full")
        rpc_id(sender, "_crew_notice", "Cargo full")
        return
    var left := clampi(space, 0, capacity)
    if left <= 0:
        return
    var taken := {}
    while left > 0:
        var mat: int = m.pull_one()
        if mat < 0:
            break
        taken[mat] = taken.get(mat, 0) + 1
        left -= 1
    if not taken.is_empty():
        var moved := 0
        for mat in taken:
            var qty := int(taken[mat])
            peer_cargo[sender][int(mat)] = validation.peer_has(peer_cargo, sender, int(mat)) + qty
            moved += qty
        peer_cargo_units[sender] = int(peer_cargo_units[sender]) + moved
        _send_peer_cargo(sender)
        rpc_id(sender, "_receive_items", taken)
    _broadcast_machine_states()

@rpc("authority", "reliable")
func _receive_items(items: Dictionary) -> void:
    var p := local_player()
    if p == null:
        return
    p._flash("Received %d items from host" % items.size())

@rpc("authority", "reliable")
func _peer_cargo(cargo: Dictionary, units: int) -> void:
    var p := local_player()
    if p == null:
        return
    var clean := validation.clamp_cargo(cargo, _cargo_cap())
    var total := 0
    for mat in clean:
        total += int(clean[mat])
    p.cargo = clean
    p.cargo_units = mini(int(units), mini(total, int(p.cargo_cap())))
    p._update_cargo_label()
    if p.terminal_open:
        p._refresh_terminal()
