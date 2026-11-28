extends "res://scripts/areas/act1/mirror_room_base.gd"
## The chapel: Edrin is here, the altar burns, and the mirror puzzle's chapel half stands on the floor.
## Edrin's talk depends on how far Maren has got; once the shrine is open he moves the stone table.

const MET_FLAG := "act1.met_edrin_chapel"
const TOLD_FLAG := "act1.edrin_told_puzzle"
const SEEN_FLAG := "act1.chapel_pieces_seen"


func _is_chapel() -> bool:
	return true


func _ready() -> void:
	super._ready()
	$Props/Edrin/Talk.pressed.connect(_talk_edrin)


func _talk_edrin(_player) -> void:
	if busy:
		return
	if not GameState.get_flag(MET_FLAG):
		busy = true
		await _say("a1_edrin_chapel_first")
		GameState.set_flag(MET_FLAG)
		busy = false
	elif GameState.get_flag(SOLVED_FLAG):
		busy = true
		await _say("a1_chapel_after")
		busy = false
	elif not GameState.get_flag(CHASE_FLAG):
		busy = true
		await _say("a1_edrin_shrine_hint")
		busy = false
	else:
		if not GameState.get_flag(TOLD_FLAG):
			busy = true
			await _say("a1_edrin_puzzle_intro")
			GameState.set_flag(TOLD_FLAG)
			busy = false
		await edrin_menu()


## Once the vestry is behind her, the first time Maren is back among the chapel's odd furniture she notices it.
func _first_look() -> void:
	if not GameState.get_flag(CHASE_FLAG) or GameState.get_flag(SEEN_FLAG) or GameState.get_flag(SOLVED_FLAG):
		return
	var mgr := get_tree().get_first_node_in_group("area_manager")
	while mgr != null and mgr.busy and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree() or busy or GameState.get_flag(SEEN_FLAG):
		return
	GameState.set_flag(SEEN_FLAG)
	busy = true
	await _say("a1_chapel_pieces_look")
	busy = false


## After the win Edrin keeps his back to the room: he will not look up.
func _show_solved(_animate: bool) -> void:
	var marks := get_node_or_null("Floor/Marks")
	if marks != null:
		marks.visible = not GameState.get_flag(SOLVED_FLAG)
	_first_look.call_deferred()
	$Props/Edrin/Sprite.facing = "up" if GameState.get_flag(SOLVED_FLAG) else "left"
