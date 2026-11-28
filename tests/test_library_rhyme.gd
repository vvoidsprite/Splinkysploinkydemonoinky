extends SceneTree
## The library rhyme: pulling moon, then star, then sun solves it; any wrong pull resets the progress;
## the progress string survives a save/load round trip; solving rolls the east bookcase aside and opens
## the stair exit; a fresh library built from the flags is already open.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_library_rhyme.gd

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


func drive(choice := 0, idle_limit := 90) -> void:
	var idle := 0
	while idle < idle_limit:
		await physics_frame
		if not D.is_open:
			idle += 1
			continue
		idle = 0
		if D._choosing:
			D._cursor = choice
		var e := InputEventAction.new()
		e.action = "interact"
		e.pressed = true
		D._input(e)


func pull(shelf: String) -> void:
	room.get_node("Interactables/Shelf" + shelf).interact(P)
	await drive(0)


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	var Shelves: Script = load("res://scripts/puzzles/library_shelves.gd")
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	G = root.get_node("GameState")
	D = root.get_node("Dialogue")
	G.reset()

	# Pure rule.
	check("L1 the order is moon, star, sun", Shelves.ORDER == ["moon", "star", "sun"])
	check("L2 result_of follows the prefix rule", Shelves.result_of([], "moon") == "first" and Shelves.result_of(["moon"], "star") == "second"
		and Shelves.result_of(["moon", "star"], "sun") == "solved" and Shelves.result_of([], "star") == "wrong" and Shelves.result_of(["moon"], "sun") == "wrong")
	check("L3 shelves map W=star, M=sun, E=moon", Shelves.BOOK_OF == {"w": "star", "m": "sun", "e": "moon"})

	# Wrong pulls reset.
	G.set_flag("act1.library_door_open")
	M.enter_directly("act1_library", "from_gallery")
	await frames(5)
	room = M.current_area
	check("L4 in the library, not solved", M.current_id == "act1_library" and not G.get_flag("act1.library_solved"))
	await pull("M")  # sun first: wrong
	check("L5 a wrong first pull leaves no progress", G.get_flag("act1.library_pulls", "") == "")
	await pull("E")
	check("L6 moon first is remembered", G.get_flag("act1.library_pulls") == "moon")
	await pull("M")  # sun before star: wrong, resets
	check("L7 a wrong pull resets the progress", G.get_flag("act1.library_pulls", "") == "" and not G.get_flag("act1.library_solved"))
	await pull("E")
	await pull("W")
	check("L8 moon then star is remembered", G.get_flag("act1.library_pulls") == "moon,star")

	# The progress string survives a save round trip.
	var saved: Dictionary = G.to_dict()
	var json := JSON.stringify(saved)
	var parsed: Variant = JSON.parse_string(json)
	G.reset()
	check("L9 reset clears the progress", G.get_flag("act1.library_pulls", "") == "")
	G.from_dict(parsed)
	check("L10 the progress string round-trips through JSON", G.get_flag("act1.library_pulls") == "moon,star", str(G.get_flag("act1.library_pulls")))

	# Solve it.
	var base_x: float = room.get_node("Props/ShelfE").position.x
	check("L11 before solving the stair exit is off and the doorway hidden", not room.get_node("Exits/StairExit").enabled and not room.get_node("WallDecor/StairDoorway").visible)
	await pull("M")
	await frames(60)
	check("L12 sun last solves it", G.get_flag("act1.library_solved"))
	check("L13 the east bookcase rolled aside", room.get_node("Props/ShelfE").position.x < base_x - 40.0, str(room.get_node("Props/ShelfE").position.x))
	check("L14 the stair exit is open and the doorway shows", room.get_node("Exits/StairExit").enabled and room.get_node("WallDecor/StairDoorway").visible)
	await pull("W")
	check("L15 pulling after it is solved changes nothing", G.get_flag("act1.library_solved") and G.get_flag("act1.library_pulls") == "moon,star,sun")

	# A fresh library built from the flags is open at once.
	var fresh: Node2D = (load("res://scenes/areas/act1/library.tscn") as PackedScene).instantiate()
	root.add_child(fresh)
	await frames(2)
	check("L16 a fresh library from the flags is already open", fresh.get_node("Exits/StairExit").enabled and fresh.get_node("Props/ShelfE").position.x < base_x - 40.0)
	fresh.queue_free()
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
