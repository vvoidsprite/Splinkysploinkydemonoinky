extends Node2D
## The entrance hall, a narrow hallway that runs top to bottom. Edrin leads Maren from the front door at the
## bottom the whole length of the hall to the stair at the top. When Maren walks up the stair, a slow
## cutscene plays: she climbs into the dark under the arch, the torch fire turns blue (never explained),
## Edrin follows, and then the story moves on to her room.

signal cutscene_finished

const NpcWalker := preload("res://scripts/characters/npc_walker.gd")
## Edrin's route, as waypoints (cells): from the front door up the centre column (6), which is the hall's exact middle (x 104), then a step aside at the stair.
const DOOR_END_CELL := Vector2i(6, 25)
const STAIR_END_LANE_CELL := Vector2i(6, 9)
const STAIR_SIDE_LANE_CELL := Vector2i(4, 9)
const STAIR_FOOT_CELL := Vector2i(4, 8)
const ROUTE_WAYPOINTS: Array[Vector2i] = [DOOR_END_CELL, STAIR_END_LANE_CELL, STAIR_SIDE_LANE_CELL, STAIR_FOOT_CELL]

const TORCHES_BLUE_FLAG := "prologue.torches_blue"
const NEXT_AREA := "maren_room"
const NEXT_SPAWN := "start"
## Stair cutscene. Speeds are a share of normal walking (Maren 90 px/s, Edrin 72 px/s).
const SLOW := 0.45
const MAREN_SPEED := 90.0
const EDRIN_SPEED := 72.0
## Where they vanish: fully visible below FADE_START_Y, gone by FADE_END_Y (inside the arch's dark).
const FADE_START_Y := 92.0
const FADE_END_Y := 62.0
const TOP_Y := 52.0
const STAIR_X := 104.0
const BEAT_BEFORE_BLUE := 0.5
const BLUE_SECONDS := 1.4
const BEAT_BEFORE_EDRIN := 1.0
const BEAT_AFTER_EDRIN := 0.5
const GLOW_ORANGE := Color(1, 0.7, 0.35, 0.11)
const GLOW_BLUE := Color(0.3, 0.68, 1.0, 0.12)

## Tests raise this to run the cutscene faster (1 = the real slow speed).
var cutscene_speed := 1.0
var cutscene_running := false
var cutscene_done := false

@onready var edrin: Node2D = $Edrin
@onready var door_exit: Area2D = $RoomExit
@onready var front_exit: Area2D = $FrontExit

var _walk_done := false
var _skip := false
var _handed_off := false
var _blue := 0.0
var _tree: SceneTree


func _ready() -> void:
	_tree = get_tree()
	door_exit.triggered.connect(_on_stair_exit)
	_set_torches_blue(1.0 if GameState.get_flag(TORCHES_BLUE_FLAG) else 0.0)
	_walk_done = GameState.get_flag("prologue.in_hall")
	GameState.set_flag("prologue.in_hall")
	if GameState.get_flag(TORCHES_BLUE_FLAG):
		_retire_edrin()
		door_exit.enabled = true
	elif _walk_done:
		_place_edrin_at_stair()
		door_exit.enabled = true
	else:
		door_exit.enabled = false
		_lead_the_way.call_deferred()


func apply_state() -> void:
	_set_torches_blue(1.0 if GameState.get_flag(TORCHES_BLUE_FLAG) else 0.0)
	if GameState.get_flag(TORCHES_BLUE_FLAG):
		_retire_edrin()
		door_exit.enabled = true
	elif _walk_done:
		_place_edrin_at_stair()
		door_exit.enabled = true


func _exit_tree() -> void:
	# Left without handing over (the hall was freed mid-cutscene): never leave Maren hidden or frozen.
	if cutscene_running and not _handed_off:
		_restore_player()


func _place_edrin_at_stair() -> void:
	edrin.visible = true
	edrin.modulate = Color.WHITE
	edrin.get_node("Block/Shape").set_deferred("disabled", false)
	edrin.global_position = NavGrid.center_of(STAIR_FOOT_CELL)
	NpcWalker.face(edrin.get_node("Sprite"), "down")


func _retire_edrin() -> void:
	edrin.visible = false
	edrin.get_node("Block/Shape").set_deferred("disabled", true)


## Every cell stepped through, from the cell after the first waypoint to the last.
func route_cells() -> Array:
	var cells: Array = []
	for i in range(1, ROUTE_WAYPOINTS.size()):
		var from: Vector2i = ROUTE_WAYPOINTS[i - 1]
		var to: Vector2i = ROUTE_WAYPOINTS[i]
		var step := Vector2i(signi(to.x - from.x), signi(to.y - from.y))
		var c := from + step
		while true:
			cells.append(c)
			if c == to:
				break
			c += step
	return cells


func _lead_the_way() -> void:
	var mgr := get_tree().get_first_node_in_group("area_manager")
	while mgr != null and mgr.busy and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.frozen = true
	var sprite: Node = edrin.get_node("Sprite")
	await NpcWalker.walk(edrin, sprite, route_cells())
	if not is_inside_tree():
		return
	NpcWalker.face(sprite, "down")
	_walk_done = true
	door_exit.enabled = true
	if player != null:
		player.frozen = false


# ---- torches -------------------------------------------------------------------------------

## 0 = orange fire, 1 = blue fire (flame sprites by shader, glows by colour).
func torch_blue_amount() -> float:
	return _blue


func _set_torches_blue(amount: float) -> void:
	_blue = clampf(amount, 0.0, 1.0)
	for t in $Torches.get_children():
		var mat := (t as CanvasItem).material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("blue", _blue)
	for g in $Glows.get_children():
		(g as Polygon2D).color = GLOW_ORANGE.lerp(GLOW_BLUE, _blue)


# ---- the stair cutscene --------------------------------------------------------------------

func _on_stair_exit(_body: Node2D) -> void:
	start_stair_cutscene()


## Takes control, plays the slow climb, turns the torches blue, lets Edrin follow, then changes area.
## Safe to call twice (the second call does nothing).
func start_stair_cutscene() -> void:
	if cutscene_running or cutscene_done:
		return
	cutscene_running = true
	_skip = false
	_handed_off = false
	door_exit.enabled = false
	_tree = get_tree()
	var player := _tree.get_first_node_in_group("player")
	var mgr := _tree.get_first_node_in_group("area_manager")
	if player == null:
		cutscene_running = false
		return
	player.frozen = true
	player.velocity = Vector2.ZERO
	player.puppet = true
	player.prompt.visible = false
	var maren_sprite: Node = player.get_node("Sprite")
	var edrin_sprite: Node = edrin.get_node("Sprite")
	NpcWalker.face(edrin_sprite, "up")
	maren_sprite.facing = "up"
	# Maren climbs.
	await _glide(player, maren_sprite, Vector2(STAIR_X, player.global_position.y), MAREN_SPEED)
	await _glide(player, maren_sprite, Vector2(STAIR_X, TOP_Y), MAREN_SPEED)
	player.visible = false
	await _wait(BEAT_BEFORE_BLUE)
	# The fire turns blue.
	GameState.set_flag(TORCHES_BLUE_FLAG)
	await _tween_blue(1.0, BLUE_SECONDS)
	await _wait(BEAT_BEFORE_EDRIN)
	# Edrin follows the same way.
	await _glide(edrin, edrin_sprite, Vector2(STAIR_X, edrin.global_position.y), EDRIN_SPEED)
	await _glide(edrin, edrin_sprite, Vector2(STAIR_X, TOP_Y), EDRIN_SPEED)
	_retire_edrin()
	edrin.modulate = Color.WHITE
	await _wait(BEAT_AFTER_EDRIN)
	await _hand_over(player, mgr)


func _hand_over(player: Node, mgr: Node) -> void:
	while mgr != null and mgr.busy:
		await _tree.process_frame
	cutscene_done = true
	_handed_off = true
	player.puppet = false
	player.frozen = false  # Main.go_to refuses a frozen player; it freezes her again itself
	if mgr != null:
		mgr.go_to(NEXT_AREA, NEXT_SPAWN)
		var n := 0
		while mgr.current_area == self and n < 120:
			await _tree.process_frame
			n += 1
		if mgr.current_area != self:
			_restore_player()
			cutscene_running = false
			cutscene_finished.emit()
			return
	# The change did not happen: put everyone back so the player is never stuck.
	_handed_off = false
	cutscene_done = false
	_restore_player()
	player.place_at(NavGrid.center_of(STAIR_FOOT_CELL + Vector2i(2, 0)))
	player.face("down")
	_place_edrin_at_stair()
	door_exit.enabled = true
	cutscene_running = false
	cutscene_finished.emit()


func _restore_player() -> void:
	var player := _tree.get_first_node_in_group("player") if _tree != null else null
	if player == null:
		return
	player.puppet = false
	player.visible = true
	player.modulate = Color.WHITE
	if not _handed_off:
		player.frozen = false


## Tests: finish the running cutscene at once (flags, blue torches, Edrin gone, then the area change).
func skip_cutscene() -> void:
	_skip = true


func _wait(seconds: float) -> void:
	if _skip:
		return
	await _tree.create_timer(seconds / cutscene_speed).timeout


func _tween_blue(target: float, seconds: float) -> void:
	var from := _blue
	var t := 0.0
	while t < seconds and not _skip:
		t += cutscene_speed / float(Engine.physics_ticks_per_second)
		_set_torches_blue(lerpf(from, target, smoothstep(0.0, 1.0, t / seconds)))
		await _tree.physics_frame
	_set_torches_blue(target)


## Slowly moves actor to `to`, walking animation matched to the distance covered, fading it out as it
## goes up into the arch's dark.
func _glide(actor: Node2D, sprite: Node, to: Vector2, base_speed: float) -> void:
	var speed := base_speed * SLOW * cutscene_speed
	while is_instance_valid(actor) and actor.global_position != to and not _skip:
		var d := to - actor.global_position
		var step := minf(speed / float(Engine.physics_ticks_per_second), d.length())
		actor.global_position += d.normalized() * step
		sprite.update_motion(d.normalized() * base_speed * SLOW, false)
		_fade_by_height(actor)
		await _tree.physics_frame
	if is_instance_valid(actor):
		actor.global_position = to
		_fade_by_height(actor)
		sprite.update_motion(Vector2.ZERO, false)


func _fade_by_height(actor: CanvasItem) -> void:
	var a := clampf(inverse_lerp(FADE_END_Y, FADE_START_Y, (actor as Node2D).global_position.y), 0.0, 1.0)
	actor.modulate = Color(a, a, a, a)
