extends SceneTree
## Builds the five lower-floor Act 1 scenes (lower hall, chapel, vestry, shrine, crypt) into
## scenes/areas/act1/. The numbers come from docs/plans/act1-first-version.md section 2.8-2.12.
## Re-run this to regenerate them; edit the code here, not the .tscn files, unless you are sure.
## Run: <godot> --path . --headless --script scripts/tools/build_act1_lower_rooms.gd

const OUT := "res://scenes/areas/act1/"
const INT_TEX := "res://assets/RPG_Buildings_CASTLE_v1.0/castle_interriors.png"
const TORCH_TEX := "res://assets/RPG_Buildings_CASTLE_v1.0/Anim/torch.png"
const CORNERS := "res://assets/castle_wall_corners.png"
const FD := "res://assets/furniture_derived/"
const MEMAO := "res://assets/MemaoCharacterFantasySpritePack-v3/"
const S_PAINTER := "res://scripts/world/tile_painter.gd"
const S_FRAME := "res://scripts/world/frame_loop.gd"
const S_EXIT := "res://scripts/world/exit.gd"
const S_INTER := "res://scripts/interaction/interactable.gd"
const S_PICKUP := "res://scripts/interaction/pickup.gd"
const S_SPOT := "res://scripts/interaction/item_spot.gd"
const S_HOOK := "res://scripts/areas/act1/hook_spot.gd"
const S_PIECE := "res://scripts/puzzles/mirror_piece.gd"
const S_CHAR := "res://scripts/characters/character_sprite.gd"
const ML := preload("res://scripts/puzzles/mirror_logic.gd")
const LEGEND := {
	"^": Rect2i(2, 4, 1, 1), "b": Rect2i(2, 6, 1, 1), "B": Rect2i(2, 8, 1, 1), "L": Rect2i(4, 2, 1, 1),
	"R": Rect2i(0, 2, 1, 1), "_": Rect2i(2, 0, 1, 1), ".": Rect2i(15, 14, 2, 2), "g": Rect2i(14, 38, 2, 2),
	"i": Rect2i(17, 38, 2, 2), "m": Rect2i(14, 35, 2, 2), "n": Rect2i(16, 35, 2, 2), "q": Rect2i(18, 35, 2, 2),
}

var R: Node2D
var W := 0
var H := 0
var wall_decor: Node2D
var floor_n: Node2D
var props: Node2D
var glows: Node2D
var inters: Node2D
var exits: Node2D
var spawns: Node2D
var walls: Node2D
var torches: Node2D
var add_mat: CanvasItemMaterial


func _initialize() -> void:
	add_mat = CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	build_hall()
	build_chapel()
	build_vestry()
	build_shrine()
	build_crypt()
	quit()


# --- generic helpers ----------------------------------------------------------------------------

func T(path: String) -> Texture2D:
	return load(path) as Texture2D


func mk(parent: Node, node: Node, nm: String, pos := Vector2.ZERO) -> Node:
	node.name = nm
	if node is Node2D:
		(node as Node2D).position = pos
	parent.add_child(node)
	node.owner = R
	return node


func n2d(parent: Node, nm: String, z := 0, ysort := false) -> Node2D:
	var n := Node2D.new()
	n.z_index = z
	n.y_sort_enabled = ysort
	return mk(parent, n, nm) as Node2D


func begin(root_name: String, script: String, rows: PackedStringArray, label: String, chill: Color) -> void:
	R = Node2D.new()
	R.name = root_name
	R.y_sort_enabled = true
	R.set_script(load(script))
	H = rows.size()
	W = rows[0].length()
	R.set_meta("area_size", Vector2i(W * 32, H * 32))
	R.set_meta("area_label", label)
	R.set_meta("border", "black")
	var c := CanvasModulate.new()
	c.color = chill
	mk(R, c, "Chill")
	var tiles := TileMapLayer.new()
	tiles.z_index = -1
	tiles.set_script(load(S_PAINTER))
	tiles.set("atlas", T(INT_TEX))
	tiles.set("legend", LEGEND)
	tiles.set("rows", rows)
	mk(R, tiles, "Tiles")
	var corner_pos := {"CornerTL": Vector2(0, 0), "CornerTR": Vector2((W - 1) * 32, 0), "CornerBL": Vector2(0, (H - 1) * 32), "CornerBR": Vector2((W - 1) * 32, (H - 1) * 32)}
	var idx := 0
	for nm in ["CornerTL", "CornerTR", "CornerBL", "CornerBR"]:
		var s := Sprite2D.new()
		s.texture = T(CORNERS)
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(idx * 32, 0, 32, 32)
		mk(tiles, s, nm, corner_pos[nm])
		idx += 1
	floor_n = n2d(R, "Floor", -1)
	wall_decor = n2d(R, "WallDecor", -1)
	props = n2d(R, "Props", 0, true)
	n2d(R, "Overhead", 1)
	glows = n2d(R, "Glows", 2)
	inters = n2d(R, "Interactables")
	exits = n2d(R, "Exits")
	spawns = n2d(R, "Spawns")
	walls = n2d(R, "Walls")
	torches = null


func finish(file: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(R)
	if err != OK:
		push_error("pack failed for %s: %d" % [file, err])
	else:
		ResourceSaver.save(ps, OUT + file)
		print("wrote ", OUT + file)
	R.free()


func rect_shape(size: Vector2) -> RectangleShape2D:
	var r := RectangleShape2D.new()
	r.size = size
	return r


func body(parent: Node, nm: String, rect: Rect2) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	mk(parent, b, nm, rect.get_center())
	var s := CollisionShape2D.new()
	s.shape = rect_shape(rect.size)
	mk(b, s, "Shape")
	return b


func area(parent: Node, nm: String, rect: Rect2, script: String, layer: int, mask := 0) -> Area2D:
	var a := Area2D.new()
	if script != "":
		a.set_script(load(script))
	a.collision_layer = layer
	a.collision_mask = mask
	mk(parent, a, nm, rect.get_center())
	var s := CollisionShape2D.new()
	s.shape = rect_shape(rect.size)
	mk(a, s, "Shape")
	return a


func inter(nm: String, rect: Rect2, conv: String, script := S_INTER) -> Area2D:
	var a := area(inters, nm, rect, script, 4)
	a.set("conversation_id", conv)
	return a


func exit_to(nm: String, rect: Rect2, target: String, spawn: String, enabled := true) -> Area2D:
	var a := area(exits, nm, rect, S_EXIT, 0, 2)
	a.set("target_area", target)
	a.set("target_spawn", spawn)
	a.set("enabled", enabled)
	return a


func spawn(nm: String, pos: Vector2, facing: String) -> void:
	var m := Marker2D.new()
	m.set_meta("facing", facing)
	mk(spawns, m, nm, pos)


func spr(parent: Node, path: String, pos: Vector2, nm: String, region := Rect2(), offset := Vector2.ZERO) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = T(path)
	s.centered = false
	s.offset = offset
	if region.size != Vector2.ZERO:
		s.region_enabled = true
		s.region_rect = region
	mk(parent, s, nm, pos)
	return s


## A door sprite in the north wall face: bottom edge on the floor line, centred on a tile column.
func door(col: int, x: float, w: float, nm: String, open := false) -> Sprite2D:
	return spr(wall_decor, INT_TEX, Vector2(32 * col + 16, 96), nm, Rect2(x, 1039.0 if open else 975.0, w, 49), Vector2(-16, -49))


func wall_item(piece: String, x: float, bottom: float, nm: String, tint := Color.WHITE) -> Sprite2D:
	var t := T(FD + piece + ".png")
	var s := spr(wall_decor, FD + piece + ".png", Vector2(x, bottom), nm, Rect2(), Vector2(-t.get_width() / 2.0, -t.get_height()))
	s.modulate = tint
	return s


func glow(pos: Vector2, color: Color, nm: String, r := 28.0, parent: Node = null) -> Polygon2D:
	var p := Polygon2D.new()
	p.material = add_mat
	p.color = color
	var k := r * 0.68
	p.polygon = PackedVector2Array([Vector2(-r, 0), Vector2(-k, -k), Vector2(0, -r), Vector2(k, -k), Vector2(r, 0), Vector2(k, k), Vector2(0, r), Vector2(-k, k)])
	mk(parent if parent != null else glows, p, nm, pos)
	return p


func torch(x: float, nm: String) -> void:
	if torches == null:
		torches = n2d(wall_decor, "Torches")
	var s := Sprite2D.new()
	s.texture = T(TORCH_TEX)
	s.hframes = 4
	s.vframes = 2
	s.set_script(load(S_FRAME))
	var m := ShaderMaterial.new()
	m.shader = load("res://scenes/areas/prologue/torch_flame.gdshader")
	m.set_shader_parameter("blue", 0.0)
	s.material = m
	mk(torches, s, "Torch" + nm, Vector2(x, 64))
	glow(Vector2(x, 62), Color(1, 0.7, 0.35, 0.11), "GlowTorch" + nm)


func shade(rect: Rect2, nm: String, parent: Node = null) -> void:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.color = Color(0, 0, 0, 0.25)
	c.offset_left = rect.position.x
	c.offset_top = rect.position.y
	c.offset_right = rect.end.x
	c.offset_bottom = rect.end.y
	mk(parent if parent != null else floor_n, c, nm)


## Furniture: feet at `feet`, art from furniture_derived, a collider (default: the width rounded up to 16 by
## one cell), an optional soft shadow right and down, and an optional examine spot on its footprint.
func prop(nm: String, piece: String, feet: Vector2, coll := Rect2(), conv := "", shadow := true) -> StaticBody2D:
	var t := T(FD + piece + ".png")
	var w := float(t.get_width())
	var h := float(t.get_height())
	if coll.size == Vector2.ZERO:
		var cw := ceilf(w / 16.0) * 16.0
		coll = Rect2(-cw / 2.0, -16, cw, 16)
	var b := StaticBody2D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	mk(props, b, nm, feet)
	var cs := CollisionShape2D.new()
	cs.shape = rect_shape(coll.size)
	mk(b, cs, "Shape", coll.get_center())
	spr(b, FD + piece + ".png", Vector2.ZERO, "Art", Rect2(), Vector2(-w / 2.0, -h))
	if shadow:
		shade(Rect2(feet.x - w / 2.0 + 3, feet.y - 3, w - 2, 6), nm + "Shadow")
	if conv != "":
		var a := Area2D.new()
		a.set_script(load(S_INTER))
		a.collision_layer = 4
		a.collision_mask = 0
		a.set("conversation_id", conv)
		mk(b, a, "Talk")
		var s := CollisionShape2D.new()
		s.shape = rect_shape(coll.size + Vector2(2, 2))
		mk(a, s, "Shape", coll.get_center())
	return b


func character(parent: Node, sheet: String, nm: String, facing: String, tint := Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = T(MEMAO + sheet)
	s.offset = Vector2(0, -17)
	s.hframes = 8
	s.vframes = 41
	s.set_script(load(S_CHAR))
	s.set("facing", facing)
	s.modulate = tint
	mk(parent, s, nm)
	return s


## The standard wall colliders. `gaps` are x ranges (in px) of door cells (y 80..96) left open in the north
## wall; `south_col` is the bottom-cap opening column (-1 = none).
func make_walls(gaps: Array, south_col := -1) -> void:
	var full_w := float(W * 32)
	var upper := body(walls, "WallNorth", Rect2(0, 0, full_w, 80))
	var x := 0.0
	var i := 0
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(a, b): return a.x < b.x)
	for g: Vector2 in sorted:
		if g.x > x:
			_strip(upper, "Seg%d" % i, Rect2(x, 80, g.x - x, 16))
			i += 1
		x = g.y
	if x < full_w:
		_strip(upper, "Seg%d" % i, Rect2(x, 80, full_w - x, 16))
	body(walls, "WallWest", Rect2(0, 0, 32, H * 32))
	body(walls, "WallEast", Rect2(full_w - 32, 0, 32, H * 32))
	var sy := float((H - 1) * 32)
	if south_col < 0:
		body(walls, "WallSouth", Rect2(0, sy, full_w, 32))
	else:
		var ox := south_col * 32.0
		body(walls, "WallSouthW", Rect2(0, sy, ox, 32))
		body(walls, "WallSouthE", Rect2(ox + 32, sy, full_w - ox - 32, 32))
		body(walls, "SouthStop", Rect2(ox, sy + 16, 32, 16))
		# The 2 px threshold strip just inside the opening, as in Maren's room.
		var edge := ColorRect.new()
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge.color = Color(0.42, 0.32, 0.24, 1)
		edge.offset_left = ox
		edge.offset_right = ox + 32
		edge.offset_top = sy
		edge.offset_bottom = sy + 2
		mk(floor_n, edge, "ThresholdEdge")
		var stone := ColorRect.new()
		stone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stone.color = Color(0.3, 0.22, 0.17, 1)
		stone.offset_left = ox
		stone.offset_right = ox + 32
		stone.offset_top = sy
		stone.offset_bottom = sy + 16
		mk(floor_n, stone, "ThresholdStone")
		floor_n.move_child(stone, floor_n.get_child_count() - 2)


## Extra collision shapes can sit in one body: the upper wall body also carries the door-strip segments.
func _strip(b: StaticBody2D, nm: String, rect: Rect2) -> void:
	var s := CollisionShape2D.new()
	s.shape = rect_shape(rect.size)
	mk(b, s, nm, rect.get_center() - b.position)


func south_exit(col: int, target: String, spawn_name: String) -> Area2D:
	return exit_to("Exit", Rect2(col * 32, (H - 1) * 32, 32, 16), target, spawn_name)


func piece_node(piece: String, art: String, mirrored: bool) -> void:
	var t := T(FD + art + ".png")
	var a := Area2D.new()
	a.set_script(load(S_PIECE))
	a.collision_layer = 4
	a.collision_mask = 0
	a.set("piece", piece)
	a.set("mirrored", mirrored)
	var slot: Vector2i = ML.mirror_slot(ML.START[piece]) if mirrored else ML.START[piece]
	mk(props, a, "Piece_" + piece, ML.slot_center(slot) + Vector2(0, 8))
	var s := CollisionShape2D.new()
	s.shape = rect_shape(Vector2(16, 16))
	mk(a, s, "Shape", Vector2(0, -8))
	var b := StaticBody2D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	mk(a, b, "Block")
	var bs := CollisionShape2D.new()
	bs.shape = rect_shape(Vector2(16, 16))
	mk(b, bs, "Shape", Vector2(0, -8))
	spr(a, FD + art + ".png", Vector2.ZERO, "Art", Rect2(), Vector2(-t.get_width() / 2.0, -t.get_height()))


func ring(center: Vector2, nm: String, parent: Node) -> void:
	var p := Polygon2D.new()
	p.color = Color(0.35, 0.75, 0.7, 0.45)
	var pts := PackedVector2Array()
	for i in 16:
		pts.append(Vector2.from_angle(TAU * i / 16.0) * 7.0)
	for i in 16:
		pts.append(Vector2.from_angle(TAU * i / 16.0) * 5.0)
	p.polygon = pts
	var quads := []
	for i in 16:
		var j := (i + 1) % 16
		quads.append(PackedInt32Array([i, j, 16 + j, 16 + i]))
	p.polygons = quads
	mk(parent, p, nm, center)
	glow(center, Color(0.35, 0.8, 0.75, 0.35), "Glow" + nm, 9.0, parent)


# --- the rooms ----------------------------------------------------------------------------------

func build_hall() -> void:
	begin("LowerHall", "res://scripts/areas/act1/lower_hall.gd",
		PackedStringArray([" ^^^^^^^^^^^^^^ ", "LbbbbbbbbbbbbbbR", "LBBBBBBBBBBBBBBR", "LmmmmmmmmmmmmmmR", "LmmmmmmmmmmmmmmR", "LmmmmmmmmmmmmmmR", " ______________ "]),
		"Lower hall", Color(0.70, 0.66, 0.76))
	door(1, 593, 31, "GroundsDoor")
	door(4, 448, 32, "ChapelDoor")
	door(11, 544, 31, "VestryDoorClosed")
	door(11, 544, 32, "VestryDoorOpen", true)
	spr(wall_decor, INT_TEX, Vector2(416, 32), "BackStair", Rect2(512, 896, 64, 64))
	for x in [96, 224, 400]:
		torch(x, "%d" % x)
	wall_item("banner_red", 208, 92, "BannerW")
	wall_item("banner_red", 304, 92, "BannerE")
	make_walls([Vector2(128, 160), Vector2(352, 384), Vector2(432, 464)])
	# Floor: a red runner along row 4.
	# Same two-layer build as the gallery runner: dark edge, lighter centre, gold trim.
	var runner: Node = null
	for r in [["Runner", 40, 128, 472, 160, Color(0.3, 0.09, 0.11)], ["RunnerInner", 1, 2, 431, 30, Color(0.36, 0.11, 0.13)],
			["TrimTop", 0, 0, 432, 1, Color(0.55, 0.42, 0.2)], ["TrimBottom", 0, 31, 432, 32, Color(0.55, 0.42, 0.2)]]:
		var c := ColorRect.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.color = r[5]
		c.offset_left = r[1]
		c.offset_top = r[2]
		c.offset_right = r[3]
		c.offset_bottom = r[4]
		if r[0] == "Runner":
			runner = mk(floor_n, c, "Runner")
		else:
			mk(runner, c, r[0])
	var chain := Line2D.new()
	chain.width = 2.0
	chain.default_color = Color(0.55, 0.55, 0.58)
	chain.points = PackedVector2Array([Vector2(352, 110), Vector2(368, 112), Vector2(384, 110)])
	chain.visible = false
	mk(floor_n, chain, "Chain")
	prop("Warden", "gargoyle", Vector2(256, 118), Rect2(-16, -16, 32, 16), "a1_lh_statue")
	prop("Bench", "house_long_dresser", Vector2(200, 190), Rect2(-32, -16, 64, 16), "a1_lh_bench")
	var crow: Node2D = load("res://scenes/world/save_crow.tscn").instantiate()
	crow.set("crow_id", "act1_crow")
	crow.set("first_conversation_id", "a1_crow_first")
	crow.set("repeat_pool", PackedStringArray(["a1_crow_repeat_1", "a1_crow_repeat_2", "a1_crow_repeat_3"]))
	crow.set("visible_flag", "act1.library_solved")
	mk(props, crow, "Crow", Vector2(304, 184))
	inter("GroundsDoor", Rect2(32, 80, 32, 16), "a1_lh_grounds_door")
	exit_to("ChapelExit", Rect2(128, 80, 32, 16), "act1_chapel", "from_hall")
	exit_to("VestryExit", Rect2(352, 80, 32, 16), "act1_vestry", "from_hall")
	exit_to("StairExit", Rect2(432, 80, 32, 16), "act1_library", "from_stair")
	spawn("from_stair", Vector2(448, 112), "down")
	spawn("from_chapel", Vector2(144, 112), "down")
	spawn("from_vestry", Vector2(368, 112), "down")
	finish("lower_hall.tscn")


func build_chapel() -> void:
	begin("Chapel", "res://scripts/areas/act1/chapel.gd",
		PackedStringArray([" ^^^^^^^^ ", "LbbbbbbbbR", "LBBBBBBBBR", "LmmmmmmmmR", "LmmmmmmmmR", "LmmmmmmmmR", "LmmmmmmmmR", " ___ ____ "]),
		"Chapel", Color(0.86, 0.82, 0.78))
	wall_item("stained_glass_a", 72, 90, "GlassW")
	wall_item("stained_glass_b", 152, 90, "GlassC")
	wall_item("stained_glass_c", 232, 90, "GlassE")
	var g := spr(wall_decor, INT_TEX, Vector2(258, 72), "Grille", Rect2(2, 972, 28, 20))
	g.modulate = Color(0.5, 0.5, 0.55)
	make_walls([], 4)
	prop("Altar", "order_altar", Vector2(152, 110), Rect2(-32, -16, 64, 16), "a1_chapel_altar")
	prop("CandelabraW", "candelabra_gold", Vector2(124, 110))
	prop("CandelabraE", "candelabra_gold", Vector2(180, 110))
	glow(Vector2(124, 98), Color(1, 0.7, 0.35, 0.14), "GlowCandleW", 22.0)
	glow(Vector2(180, 98), Color(1, 0.7, 0.35, 0.14), "GlowCandleE", 22.0)
	prop("Organ", "organ", Vector2(224, 136), Rect2(-32, -16, 64, 16), "a1_chapel_organ")
	prop("PewW", "pew", Vector2(72, 208), Rect2(-24, -16, 48, 16))
	prop("PewE", "pew", Vector2(232, 208), Rect2(-24, -16, 48, 16))
	prop("FixedPewW", "pew", Vector2(120, 160), Rect2(-8, -16, 16, 16))
	prop("FixedPewE", "pew", Vector2(184, 160), Rect2(-8, -16, 16, 16))
	piece_node("candle", "fp_candle_white", true)
	piece_node("banner", "fp_banner_dove", true)
	piece_node("table", "shr_table_red", true)
	var e := Node2D.new()
	mk(props, e, "Edrin", Vector2(216, 168))
	character(e, "004.png", "Sprite", "left")
	var eb := body(e, "Block", Rect2(-6, -8, 12, 8))
	eb.position = Vector2.ZERO
	eb.get_node("Shape").position = Vector2(0, -4)
	var talk := area(e, "Talk", Rect2(-10, -18, 20, 20), S_HOOK, 4)
	talk.position = Vector2.ZERO
	talk.get_node("Shape").position = Vector2(0, -8)
	inter("Grille", Rect2(264, 80, 16, 16), "a1_chapel_grille")
	inter("Window", Rect2(144, 80, 16, 16), "a1_chapel_window")
	south_exit(4, "act1_lower_hall", "from_chapel")
	spawn("from_hall", Vector2(144, 216), "up")
	finish("chapel.tscn")


func build_vestry() -> void:
	begin("Vestry", "res://scripts/areas/act1/vestry.gd",
		PackedStringArray([" ^^^^^^^^^^ ", "LbbbbbbbbbbR", "LBBBBBBBBBBR", "L..........R", "L..........R", "L..........R", "L..........R", " ____ _____ "]),
		"Vestry", Color(0.72, 0.68, 0.72))
	torch(112, "W")
	torch(304, "E")
	make_walls([Vector2(320, 352)], 5)
	body(walls, "DoorBlock", Rect2(320, 80, 32, 16))
	# Wall 1 (gap at the bottom) and wall 2 (gap at the top): colliders seal the whole footprint.
	prop("Wardrobe1", "wardrobe", Vector2(152, 112), Rect2(-16, -16, 32, 16), "a1_vestry_wardrobe")
	prop("Commode1", "commode", Vector2(152, 144), Rect2(-16, -32, 32, 32))
	prop("Chest1", "house_chest_arch", Vector2(152, 176), Rect2(-16, -32, 32, 32))
	prop("Curtain2", "vestment_curtain", Vector2(264, 144), Rect2(-16, -16, 32, 16))
	prop("Wardrobe2", "wardrobe", Vector2(264, 176), Rect2(-16, -32, 32, 32))
	prop("Commode2", "commode", Vector2(264, 208), Rect2(-16, -32, 32, 48))
	var ns := prop("Nightstand", "nightstand", Vector2(216, 112), Rect2(-8, -16, 16, 16))
	var pu := Area2D.new()
	pu.set_script(load(S_PICKUP))
	pu.collision_layer = 4
	pu.collision_mask = 0
	pu.set("conversation_id", "a1_vestry_charcoal")
	pu.set("item_id", "charcoal")
	pu.set("taken_flag", "act1.charcoal_taken")
	mk(props, pu, "Charcoal", Vector2(216, 113))
	var pcs := CollisionShape2D.new()
	pcs.shape = rect_shape(Vector2(16, 16))
	mk(pu, pcs, "Shape", Vector2(0, -9))
	var nh := float(T(FD + "nightstand.png").get_height())
	spr(pu, "res://assets/act1/lower/charcoal.png", Vector2(-3, -(nh - 3)), "Art")
	ns.name = "Nightstand"
	prop("CandelabraStanding", "candelabra_standing", Vector2(48, 208))
	# After the chase: the kit is gone and these show instead.
	var st := Node2D.new()
	st.y_sort_enabled = true
	mk(R, st, "Static")
	var od := spr(st, INT_TEX, Vector2(DOOR_X, 96), "OpenDoor", Rect2(544, 1039, 32, 49), Vector2(-16, -49))
	od.z_index = -1
	var broken := StaticBody2D.new()
	broken.collision_layer = 1
	broken.collision_mask = 0
	mk(st, broken, "Broken", Vector2(80, 112))
	var bsh := CollisionShape2D.new()
	bsh.shape = rect_shape(Vector2(24, 16))
	mk(broken, bsh, "Shape", Vector2(0, -8))
	var wt := T(FD + "wardrobe.png")
	var ba := spr(broken, FD + "wardrobe.png", Vector2.ZERO, "Art", Rect2(), Vector2(-wt.get_width() / 2.0, -wt.get_height()))
	ba.modulate = Color(0.6, 0.6, 0.6)
	var bt := Area2D.new()
	bt.set_script(load(S_INTER))
	bt.collision_layer = 4
	bt.collision_mask = 0
	bt.set("conversation_id", "a1_vestry_wardrobe_broken")
	bt.set("visible_flag", "act1.chase_done")
	mk(broken, bt, "Talk")
	var bts := CollisionShape2D.new()
	bts.shape = rect_shape(Vector2(26, 18))
	mk(bt, bts, "Shape", Vector2(0, -8))
	var de := Area2D.new()
	de.set_script(load(S_EXIT))
	de.collision_layer = 0
	de.collision_mask = 2
	de.set("target_area", "act1_shrine")
	de.set("target_spawn", "from_vestry")
	de.set("enabled", false)
	mk(st, de, "DoorExit", Vector2(DOOR_X, 88))
	var des := CollisionShape2D.new()
	des.shape = rect_shape(Vector2(32, 12))
	mk(de, des, "Shape")
	south_exit(5, "act1_lower_hall", "from_vestry").name = "HallExit"
	spawn("from_hall", Vector2(176, 216), "up")
	spawn("from_shrine", Vector2(DOOR_X, 112), "down")
	finish("vestry.tscn")


const DOOR_X := 336.0


func build_shrine() -> void:
	begin("Shrine", "res://scripts/areas/act1/shrine.gd",
		PackedStringArray([" ^^^^^^^^ ", "LbbbbbbbbR", "LBBBBBBBBR", "LqqqqqqqqR", "LqqqqqqqqR", "LqqqqqqqqR", "LqqqqqqqqR", " ___ ____ "]),
		"Old Faith shrine", Color(0.55, 0.64, 0.70))
	var g := spr(wall_decor, INT_TEX, Vector2(42, 72), "Grille", Rect2(2, 972, 28, 20))
	g.modulate = Color(0.5, 0.5, 0.55)
	wall_item("banner_stripe", 264, 92, "BannerStripe", Color(0.55, 0.55, 0.6))
	spr(wall_decor, INT_TEX, Vector2(224, 32), "CryptStair", Rect2(576, 896, 64, 64))
	make_walls([Vector2(240, 272)], 4)
	body(walls, "StairBlock", Rect2(240, 80, 32, 16))
	# Rings first (the Floor layer): the three target marks.
	var marks := n2d(floor_n, "Marks")
	for p in ML.PIECES:
		ring(ML.slot_center(ML.TARGET[p]), "Ring_" + p, marks)
	prop("Altar", "shr_plinth", Vector2(152, 110), Rect2(-16, -16, 32, 16), "a1_shrine_altar")
	prop("PillarA", "shr_pillar_a", Vector2(88, 112), Rect2(-16, -16, 32, 16), "a1_shrine_pillar")
	prop("PillarB", "shr_pillar_b", Vector2(216, 112), Rect2(-16, -16, 32, 16), "a1_shrine_pillar")
	prop("Ankh", "ankh", Vector2(56, 144), Rect2(-8, -16, 16, 16), "a1_shrine_ankh")
	prop("FallenStone", "fallen_stone", Vector2(216, 192), Rect2(-8, -16, 16, 16), "a1_shrine_stone")
	piece_node("candle", "fp_candle_violet", false)
	piece_node("banner", "fp_banner_green", false)
	piece_node("table", "shr_table_green", false)
	inter("Grille", Rect2(48, 80, 16, 16), "", S_HOOK)
	south_exit(4, "act1_vestry", "from_shrine")
	exit_to("CryptExit", Rect2(240, 80, 32, 16), "act1_crypt1", "from_shrine", false)
	spawn("from_vestry", Vector2(144, 216), "up")
	spawn("from_crypt", Vector2(256, 112), "down")
	finish("shrine.tscn")


func build_crypt() -> void:
	begin("Crypt1", "res://scripts/areas/act1/crypt1.gd",
		PackedStringArray([" ^^^^^ ", "LbbbbbR", "LBBBBBR", "LqqqqqR", "LqqqqqR", "LqqqqqR", " __ __ "]),
		"Old Faith crypt", Color(0.42, 0.48, 0.56))
	spr(wall_decor, "res://assets/act1/lower/crypt1_carving.png", Vector2(80, 56), "Carving")
	glow(Vector2(112, 74), Color(0.35, 0.8, 0.75, 0.10), "GlowCarving", 26.0)
	make_walls([], 3)
	prop("TombW", "fp_tombstone", Vector2(48, 128), Rect2(-16, -16, 32, 16), "a1_crypt_tomb")
	prop("TombE", "fp_tombstone", Vector2(176, 128), Rect2(-16, -16, 32, 16), "a1_crypt_tomb")
	for side in [["W", 48.0], ["E", 176.0]]:
		var pl := prop("Plinth" + side[0], "shr_plinth", Vector2(side[1], 184), Rect2(-16, -16, 32, 16), "a1_crypt_candle")
		var ph := float(T(FD + "shr_plinth.png").get_height())
		var ct := T(FD + "candlestick.png")
		spr(pl, FD + "candlestick.png", Vector2(0, 0), "Candle", Rect2(), Vector2(-ct.get_width() / 2.0, -ph - ct.get_height() + 4))
		glow(Vector2(side[1], 184 - ph - 8), Color(1, 0.7, 0.35, 0.12), "GlowCandle" + side[0], 18.0)
	var carve := area(inters, "Carving", Rect2(104, 80, 16, 16), S_SPOT, 4)
	carve.set("conversation_id", "a1_crypt_carving")
	carve.set("accepts", PackedStringArray(["charcoal"]))
	carve.set("consume", true)
	carve.set("success_conversation_id", "a1_crypt_rubbing")
	carve.set("done_flag", "act1.crypt1_copied")
	south_exit(3, "act1_shrine", "from_crypt")
	spawn("from_shrine", Vector2(112, 184), "up")
	finish("crypt1.tscn")
