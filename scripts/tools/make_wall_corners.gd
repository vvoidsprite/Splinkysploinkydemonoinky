extends SceneTree
## Builds assets/castle_wall_corners.png: the four mitred room corners (TL, TR, BL, BR), each a
## 32x32 cell, made only from pixels of the castle interior atlas.
## The atlas has frame corners, but only the kind where the band sits inside the light line.
## A room wants the opposite: void outside, a band, then the light line facing the room. So each
## corner joins the room's own wall pieces (top '^', bottom '_', left 'L', right 'R') with a
## diagonal mitre from the band's outer corner to the point where the two light lines meet.
## Run: <godot> --path . --headless --script scripts/tools/make_wall_corners.gd

const ATLAS := "res://assets/RPG_Buildings_CASTLE_v1.0/castle_interriors.png"
const OUT := "res://assets/castle_wall_corners.png"
const CELL := 32
const LIGHT := Color("948271")
## Wall pieces as atlas tile coordinates.
const TOP := Vector2i(2, 4)
const BOTTOM := Vector2i(2, 0)
const LEFT := Vector2i(4, 2)
const RIGHT := Vector2i(0, 2)


func _init() -> void:
	var atlas := Image.load_from_file(ProjectSettings.globalize_path(ATLAS))
	var out := Image.create(CELL * 4, CELL, false, Image.FORMAT_RGBA8)
	var corners := [[TOP, LEFT, true, true], [TOP, RIGHT, false, true], [BOTTOM, LEFT, true, false], [BOTTOM, RIGHT, false, false]]
	for i in 4:
		var c: Array = corners[i]
		_corner(atlas, out, i * CELL, c[0], c[1], c[2], c[3])
	out.save_png(ProjectSettings.globalize_path(OUT))
	print("saved ", OUT)
	quit()


func _is_void(img: Image, tile: Vector2i, x: int, y: int, void_color: Color) -> bool:
	return img.get_pixel(tile.x * CELL + x, tile.y * CELL + y).is_equal_approx(void_color)


## horiz = the wall along the top or bottom edge, vert = the wall down the left or right edge.
## west/north say which corner this is, so the mitre faces the right way.
func _corner(atlas: Image, out: Image, ox: int, horiz: Vector2i, vert: Vector2i, west: bool, north: bool) -> void:
	var void_color := atlas.get_pixel(horiz.x * CELL, horiz.y * CELL + (0 if north else CELL - 1))
	if north:
		void_color = atlas.get_pixel(horiz.x * CELL, horiz.y * CELL)
	else:
		void_color = atlas.get_pixel(horiz.x * CELL, horiz.y * CELL + CELL - 1)
	# the band's rows (in the horizontal piece) and columns (in the vertical piece)
	var rows := []
	var light_row := -1
	for y in CELL:
		var p := atlas.get_pixel(horiz.x * CELL + 16, horiz.y * CELL + y)
		if not p.is_equal_approx(void_color):
			rows.append(y)
		if p.is_equal_approx(LIGHT):
			light_row = y
	var cols := []
	var light_col := -1
	for x in CELL:
		var p := atlas.get_pixel(vert.x * CELL + x, vert.y * CELL + 16)
		if not p.is_equal_approx(void_color):
			cols.append(x)
		if p.is_equal_approx(LIGHT):
			light_col = x
	var outer := Vector2(cols[0] if west else cols[cols.size() - 1], rows[0] if north else rows[rows.size() - 1])
	var inner := Vector2(light_col, light_row)
	var d := inner - outer
	var along := 1.0 if west else -1.0  # which way the horizontal wall carries on
	var h_side := signf(-d.y * along)
	for x in CELL:
		for y in CELL:
			var px := Color(void_color)
			if cols.has(x) and rows.has(y):
				var cross := d.x * (y - outer.y) - d.y * (x - outer.x)
				var use_h := cross * h_side >= 0.0
				if use_h:
					px = atlas.get_pixel(horiz.x * CELL + x, horiz.y * CELL + y)
				else:
					px = atlas.get_pixel(vert.x * CELL + x, vert.y * CELL + y)
			out.set_pixel(ox + x, y, px)
