extends SceneTree
## Layouts of the seven upper-floor Act 1 rooms: sizes and metadata, tile rows (wall tiles only in the
## wall rows, floor tiles only in floor rows), real door sprites (49 px tall, bottom on the floor line,
## no ColorRect doors), layering (floor z -1, props y-sorted, overhead 1, glows 2, nothing scaled),
## exits that point at real rooms and spawns, spawns free and connected, every talk spot reachable,
## locked doors and hidden doorways blocked until their flag is set, animated lights animate.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_act1_upper_layouts.gd

const WALL_CHARS := "^bBLR_"
const FLOOR_CHARS := ".gimnq"
const FRAME_LOOP := "res://scripts/world/frame_loop.gd"
const DIR := "res://scenes/areas/act1/"

## id -> [scene file, width in tiles, height in tiles, floor char]
const ROOMS := {
	"act1_passage": ["passage", 5, 8, "."],
	"act1_gallery": ["gallery", 18, 7, "g"],
	"act1_study": ["study", 10, 7, "."],
	"act1_schoolroom": ["schoolroom", 9, 7, "i"],
	"act1_library": ["library", 16, 9, "n"],
	"act1_library_annex": ["library_annex", 8, 7, "n"],
	"act1_bound_nook": ["bound_nook", 5, 6, "q"],
}

var fails := 0
var areas := {}


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


func rect_of(a: Area2D) -> Rect2:
	var cs := a.get_node("Shape") as CollisionShape2D
	var size: Vector2 = (cs.shape as RectangleShape2D).size
	return Rect2(a.position + cs.position - size / 2.0, size)


func cells_of(r: Rect2) -> Array:
	var out := []
	for y in range(floori(r.position.y / 16.0), ceili(r.end.y / 16.0)):
		for x in range(floori(r.position.x / 16.0), ceili(r.end.x / 16.0)):
			out.append(Vector2i(x, y))
	return out


func flood(space: PhysicsDirectSpaceState2D, start: Vector2i, size: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= size.x / 16 or n.y >= size.y / 16 or seen.has(n):
				continue
			if NavGrid.tile_blocked(space, n):
				continue
			seen[n] = true
			queue.append(n)
	return seen


func blocked(space: PhysicsDirectSpaceState2D, cells: Array) -> bool:
	return cells.all(func(c): return NavGrid.tile_blocked(space, c))


func open(space: PhysicsDirectSpaceState2D, cells: Array) -> bool:
	return cells.all(func(c): return not NavGrid.tile_blocked(space, c))


func load_room(id: String) -> Node2D:
	var a: Node2D = (load(DIR + ROOMS[id][0] + ".tscn") as PackedScene).instantiate()
	root.add_child(a)
	return a


func run() -> void:
	var G: Node = root.get_node("GameState")
	G.reset()
	G.set_flag("act1.started")
	var Main: Script = load("res://scripts/main.gd")
	var AREAS: Dictionary = Main.get_script_constant_map()["AREAS"]
	for id in ROOMS:
		check("A0 %s is registered in Main.AREAS" % id, AREAS.get(id, "") == DIR + ROOMS[id][0] + ".tscn")
	for id in ["act1_lower_hall", "act1_chapel", "act1_vestry", "act1_shrine", "act1_crypt1"]:
		check("A0b %s is registered too" % id, str(AREAS.get(id, "")).begins_with("res://scenes/areas/act1/"))

	for id in ROOMS:
		var info: Array = ROOMS[id]
		var tag: String = info[0]
		var W: int = info[1]
		var H: int = info[2]
		var area := load_room(id)
		areas[id] = area
		await frames(3)
		var space := root.world_2d.direct_space_state
		var size := Vector2i(W * 32, H * 32)
		check(tag + " 1 area_size, label and black border", Vector2i(area.get_meta("area_size")) == size and str(area.get_meta("area_label", "")) != "" and str(area.get_meta("border", "")) == "black", str(area.get_meta("area_size")))
		for n in ["Chill", "Tiles", "Floor", "WallDecor", "Props", "Overhead", "Glows", "Interactables", "Exits", "Spawns", "Walls"]:
			if not area.has_node(n):
				check(tag + " 2 has node " + n, false)
		var z_ok: bool = area.get_node("Floor").z_index == -1 and area.get_node("WallDecor").z_index == -1 and area.get_node("Props").y_sort_enabled and area.get_node("Overhead").z_index == 1 and area.get_node("Glows").z_index == 2 and area.y_sort_enabled
		check(tag + " 2 layering: floor and wall decor -1, props y-sorted, overhead 1, glows 2", z_ok)
		var unscaled := true
		for n in area.find_children("*", "Node2D", true, false):
			unscaled = unscaled and ((n as Node2D).scale == Vector2.ONE or area.get_node("Props").is_ancestor_of(n) and str(n.get_path()).contains("SaveCrow"))
		check(tag + " 3 nothing is scaled", unscaled)

		# Tile rows: wall chars in the wall rows only, floor chars in the floor rows only.
		var rows: PackedStringArray = area.get_node("Tiles").rows
		var rows_ok := rows.size() == H
		for y in rows.size():
			var r := rows[y]
			rows_ok = rows_ok and r.length() == W
			var wall_row := y <= 2 or y == rows.size() - 1
			for ch in r:
				if wall_row and FLOOR_CHARS.contains(ch):
					rows_ok = false
				if not wall_row and WALL_CHARS.contains(ch) and not (ch == "L" or ch == "R"):
					rows_ok = false
		check(tag + " 4 wall tiles in wall rows, floor tiles in floor rows", rows_ok)
		check(tag + " 4b the floor uses its own tile (%s)" % info[3], str(rows[3]).contains(info[3]))
		check(tag + " 4c the corner cells are blank with four corner sprites", rows[0][0] == " " and rows[0][W - 1] == " " and rows[H - 1][0] == " " and rows[H - 1][W - 1] == " " and area.get_node("Tiles").get_child_count() == 4)

		# Doors: real sprites, in the north wall face, bottom on the floor line.
		var doors_ok := true
		var door_count := 0
		for s in area.get_node("WallDecor").get_children():
			if s is ColorRect and str(s.name).to_lower().contains("door"):
				doors_ok = false
			if s is Sprite2D and (s as Sprite2D).region_enabled and (s as Sprite2D).region_rect.size.y == 49.0:
				door_count += 1
				var sp := s as Sprite2D
				doors_ok = doors_ok and is_equal_approx(sp.position.y, 96.0) and not sp.centered and sp.offset == Vector2(-16, -49)
		check(tag + " 5 doors are sprites (49 px, bottom on y 96), no ColorRect doors", doors_ok and (door_count > 0 or ["bound_nook", "study", "schoolroom"].has(tag)), "doors: %d" % door_count)
		var tex_ok := true
		for s in area.find_children("*", "Sprite2D", true, false):
			tex_ok = tex_ok and (s as Sprite2D).texture != null
		check(tag + " 6 every sprite has a texture", tex_ok)
		var props_ok := true
		for b in area.get_node("Props").get_children():
			if b is StaticBody2D:
				props_ok = props_ok and b.has_node("Art") and b.has_node("Shape") and ((b.get_node("Art") as Sprite2D).offset.y == -(b.get_node("Art") as Sprite2D).texture.get_height()) and not (b.get_node("Art") as Sprite2D).centered
		check(tag + " 7 props have their feet at the origin", props_ok)

		# Exits point at real rooms and spawns.
		var exits_ok := true
		var bad := []
		for e in area.get_node("Exits").get_children():
			var target: String = e.target_area
			var spawn: String = e.target_spawn
			if not AREAS.has(target):
				exits_ok = false
				bad.append(str(e.name) + "->" + target)
				continue
			if ResourceLoader.exists(AREAS[target]):
				var inst: Node = (load(AREAS[target]) as PackedScene).instantiate()
				if not inst.has_node("Spawns/" + spawn):
					exits_ok = false
					bad.append(str(e.name) + " has no spawn " + spawn + " in " + target)
				inst.free()
		check(tag + " 8 exits lead to real rooms and spawns", exits_ok and area.get_node("Exits").get_child_count() > 0, ", ".join(bad))

		# Spawns are free and connected; every talk spot can be reached.
		var spawns := []
		for m in area.get_node("Spawns").get_children():
			spawns.append(NavGrid.cell_of((m as Node2D).global_position))
		check(tag + " 9 spawns are free", open(space, spawns), str(spawns))
		var reach := flood(space, spawns[0], size)
		var cut := []
		for c in spawns:
			if not reach.has(c):
				cut.append(str(c))
		check(tag + " 10 every spawn is connected", cut.is_empty(), ", ".join(cut))
		var unreachable := []
		for a in area.get_node("Interactables").get_children():
			var r := rect_of(a as Area2D)
			var own := cells_of(r)
			var ok := false
			for c in own:
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var n: Vector2i = c + d
					if not own.has(n) and reach.has(n):
						ok = true
			if not ok:
				unreachable.append(str(a.name))
		check(tag + " 11 every talk spot has a reachable neighbour cell", unreachable.is_empty(), ", ".join(unreachable))
		# Edges are solid.
		var edge := []
		for y in range(0, H * 2):
			edge.append(Vector2i(0, y))
			edge.append(Vector2i(W * 2 - 1, y))
		for x in range(0, W * 2):
			edge.append(Vector2i(x, 0))
			edge.append(Vector2i(x, 1))
		check(tag + " 12 outer edges and the top wall are solid", blocked(space, edge))
		# Lights animate.
		var lights_ok := true
		for l in area.find_children("*", "Sprite2D", true, false):
			var sc := (l as Sprite2D).get_script() as Script
			if sc != null and sc.resource_path == FRAME_LOOP:
				lights_ok = lights_ok and (l as Sprite2D).hframes * (l as Sprite2D).vframes >= (l as Sprite2D).frame_count and (l as Sprite2D).frame_count > 1
		check(tag + " 13 animated lights have enough frames", lights_ok)
		# South openings have an exit; the exit on a south gap sits in the cap row.
		var last := str(rows[H - 1])
		var gaps := 0
		for c in range(1, W - 1):
			if last[c] == " ":
				gaps += 1
		check(tag + " 14 every south opening has a threshold", area.get_node("Floor").get_children().filter(func(n): return str(n.name).begins_with("ThresholdStone")).size() == gaps and (gaps > 0 or tag == "passage"))
		area.free()
		await frames(2)

	await _doors_and_hidden(G)
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)


func _doors_and_hidden(G: Node) -> void:
	# Passage door: blocked until the servant key opens it.
	G.reset()
	G.set_flag("act1.started")
	var pass_room := load_room("act1_passage")
	await frames(3)
	var space := root.world_2d.direct_space_state
	var door_cells := [Vector2i(4, 5), Vector2i(5, 5)]
	check("D1 the passage door is shut: its cells are blocked and its exit is off", blocked(space, door_cells) and not pass_room.get_node("Exits/PassageDoorExit").enabled and pass_room.get_node("WallDecor/PassageDoorClosed").visible)
	G.set_flag("act1.passage_door_open")
	await frames(3)
	check("D2 once open: cells free, exit on, the open doorway shows", open(space, door_cells) and pass_room.get_node("Exits/PassageDoorExit").enabled and pass_room.get_node("WallDecor/PassageDoorOpen").visible and not pass_room.get_node("WallDecor/PassageDoorClosed").visible)
	check("D3 the key nail pickup is a Pickup with the servant key", pass_room.get_node("Interactables/KeyNail").item_id == "servant_key" and pass_room.get_node("Interactables/PassageDoor").accepts.has("servant_key"))
	G.set_flag("act1.servant_key_taken")
	check("D4 a taken key hides the nail pickup", not pass_room.get_node("Interactables/KeyNail").visible)
	pass_room.free()
	await frames(2)

	# Gallery library door: needs the ribboned key.
	G.reset()
	var gal := load_room("act1_gallery")
	await frames(3)
	space = root.world_2d.direct_space_state
	var lib_cells := [Vector2i(32, 5), Vector2i(33, 5)]
	check("D5 the library door is locked until the ribboned key is used", blocked(space, lib_cells) and not gal.get_node("Exits/LibraryDoorExit").enabled and gal.get_node("Interactables/LibraryDoor").accepts.has("library_key"))
	check("D6 the study and schoolroom doors are open exits", gal.get_node("Exits/StudyDoorExit").enabled and gal.get_node("Exits/SchoolDoorExit").enabled and open(space, [Vector2i(10, 5), Vector2i(11, 5), Vector2i(24, 5), Vector2i(25, 5)]))
	check("D7 the main stair door never opens", blocked(space, [Vector2i(2, 5), Vector2i(3, 5)]))
	check("D8 the crow shows until the library is solved, the feather after", gal.get_node("Props/SaveCrow").visible and not gal.get_node("Interactables/Feather").visible)
	G.set_flag("act1.library_solved")
	await frames(90)
	check("D9 after the library is solved: the feather shows and the crow is gone", gal.get_node("Interactables/Feather").visible and not gal.get_node("Props/SaveCrow").visible)
	gal.free()
	await frames(2)

	# Library hidden doorway behind the east shelf.
	G.reset()
	var lib := load_room("act1_library")
	await frames(3)
	space = root.world_2d.direct_space_state
	var hidden_cells := [Vector2i(25, 6), Vector2i(26, 6)]
	check("D10 the library doorway is hidden and blocked by the east shelf", blocked(space, hidden_cells) and not lib.get_node("WallDecor/StairDoorway").visible and not lib.get_node("Exits/StairExit").enabled)
	G.set_flag("act1.library_solved")
	lib.apply_state()
	await frames(90)
	check("D11 solved: the doorway cells are free and the exit is on", open(space, hidden_cells) and lib.get_node("Exits/StairExit").enabled)
	lib.free()
	await frames(2)

	# Annex hidden nook behind the crooked case.
	G.reset()
	var annex := load_room("act1_library_annex")
	await frames(3)
	space = root.world_2d.direct_space_state
	var nook_cells := [Vector2i(10, 6), Vector2i(11, 6)]
	check("D12 the nook doorway is hidden behind the crooked case", blocked(space, nook_cells) and not annex.get_node("Exits/NookExit").enabled and not annex.get_node("WallDecor/NookDoorway").visible)
	G.set_flag("act1.annex_case_moved")
	annex.apply_state()
	await frames(3)
	check("D13 case moved: the doorway cells are free and the exit is on", open(space, nook_cells) and annex.get_node("Exits/NookExit").enabled)
	annex.free()
	await frames(2)

	# Nook: the Bound is shown until freed.
	G.reset()
	var nook := load_room("act1_bound_nook")
	await frames(3)
	check("D14 the Bound shows in its lantern", nook.get_node("Props/Plinth/Bound").visible and not nook.get_node("Glows/TealGlow").visible)
	G.set_flag("act1.bound1_freed")
	await frames(3)
	check("D15 freed: the Bound is gone and the teal glow shows", not nook.get_node("Props/Plinth/Bound").visible and nook.get_node("Glows/TealGlow").visible and nook.get_node("Interactables/LanternTalk").conversation_id == "a1_nook_after")
	nook.free()
