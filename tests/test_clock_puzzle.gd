extends SceneTree
## The gallery clock puzzle: portraits and register only point at the missing heir (no choice, no key);
## the clock opens only at nine and a quarter past (the schoolroom and study clues); a wrong setting is
## harmless and keeps its hands; the right one gives the ribboned key, the solved flag and the Caldris page
## (via the "journal moved" cue); the setting survives a reload from the flags.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_clock_puzzle.gd

var fails := 0
var M: Node
var P: CharacterBody2D
var G: Node
var D: Node
var room: Node2D


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


## Presses "interact" through every open conversation, choosing `picks` (indexes) in order at choices.
func drive(picks: Array, idle_limit := 150) -> void:
	var idle := 0
	var i := 0
	while idle < idle_limit:
		await physics_frame
		if not D.is_open:
			idle += 1
			continue
		idle = 0
		if D._choosing:
			D._cursor = picks[i] if i < picks.size() else 0
			i += 1
		var e := InputEventAction.new()
		e.action = "interact"
		e.pressed = true
		D._input(e)


func clock(picks: Array) -> void:
	room.get_node("Interactables/ClockTalk").interact(P)
	await drive(picks)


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
	M.enter_directly("act1_gallery", "from_passage")
	await frames(5)
	room = M.current_area
	check("K1 in the gallery, free to act", M.current_id == "act1_gallery" and not P.frozen)
	for n in range(1, 6):
		var line: Array = D._conversations["a1_gallery_portrait_%d" % n]
		check("K2 portrait %d is only a description (no choice)" % n, line.all(func(l): return not l.has("choices")))
	await clock([2])  # Leave it
	check("K3 leaving the clock changes nothing", not G.has_item("library_key") and not G.get_flag("act1.clock_solved"))
	# Wrong: nine alone, then a wrong minute.
	await clock([0, 2])  # hour hand -> nine
	check("K4 the hour hand stays at nine", str(G.get_flag("act1.clock_hour")) == "9" and not G.has_item("library_key"))
	await clock([1, 2])  # minute hand -> half past
	check("K5 nine and half past is wrong and harmless", str(G.get_flag("act1.clock_minute")) == "30" and not G.has_item("library_key") and not G.get_flag("act1.clock_solved"))
	await clock([0, 0])  # hour -> three
	check("K6 three and half past is wrong too", not G.has_item("library_key") and not G.get_flag("act1.clock_solved"))
	# Right.
	var cues := []
	G.flag_changed.connect(func(id, _v): cues.append(id))
	await clock([0, 2])  # hour -> nine
	await clock([1, 1])  # minute -> quarter past
	await frames(5)
	check("K7 nine and a quarter past gives the ribboned key", G.has_item("library_key"))
	check("K8 the solved flag is set", G.get_flag("act1.clock_solved"))
	check("K9 the Caldris page unlocked after the key (journal cue)", G.get_flag("act1.caldris_page_1") and cues.find("act1.clock_solved") < cues.find("act1.caldris_page_1"), str(cues))
	var ids := []
	for e in G.journal_list():
		ids.append(e["id"])
	check("K10 the journal lists the Caldris page", ids.has("caldris_right_thing"), str(ids))
	check("K11 Maren is free again after the cue", not P.frozen and not D.is_open)
	check("K12 the clock now plays its after line", room.get_node("Interactables/ClockTalk").conversation_id == "a1_gallery_clock_after")
	var keys: int = G.item_count("library_key")
	await clock([])
	check("K13 a second look gives no second key", G.item_count("library_key") == keys)
	var fresh: Node2D = (load("res://scenes/areas/act1/gallery.tscn") as PackedScene).instantiate()
	root.add_child(fresh)
	await frames(2)
	check("K14 a fresh gallery built from the flags shows the clock solved", fresh.get_node("Interactables/ClockTalk").conversation_id == "a1_gallery_clock_after")
	fresh.queue_free()
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
