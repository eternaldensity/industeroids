extends Node3D

# In-world machine panel: shows furnace state when player looks at it.
# Press E to interact. Displays recipe, rate, input/output, power, heat.

var target_machine: Node = null
var panel: Label3D = null
var interact_range: float = 3.0

func _ready() -> void:
    panel = Label3D.new()
    panel.text = ""
    panel.font_size = 24
    panel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    panel.visible = false
    add_child(panel)

func _process(_delta: float) -> void:
    _update_target()

func _update_target() -> void:
    var player = get_tree().get_first_node_in_group("player")
    if player == null:
        _hide_panel()
        return
    var cam = player.get_node_or_null("Camera3D")
    if cam == null:
        _hide_panel()
        return
    var from: Vector3 = cam.global_position
    var to: Vector3 = from + (-cam.global_transform.basis.z) * interact_range
    var space := get_world_3d().direct_space_state
    if space == null:
        _hide_panel()
        return
    var q := PhysicsRayQueryParameters3D.create(from, to)
    var hit := space.intersect_ray(q)
    if hit.is_empty():
        _hide_panel()
        return
    var collider = hit.collider
    if collider == null or not collider.is_in_group("machine"):
        _hide_panel()
        return
    target_machine = collider
    _show_panel(collider, hit.position)

func _show_panel(machine: Node, pos: Vector3) -> void:
    if panel == null:
        return
    panel.visible = true
    panel.global_position = pos + Vector3(0, 1.5, 0)
    var text := ""
    if machine.has_method("get_input") and machine.has_method("get_output"):
        text = "Furnace\n"
        text += "Input: %d ore\n" % machine.get_input()
        text += "Output: %d ingot\n" % machine.get_output()
        text += "Recipe: 20 ore -> 20 ingot (12s)\n"
        text += "Power: 60 kW  Heat: 40 kW"
    elif machine.has_method("get_output"):
        text = "Storage\n"
        text += "Items: %d" % machine.get_output()
    panel.text = text

func _hide_panel() -> void:
    if panel != null:
        panel.visible = false
    target_machine = null