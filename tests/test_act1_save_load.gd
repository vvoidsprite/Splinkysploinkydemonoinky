extends SceneTree
## Saving partway through Act 1 and loading it back: Maren is in the lower hall with the key and the
## charcoal, the library rhyme half done, the annex case pushed, one mirror piece moved. After the save
## is written, the game state is wiped and the slot is loaded; everything must come back, and the rooms
## must show it (the library shelf and its shadow, the chapel's mirror piece). Then a solved library
## shows the bookcase AND its shadow moved aside. Uses a throwaway save folder.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_act1_save_load.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const SS := preload("res://scripts/core/save_system.gd")
const ML := preload("res://scripts/puzzles/mirror_logic.gd")

var fails := 0
var M: Node
var P: CharacterBody2D
var G: Node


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


func _wipe(dir: String) -> void:
	var abs := ProjectSettings.globalize_path(dir)
	if not DirAccess.dir_exists_absolute(abs):
		return
	for f in DirAccess.get_files_at(abs):
		DirAccess.remove_absolute(abs.path_join(f))
	DirAccess.remove_absolute(abs)


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	G = root.get_node("GameState")
	SS.save_dir = "user://test_act1_saves/"
	_wipe(SS.save_dir)
	G.reset()

	# Partway through Act 1, standing in the lower hall.
	G.set_flag("act1.started")
	G.set_flag("act1.passage_door_open")
	G.add_item("servant_key")
	G.add_item("charcoal")
	G.set_flag("act1.library_pulls", "moon,star")
	G.set_flag("act1.annex_case_moved")
	G.set_flag("act1.chase_done")
	var lg = ML.new()
	lg.push("candle", ML.NORTH, false)
	lg.save_flags(func(id, v): G.set_flag(id, v))
	var candle_str: String = ML.slot_to_string(lg.pos["candle"])
	M.enter_directly("act1_lower_hall", "from_stair")
	check("S1 Maren is in the lower hall", await wait_until(func(): return M.current_id == "act1_lower_hall" and not M.busy, 300))
	await frames(5)
	var data: Dictionary = M.build_save_data("act1_crow")
	check("S2 slot written", SS.save_slot(1, data))
	var cell: Vector2i = P.cell

	# Wipe everything and go somewhere else, as if the game had been restarted.
	G.reset()
	M.enter_directly("maren_room", "start")
	await frames(10)
	check("S3 state really wiped", not G.get_flag("act1.started") and not G.has_item("servant_key"))

	var loaded: Dictionary = SS.load_slot(1)
	check("S4 slot reads back with the lower hall", loaded.get("area_id", "") == "act1_lower_hall"
		and loaded.get("save_point", "") == "act1_crow")
	check("S5 load accepted", M.load_game(loaded))
	check("S6 Maren is back in the lower hall", await wait_until(func(): return M.current_id == "act1_lower_hall" and not M.busy, 300), M.current_id)
	await frames(5)
	check("S7 on the saved cell", P.cell == cell, str(P.cell))
	check("S8 key and charcoal are in the satchel", G.has_item("servant_key") and G.has_item("charcoal"))
	check("S9 library progress intact (moon, star)", str(G.get_flag("act1.library_pulls", "")) == "moon,star"
		and not G.get_flag("act1.library_solved"))
	check("S10 annex case and chase flags intact", G.get_flag("act1.annex_case_moved") and G.get_flag("act1.chase_done"))
	check("S11 mirror piece position intact", str(G.get_flag("act1.mirror.candle", "")) == candle_str, str(G.get_flag("act1.mirror.candle", "")))
	check("S12 vestry door shows open after the chase", M.current_area.get_node("WallDecor/VestryDoorOpen").visible
		and not M.current_area.get_node("WallDecor/VestryDoorClosed").visible)

	# The rooms show the loaded state.
	M.enter_directly("act1_library", "from_stair")
	await frames(10)
	var lib: Node2D = M.current_area
	var shelf_x: float = lib.get_node("Props/ShelfE").position.x
	var shadow_x: float = lib.get_node("Floor/ShelfEShadow").position.x
	check("S13 library shelf still in place, shadow too", shelf_x == lib._base_x["Props"] and shadow_x == lib._base_x["Shadow"]
		and not lib.get_node("WallDecor/StairDoorway").visible)
	M.enter_directly("act1_chapel", "from_hall")
	await frames(10)
	var piece: Node2D = M.current_area.get_node("Props/Piece_candle")
	check("S14 chapel candle sits on its saved slot", piece.slot == lg.pos["candle"]
		and piece.position.is_equal_approx(piece.feet_for(lg.pos["candle"])), str(piece.position))
	M.enter_directly("act1_library_annex", "from_library")
	await frames(10)
	var annex: Node2D = M.current_area
	var moved_x: float = annex.get_node("Props/CrookedCase").position.x
	check("S15 annex case moved aside, shadow with it", moved_x == annex._base_x["Props"] + annex.SLIDE
		and annex.get_node("Floor/CrookedCaseShadow").position.x == annex._base_x["Shadow"] + annex.SLIDE,
		str(moved_x))

	# A solved library: the case and its shadow have both slid.
	G.set_flag("act1.library_pulls", "moon,star,sun")
	G.set_flag("act1.library_solved")
	M.enter_directly("act1_library", "from_stair")
	await frames(10)
	lib = M.current_area
	lib.apply_state()
	check("S16 solved: bookcase slid aside", is_equal_approx(lib.get_node("Props/ShelfE").position.x, lib._base_x["Props"] + lib.SLIDE))
	check("S17 solved: its shadow slid with it", is_equal_approx(lib.get_node("Floor/ShelfEShadow").position.x, lib._base_x["Shadow"] + lib.SLIDE))
	check("S18 solved: stair doorway open", lib.get_node("WallDecor/StairDoorway").visible and lib.get_node("Exits/StairExit").enabled)

	_wipe(SS.save_dir)
	print("DONE fails=%d" % fails)
	await frames(90)
	M._clear_cache()
	M.queue_free()
	await physics_frame
	await physics_frame
	quit(1 if fails > 0 else 0)
