extends Node2D
## What the chapel and the shrine share: the mirror puzzle's state (kept in flags, so the two rooms
## agree), the pieces on screen, what a push does, Edrin's menu, and the win. Rooms extend this and
## add their own look. No class_name on purpose.

const ML := preload("res://scripts/puzzles/mirror_logic.gd")
const SOLVED_FLAG := "act1.mirror_solved"
const TWIN_FLAG := "act1.mirror_twin_heard"
const CHASE_FLAG := "act1.chase_done"
const SLIDE_WAIT := 0.2
## What a refused push says, by reason (the default is a1_mirror_blocked).
const REFUSALS := {"stand": "a1_mirror_nostand", "piece": "a1_mirror_piece"}
const RING_COLOR := Color(0.35, 0.75, 0.7, 0.4)
const RING_DONE := Color(0.7, 1.0, 0.9, 0.9)

var logic = ML.new()
var pieces := {}
var busy := false


func _is_chapel() -> bool:
	return false


## The room paints its solved/unsolved look. `animate` is true only at the moment of the win.
func _show_solved(_animate: bool) -> void:
	pass


func _ready() -> void:
	for p in ML.PIECES:
		var n := get_node_or_null("Props/Piece_" + p)
		if n != null:
			pieces[p] = n
			n.pushed.connect(_on_pushed)
	_build_marks()
	_load()


func apply_state() -> void:
	_load()
	_show_solved(false)


func _load() -> void:
	logic.from_flags(func(id): return GameState.get_flag(id, null))
	sync_pieces(false)


func sync_pieces(animate: bool) -> void:
	for p in pieces:
		pieces[p].place(logic.pos[p], animate)
	_refresh_marks()


func _save() -> void:
	logic.save_flags(func(id, v): GameState.set_flag(id, v))


func _say(id: String) -> void:
	Dialogue.play(id)
	await Dialogue.finished


## Maren pushes a light piece in the direction she faces.
func _on_pushed(piece_name: String, player: Node) -> void:
	if busy:
		return
	busy = true
	if not GameState.get_flag(CHASE_FLAG):
		# The shrine is not known yet; the pieces stay put so the reveal is not spoiled.
		await _say("a1_mirror_too_heavy_alone")
		busy = false
		return
	if GameState.get_flag(SOLVED_FLAG):
		await _say("a1_mirror_done")
	else:
		var d: Vector2i = player.facing_dir
		var dir: Vector2i = ML.chapel_to_shrine(d) if _is_chapel() else d
		var why: String = logic.why_not(piece_name, dir, false)
		if why == "heavy":
			await _say("a1_mirror_heavy")
		elif why != "":
			await _say(REFUSALS.get(why, "a1_mirror_blocked"))
		else:
			logic.push(piece_name, dir, false)
			_save()
			sync_pieces(true)
			pulse_grille()
			await get_tree().create_timer(SLIDE_WAIT).timeout
			await _after_move()
	busy = false


## After any successful push: the win, or the one-time "something scrapes in the other room" line.
func _after_move() -> void:
	if logic.is_solved():
		GameState.set_flag(SOLVED_FLAG)
		_show_solved(true)
		await _say("a1_chapel_solved_far" if _is_chapel() else "a1_shrine_solved")
	elif not GameState.get_flag(TWIN_FLAG):
		GameState.set_flag(TWIN_FLAG)
		await _say("a1_mirror_twin_first")
		await _say("a1_mirror_twin_how")


## Edrin's choices (in the chapel, or through the shrine grille): move the table, or put everything back.
func edrin_menu() -> void:
	if busy:
		return
	busy = true
	await _say("a1_edrin_choose")
	var c := str(Dialogue.last_choice)
	if c == "move":
		await _say("a1_edrin_dir")
		var word := str(Dialogue.last_choice)
		var dir: Vector2i = ML.chapel_to_shrine(ML.chapel_dir(word))
		if dir != Vector2i.ZERO and logic.push("table", dir, true):
			_save()
			sync_pieces(true)
			pulse_grille()
			await _say("a1_edrin_push_ok")
			await _after_move()
		else:
			await _say("a1_edrin_push_blocked")
	elif c == "hint":
		await _say("a1_edrin_hint")
	elif c == "reset":
		logic.reset()
		_save()
		sync_pieces(true)
		await _say("a1_edrin_reset")
	busy = false


## Marks on the floor show where each piece belongs, in this room's own left and right. The shrine has
## them in its scene; the chapel gets the same rings, mirrored, so the goal is readable in both rooms.
func _build_marks() -> void:
	if has_node("Floor/Marks"):
		return
	var marks := Node2D.new()
	marks.name = "Marks"
	$Floor.add_child(marks)
	for p in ML.PIECES:
		var ring := Polygon2D.new()
		ring.name = "Ring_" + p
		var pts := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			pts.append(Vector2(cos(a), sin(a)) * 7.0)
		ring.polygon = pts
		ring.color = RING_COLOR
		var hole := Polygon2D.new()  # a cut-out look: a darker disc inside the ring
		var inner := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			inner.append(Vector2(cos(a), sin(a)) * 5.0)
		hole.polygon = inner
		hole.color = Color(0.08, 0.1, 0.12, 0.55)
		ring.add_child(hole)
		var target: Vector2i = ML.TARGET[p]
		if _is_chapel():
			target = ML.mirror_slot(target)
		ring.position = ML.slot_center(target)
		marks.add_child(ring)


## A ring lights up while its piece stands on it.
func _refresh_marks() -> void:
	var marks := get_node_or_null("Floor/Marks")
	if marks == null:
		return
	for p in ML.PIECES:
		var ring := marks.get_node_or_null("Ring_" + p) as Polygon2D
		if ring != null:
			ring.color = RING_DONE if logic.on_target(p) else RING_COLOR
			var glow := marks.get_node_or_null("GlowRing_" + p) as CanvasItem
			if glow != null:
				glow.modulate = Color(1.6, 1.6, 1.6) if logic.on_target(p) else Color.WHITE


## The grille between the two rooms flashes whenever a piece moves: the twin room is answering.
func pulse_grille() -> void:
	var g := get_node_or_null("WallDecor/Grille") as CanvasItem
	if g == null or not is_inside_tree():
		return
	var base := Color(0.5, 0.5, 0.55, 1.0)
	g.modulate = Color(1.9, 1.7, 1.2, 1.0)
	create_tween().tween_property(g, "modulate", base, 0.9)
