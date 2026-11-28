extends "res://scripts/areas/act1/room_base.gd"
## Long Gallery: the five heir portraits and the register (the clues that an heir is missing), the stopped
## clock (the puzzle, see clock_puzzle.gd), the doors to the study, schoolroom and (with the ribboned key)
## the library, and the crow.

const ClockPuzzle := preload("res://scripts/puzzles/clock_puzzle.gd")


func _ready() -> void:
	watch_door("LibraryDoor", "act1.library_door_open")
	$Interactables/ClockTalk.talked.connect(_on_clock_talked)
	GameState.flag_changed.connect(func(id: String, _v: Variant):
		if id == ClockPuzzle.SOLVED_FLAG and is_inside_tree():
			apply_state())
	apply_state()


func apply_state() -> void:
	set_door("LibraryDoor", GameState.get_flag("act1.library_door_open"))
	$Interactables/ClockTalk.conversation_id = "a1_gallery_clock_after" if ClockPuzzle.solved() else "a1_gallery_clock"


func _on_clock_talked(_conversation: String) -> void:
	if ClockPuzzle.solved():
		return
	var pick: String = Dialogue.last_choice
	if pick == "hour" or pick == "minute":
		var hand_conversation := "a1_clock_hour" if pick == "hour" else "a1_clock_minute"
		var value := await ask(hand_conversation)
		if value != "":
			await ClockPuzzle.set_hand(pick, value, get_tree())
