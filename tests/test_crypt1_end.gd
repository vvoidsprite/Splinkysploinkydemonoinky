extends SceneTree
## The crypt and the end of Act One: examining the carving, the wrong-item answer without charcoal, and the
## ending in the planned order (copied flag, the journal scare, j1 flag, done flag, then the end card),
## checked against a stand-in area manager that records the order of calls.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_crypt1_end.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const CRYPT := "res://scenes/areas/act1/crypt1.tscn"

class StubMgr:
	extends Node2D
	var log: Array = []
	var flags_at: Array = []
	var gs: Node

	func play_journal_scare(open_id: String, leak_id: String) -> void:
		log.append(["scare", open_id, leak_id])
		flags_at.append([gs.get_flag("act1.crypt1_copied"), gs.get_flag("act1.j1_done"), gs.get_flag("act1.done")])

	func end_chapter(card_id: String, _next := "", _spawn := "") -> void:
		log.append(["end", card_id])
		flags_at.append([gs.get_flag("act1.crypt1_copied"), gs.get_flag("act1.j1_done"), gs.get_flag("act1.done")])

var fails := 0
var DLG: Node
var GS: Node
var shown: Array = []


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


func _drain() -> void:
	var guard := 0
	var idle := 0
	while guard < 1500 and idle < 4:
		guard += 1
		if DLG.is_open:
			idle = 0
			var t: String = str(DLG._lines[DLG._index].get("text", ""))
			if shown.is_empty() or shown[-1] != t:
				shown.append(t)
			var e := InputEventAction.new()
			e.action = "interact"
			e.pressed = true
			DLG._input(e)
		else:
			idle += 1
		await process_frame


func run() -> void:
	DLG = root.get_node("Dialogue")
	GS = root.get_node("GameState")
	var mgr := StubMgr.new()
	mgr.gs = GS
	mgr.add_to_group("area_manager")
	root.add_child(mgr)
	var crypt: Node2D = (load(CRYPT) as PackedScene).instantiate()
	mgr.add_child(crypt)
	for i in 3:
		await process_frame
	var spot: Area2D = crypt.get_node("Interactables/Carving")
	check("E1 the carving is an item spot taking only charcoal", spot.accepts == PackedStringArray(["charcoal"]) and spot.consume and spot.done_flag == "act1.crypt1_copied")
	check("E2 the carving art is the PLACEHOLDER 64x36 and bottom at y 92",
		crypt.get_node("WallDecor/Carving").texture.get_size() == Vector2(64, 36) and crypt.get_node("WallDecor/Carving").position.y + 36 == 92.0)

	spot.interact(null)
	await _drain()
	check("E3 examining plays the faint-marks line", shown.has(DLG.text_of("a1_crypt_carving")))
	shown.clear()
	spot.use_item("charcoal", null)
	await _drain()
	check("E4 without charcoal in the satchel the answer is 'doesn't fit'", shown.has(DLG.text_of("a1_sys_wrong_item")) and GS.get_flag("act1.crypt1_copied") == false)
	check("E5 nothing happened to the ending flags or the manager", mgr.log.is_empty() and GS.get_flag("act1.done") == false)

	GS.add_item("charcoal")
	shown.clear()
	spot.use_item("charcoal", null)
	await _drain()
	await _drain()
	check("E6 the charcoal was used up", not GS.has_item("charcoal"))
	var order := [DLG.text_of("a1_crypt_rubbing"), DLG.text_of("a1_crypt_maren_reads"), DLG.text_of("a1_crypt_check"), DLG.text_of("a1_crypt_after")]
	var at := -1
	var in_order := true
	for t in order:
		var i := shown.find(t)
		if i <= at:
			in_order = false
		at = i
	check("E7 the four ending conversations play in order", in_order, str(shown))
	check("E8 the journal scare opens the shadow-dog entry and leaks leak_1", mgr.log.size() >= 1 and mgr.log[0] == ["scare", "childhood_shadow_dog", "leak_1"], str(mgr.log))
	check("E9 the end card is a1_card_end and comes last", mgr.log.size() == 2 and mgr.log[1] == ["end", "a1_card_end"], str(mgr.log))
	check("E10 crypt1_copied was set before the scare and j1_done not yet", mgr.flags_at[0] == [true, false, false], str(mgr.flags_at))
	check("E11 at the end card all three flags are set", mgr.flags_at[1] == [true, true, true], str(mgr.flags_at))
	check("E12 the To be continued card text exists for the chain", DLG.text_of("a1_card_tbc") == "To be continued")

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
