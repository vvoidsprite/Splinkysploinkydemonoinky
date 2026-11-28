extends "res://scripts/interaction/interactable.gd"
## A place that takes an item from Maren's satchel (a locked door, a carving, a lantern). Examining it
## still plays conversation_id. Using an item on it (menu > Items while facing it) plays the success
## line when the item is one of `accepts`, otherwise the wrong-item line. No class_name on purpose.

## Emitted after the success dialogue has finished.
signal used(item_id: String)

@export var accepts: PackedStringArray = []
@export var consume := true
@export var success_conversation_id := ""
@export var wrong_conversation_id := "a1_sys_wrong_item"
## Set on success. Once set the spot stops accepting items (examining it still works).
@export var done_flag := ""


## Always true (the spot handled it): plays the success or the wrong-item line.
func use_item(item_id: String, _player = null) -> bool:
	if done_flag != "" and GameState.get_flag(done_flag):
		Dialogue.play("a1_sys_nothing")
		await Dialogue.finished
		return true
	if not accepts.has(item_id) or not GameState.has_item(item_id):
		Dialogue.play(wrong_conversation_id)
		await Dialogue.finished
		return true
	if consume:
		GameState.remove_item(item_id)
	if done_flag != "":
		GameState.set_flag(done_flag)
	if success_conversation_id != "":
		Dialogue.play(success_conversation_id)
		await Dialogue.finished
	used.emit(item_id)
	return true
