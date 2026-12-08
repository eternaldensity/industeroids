extends Node

# Applies the menu's pending session action (load a save slot or start fresh)
# once the game scene is ready. The menu sets SaveManager.pending_action.

func _ready() -> void:
    var sm := get_node_or_null("/root/SaveManager")
    if sm == null:
        return
    var action: Dictionary = sm.take_pending_action()
    if action.is_empty():
        return
    if str(action.get("type", "")) != "load":
        return
    await get_tree().process_frame
    var player := get_tree().get_first_node_in_group("player")
    var ast := get_tree().get_first_node_in_group("asteroid")
    if not sm.load_game(ast, player, int(action.get("slot", sm.current_slot))):
        # Fall back to the starter claim so a broken slot is never a dead end.
        var cm := get_node_or_null("/root/ClaimManager")
        if cm != null:
            cm.suppress_autostart = false
            cm._enter_initial_claim()
