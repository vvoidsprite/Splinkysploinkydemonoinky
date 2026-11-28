extends Area2D
## Chained reliquary cabinet. First interact warns, second opens it.

signal opened

## Conversation ids, so each area can word its own cabinet (the defaults keep the manor room working).
@export var warning_conversation_id := "cabinet_warning"
@export var open_conversation_id := "cabinet_open"

var _stage := 0
var _busy := false


func _ready() -> void:
	add_to_group("interactable")


func interact(_player) -> void:
	if _busy or _stage >= 2:
		return
	_busy = true
	var conversation := warning_conversation_id if _stage == 0 else open_conversation_id
	var dialogue := get_node_or_null("/root/Dialogue")
	if dialogue != null:
		dialogue.play(conversation)
		await dialogue.finished
	_stage += 1
	_busy = false
	if _stage >= 2:
		monitorable = false
		opened.emit()
