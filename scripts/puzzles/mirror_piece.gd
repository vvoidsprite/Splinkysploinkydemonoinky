extends "res://scripts/interaction/interactable.gd"
## One pushable piece of the mirror puzzle, as seen in one room. Its origin is its feet. It sits on a
## slot of the shared 7x4 grid (shrine coordinates; the chapel shows the mirrored slot). A child body
## "Block" (one cell) really blocks Maren and follows the piece while it slides. The room decides what a
## push does; this only reports it. No class_name on purpose.

const ML := preload("res://scripts/puzzles/mirror_logic.gd")
const SECONDS_PER_SLOT := 0.15
const ART_FRONT := 5.0

signal pushed(piece_name: String, player: Node)

@export var piece := ""
## True in the chapel, which shows the grid left-to-right reversed.
@export var mirrored := false

var slot := Vector2i(-1, -1)
var _tween: Tween


func interact(player) -> void:
	pushed.emit(piece, player)


## The feet position for a shrine-coordinate slot, in this room.
func feet_for(shrine_slot: Vector2i) -> Vector2:
	var s: Vector2i = ML.mirror_slot(shrine_slot) if mirrored else shrine_slot
	return ML.slot_center(s) + Vector2(0, 8)


func place(shrine_slot: Vector2i, animate := false) -> void:
	var from := slot
	slot = shrine_slot
	# Pieces on the altar row stand a little in front of it instead of on top of it (art only).
	var art := get_node_or_null("Art")
	if art != null:
		art.position.y = ART_FRONT if shrine_slot.y == 0 else 0.0
	var to := feet_for(shrine_slot)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if not animate or from == Vector2i(-1, -1) or not is_inside_tree():
		position = to
		return
	var d := maxi(absi(shrine_slot.x - from.x), absi(shrine_slot.y - from.y))
	_tween = create_tween()
	_tween.tween_property(self, "position", to, SECONDS_PER_SLOT * maxf(d, 1.0))
