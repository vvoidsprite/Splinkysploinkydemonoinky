extends "res://scripts/interaction/interactable.gd"
## Something Maren can pick up. Interacting plays conversation_id, adds the item, sets taken_flag
## (which also hides the pickup), and the very first pickup of the whole game also plays the item
## lesson once. No class_name on purpose.

const LESSON_FLAG := "ui.item_lesson_done"
const LESSON_ID := "a1_sys_item_lesson"

@export var item_id := ""
## Set when taken; also used as hidden_flag automatically.
@export var taken_flag := ""


func _ready() -> void:
	if taken_flag != "" and hidden_flag == "":
		hidden_flag = taken_flag
	super._ready()


func interact(_player) -> void:
	if taken_flag != "" and GameState.get_flag(taken_flag):
		return
	GameState.mark_talked(state_key())
	if conversation_id != "":
		Dialogue.play(conversation_id)
		await Dialogue.finished
	GameState.add_item(item_id)
	if taken_flag != "":
		GameState.set_flag(taken_flag)
	talked.emit(conversation_id)
	if not GameState.get_flag(LESSON_FLAG):
		GameState.set_flag(LESSON_FLAG)
		Dialogue.play(LESSON_ID)
		await Dialogue.finished
