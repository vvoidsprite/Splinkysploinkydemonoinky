extends SceneTree
## Builds the seven upper-floor Act 1 scenes in res://scenes/areas/act1/ (passage, gallery, study,
## schoolroom, library, library_annex, bound_nook) from the data below, so the room geometry and
## furniture are written down once. Rerun it after changing a room; hand edits to the scenes are lost.
## The room scripts (scripts/areas/act1/*.gd) are hand-written and only referenced here.
## Run: <godot> --path . --headless --script scripts/tools/make_act1_upper_rooms.gd
##
## Conventions (see docs/furnishing-rooms.md and docs/plans/act1-first-version.md section 2.0/4.1):
## a prop's origin is its feet; its collider is one 16 px row of whole cells (snapped to the grid);
## doors are real sprites in the north wall face with their bottom on y 96; south exits are openings.

const CASTLE := "res://assets/RPG_Buildings_CASTLE_v1.0/castle_interriors.png"
const DECOR := "res://assets/RPG_Buildings_CASTLE_v1.0/castle_decoratives.png"
const CORNERS := "res://assets/castle_wall_corners.png"
const TORCH := "res://assets/RPG_Buildings_CASTLE_v1.0/Anim/torch.png"
const FIRE := "res://assets/RPG_Buildings_CASTLE_v1.0/Anim/light1a.png"
const FLAME_SHADER := "res://scenes/areas/prologue/torch_flame.gdshader"
const FD := "res://assets/furniture_derived/"
const UP := "res://assets/act1/upper/"
const OUT := "res://scenes/areas/act1/"
const SCRIPT_DIR := "res://scripts/areas/act1/"
const S_INTERACT := "res://scripts/interaction/interactable.gd"
const S_SPOT := "res://scripts/interaction/item_spot.gd"
const S_PICKUP := "res://scripts/interaction/pickup.gd"
const S_EXIT := "res://scripts/world/exit.gd"
const S_FRAME := "res://scripts/world/frame_loop.gd"
const S_PAINTER := "res://scripts/world/tile_painter.gd"

const LEGEND := {
	"^": Rect2i(2, 4, 1, 1), "b": Rect2i(2, 6, 1, 1), "B": Rect2i(2, 8, 1, 1), "L": Rect2i(4, 2, 1, 1),
	"R": Rect2i(0, 2, 1, 1), "_": Rect2i(2, 0, 1, 1), ".": Rect2i(15, 14, 2, 2), "g": Rect2i(14, 38, 2, 2),
	"i": Rect2i(17, 38, 2, 2), "m": Rect2i(14, 35, 2, 2), "n": Rect2i(16, 35, 2, 2), "q": Rect2i(18, 35, 2, 2),
}
## Open-door regions by closed-door x (the open doorway is 49 px tall at y 1039).
const OPEN_X := {448: 448, 496: 496, 544: 544, 593: 592}

var rm: Node2D
var W := 0
var H := 0
var n_floor: Node2D
var n_decor: Node2D
var n_props: Node2D
var n_over: Node2D
var n_glows: Node2D
var n_inter: Node2D
var n_exits: Node2D
var n_spawns: Node2D
var n_walls: Node2D
var add_mat: CanvasItemMaterial
var flame_mat: ShaderMaterial
var failures := 0


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	add_mat = CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flame_mat = ShaderMaterial.new()
	flame_mat.shader = load(FLAME_SHADER)
	flame_mat.set_shader_parameter("blue", 0.0)
	_passage()
	_gallery()
	_study()
	_schoolroom()
	_library()
	_annex()
	_nook()
	print("make_act1_upper_rooms: done, failures=%d" % failures)
	quit(1 if failures > 0 else 0)


# --- Builder helpers --------------------------------------------------------------------------

func add(parent: Node, node: Node, node_name := "") -> Node:
	if node_name != "":
		node.name = node_name
	parent.add_child(node)
	node.owner = rm
	return node


func group(node_name: String, z := 0, ysort := false) -> Node2D:
	var n := Node2D.new()
	n.z_index = z
	n.y_sort_enabled = ysort
	add(rm, n, node_name)
	return n


func begin(file: String, label: String, rows: Array, chill: Color) -> void:
	rm = Node2D.new()
	rm.name = file.to_pascal_case()
	rm.y_sort_enabled = true
	rm.set_script(load(SCRIPT_DIR + file + ".gd"))
	H = rows.size()
	W = str(rows[0]).length()
	rm.set_meta("area_size", Vector2i(W * 32, H * 32))
	rm.set_meta("area_label", label)
	rm.set_meta("border", "black")
	var cm := CanvasModulate.new()
	cm.color = chill
	add(rm, cm, "Chill")
	var tiles := TileMapLayer.new()
	tiles.z_index = -1
	tiles.set_script(load(S_PAINTER))
	tiles.set("atlas", load(CASTLE))
	tiles.set("legend", LEGEND)
	tiles.set("rows", PackedStringArray(rows))
	add(rm, tiles, "Tiles")
	for c in [["CornerTL", 0, 0, 0], ["CornerTR", (W - 1) * 32, 0, 32], ["CornerBL", 0, (H - 1) * 32, 64], ["CornerBR", (W - 1) * 32, (H - 1) * 32, 96]]:
		var s := Sprite2D.new()
		s.texture = load(CORNERS)
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(c[3], 0, 32, 32)
		s.position = Vector2(c[1], c[2])
		add(tiles, s, c[0])
	n_floor = group("Floor", -1)
	n_decor = group("WallDecor", -1)
	n_props = group("Props", 0, true)
	n_over = group("Overhead", 1)
	n_glows = group("Glows", 2)
	n_inter = group("Interactables")
	n_exits = group("Exits")
	n_spawns = group("Spawns")
	n_walls = group("Walls")


func finish(file: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(rm)
	if err == OK:
		err = ResourceSaver.save(ps, OUT + file + ".tscn")
	print(("saved " if err == OK else "FAILED ") + OUT + file + ".tscn")
	if err != OK:
		failures += 1
	rm.free()


func rect_shape(size: Vector2) -> RectangleShape2D:
	var r := RectangleShape2D.new()
	r.size = size
	return r


func shape_node(parent: Node, rect: Rect2, node_name := "Shape") -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	cs.position = rect.get_center()
	cs.shape = rect_shape(rect.size)
	add(parent, cs, node_name)
	return cs


func body(parent: Node, node_name: String, rect: Rect2) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	add(parent, b, node_name)
	shape_node(b, rect)
	return b


func color_rect(parent: Node, node_name: String, rect: Rect2, c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = rect.position
	r.size = rect.size
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(parent, r, node_name)
	return r


func region_sprite(parent: Node, node_name: String, tex: String, region: Rect2, pos: Vector2, foot_offset := true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(tex)
	s.region_enabled = true
	s.region_rect = region
	s.centered = false
	s.position = pos
	if foot_offset:
		s.offset = Vector2(-region.size.x / 2.0, -region.size.y)
	add(parent, s, node_name)
	return s


## A whole-image sprite with its feet (bottom centre) at `pos`.
func piece_sprite(parent: Node, node_name: String, path: String, pos: Vector2) -> Sprite2D:
	var tex: Texture2D = load(path)
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
	s.position = pos
	add(parent, s, node_name)
	return s


## The 16 px collider row a piece occupies: k whole cells wide, centred near `feet.x`, ending on the
## grid line nearest `feet.y`.
func snap_rect(feet: Vector2, k: int) -> Rect2:
	var cx := roundf(feet.x / 16.0) * 16.0 if k % 2 == 0 else roundf((feet.x - 8.0) / 16.0) * 16.0 + 8.0
	var by := roundf(feet.y / 16.0) * 16.0
	return Rect2(cx - k * 8.0, by - 16.0, k * 16.0, 16.0)


## Furniture: StaticBody2D at the feet, collider on whole cells, Art sprite, soft shadow on the floor.
## Returns the collider rect in room coordinates (talk areas reuse it).
func prop(node_name: String, piece: String, feet: Vector2, k := 0, parent: Node = null) -> Rect2:
	var tex: Texture2D = load(FD + piece + ".png")
	if k == 0:
		k = maxi(1, roundi(tex.get_width() / 16.0))
	var r := snap_rect(feet, k)
	var b := StaticBody2D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.position = feet
	add(parent if parent != null else n_props, b, node_name)
	var cs := CollisionShape2D.new()
	cs.position = r.get_center() - feet
	cs.shape = rect_shape(r.size)
	add(b, cs, "Shape")
	var art := Sprite2D.new()
	art.texture = tex
	art.centered = false
	art.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
	add(b, art, "Art")
	# Shadow: light comes from the upper left, so it falls 2-3 px right and down.
	color_rect(n_floor, node_name + "Shadow", Rect2(feet.x - tex.get_width() / 2.0 + 3, feet.y - 4, tex.get_width() - 2, 6), Color(0, 0, 0, 0.25))
	return r


func torch(x: float, y: float, node_name: String) -> void:
	var s := Sprite2D.new()
	s.texture = load(TORCH)
	s.material = flame_mat
	s.hframes = 4
	s.vframes = 2
	s.position = Vector2(x, y)
	s.set_script(load(S_FRAME))
	add(n_decor, s, "Torch" + node_name)
	glow(Vector2(x, y - 2), "GlowTorch" + node_name)


func glow(pos: Vector2, node_name: String, radius := 28.0, alpha := 0.11) -> Polygon2D:
	var p := Polygon2D.new()
	p.material = add_mat
	p.position = pos
	p.color = Color(1, 0.7, 0.35, alpha)
	var a := radius
	var d := radius * 0.68
	p.polygon = PackedVector2Array([Vector2(-a, 0), Vector2(-d, -d), Vector2(0, -a), Vector2(d, -d), Vector2(a, 0), Vector2(d, d), Vector2(0, a), Vector2(-d, d)])
	add(n_glows, p, node_name)
	return p


## An Area2D talk spot / item spot / pickup (layer 4) with an exported-property dictionary.
func spot(node_name: String, script: String, rect: Rect2, props := {}, parent: Node = null) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 4
	a.collision_mask = 0
	a.position = rect.get_center()
	a.set_script(load(script))
	for k in props:
		a.set(k, props[k])
	add(parent if parent != null else n_inter, a, node_name)
	var cs := CollisionShape2D.new()
	cs.shape = rect_shape(rect.size)
	add(a, cs, "Shape")
	return a


func talk(node_name: String, rect: Rect2, conversation: String, props := {}) -> Area2D:
	var p := {"conversation_id": conversation}
	p.merge(props, true)
	return spot(node_name, S_INTERACT, rect, p)


func cell_rect(cx: float, cy: float, w := 32.0, h := 16.0) -> Rect2:
	return Rect2(cx - w / 2.0, cy - h / 2.0, w, h)


func exit_to(node_name: String, rect: Rect2, area: String, spawn_id: String, enabled := true) -> Area2D:
	var a := Area2D.new()
	a.position = rect.get_center()
	a.set_script(load(S_EXIT))
	a.set("target_area", area)
	a.set("target_spawn", spawn_id)
	a.set("enabled", enabled)
	add(n_exits, a, node_name)
	var cs := CollisionShape2D.new()
	cs.shape = rect_shape(rect.size)
	add(a, cs, "Shape")
	return a


func spawn_at(node_name: String, pos: Vector2, facing: String) -> void:
	var m := Marker2D.new()
	m.position = pos
	m.set_meta("facing", facing)
	add(n_spawns, m, node_name)


## A door sprite in the north wall face, bottom on the floor line (y 96), centred on column `col`.
func door_sprite(node_name: String, col: int, closed_x: int, open := false) -> Sprite2D:
	var rect := Rect2(OPEN_X[closed_x] if open else closed_x, 1039 if open else 975, 32 if (open or closed_x < 544) else 31, 49)
	var s := Sprite2D.new()
	s.texture = load(CASTLE)
	s.centered = false
	s.offset = Vector2(-16, -49)
	s.position = Vector2(32 * col + 16, 96)
	s.region_enabled = true
	s.region_rect = rect
	add(n_decor, s, node_name)
	return s


func dc(col: int) -> Vector2:
	return Vector2(32 * col, 32 * col + 32)


func door_cells(col: int) -> Rect2:
	return Rect2(32 * col, 80, 32, 16)


## Walls: west, east, north (each gap is an x-range left open in the wall face, y 80-96, for a door or a
## hidden doorway) and the south cap (gaps in the bottom row are openings with a threshold, an Exit and a stop).
func walls(gaps: Array) -> void:
	body(n_walls, "WallWest", Rect2(0, 0, 32, H * 32))
	body(n_walls, "WallEast", Rect2((W - 1) * 32, 0, 32, H * 32))
	var north := body(n_walls, "WallNorth", Rect2(32, 0, (W - 2) * 32, 80))
	var cursor := 32.0
	var n := 0
	var spans := gaps.duplicate()
	spans.sort_custom(func(a, b): return a.x < b.x)
	spans.append(Vector2((W - 1) * 32, (W - 1) * 32))
	for g: Vector2 in spans:
		if g.x > cursor:
			shape_node(north, Rect2(cursor, 80, g.x - cursor, 16), "ShapeFace%d" % n)
			n += 1
		cursor = maxf(cursor, g.y)
	var last: String = rows_of_last
	var south := StaticBody2D.new()
	south.collision_layer = 1
	south.collision_mask = 0
	add(n_walls, south, "WallSouth")
	var run_start := -1
	n = 0
	for c in range(1, W):
		var solid := c < W - 1 and last[c] != " "
		if solid and run_start < 0:
			run_start = c
		if not solid and run_start >= 0:
			shape_node(south, Rect2(run_start * 32, (H - 1) * 32, (c - run_start) * 32, 32), "Shape%d" % n)
			n += 1
			run_start = -1
	for c in range(1, W - 1):
		if last[c] == " ":
			var gx := c * 32
			var top := (H - 1) * 32
			color_rect(n_floor, "Threshold%d" % c, Rect2(gx - 4, top - 8, 40, 8), Color(0, 0, 0, 0.18))
			color_rect(n_floor, "ThresholdStone%d" % c, Rect2(gx, top, 32, 16), Color(0.3, 0.22, 0.17))
			color_rect(n_floor, "ThresholdEdge%d" % c, Rect2(gx, top, 32, 2), Color(0.42, 0.32, 0.24))
			body(n_walls, "SouthStop%d" % c, Rect2(gx, top + 16, 32, 16))


var rows_of_last := ""


## A locked door: closed and open sprites, blocker, item spot, and a disabled Exit that the room
## script enables (set_door in room_base.gd). The prefix names all of them.
func locked_door(prefix: String, col: int, closed_x: int, item: String, flag: String, examine: String, success: String, to_area: String, to_spawn: String) -> void:
	door_sprite(prefix + "Closed", col, closed_x)
	var op := door_sprite(prefix + "Open", col, closed_x, true)
	op.visible = false
	var cells := door_cells(col)
	body(n_walls, prefix + "Block", cells)
	spot(prefix, S_SPOT, cells, {"conversation_id": examine, "accepts": PackedStringArray([item]), "success_conversation_id": success, "done_flag": flag})
	exit_to(prefix + "Exit", cells, to_area, to_spawn, false)


func plain_door(prefix: String, col: int, closed_x: int, to_area: String, to_spawn: String) -> void:
	door_sprite(prefix, col, closed_x)
	exit_to(prefix + "Exit", door_cells(col), to_area, to_spawn)


func south_exit(col: int, to_area: String, to_spawn: String) -> void:
	exit_to("SouthExit", Rect2(col * 32, (H - 1) * 32, 32, 16), to_area, to_spawn)


func tex_size(path: String) -> Vector2:
	return (load(path) as Texture2D).get_size()


func rows_for(rows: Array) -> void:
	rows_of_last = str(rows[rows.size() - 1])


# --- Rooms ------------------------------------------------------------------------------------

func _passage() -> void:
	var rows := [" ^^^ ", "LbbbR", "LBBBR", "L...R", "L...R", "L...R", "L...R", " ___ "]
	rows_for(rows)
	begin("passage", "Servants' Passage", rows, Color(0.62, 0.58, 0.70))
	walls([dc(2)])
	locked_door("PassageDoor", 2, 448, "servant_key", "act1.passage_door_open", "a1_passage_door", "a1_passage_door_open", "act1_gallery", "from_passage")
	var shelf := prop("Shelf", "house_shelf_slats", Vector2(56, 144))
	var cs := region_sprite(rm.get_node("Props/Shelf"), "Candlestick", DECOR, Rect2(43, 81, 8, 15), Vector2(-8, -26))
	cs.name = "Candlestick"
	talk("ShelfTalk", shelf, "a1_passage_shelf")
	prop("Stool", "stool", Vector2(112, 200))
	var lantern := region_sprite(n_over, "Lantern", DECOR, Rect2(458, 256, 11, 31), Vector2(120, 72))
	lantern.name = "Lantern"
	var key := spot("KeyNail", S_PICKUP, cell_rect(112, 88), {"conversation_id": "a1_passage_key", "item_id": "servant_key", "taken_flag": "act1.servant_key_taken"})
	var ks := Sprite2D.new()
	ks.texture = load(UP + "key_small.png")
	ks.position = Vector2(0, -14)
	add(key, ks, "Key")
	talk("WallTalk", Rect2(32, 224, 96, 16), "a1_passage_wall")
	spawn_at("from_mirror", Vector2(80, 200), "up")
	spawn_at("from_gallery", Vector2(80, 120), "down")
	finish("passage")


func _gallery() -> void:
	var rows := [" ^^^^^^^^^^^^^^^^ ", "LbbbbbbbbbbbbbbbbR", "LBBBBBBBBBBBBBBBBR", "LggggggggggggggggR", "LggggggggggggggggR", "LggggggggggggggggR", " _ ______________ "]
	rows_for(rows)
	begin("gallery", "Long Gallery", rows, Color(0.82, 0.78, 0.88))
	walls([dc(5), dc(12), dc(16)])
	# Floor runner, row 4.
	var run := color_rect(n_floor, "Runner", Rect2(32, 136, 512, 16), Color(0.3, 0.09, 0.11))
	color_rect(run, "RunnerInner", Rect2(1, 2, 510, 12), Color(0.36, 0.11, 0.13))
	color_rect(run, "TrimTop", Rect2(0, 0, 512, 1), Color(0.55, 0.42, 0.2))
	color_rect(run, "TrimBottom", Rect2(0, 15, 512, 1), Color(0.55, 0.42, 0.2))
	# Doors, left to right.
	door_sprite("StairDoor", 1, 496)
	talk("StairTalk", door_cells(1), "a1_gallery_stair_door")
	plain_door("StudyDoor", 5, 448, "act1_study", "from_gallery")
	plain_door("SchoolDoor", 12, 544, "act1_schoolroom", "from_gallery")
	locked_door("LibraryDoor", 16, 593, "library_key", "act1.library_door_open", "a1_gallery_library_door", "a1_gallery_library_open", "act1_library", "from_gallery")
	# Window and the five portraits.
	var win := piece_sprite(n_decor, "Window", "%scurtain_window.png" % FD, Vector2(128, 88))
	win.name = "Window"
	talk("WindowTalk", cell_rect(128, 88, 40, 16), "a1_gallery_window")
	for i in 5:
		var x := 216 + 40 * i
		piece_sprite(n_decor, "Portrait%dArt" % (i + 1), "%sheir_%d.png" % [UP, i + 1], Vector2(x, 84))
		talk("Portrait%d" % (i + 1), cell_rect(x, 88, 20, 16), "a1_gallery_portrait_%d" % (i + 1))
	var plaque := Polygon2D.new()
	plaque.polygon = PackedVector2Array([Vector2(-6, -2), Vector2(6, -2), Vector2(6, 2), Vector2(-6, 2)])
	plaque.color = Color(0.78, 0.62, 0.25)
	plaque.position = Vector2(312, 92)
	add(n_decor, plaque, "PlaqueArt")
	talk("Plaque", cell_rect(312, 88, 16, 16), "a1_gallery_plaque")
	piece_sprite(n_decor, "PaintingLand", FD + "painting_land.png", Vector2(456, 70))
	piece_sprite(n_decor, "SconceL", FD + "sconce.png", Vector2(432, 80))
	piece_sprite(n_decor, "SconceR", FD + "sconce.png", Vector2(480, 80))
	torch(96, 64, "W")
	torch(448, 64, "E")
	# Furniture.
	prop("Sideboard", "sideboard", Vector2(128, 112))
	prop("ChairL", "noble_chair", Vector2(100, 118))
	prop("ChairR", "noble_chair", Vector2(156, 118))
	var clock := prop("Clock", "noble_clock", Vector2(496, 112))
	talk("ClockTalk", clock, "a1_gallery_clock")
	prop("Armchair", "armchair", Vector2(440, 120))
	var stand := prop("RegisterStand", "noble_side_table", Vector2(296, 124))
	var cand := piece_sprite(rm.get_node("Props/RegisterStand"), "Candlestick", FD + "candlestick.png", Vector2(0, -19))
	cand.name = "Candlestick"
	talk("Register", stand, "a1_gallery_register")
	piece_sprite(n_over, "ChandelierL", FD + "chandelier.png", Vector2(176, 150))
	piece_sprite(n_over, "ChandelierR", FD + "chandelier.png", Vector2(424, 150))
	# Crow and feather (the same spot, one at a time).
	var crow := (load("res://scenes/world/save_crow.tscn") as PackedScene).instantiate()
	crow.name = "SaveCrow"
	crow.position = Vector2(464, 184)
	crow.set("crow_id", "act1_crow")
	crow.set("first_conversation_id", "a1_crow_first")
	crow.set("repeat_pool", PackedStringArray(["a1_crow_repeat_1", "a1_crow_repeat_2", "a1_crow_repeat_3"]))
	crow.set("hidden_flag", "act1.library_solved")
	n_props.add_child(crow)
	crow.owner = rm
	var feather := spot("Feather", S_INTERACT, cell_rect(464, 184, 28, 28), {"conversation_id": "a1_gallery_feather", "visible_flag": "act1.library_solved"})
	var quill := Polygon2D.new()
	quill.color = Color(0.05, 0.05, 0.07)
	quill.polygon = PackedVector2Array([Vector2(-7, 1), Vector2(-2, -3), Vector2(5, -3), Vector2(8, 0), Vector2(2, 2), Vector2(-4, 3)])
	add(feather, quill, "Quill")
	south_exit(2, "act1_passage", "from_gallery")
	spawn_at("from_passage", Vector2(80, 184), "up")
	spawn_at("from_study", Vector2(176, 112), "down")
	spawn_at("from_schoolroom", Vector2(400, 112), "down")
	spawn_at("from_library", Vector2(528, 112), "down")
	finish("gallery")


func _study() -> void:
	var rows := [" ^^^^^^^^ ", "LbbbbbbbbR", "LBBBBBBBBR", "L........R", "L........R", "L........R", " ___ ____ "]
	rows_for(rows)
	begin("study", "Steward's Study", rows, Color(0.85, 0.76, 0.70))
	walls([])
	piece_sprite(n_decor, "Deer", FD + "noble_deer.png", Vector2(64, 72))
	talk("DeerTalk", cell_rect(64, 88, 32, 16), "a1_study_deer")
	piece_sprite(n_decor, "PaintingFlowers", FD + "noble_painting_flowers.png", Vector2(256, 70))
	torch(224, 64, "E")
	# The fireplace sits at x 176 (not 160) so the opening column x 128-160 stays clear.
	var fire := prop("Fireplace", "fireplace", Vector2(176, 110), 2)
	talk("FireplaceTalk", fire, "a1_study_fireplace")
	var flame := Sprite2D.new()
	flame.texture = load(FIRE)
	flame.material = add_mat
	flame.modulate = Color(1, 0.75, 0.4, 0.55)
	flame.hframes = 4
	flame.vframes = 2
	flame.position = Vector2(176, 90)
	flame.set_script(load(S_FRAME))
	add(n_glows, flame, "FireGlow")
	var case := prop("Bookcase", "noble_bookcase_narrow", Vector2(52, 112))
	talk("LedgerTalk", case, "a1_study_ledger")
	var desk := prop("Desk", "noble_desk_letters", Vector2(240, 140))
	talk("Letter", desk, "a1_study_letter")
	prop("DeskChair", "noble_chair", Vector2(240, 158))
	prop("Sofa", "noble_sofa", Vector2(88, 190))
	var chess := prop("Chess", "noble_chess", Vector2(216, 196))
	talk("ChessTalk", chess, "a1_study_chess")
	south_exit(4, "act1_gallery", "from_study")
	spawn_at("from_gallery", Vector2(144, 184), "up")
	finish("study")


func _schoolroom() -> void:
	var rows := [" ^^^^^^^ ", "LbbbbbbbR", "LBBBBBBBR", "LiiiiiiiR", "LiiiiiiiR", "LiiiiiiiR", " ___ ___ "]
	rows_for(rows)
	begin("schoolroom", "Old Schoolroom", rows, Color(0.78, 0.78, 0.84))
	walls([])
	piece_sprite(n_decor, "Window", FD + "arched_window.png", Vector2(208, 80))
	talk("WindowTalk", cell_rect(208, 88, 32, 16), "a1_school_window")
	piece_sprite(n_decor, "PaintingSmall", FD + "painting_small.png", Vector2(96, 70))
	piece_sprite(n_decor, "Banner", FD + "banner_stripe.png", Vector2(256, 92))
	var hearth := prop("Hearth", "fp_hearth", Vector2(56, 112))
	talk("HearthTalk", hearth, "a1_school_hearth")
	var teacher := prop("TeacherDesk", "fp_desk_book", Vector2(144, 124))
	talk("Primer", teacher, "a1_school_primer")
	var left := prop("PupilDeskL", "nightstand", Vector2(96, 170))
	talk("DeskCarving", left, "a1_school_desk_carving")
	prop("PupilDeskR", "nightstand", Vector2(192, 170))
	prop("StoolL", "stool", Vector2(96, 186))
	prop("StoolR", "stool", Vector2(192, 186))
	var shelf := prop("Shelf", "fp_bookcase_low", Vector2(240, 112))
	talk("ShelfTalk", shelf, "a1_school_shelf")
	south_exit(4, "act1_gallery", "from_schoolroom")
	spawn_at("from_gallery", Vector2(144, 184), "up")
	finish("schoolroom")


func _library() -> void:
	var rows := [" ^^^^^^^^^^^^^^ ", "LbbbbbbbbbbbbbbR", "LBBBBBBBBBBBBBBR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", " _______ ______ "]
	rows_for(rows)
	begin("library", "Library", rows, Color(0.80, 0.74, 0.70))
	walls([dc(14), Vector2(400, 432)])
	plain_door("AnnexDoor", 14, 448, "act1_library_annex", "from_library")
	# The hidden doorway behind the east shelf. Its Exit stays off until the rhyme is solved.
	var hidden := Sprite2D.new()
	hidden.texture = load(CASTLE)
	hidden.centered = false
	hidden.offset = Vector2(-16, -49)
	hidden.position = Vector2(416, 96)
	hidden.region_enabled = true
	hidden.region_rect = Rect2(496, 1039, 32, 49)
	hidden.visible = false
	add(n_decor, hidden, "StairDoorway")
	exit_to("StairExit", Rect2(400, 80, 32, 16), "act1_lower_hall", "from_stair", false)
	for s in [["ShelfW", 96.0, "leaf", -6.0, "w"], ["ShelfM", 256.0, "sun", 4.0, "m"], ["ShelfE", 416.0, "moon", 0.0, "e"]]:
		var r := prop(s[0], "noble_bookcase_wide", Vector2(s[1], 112))
		piece_sprite(rm.get_node("Props/" + s[0]), "Book", "%sbook_%s.png" % [UP, s[2]], Vector2(s[3], -20))
		talk(s[0], r, "a1_lib_shelf_" + s[4])
	var n1 := prop("Narrow1", "noble_bookcase_narrow", Vector2(176, 112))
	talk("Narrow1Talk", n1, "a1_lib_narrow_1")
	var n2 := prop("Narrow2", "noble_bookcase_narrow", Vector2(320, 112))
	talk("Narrow2Talk", n2, "a1_lib_narrow_2")
	var table := prop("Table", "noble_long_table", Vector2(256, 200))
	talk("TableTalk", table, "a1_lib_table")
	prop("ChairL", "noble_chair", Vector2(224, 206))
	prop("ChairR", "noble_chair", Vector2(288, 206))
	prop("Armchair", "armchair", Vector2(64, 224))
	for x in [48.0, 464.0]:
		var c := prop("Candelabra%d" % int(x), "candelabra_standing", Vector2(x, 160))
		glow(Vector2(x, 140), "GlowCandelabra%d" % int(x), 18.0, 0.1)
	piece_sprite(n_over, "Chandelier", FD + "chandelier.png", Vector2(256, 170))
	torch(176, 64, "W")
	torch(336, 64, "E")
	south_exit(8, "act1_gallery", "from_library")
	spawn_at("from_gallery", Vector2(272, 248), "up")
	spawn_at("from_annex", Vector2(464, 112), "down")
	spawn_at("from_stair", Vector2(416, 112), "down")
	finish("library")


func _annex() -> void:
	var rows := [" ^^^^^^ ", "LbbbbbbR", "LBBBBBBR", "LnnnnnnR", "LnnnnnnR", "LnnnnnnR", " __ ___ "]
	rows_for(rows)
	begin("library_annex", "Library Annex", rows, Color(0.74, 0.70, 0.70))
	walls([dc(5)])
	var hidden := Sprite2D.new()
	hidden.texture = load(CASTLE)
	hidden.centered = false
	hidden.offset = Vector2(-16, -49)
	hidden.position = Vector2(176, 96)
	hidden.region_enabled = true
	hidden.region_rect = Rect2(592, 1039, 32, 49)
	hidden.visible = false
	add(n_decor, hidden, "NookDoorway")
	exit_to("NookExit", Rect2(160, 80, 32, 16), "act1_bound_nook", "from_annex", false)
	# Shelves sit left of the case so it has room to slide east.
	var empty := prop("EmptyShelf", "house_shelf_empty", Vector2(56, 112))
	talk("EmptyShelfTalk", empty, "a1_annex_shelf")
	prop("Narrow", "noble_bookcase_narrow", Vector2(96, 112))
	prop("LowShelf", "fp_low_shelf", Vector2(128, 112))
	var case := prop("CrookedCase", "noble_bookcase_narrow", Vector2(176, 115))
	var book := piece_sprite(rm.get_node("Props/CrookedCase"), "Book", UP + "book_moon.png", Vector2(2, -22))
	book.modulate = Color(0.6, 0.6, 0.62)
	talk("CrookedCaseTalk", case, "a1_annex_case")
	var stand := prop("ReadingStand", "noble_side_table", Vector2(96, 170))
	var cand := piece_sprite(rm.get_node("Props/ReadingStand"), "Candlestick", FD + "candlestick.png", Vector2(0, -19))
	cand.name = "Candlestick"
	talk("Bookmark", stand, "a1_annex_bookmark")
	torch(80, 64, "W")
	south_exit(3, "act1_library", "from_annex")
	spawn_at("from_library", Vector2(112, 184), "up")
	spawn_at("from_nook", Vector2(176, 112), "down")
	finish("library_annex")


func _nook() -> void:
	var rows := [" ^^^ ", "LbbbR", "LBBBR", "LqqqR", "LqqqR", " _ _ "]
	rows_for(rows)
	begin("bound_nook", "Hidden Nook", rows, Color(0.55, 0.62, 0.70))
	walls([])
	var plinth := prop("Plinth", "shr_plinth", Vector2(80, 124))
	var lamp := piece_sprite(rm.get_node("Props/Plinth"), "Lantern", FD + "lantern.png", Vector2(0, -20))
	lamp.name = "Lantern"
	var bound := Sprite2D.new()
	bound.texture = load(UP + "bound_placeholder.png")  # PLACEHOLDER: the owner will draw the real one over this file
	bound.position = Vector2(0, -34)
	add(rm.get_node("Props/Plinth"), bound, "Bound")
	talk("LanternTalk", plinth, "a1_nook_lantern")
	var teal := Polygon2D.new()
	teal.material = add_mat
	teal.color = Color(0.4, 0.9, 0.8, 0.25)
	teal.position = Vector2(112, 70)
	teal.polygon = PackedVector2Array([Vector2(-14, 0), Vector2(-10, -10), Vector2(0, -14), Vector2(10, -10), Vector2(14, 0), Vector2(10, 10), Vector2(0, 14), Vector2(-10, 10)])
	teal.visible = false
	add(n_glows, teal, "TealGlow")
	south_exit(2, "act1_library_annex", "from_nook")
	spawn_at("from_annex", Vector2(80, 152), "up")
	finish("bound_nook")
