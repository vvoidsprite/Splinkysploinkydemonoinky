extends SceneTree
## The mirror puzzle played with the real game: Main, the real player walking cell by cell on the real
## rooms' colliders and pressing the real interact key. In the shrine Maren walks behind the candle and
## the banner and pushes them home, then Edrin finishes the table through the grille, and Maren walks up
## the new stair to the crypt. A chapel push shows the mirrored move in the shrine. Also checks the
## first-visit hints the rooms and Edrin give.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_mirror_play.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const ML := preload("res://scripts/puzzles/mirror_logic.gd")
const ACT := {Vector2i(0, -1): "move_up", Vector2i(0, 1): "move_down", Vector2i(-1, 0): "move_left", Vector2i(1, 0): "move_right"}

var fails := 0
var M: Node
var P: CharacterBody2D
var G: Node
var D: Node
var shown: Array = []


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func wait_until(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await physics_frame
	return cond.call()


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func _ev(action: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e


## The real interact key, as the engine would deliver it.
func tap_interact() -> void:
	Input.parse_input_event(_ev("interact"))
	await frames(2)


## Plays out the open dialogue: presses interact, picking `picks` at choices. Records each line's text.
func settle(picks: Array = []) -> void:
	var guard := 0
	await frames(2)
	while guard < 800 and D.is_open:
		guard += 1
		var line: Dictionary = D._lines[D._index]
		if shown.is_empty() or shown[-1] != line.get("text", ""):
			shown.append(line.get("text", ""))
		if line.has("choices") and D._choosing:
			var want: String = picks.pop_front() if not picks.is_empty() else ""
			var idx := 0
			for i in line["choices"].size():
				if str(line["choices"][i].get("value", "")) == want:
					idx = i
			for i in idx:
				D._input(_ev("ui_down"))
		D._input(_ev("interact"))
		await physics_frame
	await frames(2)


func _blocked(c: Vector2i) -> bool:
	return NavGrid.tile_blocked(P.get_world_2d().direct_space_state, c, P.collision_mask, [P.get_rid()])


## Shortest walkable path of cells from Maren's cell to `to` (empty if none).
func _path(to: Vector2i) -> Array:
	var start: Vector2i = P.cell
	var prev := {start: start}
	var queue := [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == to:
			break
		for d in ACT:
			var n: Vector2i = c + d
			if prev.has(n) or n.x < 1 or n.y < 1 or n.x > 40 or n.y > 30 or _blocked(n):
				continue
			prev[n] = c
			queue.append(n)
	if not prev.has(to):
		return []
	var out := []
	var c := to
	while c != start:
		out.push_front(c)
		c = prev[c]
	return out


## Walks Maren with the real movement keys, one cell at a time.
func walk_to(to: Vector2i) -> bool:
	if P.cell == to:
		return true
	var path := _path(to)
	if path.is_empty():
		print("  no path from ", P.cell, " to ", to)
		return false
	for c in path:
		var d: Vector2i = c - P.cell
		Input.action_press(ACT[d])
		await frames(2)
		Input.action_release(ACT[d])
		var ok := await wait_until(func(): return P.cell == c and not P.moving, 60)
		if not ok:
			print("  stuck stepping ", P.cell, " -> ", c, " moving=", P.moving, " frozen=", P.frozen)
			return false
	await frames(2)
	return true


## Turns Maren toward `dir` by pressing into it (a piece's own block stops her stepping into it).
func turn(dir: Vector2i) -> void:
	Input.action_press(ACT[dir])
	await frames(3)
	Input.action_release(ACT[dir])
	await wait_until(func(): return not P.moving, 30)
	await frames(2)


## Maren pushes `piece` the way she faces on screen: walk behind it, face it, press interact.
func push(room: Node, piece: String, facing: Vector2i) -> bool:
	var slot: Vector2i = room.logic.pos[piece]
	if room._is_chapel():
		slot = ML.mirror_slot(slot)
	var ok := await walk_to(ML.slot_cell(slot) - facing)
	if not ok:
		return false
	await turn(facing)
	await tap_interact()
	await frames(25)
	await settle()
	await frames(25)
	await settle()
	return true


func run() -> void:
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	G = root.get_node("GameState")
	D = root.get_node("Dialogue")
	G.reset()
	G.set_flag("act1.chase_done")
	var N := Vector2i(0, -1)
	var W := Vector2i(-1, 0)
	var E := Vector2i(1, 0)

	# The shrine, entered the way the vestry door enters it.
	M.enter_directly("act1_shrine", "from_vestry")
	await frames(10)
	var shrine: Node2D = M.current_area
	await wait_until(func(): return D.is_open, 120)
	await settle()
	check("P1 the first visit explains the room (a hint line plays)", shown.has(D.text_of("a1_shrine_enter")), str(shown))
	var logic = shrine.logic

	# Maren's part, with real walking and the real interact key.
	check("P2 Maren walks behind the candle and pushes it north", await push(shrine, "candle", N))
	check("P3 the candle moved one slot", logic.pos["candle"] == Vector2i(2, 2), str(logic.pos["candle"]))
	check("P4 the piece is drawn on its new slot", shrine.pieces["candle"].position.is_equal_approx(shrine.pieces["candle"].feet_for(Vector2i(2, 2))))
	check("P5 the first successful push says the twin answered", shown.has(D.text_of("a1_mirror_twin_first")), str(shown))
	check("P5b the first push also tells her which way the other room moved", shown.has(D.text_of("a1_mirror_twin_how")), str(shown))
	for step in [N, N, W]:
		check("P6 candle push " + str(step), await push(shrine, "candle", step))
	check("P7 candle home", logic.on_target("candle"), str(logic.pos["candle"]))
	for step in [N, N, E]:
		check("P8 banner push " + str(step), await push(shrine, "banner", step))
	check("P9 banner home, puzzle not yet solved", logic.on_target("banner") and not logic.is_solved(), str(logic.pos))

	# The heavy table: Maren is told what to do.
	shown.clear()
	await push(shrine, "table", W)
	check("P10 pushing the table gives the heavy line", shown.has(D.text_of("a1_mirror_heavy")), str(shown))

	# Edrin through the grille with the real talk.
	var gc := NavGrid.cell_of(shrine.get_node("Interactables/Grille").global_position)
	check("P11 Maren reaches the grille", await walk_to(gc + Vector2i(0, 1)))
	await turn(N)
	shown.clear()
	for m in ["right", "toward", "toward", "left"]:
		await tap_interact()
		await settle(["move", m])
		await frames(40)
	check("P12 Edrin's four pushes finish the puzzle", G.get_flag("act1.mirror_solved") == true, str(logic.pos))
	check("P13 the stair is open", shrine.stair_exit.enabled and shrine.stair.visible)

	# The new stair is reachable on foot.
	var ec := NavGrid.cell_of(shrine.get_node("Exits/CryptExit").global_position)
	check("P14 Maren can walk to the stair", await walk_to(ec + Vector2i(0, 1)))
	await turn(N)
	Input.action_press("move_up")
	var went: bool = await wait_until(func(): return M.current_id == "act1_crypt1", 200)
	Input.action_release("move_up")
	check("P15 walking up the stair leads to the crypt", went, M.current_id)

	# A fresh puzzle played from the chapel: one chapel push moves the twin the other way.
	G.reset()
	G.set_flag("act1.chase_done")
	M.enter_directly("act1_chapel", "from_hall")
	await frames(10)
	var chapel: Node2D = M.current_area
	await settle()
	check("P16 chapel candle: push right in the chapel is west in the shrine grid",
		await push(chapel, "candle", E) and chapel.logic.pos["candle"] == Vector2i(1, 3), str(chapel.logic.pos["candle"]))
	check("P17 the saved flag holds the shrine-side slot", str(G.get_flag("act1.mirror.candle", "")) == "1,3")

	print("DONE fails=%d" % fails)
	await frames(60)
	M._clear_cache()
	M.queue_free()
	await physics_frame
	await physics_frame
	quit(1 if fails > 0 else 0)
