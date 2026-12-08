extends "res://game/factory/logistics_base.gd"

# Splitter: one input stream, two output ports. Items are distributed by a
# configurable ratio (default 1:1); belts anchored at each port drain their
# own stream. Press F near the machine to cycle the ratio.

const RATIOS := [[1, 1], [2, 1], [1, 2], [3, 1], [1, 3]]

var ratio_a: int = 1
var ratio_b: int = 1
var _ratio_count: int = 0

func _ready() -> void:
    machine_type = "splitter"
    display_name = "Splitter"
    accent_color = Color(0.95, 0.75, 0.30)
    port_offsets = [Vector3(-1.35, 0.1, 0.0), Vector3(1.35, 0.1, 0.0)]
    super._ready()

func _route(_mat: int) -> int:
    var cycle: int = ratio_a + ratio_b
    var port := 0 if (_ratio_count % cycle) < ratio_a else 1
    _ratio_count += 1
    return port

func cycle_ratio() -> void:
    var idx := RATIOS.find([ratio_a, ratio_b])
    var next: Array = RATIOS[(idx + 1) % RATIOS.size()]
    ratio_a = int(next[0])
    ratio_b = int(next[1])
    _ratio_count = 0
    _update_label()

func ratio_text() -> String:
    return "%d:%d" % [ratio_a, ratio_b]

func _update_label() -> void:
    if label == null:
        return
    var lines := PackedStringArray([display_name + "  " + ratio_text() + "  (F: ratio)"])
    for i in range(queues.size()):
        lines.append("%s: %s" % [_port_name(i), _fmt(queues[i])])
    label.text = "\n".join(lines)

func serialize() -> Dictionary:
    var d: Dictionary = super.serialize()
    d["ratio_a"] = ratio_a
    d["ratio_b"] = ratio_b
    return d

func _on_restore(data: Dictionary) -> void:
    ratio_a = maxi(1, int(data.get("ratio_a", ratio_a)))
    ratio_b = maxi(1, int(data.get("ratio_b", ratio_b)))

func _port_name(i: int) -> String:
    return "A" if i == 0 else "B"
