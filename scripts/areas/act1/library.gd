extends "res://scripts/areas/act1/room_base.gd"
## Library: three shelves and the moon, star, sun rhyme. Solving it rolls the east bookcase aside and
## opens the stair to the lower hall. Progress lives in the flag act1.library_pulls.

const LibraryShelves := preload("res://scripts/puzzles/library_shelves.gd")
const SLIDE := -48.0
const SLIDE_SECONDS := 0.8

var _base_x := {}


func _ready() -> void:
	for s in ["W", "M", "E"]:
		get_node("Interactables/Shelf" + s).talked.connect(_on_shelf_talked.bind(s.to_lower()))
	_base_x = {"Props": $Props/ShelfE.position.x, "Spot": $Interactables/ShelfE.position.x,
		"Shadow": $Floor/ShelfEShadow.position.x}
	apply_state()


func apply_state() -> void:
	var solved := LibraryShelves.solved()
	_place_shelf(solved)
	$WallDecor/StairDoorway.visible = solved
	$Exits/StairExit.enabled = solved


func _place_shelf(moved: bool) -> void:
	var dx := SLIDE if moved else 0.0
	$Props/ShelfE.position.x = _base_x["Props"] + dx
	$Interactables/ShelfE.position.x = _base_x["Spot"] + dx
	$Floor/ShelfEShadow.position.x = _base_x["Shadow"] + dx


func _on_shelf_talked(_conversation: String, shelf: String) -> void:
	if Dialogue.last_choice != "pull" or LibraryShelves.solved():
		return
	var result := LibraryShelves.pull(shelf)
	Dialogue.play(LibraryShelves.line_for(result))
	await Dialogue.finished
	if result == "solved" and is_inside_tree():
		await _slide_shelf()


func _slide_shelf() -> void:
	$WallDecor/StairDoorway.visible = true
	var tw := create_tween().set_parallel()
	tw.tween_property($Props/ShelfE, "position:x", _base_x["Props"] + SLIDE, SLIDE_SECONDS)
	tw.tween_property($Interactables/ShelfE, "position:x", _base_x["Spot"] + SLIDE, SLIDE_SECONDS)
	tw.tween_property($Floor/ShelfEShadow, "position:x", _base_x["Shadow"] + SLIDE, SLIDE_SECONDS)
	await tw.finished
	$WallDecor/StairDoorway.visible = true
	$Exits/StairExit.enabled = true
