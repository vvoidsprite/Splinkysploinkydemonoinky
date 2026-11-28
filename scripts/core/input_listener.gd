extends Node
## A node that passes every input event to a callable (used to wait for one key press). No class_name.

var callback := Callable()


func _input(event: InputEvent) -> void:
	if callback.is_valid():
		callback.call(event)
