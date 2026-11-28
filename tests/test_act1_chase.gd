extends SceneTree
## The chase kit as Act 1 uses it: the cabinet's own conversation ids, the exit that stays shut while
## the chase runs, the `escaped` signal, the escaped line, the caught screen wording, and the retry
## that re-enters the area through the area manager instead of reloading the whole game.
## Also checks that the manor room's kit still uses the original ids.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_act1_chase.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const KIT := "res://scenes/chase/chase_kit.tscn"
const MANOR := "res://scenes/areas/manor_room.tscn"
const EXIT_SCRIPT := preload("res://scripts/world/exit.gd")

var fails := 0
var DLG: Node


## Stands in for the area manager and records what the retry asks of it.
class StubMgr:
	extends Node2D
	signal area_leaving(from_id: String, to_id: String)
	signal area_entered(area_id: String)
	var current_id := "test_area"
	var current_area: Node2D
	var busy := false
	var entered: Array = []
	var registered: Array = []

	func enter_directly(id: String, spawn: String) -> void:
		entered.append([id, spawn])

	func register_area(id: String, path: String) -> void:
		registered.append([id, path])


class FakePlayer:
	extends CharacterBody2D
	var frozen := false
	var can_interact := true


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func _press(target: Node, action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	target._input(e)


func _finish_dialogue() -> void:
	var guard := 0
	while DLG.is_open and guard < 600:
		_press(DLG, "interact")
		await process_frame
		guard += 1


## The first line of whatever the dialogue box is showing now.
func _shown() -> String:
	return str(DLG._lines[0].get("text", "")) if not DLG._lines.is_empty() else ""


func _line_for(id: String) -> String:
	var t: String = DLG.text_of(id)
	return t if t != "" else "[missing conversation: %s]" % id


func _initialize() -> void:
	run.call_deferred()


func _build(player_pos := Vector2(300, 200)) -> Dictionary:
	var mgr := StubMgr.new()
	mgr.add_to_group("area_manager")
	root.add_child(mgr)
	var host := Node2D.new()
	host.set_meta("area_size", Vector2i(400, 300))
	mgr.current_area = host
	mgr.add_child(host)
	var player := FakePlayer.new()
	player.add_to_group("player")
	player.position = player_pos
	root.add_child(player)
	var hall_exit := Area2D.new()
	hall_exit.name = "HallExit"
	hall_exit.set_script(EXIT_SCRIPT)
	hall_exit.target_area = "act1_lower_hall"
	hall_exit.target_spawn = "from_vestry"
	hall_exit.position = Vector2(200, 290)
	host.add_child(hall_exit)
	var kit: Node2D = (load(KIT) as PackedScene).instantiate()
	kit.start_delay = 0.1
	kit.escaped_conversation_id = "a1_vestry_escaped"
	kit.locked_exit = NodePath("../HallExit")
	kit.get_node("Cabinet").warning_conversation_id = "a1_vestry_cabinet_warn"
	kit.get_node("Cabinet").open_conversation_id = "a1_vestry_cabinet_open"
	host.add_child(kit)
	return {"mgr": mgr, "host": host, "player": player, "exit": hall_exit, "kit": kit}


func _free(b: Dictionary) -> void:
	b["mgr"].remove_from_group("area_manager")
	b["player"].remove_from_group("player")
	b["mgr"].queue_free()
	b["player"].queue_free()


func run() -> void:
	DLG = root.get_node("Dialogue")
	var b := _build()
	var kit: Node2D = b["kit"]
	var cab: Area2D = kit.get_node("Cabinet")
	var player: FakePlayer = b["player"]
	await frames(2)

	# First interact warns, second opens and starts the chase.
	check("C1 kit starts idle", kit.state == kit.State.IDLE)
	cab.interact(player)
	await frames(1)
	check("C2 first interact plays the warning id", _shown() == _line_for("a1_vestry_cabinet_warn"), _shown())
	await _finish_dialogue()
	await frames(1)
	check("C3 still idle after the warning", kit.state == kit.State.IDLE)
	cab.interact(player)
	await frames(1)
	check("C4 second interact plays the open id", _shown() == _line_for("a1_vestry_cabinet_open"), _shown())
	check("C5 the open id differs from the warning id", _line_for("a1_vestry_cabinet_open") != _line_for("a1_vestry_cabinet_warn"))
	await _finish_dialogue()
	await frames(1)
	check("C6 telegraph starts once the cabinet is open", kit.state == kit.State.TELEGRAPH)
	check("C7 the hall exit is shut during the chase", b["exit"].enabled == false)
	check("C8 the vestry door exit opens", kit.get_node("Exit").enabled == true)
	await get_create_timer_frames(30)
	check("C9 chase is RUNNING after the delay", kit.state == kit.State.RUNNING)
	check("C10 hall exit still shut while running", b["exit"].enabled == false)

	# Escaping emits `escaped` once.
	var got := []
	kit.escaped.connect(func(): got.append(1))
	b["mgr"].area_leaving.emit("act1_vestry", "act1_shrine")
	check("C11 leaving through the door ends the chase", kit.state == kit.State.ESCAPED)
	check("C12 `escaped` is emitted once", got.size() == 1, str(got.size()))
	b["mgr"].area_entered.emit("act1_shrine")
	await frames(1)
	check("C13 the escaped line is the vestry one", _shown() == _line_for("a1_vestry_escaped"), _shown())
	DLG.close()
	_free(b)
	await frames(2)

	# Caught: the screen words come from the data, and retry goes through the area manager.
	var c := _build()
	var kit2: Node2D = c["kit"]
	kit2.retry_spawn = "from_hall"
	var cab2: Area2D = kit2.get_node("Cabinet")
	await frames(2)
	cab2.interact(c["player"])
	await _finish_dialogue()
	await frames(1)
	cab2.interact(c["player"])
	await _finish_dialogue()
	await get_create_timer_frames(30)
	check("C14 second chase is RUNNING", kit2.state == kit2.State.RUNNING)
	kit2.get_node("Chaser").caught.emit()
	await frames(1)
	var screen: CanvasLayer = kit2.get_node("Screen")
	var want_title: String = DLG.text_of("a1_chase_caught") if DLG.text_of("a1_chase_caught") != "" else "Maren was caught."
	check("C15 caught screen shows the data text", screen.get_node("Title").text == want_title, screen.get_node("Title").text)
	check("C16 caught freezes the player", c["player"].frozen)
	screen.retry()
	var mgr2: StubMgr = c["mgr"]
	check("C17 retry re-enters the area through the manager", mgr2.entered == [["test_area", "from_hall"]], str(mgr2.entered))
	check("C18 retry unfreezes the player", c["player"].frozen == false and c["player"].can_interact)
	_free(c)

	# The manor room's kit keeps its old ids.
	var manor: Node2D = (load(MANOR) as PackedScene).instantiate()
	root.add_child(manor)
	await frames(2)
	var mk: Node = manor.get_node("ChaseKit")
	check("C20 manor room cabinet keeps cabinet_warning/cabinet_open",
		mk.get_node("Cabinet").warning_conversation_id == "cabinet_warning" and mk.get_node("Cabinet").open_conversation_id == "cabinet_open")
	check("C21 manor room kit keeps door_holds and has no locked exit", mk.escaped_conversation_id == "door_holds" and mk.locked_exit.is_empty())
	manor.queue_free()

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)


func get_create_timer_frames(n: int) -> void:
	await frames(n)
