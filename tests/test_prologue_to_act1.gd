extends SceneTree
## From the prologue into Act 1: solving the candles and stepping into the mirror shows the prologue end
## card, then the Act 1 card, then Maren is in the servants' passage at from_mirror (the arrival is
## narrated once). And the chapter ending: end_chapter("a1_card_end") with no next area shows the end
## card, then "To be continued", then returns to the title.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_prologue_to_act1.gd

var fails := 0
var M: Node
var P: CharacterBody2D
var G: Node
var D: Node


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


func card_text() -> String:
	var c := M.get_node_or_null("ChapterCard")
	return "" if c == null else str(c.get_node("Text").text)


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	G = root.get_node("GameState")
	D = root.get_node("Dialogue")
	G.reset()
	M.card_seconds = 0.3

	# Maren's room, candles solved, mirror open.
	G.set_flag("prologue.edrin_left")
	G.set_flag("prologue.candles_solved")
	M.enter_directly("maren_room", "start")
	await frames(10)
	var room: Node2D = M.current_area
	room.end_card_seconds = 0.2
	P.place_at(NavGrid.center_of(Vector2i(14, 7)))
	P.face("up")
	await frames(3)
	Input.action_press("move_up")
	check("T1 walking into the mirror ends the prologue", await wait_until(func(): return G.get_flag("prologue.done"), 240))
	Input.action_release("move_up")
	check("T2 the prologue end card shows first", room.get_node_or_null("EndCard") != null and room.get_node("EndCard").get_child(1).text == D.text_of("prologue_card_end"))
	check("T3 then the Act 1 card", await wait_until(func(): return card_text() == "Act One\nThe Manor", 600), card_text())
	check("T4 then Maren is in the servants passage", await wait_until(func(): return M.current_id == "act1_passage" and not M.busy, 900), M.current_id)
	await frames(10)
	check("T5 she stands at from_mirror", P.global_position.distance_to(M.current_area.get_node("Spawns/from_mirror").global_position) < 20.0, str(P.global_position))
	check("T6 the arrival is narrated once and act1.started is set", await wait_until(func(): return D.is_open, 300) and str(D._lines[0].text) == D.text_of("a1_passage_arrive") and G.get_flag("act1.started"))
	var guard := 0
	while D.is_open and guard < 20:
		D._advance()
		await frames(2)
		guard += 1
	check("T7 Maren is free in the passage", await wait_until(func(): return not P.frozen, 300))
	check("T8 the passage door is shut and the key is still on its nail", not G.get_flag("act1.passage_door_open") and M.current_area.get_node("Interactables/KeyNail").visible)

	# The chapter ending: end card, To be continued, title.
	M.card_seconds = 0.3
	var seen := []
	var watcher := func():
		var t := card_text()
		if t != "" and (seen.is_empty() or seen[seen.size() - 1] != t):
			seen.append(t)
	var done := []
	var ender := func():
		await M.end_chapter("a1_card_end")
		done.append(true)
	ender.call()
	for i in 900:
		await physics_frame
		watcher.call()
		if not done.is_empty():
			break
	check("T9 the end card shows, then To be continued", seen.size() >= 2 and seen[0] == "End of Act One" and seen[1] == "To be continued", str(seen))
	check("T10 then the game is back at the title", not done.is_empty() and M.current_id == "" and not M.busy, M.current_id)
	print("DONE fails=%d" % fails)
	await finish()


## Frees the main scene and its area cache before quitting, so the process exits cleanly (code 0 or 1).
func finish() -> void:
	M._clear_cache()
	M.queue_free()
	await physics_frame
	await physics_frame
	quit(1 if fails > 0 else 0)
