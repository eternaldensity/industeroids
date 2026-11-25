# Pure co-op validation helpers. Keep these side-effect free where possible so the
# cargo/rate rules can be unit-tested without a live NetworkManager.
extends RefCounted
class_name CoopValidation

var peer_rate: Dictionary = {}  # peer_id -> { action: last_ticks_msec }
var last_request_ms: Dictionary = {}  # peer_id -> last accepted request time

func rate_ok(peer: int, key: String, interval_ms: int) -> bool:
    var now := Time.get_ticks_msec()
    var rates: Dictionary = peer_rate.get(peer, {})
    var last := int(rates.get(key, -999999))
    if now - last < interval_ms:
        return false
    rates[key] = now
    peer_rate[peer] = rates
    last_request_ms[peer] = now
    return true

func clamp_cargo(cargo: Dictionary, cap: int) -> Dictionary:
    var out := {}
    var total := 0
    for k in cargo:
        var mat := int(k)
        var qty := int(cargo[k])
        if mat <= 0 or qty <= 0:
            continue
        var add := mini(qty, cap - total)
        if add <= 0:
            break
        out[mat] = int(out.get(mat, 0)) + add
        total += add
    return out

func peer_has(peer_cargo: Dictionary, peer: int, mat: int) -> int:
    return int(peer_cargo.get(peer, {}).get(mat, 0))

func ensure_peer_cargo(peer_cargo: Dictionary, peer_cargo_units: Dictionary,
        peer: int, cargo_before: Dictionary, units_before: int, cap: int) -> void:
    if peer_cargo.has(peer):
        return
    var clean := clamp_cargo(cargo_before, cap)
    peer_cargo[peer] = clean
    var total := 0
    for mat in clean:
        total += int(clean[mat])
    peer_cargo_units[peer] = clampi(units_before, 0, cap)
    if int(peer_cargo_units[peer]) != total:
        peer_cargo_units[peer] = total

func deduct(peer_cargo: Dictionary, peer_cargo_units: Dictionary,
        peer: int, mat: int, amount: int) -> void:
    var stock := peer_has(peer_cargo, peer, mat)
    peer_cargo[peer][mat] = stock - amount
    if int(peer_cargo[peer][mat]) <= 0:
        peer_cargo[peer].erase(mat)
    peer_cargo_units[peer] = maxi(0, int(peer_cargo_units.get(peer, 0)) - amount)

func validate_deposit(deposits: Dictionary, peer_stock: Dictionary, cap: int) -> bool:
    if deposits.size() > 32:
        return false
    var total := 0
    for k in deposits:
        var mat := int(k)
        var qty := int(deposits[k])
        if mat <= 0 or qty <= 0:
            return false
        total += qty
        if qty > int(peer_stock.get(mat, 0)):
            return false
    return total > 0 and total <= cap

func validate_collect_space(space: int, peer_units: int, cap: int) -> int:
    var capacity := cap - peer_units
    if capacity <= 0:
        return 0
    return clampi(space, 0, capacity)

func clear_peer(peer_cargo: Dictionary, peer_cargo_units: Dictionary,
        peer_rate: Dictionary, peer: int) -> void:
    peer_cargo.erase(peer)
    peer_cargo_units.erase(peer)
    peer_rate.erase(peer)

func last_request(peer: int) -> int:
    return int(last_request_ms.get(peer, 0))
