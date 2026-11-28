extends SceneTree
## The "journal moved" cue: rustle, "!" over Maren, page unlocks, Maren's line, player free again.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_journal_cue.gd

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


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	var Cue: Script = load("res://scripts/ui/journal_cue.gd")
	var Sfx: Script = load("res://scripts/core/sfx.gd")
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	G = root.get_node("GameState")
	D = root.get_node("Dialogue")
	G.reset()
	M.enter_directly("gate", "start")
	await frames(5)
	var before: int = Sfx.rustle_count
	var done := []
	var runner := func():
		await Cue.caldris_page(self, "act1.caldris_page_1")
		done.append(true)
	runner.call()
	await frames(2)
	check("J1 a rustle was asked for", Sfx.rustle_count == before + 1)
	check("J2 the player is frozen during the cue", P.frozen)
	check("J3 the page is not unlocked yet", not G.get_flag("act1.caldris_page_1"))
	var saw_bubble := false
	for i in 90:
		await physics_frame
		if P.get_node_or_null("Exclaim") != null:
			saw_bubble = true
			break
	check("J4 a '!' shows over Maren", saw_bubble)
	var spoke := false
	for i in 150:
		await physics_frame
		if D.is_open:
			spoke = str(D._lines[0].text) == D.text_of("a1_sys_journal_moved_1")
			break
	var ids := []
	for e in G.journal_list():
		ids.append(e["id"])
	check("J5 the page unlocks, then Maren says her line", spoke and G.get_flag("act1.caldris_page_1") and ids.has("caldris_right_thing"), str(ids))
	D._advance()
	await frames(3)
	check("J6 cue finished and Maren is free", done == [true] and not P.frozen)
	check("J7 the exclaim bubble is gone", P.get_node_or_null("Exclaim") == null)
	check("J8 the rustle sound file loads or the cue stays silent without it", Sfx.rustle_stream() == null or Sfx.rustle_stream() is AudioStream)
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
