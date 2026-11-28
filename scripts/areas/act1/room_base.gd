extends Node2D
## Shared helpers for the Act 1 upper-floor rooms (no class_name; the rooms extend this by path).
## Locked doors are built by scripts/tools/make_act1_upper_rooms.gd as <Prefix>Closed / <Prefix>Open
## sprites, a <Prefix>Block wall body, a <Prefix> ItemSpot and a <Prefix>Exit; set_door flips them.


func apply_state() -> void:
	pass


func manager() -> Node:
	return get_tree().get_first_node_in_group("area_manager")


## Waits until the area manager has finished its fade, so a first-entry line does not play over black.
func wait_for_manager() -> void:
	var mgr := manager()
	while mgr != null and mgr.busy and is_inside_tree():
		await get_tree().process_frame


func set_door(prefix: String, open: bool) -> void:
	get_node("WallDecor/%sClosed" % prefix).visible = not open
	get_node("WallDecor/%sOpen" % prefix).visible = open
	get_node("Walls/%sBlock/Shape" % prefix).set_deferred("disabled", open)
	get_node("Exits/%sExit" % prefix).enabled = open


## Keeps a locked door in step with its flag (now and whenever the flag changes).
func watch_door(prefix: String, flag: String) -> void:
	set_door(prefix, GameState.get_flag(flag))
	GameState.flag_changed.connect(func(id: String, value: Variant):
		if id == flag and value == true and is_inside_tree():
			set_door(prefix, true))


## Plays a conversation and returns Dialogue.last_choice once it is over.
func ask(conversation_id: String) -> String:
	Dialogue.play(conversation_id)
	await Dialogue.finished
	return str(Dialogue.last_choice)
