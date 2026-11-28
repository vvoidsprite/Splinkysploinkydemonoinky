extends "res://scripts/areas/act1/room_base.gd"
## Servants' Passage: where the mirror leaves Maren. The first entry sets act1.started and narrates the
## arrival; the key hangs on a nail; the door opens with it (an ItemSpot built into the scene).

const STARTED := "act1.started"
const DOOR_FLAG := "act1.passage_door_open"


func _ready() -> void:
	watch_door("PassageDoor", DOOR_FLAG)
	if not GameState.get_flag(STARTED):
		_first_entry.call_deferred()


func apply_state() -> void:
	set_door("PassageDoor", GameState.get_flag(DOOR_FLAG))


func _first_entry() -> void:
	if GameState.get_flag(STARTED):
		return
	await wait_for_manager()
	if not is_inside_tree() or GameState.get_flag(STARTED):
		return
	GameState.set_flag(STARTED)
	Dialogue.play("a1_passage_arrive")
	await Dialogue.finished
