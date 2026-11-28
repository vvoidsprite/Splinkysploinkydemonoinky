extends SceneTree
## The real vestry: the kit is set up with the vestry's ids, the hall door shuts while the chase runs, the
## nailed door opens with the cabinet, the chaser is a Memao sprite (no polygon body), escaping through the
## door sets act1.chase_done, and coming back shows the aftermath instead of a second chase.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_vestry_chase.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const VESTRY := "res://scenes/areas/act1/vestry.tscn"

class StubMgr:
	extends Node2D
	signal area_leaving(from_id: String, to_id: String)
	signal area_entered(area_id: String)
	var current_id := "act1_vestry"
	var current_area: Node2D
	var busy := false

class FakePlayer:
	extends CharacterBody2D
	var frozen := false
	var can_interact := true
	var facing_dir := Vector2i.UP

var fails := 0
var DLG: Node
var GS: Node


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func _drain() -> void:
	var guard := 0
	while DLG.is_open and guard < 600:
		var e := InputEventAction.new()
		e.action = "interact"
		e.pressed = true
		DLG._input(e)
		await process_frame
		guard += 1


func run() -> void:
	DLG = root.get_node("Dialogue")
	GS = root.get_node("GameState")
	var mgr := StubMgr.new()
	mgr.add_to_group("area_manager")
	root.add_child(mgr)
	var player := FakePlayer.new()
	player.add_to_group("player")
	player.position = Vector2(176, 200)
	root.add_child(player)
	var vestry: Node2D = (load(VESTRY) as PackedScene).instantiate()
	mgr.current_area = vestry
	mgr.add_child(vestry)
	await frames(3)

	var kit: Node2D = vestry.kit
	check("V1 the vestry built the chase kit", kit != null and kit.get_parent() == vestry.get_node("Props"))
	var cab: Area2D = kit.get_node("Cabinet")
	check("V2 cabinet uses the vestry's conversation ids", cab.warning_conversation_id == "a1_vestry_cabinet_warn" and cab.open_conversation_id == "a1_vestry_cabinet_open")
	check("V3 escaped line is the vestry one and retry spawn is from_hall", kit.escaped_conversation_id == "a1_vestry_escaped" and kit.retry_spawn == "from_hall")
	check("V4 the kit door and exit lead to the shrine at x 336, bottom y 96",
		kit.get_node("Door").position == Vector2(336, 96) and kit.get_node("Exit").target_area == "act1_shrine" and kit.get_node("Exit").target_spawn == "from_vestry")
	check("V5 the chaser has a Memao sprite and no polygon body", kit.get_node("Chaser/Art") is Sprite2D and kit.get_node("Chaser/Art").hframes == 8 and kit.get_node_or_null("Chaser/Body") == null)
	check("V6 the chaser sheet is 007 and tinted dark", kit.get_node("Chaser/Art").texture.resource_path.ends_with("007.png") and kit.get_node("Chaser/Art").modulate.v < 0.4)
	check("V7 the reliquary is the wardrobe art, the chain a Line2D", cab.get_node("Body/Art").texture.resource_path.ends_with("wardrobe.png") and cab.get_node("Body/Chain") is Line2D)
	check("V8 the hall door is open and the nailed door blocked before the chase", vestry.get_node("Exits/HallExit").enabled and not vestry.get_node("Walls/DoorBlock/Shape").disabled)
	check("V9 the static aftermath is hidden", not vestry.get_node("Static").visible and not vestry.get_node("Static/DoorExit").enabled)

	cab.interact(player)
	await frames(1)
	await _drain()
	cab.interact(player)
	await frames(1)
	await _drain()
	await frames(2)
	check("V10 chase telegraphs once the cabinet is open", kit.state == kit.State.TELEGRAPH or kit.state == kit.State.RUNNING)
	check("V11 hall door shut, nailed door cleared", not vestry.get_node("Exits/HallExit").enabled and vestry.get_node("Walls/DoorBlock/Shape").disabled)
	check("V12 chase_done is not set yet", GS.get_flag("act1.chase_done") == false)
	await frames(90)
	check("V13 chase runs", kit.state == kit.State.RUNNING)

	mgr.area_leaving.emit("act1_vestry", "act1_shrine")
	check("V14 leaving through the door sets act1.chase_done", GS.get_flag("act1.chase_done") == true)
	mgr.area_entered.emit("act1_shrine")
	await frames(1)
	DLG.close()

	# Coming back: no second chase.
	vestry.queue_free()
	await frames(2)
	var again: Node2D = (load(VESTRY) as PackedScene).instantiate()
	mgr.add_child(again)
	await frames(3)
	check("V15 afterwards there is no kit", again.kit == null and again.get_node("Props").get_node_or_null("ChaseKit") == null)
	check("V16 the aftermath shows: open doorway, enabled shrine exit, hall door open",
		again.get_node("Static").visible and again.get_node("Static/DoorExit").enabled and again.get_node("Exits/HallExit").enabled)
	await frames(2)
	check("V17 the nailed door no longer blocks", again.get_node("Walls/DoorBlock/Shape").disabled)
	check("V18 the broken reliquary can be examined", again.get_node("Static/Broken/Talk").visible)

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
