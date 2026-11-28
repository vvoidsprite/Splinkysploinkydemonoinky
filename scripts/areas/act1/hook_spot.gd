extends "res://scripts/interaction/interactable.gd"
## An interactable whose room decides what happens: pressing it only emits `pressed`.
## Used for Edrin and the shrine grille. No class_name on purpose.

signal pressed(player)


func interact(player) -> void:
	GameState.mark_talked(state_key())
	pressed.emit(player)
