extends SceneTree
## Being caught in the vestry chase, then retrying with the real interact key, leaves the game usable:
## the player is free, the menu opens, the chase can be started again.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_chase_retry_play.gd

var fails := 0
var M: Node
var P: CharacterBody2D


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


func tap(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	var r := InputEventAction.new()
	r.action = action
	r.pressed = false
	Input.parse_input_event(r)
	await frames(2)


func run() -> void:
	M = root.get_node("Main") if root.has_node("Main") else root.get_child(root.get_child_count() - 1)
	P = M.get_tree().get_first_node_in_group("player")
	M.enter_directly("act1_vestry", "from_hall")
	await frames(10)
	var kit: Node = M.current_area.get("kit")
	check("T1 kit exists", kit != null)
	kit.get_node("Cabinet").opened.emit()
	await frames(100)
	check("T2 chase running", kit.state == kit.State.RUNNING)
	kit.get_node("Chaser").caught.emit()
	await frames(150)
	check("T3 caught, player frozen", P.frozen and kit.state == kit.State.CAUGHT)
	check("T3b menu cannot open yet (by design)", not M.can_open_menu())
	await tap("interact")
	await frames(30)
	check("T4 player free after retry", not P.frozen and P.can_interact, "frozen=%s can=%s busy=%s" % [P.frozen, P.can_interact, M.busy])
	check("T5 menu can open after retry", M.can_open_menu(), "area=%s dialogue=%s" % [M.current_id, root.get_node("Dialogue").is_open])
	var kit2: Node = M.current_area.get("kit")
	check("T6 fresh kit idle", kit2 != null and kit2.state == kit2.State.IDLE)
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
