extends SceneTree
## Builds assets/furniture_derived/*.png: the pieces for Maren's room, cut from the two furniture
## sheets, recoloured to the room's warm dark wood and resized (nearest-neighbour, so pixels stay
## crisp) to sit right next to the 48x48 character frames (Maren is about 25 px tall).
##  - House Objects 1 Revised (Janna, CC0) is drawn for a 32 px tall person: scaled by 0.75.
##  - GothicFurnitureSprites48x48 (licence unknown) is drawn bigger: scaled by 0.5, its purple and
##    black wood re-mapped onto the brown wood ramp; red upholstery and gold stay as they are.
## Run: <godot> --path . --headless --script scripts/tools/make_furniture_derived.gd

const HOUSE := "res://assets/ALL FURNITURE ASSETS/House Objects 1 Revised.png"
const GOTHIC := "res://assets/ALL FURNITURE ASSETS/GothicFurnitureSprites48x48.png"
const DECOR := "res://assets/RPG_Buildings_CASTLE_v1.0/castle_decoratives.png"
const NOBLE := "res://assets/ALL FURNITURE ASSETS/furniturefornobles_mv_mz.png"
const FP1 := "res://assets/ALL FURNITURE ASSETS/Furniture Pack/Sheets/furniture-24x24-5x4-sheet.png"
const FP2 := "res://assets/ALL FURNITURE ASSETS/Furniture Pack/Sheets/furniture-2-24x24-5x5-sheet.png"
const SHR := "res://assets/ALL FURNITURE ASSETS/Furniture Pack/Sheets/shrines-altars-24x24-5x4-sheet.png"
const ROCKS := "res://assets/RPGFW_Set1_v1.0/_PNG/rocks_no_shadows.png"
const OUT_DIR := "res://assets/furniture_derived/"

## Brown wood ramp (dark -> light) taken from the House Objects wood and the room's shelf/door.
const WOOD_DARK := Color("1f1514")
const WOOD_MID := Color("5a443a")
const WOOD_LIGHT := Color("9a7556")

## [output name, sheet, source region, scale, treatment]
const PIECES := [
	["bed", HOUSE, Rect2i(160, 128, 32, 64), 0.75, "bed"],
	["nightstand", HOUSE, Rect2i(64, 128, 32, 32), 0.75, ""],
	["desk", HOUSE, Rect2i(64, 80, 64, 48), 0.75, ""],
	["stool", HOUSE, Rect2i(96, 130, 32, 30), 0.75, ""],
	["bookshelf", HOUSE, Rect2i(64, 0, 64, 64), 0.75, "books"],
	["wardrobe", GOTHIC, Rect2i(432, 213, 48, 75), 0.5, "wood"],
	["commode", GOTHIC, Rect2i(543, 529, 66, 47), 0.5, "wood"],
	["armchair", GOTHIC, Rect2i(584, 386, 32, 48), 0.5, "wood"],
	["candelabra_standing", GOTHIC, Rect2i(637, 677, 21, 40), 0.5, "wood"],
	["candelabra_gold", GOTHIC, Rect2i(686, 579, 21, 37), 0.5, ""],
	["washbowl", DECOR, Rect2i(7, 72, 16, 16), 0.75, ""],
	# --- Act 1 pieces (see docs/plans/act1-first-version.md section 3.2). Regions were measured with an
	# alpha bounding-box scan of each sheet (the "eye" ones were re-measured this way too).
	["organ", GOTHIC, Rect2i(248, 655, 129, 110), 0.5, "neutral"],
	["stained_glass_a", GOTHIC, Rect2i(481, 674, 47, 82), 0.5, ""],
	["stained_glass_b", GOTHIC, Rect2i(529, 674, 47, 82), 0.5, ""],
	["stained_glass_c", GOTHIC, Rect2i(577, 674, 47, 82), 0.5, ""],
	["gargoyle", GOTHIC, Rect2i(307, 265, 58, 118), 0.5, "neutral"],
	["ankh", GOTHIC, Rect2i(581, 586, 38, 83), 0.5, "neutral"],
	["order_altar", GOTHIC, Rect2i(645, 624, 104, 46), 0.5, ""],
	["curtain_window", GOTHIC, Rect2i(4, 195, 89, 91), 0.5, ""],
	["arched_window", GOTHIC, Rect2i(485, 546, 38, 54), 0.5, "neutral"],
	["sideboard", GOTHIC, Rect2i(386, 318, 92, 65), 0.5, "wood"],
	["fireplace", GOTHIC, Rect2i(200, 336, 80, 131), 0.5, "neutral"],
	["sconce", GOTHIC, Rect2i(628, 388, 41, 42), 0.5, ""],
	["chandelier", GOTHIC, Rect2i(685, 493, 70, 67), 0.5, ""],
	["chair_red", GOTHIC, Rect2i(445, 390, 26, 42), 0.5, "wood"],
	["painting_land", GOTHIC, Rect2i(245, 581, 86, 37), 0.5, ""],
	["painting_small", GOTHIC, Rect2i(344, 584, 32, 32), 0.5, ""],
	["banner_red", GOTHIC, Rect2i(55, 586, 34, 83), 0.5, ""],
	["banner_stripe", GOTHIC, Rect2i(7, 586, 34, 83), 0.5, ""],
	["pew", GOTHIC, Rect2i(0, 684, 48, 30), 0.5, "wood"],
	["vestment_curtain", GOTHIC, Rect2i(384, 96, 48, 96), 0.5, ""],
	["dresser_books", GOTHIC, Rect2i(433, 599, 46, 69), 0.5, "wood"],
	["noble_bookcase_wide", NOBLE, Rect2i(0, 336, 96, 96), 0.5, "noble"],
	["noble_bookcase_narrow", NOBLE, Rect2i(96, 336, 48, 96), 0.5, "noble"],
	["noble_clock", NOBLE, Rect2i(100, 245, 40, 86), 0.5, "noble"],
	["noble_desk_letters", NOBLE, Rect2i(243, 32, 90, 64), 0.5, "noble"],
	["noble_long_table", NOBLE, Rect2i(51, 15, 90, 52), 0.5, "noble"],
	["noble_sofa", NOBLE, Rect2i(9, 96, 78, 48), 0.5, "noble_keep"],
	["noble_chair", NOBLE, Rect2i(107, 96, 26, 48), 0.5, "noble"],
	["noble_chess", NOBLE, Rect2i(195, 97, 43, 46), 0.5, "noble"],
	["noble_side_table", NOBLE, Rect2i(297, 98, 32, 42), 0.5, "noble"],
	["noble_portrait_lady", NOBLE, Rect2i(102, 461, 36, 43), 0.5, ""],
	["noble_deer", NOBLE, Rect2i(21, 439, 55, 57), 0.5, ""],
	["noble_painting_flowers", NOBLE, Rect2i(146, 447, 43, 33), 0.5, ""],
	["house_shelf_slats", HOUSE, Rect2i(128, 80, 64, 48), 0.75, ""],
	["house_shelf_empty", HOUSE, Rect2i(128, 0, 64, 64), 0.75, ""],
	["house_chest_arch", HOUSE, Rect2i(0, 139, 32, 53), 0.75, ""],
	["house_long_dresser", HOUSE, Rect2i(64, 160, 64, 32), 0.75, ""],
	["fp_hearth", FP1, Rect2i(24, 24, 24, 24), 1.0, ""],
	["fp_desk_book", FP1, Rect2i(24, 72, 24, 24), 1.0, ""],
	["fp_low_shelf", FP1, Rect2i(48, 72, 24, 24), 1.0, ""],
	["fp_bookcase_low", FP1, Rect2i(0, 0, 24, 24), 1.0, ""],
	["fp_banner_dove", FP2, Rect2i(48, 0, 24, 24), 1.0, ""],
	["fp_banner_green", FP2, Rect2i(48, 24, 24, 24), 1.0, ""],
	["fp_candle_white", FP2, Rect2i(96, 72, 24, 24), 1.0, ""],
	["fp_candle_violet", FP2, Rect2i(96, 96, 24, 24), 1.0, ""],
	["fp_tombstone", FP2, Rect2i(48, 96, 24, 24), 1.0, "neutral"],
	["shr_plinth", SHR, Rect2i(0, 0, 24, 24), 1.0, ""],
	["shr_altar_glyph", SHR, Rect2i(72, 0, 24, 24), 1.0, ""],
	["shr_table_red", SHR, Rect2i(0, 72, 24, 24), 1.0, ""],
	["shr_table_green", SHR, Rect2i(72, 72, 24, 24), 1.0, ""],
	["shr_pillar_a", SHR, Rect2i(24, 48, 24, 24), 1.0, ""],
	["shr_pillar_b", SHR, Rect2i(48, 48, 24, 24), 1.0, ""],
	["fallen_stone", ROCKS, Rect2i(774, 73, 20, 18), 1.0, "neutral"],
	["lantern", DECOR, Rect2i(458, 256, 11, 31), 1.0, ""],
	["candlestick", DECOR, Rect2i(43, 81, 8, 15), 1.0, ""],
]

## Stone ramp (dark -> light) for the "neutral" treatment: grey-brown, no purple.
const STONE_DARK := Color("1c1a19")
const STONE_MID := Color("4b4541")
const STONE_LIGHT := Color("8c837a")

## Shelf compartments of the bookshelf (native pixels, relative to its region): x range, the row
## the books stand on, and the row of the shelf above them.
const SHELVES := [[5, 58, 25, 20], [5, 58, 38, 33], [5, 58, 54, 48]]
const BOOK_COLORS := [Color("5a1a1c"), Color("3a2a24"), Color("6b4a2a"), Color("2c3a30"), Color("7a6a4c"), Color("4a2a3a")]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var sheets := {}
	for p in PIECES:
		if not sheets.has(p[1]):
			sheets[p[1]] = Image.load_from_file(ProjectSettings.globalize_path(p[1]))
			sheets[p[1]].convert(Image.FORMAT_RGBA8)
		var img: Image = sheets[p[1]].get_region(p[2])
		match p[4]:
			"wood":
				_to_wood(img)
			"neutral":
				_to_neutral(img)
			"noble_keep":
				_to_noble(img, false)
			"noble":
				_to_noble(img)
			"bed":
				_to_red_bed(img)
			"books":
				_add_books(img)
		var f: float = p[3]
		img.resize(roundi(img.get_width() * f), roundi(img.get_height() * f), Image.INTERPOLATE_NEAREST)
		img.save_png(ProjectSettings.globalize_path(OUT_DIR + p[0] + ".png"))
		print("saved ", p[0], " ", img.get_size())
	quit()


func _ramp(t: float) -> Color:
	t = clampf(t, 0.0, 1.0)
	return WOOD_DARK.lerp(WOOD_MID, t * 2.0) if t < 0.5 else WOOD_MID.lerp(WOOD_LIGHT, (t - 0.5) * 2.0)


## Purple, black and grey wood becomes brown by its brightness; red cloth and gold are kept.
func _to_wood(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.1:
				continue
			var red: bool = c.s > 0.4 and (c.h < 0.05 or c.h > 0.93)
			var gold: bool = c.s > 0.35 and c.h > 0.08 and c.h < 0.18
			if red:
				img.set_pixel(x, y, Color.from_hsv(c.h, c.s, c.v * 0.85, c.a))
			elif not gold:
				var t := clampf((c.get_luminance() - 0.04) / 0.26, 0.0, 1.0)
				var w := _ramp(t)
				w.a = c.a
				img.set_pixel(x, y, w)


## Purple, black and grey become a neutral grey-brown stone ramp by brightness. Red, gold, teal and
## green are kept as drawn.
func _to_neutral(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.1:
				continue
			var red: bool = c.s > 0.4 and (c.h < 0.05 or c.h > 0.93)
			var gold: bool = c.s > 0.35 and c.h > 0.08 and c.h < 0.18
			var green_teal: bool = c.s > 0.3 and c.h > 0.28 and c.h < 0.55 and c.v > 0.15
			if not (red or gold or green_teal):
				var t := clampf((c.get_luminance() - 0.04) / 0.3, 0.0, 1.0)
				var w: Color = STONE_DARK.lerp(STONE_MID, t * 2.0) if t < 0.5 else STONE_MID.lerp(STONE_LIGHT, (t - 0.5) * 2.0)
				w.a = c.a
				img.set_pixel(x, y, w)


## The Nobles sheet's pinkish-red wood becomes the brown wood ramp (by brightness); gold trim and
## purple cloth stay. The sheet's baked half-transparent black floor shadow is removed, because Act 1
## rooms draw their own soft shadows on the Floor layer. "noble_keep" does the shadow only (upholstery).
func _to_noble(img: Image, recolour := true) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.1:
				continue
			if c.r < 0.02 and c.g < 0.02 and c.b < 0.02 and c.a < 0.9:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var pink: bool = (c.h >= 0.93 or c.h <= 0.03) and c.s >= 0.3
			if recolour and pink:
				var w := _ramp(clampf((c.get_luminance() - 0.03) / 0.4, 0.0, 1.0))
				w.a = c.a
				img.set_pixel(x, y, w)


## Blue blanket -> the rug's dark red; white sheets -> a warm linen.
func _to_red_bed(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.1:
				continue
			if c.b > c.r + 0.12:
				img.set_pixel(x, y, Color.from_hsv(0.985, minf(c.s + 0.05, 0.85), c.v * 0.72, c.a))
			elif c.s < 0.15 and c.v > 0.7:
				img.set_pixel(x, y, Color(c.r * 0.92, c.g * 0.86, c.b * 0.76, c.a))


## Fills the empty shelves with a row of spines (fixed seed, so the result is stable).
func _add_books(img: Image) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for s in SHELVES:
		var x: int = s[0]
		while x < s[1] - 3:
			if rng.randf() < 0.18:
				x += rng.randi_range(2, 4)
				continue
			var w := rng.randi_range(2, 3)
			var h := rng.randi_range(4, 6)
			var col: Color = BOOK_COLORS[rng.randi() % BOOK_COLORS.size()]
			for dx in w:
				for dy in h:
					var py: int = s[2] - dy
					if py <= s[3]:
						continue
					var shade := 0.78 if dx == w - 1 else 1.0
					img.set_pixel(x + dx, py, Color(col.r * shade, col.g * shade, col.b * shade, 1.0))
			x += w
