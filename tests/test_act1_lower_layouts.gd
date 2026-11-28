extends SceneTree
## The five lower-floor Act 1 rooms: size and tiles, wall/floor characters, corners, real door sprites
## standing on the floor line, layer order, no scaled sprites, furniture feet, exits that lead somewhere,
## spawns on open floor, everything on foot reachable, and every line the rooms play in the data.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_act1_lower_layouts.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.


const ROOMS := {
	"act1_lower_hall": [16, 7, "m"],
	"act1_chapel": [10, 8, "m"],
	"act1_vestry": [12, 8, "."],
	"act1_shrine": [10, 8, "q"],
	"act1_crypt1": [7, 7, "q"],
}
const WALL_CHARS := "^bBLR_"
const FLOOR_CHARS := ".gimnq"

var fails := 0
var DLG: Node


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


func _all(node: Node, out: Array = []) -> Array:
	out.append(node)
	for c in node.get_children():
		_all(c, out)
	return out


## Collision rectangles (layer 1 static bodies, enabled shapes) in room pixels.
func _blockers(room: Node) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for n in _all(room):
		if n is StaticBody2D and (n as StaticBody2D).collision_layer & 1:
			for c in n.get_children():
				if c is CollisionShape2D and not (c as CollisionShape2D).disabled and (c as CollisionShape2D).shape is RectangleShape2D:
					var s: Vector2 = ((c as CollisionShape2D).shape as RectangleShape2D).size
					out.append(Rect2((c as CollisionShape2D).global_position - s / 2.0, s))
	return out


func _open(blockers: Array[Rect2], cell: Vector2i) -> bool:
	var probe := Rect2(Vector2(cell) * 16.0 + Vector2(2, 2), Vector2(12, 12))
	for b in blockers:
		if b.intersects(probe):
			return false
	return true


func _reachable(room: Node, from: Vector2, size: Vector2i, skip_exits: Array) -> Dictionary:
	var blk := _blockers(room)
	var start := Vector2i(int(from.x / 16), int(from.y / 16))
	var seen := {start: true}
	var queue := [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= size.x / 16 or n.y >= size.y / 16 or seen.has(n):
				continue
			if _open(blk, n):
				seen[n] = true
				queue.append(n)
	return seen


func run() -> void:
	DLG = root.get_node("Dialogue")
	var areas: Dictionary = load("res://scripts/main.gd").AREAS
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/act1_lower.json"))
	var convs: Dictionary = data["conversations"]

	# Every conversation in the file: at most 3 lines of at most 110 characters.
	var long_ok := true
	var bad := ""
	for k in convs:
		var lines: Array = convs[k]
		if lines.size() > 3:
			long_ok = false
			bad = k
		for l in lines:
			if str(l.get("text", "")).length() > 110:
				long_ok = false
				bad = k
	check("L0 every line in act1_lower.json is at most 110 chars, at most 3 lines per conversation", long_ok, bad)
	var keys_ok := true
	for k in ["a1_edrin_chapel_first", "a1_edrin_shrine_hint", "a1_edrin_choose", "a1_edrin_push_ok", "a1_edrin_push_blocked", "a1_edrin_reset", "a1_shrine_grille",
			"a1_mirror_heavy", "a1_mirror_blocked", "a1_mirror_twin_first", "a1_shrine_solved", "a1_chapel_solved_far", "a1_chapel_after", "a1_vestry_nailed",
			"a1_vestry_cabinet_warn", "a1_vestry_cabinet_open", "a1_vestry_escaped", "a1_chase_caught", "a1_chase_retry", "a1_vestry_charcoal", "a1_crypt_carving",
			"a1_crypt_rubbing", "a1_crypt_maren_reads", "a1_crypt_check", "a1_crypt_after", "a1_lh_grounds_door", "a1_card_tbc", "a1_gate_cat"]:
		if not convs.has(k):
			keys_ok = false
			print("  missing key ", k)
	check("L0b every key the plan names exists", keys_ok)
	check("L0c the heir is not called Mabry here", not JSON.stringify(data).contains("Mabry"))

	for id in ROOMS:
		var spec: Array = ROOMS[id]
		var short: String = id.trim_prefix("act1_")
		var path: String = areas.get(id, "")
		check("%s registered in AREAS" % id, path != "" and ResourceLoader.exists(path), path)
		var room: Node2D = (load(path) as PackedScene).instantiate()
		root.add_child(room)
		for i in 3:
			await process_frame
		var tiles: TileMapLayer = room.get_node("Tiles")
		var rows: PackedStringArray = tiles.rows
		var W: int = spec[0]
		var H: int = spec[1]
		var size := Vector2i(W * 32, H * 32)
		check("%s rows are %dx%d and area_size matches" % [id, W, H], rows.size() == H and rows[0].length() == W and room.get_meta("area_size") == size)
		var rule_ok := true
		for y in H:
			for x in W:
				var ch := rows[y][x]
				var is_floor_row := y >= 3 and y < H - 1
				if is_floor_row and x > 0 and x < W - 1:
					if WALL_CHARS.contains(ch) or ch != spec[2]:
						rule_ok = false
				elif FLOOR_CHARS.contains(ch):
					rule_ok = false
		check("%s wall chars never in floor, floor chars never in walls" % id, rule_ok)
		var corners := ["CornerTL", "CornerTR", "CornerBL", "CornerBR"]
		var want := [Vector2(0, 0), Vector2((W - 1) * 32, 0), Vector2(0, (H - 1) * 32), Vector2((W - 1) * 32, (H - 1) * 32)]
		var corners_ok := true
		for i in 4:
			var c: Sprite2D = tiles.get_node_or_null(corners[i])
			if c == null or c.position != want[i] or c.region_rect != Rect2(i * 32, 0, 32, 32):
				corners_ok = false
		check("%s four corner sprites placed" % id, corners_ok)
		check("%s layer order (tiles/floor/walldecor -1, props sorted 0, overhead 1, glows 2)" % id,
			tiles.z_index == -1 and room.get_node("Floor").z_index == -1 and room.get_node("WallDecor").z_index == -1
			and room.get_node("Props").y_sort_enabled and room.get_node("Props").z_index == 0
			and room.get_node("Overhead").z_index == 1 and room.get_node("Glows").z_index == 2)

		# Doors: real sprites, bottom on the floor line, centred on a tile column; no ColorRect doors.
		var doors_ok := true
		var door_count := 0
		for n in room.get_node("WallDecor").get_children():
			if String(n.name).contains("Door") and n is Sprite2D:
				door_count += 1
				var s := n as Sprite2D
				if s.position.y != 96.0 or int(s.position.x - 16) % 32 != 0 or s.offset != Vector2(-16, -49) or s.region_rect.size.y != 49.0:
					doors_ok = false
		var rect_doors := _all(room).filter(func(n): return n is ColorRect and String(n.name).to_lower().contains("door"))
		check("%s door sprites stand on the floor line" % id, doors_ok and rect_doors.is_empty(), "doors=%d" % door_count)

		var scaled := _all(room).filter(func(n): return n is Sprite2D and n.owner == room and (n as Sprite2D).scale != Vector2.ONE)
		check("%s no scaled sprites" % id, scaled.is_empty(), ", ".join(scaled.map(func(n): return str(room.get_path_to(n)))))
		var feet_ok := true
		for b in room.get_node("Props").get_children():
			var art: Sprite2D = b.get_node_or_null("Art")
			if art != null and b is CollisionObject2D and art.texture != null and "furniture_derived" in art.texture.resource_path:
				var t := art.texture.get_size()
				if art.centered or art.offset != Vector2(-t.x / 2.0, -t.y):
					feet_ok = false
		check("%s furniture feet sit at the node origin" % id, feet_ok)

		# Exits lead somewhere real.
		var exit_ok := true
		var detail := ""
		for e in room.get_node("Exits").get_children():
			var ta: String = e.target_area
			var ts: String = e.target_spawn
			if not areas.has(ta):
				exit_ok = false
				detail += " %s->%s(unregistered)" % [e.name, ta]
				continue
			if ResourceLoader.exists(areas[ta]):
				var other: Node = (load(areas[ta]) as PackedScene).instantiate()
				if other.get_node_or_null("Spawns/" + ts) == null:
					exit_ok = false
					detail += " %s->%s/%s(no spawn)" % [e.name, ta, ts]
				other.free()
		check("%s exits target registered areas and real spawns" % id, exit_ok, detail)

		# Spawns are on open floor; everything on foot is reachable from the first spawn.
		var blk := _blockers(room)
		var spawn_ok := true
		for s in room.get_node("Spawns").get_children():
			var cell := Vector2i(int(s.position.x / 16), int(s.position.y / 16))
			if not _open(blk, cell):
				spawn_ok = false
				detail = str(s.name)
		check("%s spawns are on open cells" % id, spawn_ok, detail)
		var first: Node2D = room.get_node("Spawns").get_child(0)
		var seen := _reachable(room, first.position, size, [])
		var reach_ok := true
		for s in room.get_node("Spawns").get_children():
			if not seen.has(Vector2i(int(s.position.x / 16), int(s.position.y / 16))):
				reach_ok = false
				detail = "spawn " + str(s.name)
		for e in room.get_node("Exits").get_children():
			if not e.enabled and id != "act1_shrine":
				continue
			var c := Vector2i(int(e.position.x / 16), int(e.position.y / 16))
			var near := false
			for d in [Vector2i.ZERO, Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
				near = near or seen.has(c + d)
			if not near and String(e.name) != "CryptExit":
				reach_ok = false
				detail = "exit " + str(e.name)
		check("%s spawns and exits are reachable on foot" % id, reach_ok, detail)

		# Every conversation an interactable plays exists.
		var conv_ok := true
		for n in _all(room):
			if n.is_in_group("interactable") or n.get("conversation_id") != null:
				for prop in ["conversation_id", "success_conversation_id", "repeat_conversation_id"]:
					var v = n.get(prop)
					if v != null and str(v) != "" and DLG.text_of(str(v)) == "":
						conv_ok = false
						detail = "%s.%s=%s" % [n.name, prop, v]
		check("%s every interactable conversation exists" % id, conv_ok, detail)
		room.queue_free()
		await process_frame

	# Room specifics.
	var hall: Node2D = (load(areas["act1_lower_hall"]) as PackedScene).instantiate()
	root.add_child(hall)
	await process_frame
	check("H1 hall has four door/stair exits' sprites: grounds, chapel, vestry (closed+open), stair",
		hall.get_node("WallDecor/GroundsDoor") != null and hall.get_node("WallDecor/ChapelDoor") != null and hall.get_node("WallDecor/BackStair") != null)
	check("H2 hall vestry door shows closed before the chase", hall.get_node("WallDecor/VestryDoorClosed").visible and not hall.get_node("WallDecor/VestryDoorOpen").visible)
	check("H3 the chain is hidden before the chase", not hall.get_node("Floor/Chain").visible)
	check("H4 hall crow shares the gallery crow id", hall.get_node("Props/Crow").crow_id == "act1_crow" and hall.get_node("Props/Crow").visible_flag == "act1.library_solved")
	hall.queue_free()
	await process_frame

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
