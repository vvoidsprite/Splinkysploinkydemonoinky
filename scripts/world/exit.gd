extends Area2D
## Area transition trigger. Asks the "area_manager" group node to go_to(target_area, target_spawn).
## With `manual` set it only emits `triggered` (the area plays its own cutscene, then moves on itself).
## With `door_closed` and `door_open` set (sprite paths relative to this node) the door swings open
## for a moment before the player goes through.

signal triggered(body: Node2D)

const SWING_SECONDS := 0.25

@export var target_area := ""
@export var target_spawn := ""
@export var manual := false
@export var door_closed: NodePath
@export var door_open: NodePath
@export var enabled := true:
	set(value):
		var was := enabled
		enabled = value
		if enabled and not was and is_inside_tree():
			_check_overlap.call_deferred()

var _swinging := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	if enabled:
		_check_overlap.call_deferred()


func _check_overlap() -> void:
	if not enabled or not is_inside_tree():
		return
	for b in get_overlapping_bodies():
		_on_body_entered(b)


func _on_body_entered(body: Node2D) -> void:
	if not enabled or not body.is_in_group("player") or body.get("frozen") == true:
		return
	if manual:
		triggered.emit(body)
		return
	var mgr := get_tree().get_first_node_in_group("area_manager")
	if mgr == null:
		return
	var closed := get_node_or_null(door_closed) as CanvasItem if not door_closed.is_empty() else null
	var open := get_node_or_null(door_open) as CanvasItem if not door_open.is_empty() else null
	if closed != null and open != null and not open.visible:
		if _swinging:
			return
		_swinging = true
		closed.visible = false
		open.visible = true
		await get_tree().create_timer(SWING_SECONDS).timeout
		_swinging = false
		if not is_inside_tree() or not enabled:
			return
	mgr.go_to(target_area, target_spawn)
