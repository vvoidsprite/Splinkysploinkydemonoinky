extends Node2D
## The little crypt under the old shrine. Rubbing the carving with the charcoal ends Act One:
## Maren reads the marks, checks her copy, the journal is taken for a moment, and the chapter card shows.

const COPIED_FLAG := "act1.crypt1_copied"
const J1_FLAG := "act1.j1_done"
const DONE_FLAG := "act1.done"

var ending := false


func _ready() -> void:
	$Interactables/Carving.used.connect(_on_used)


func _on_used(_item_id: String) -> void:
	if ending:
		return
	ending = true
	await run_ending()


func _say(id: String) -> void:
	Dialogue.play(id)
	await Dialogue.finished


## The ending in order (the rubbing line has already played).
func run_ending() -> void:
	var mgr := get_tree().get_first_node_in_group("area_manager")
	GameState.set_flag(COPIED_FLAG)
	await _say("a1_crypt_maren_reads")
	await _say("a1_crypt_check")
	if mgr != null:
		await mgr.play_journal_scare("childhood_shadow_dog", "leak_1")
	GameState.set_flag(J1_FLAG)
	await _say("a1_crypt_after")
	GameState.set_flag(DONE_FLAG)
	if mgr != null:
		await mgr.end_chapter("a1_card_end")
