extends SceneTree
## Builds assets/hall_arch.png: the dark stone arch over the entrance hall's staircase.
## 80x112 px. A round arch (inner radius 32, stone ring 8 thick) with straight jambs down to the stair
## foot. The inside is the dark void of the castle atlas and fades out towards the bottom so the stairs
## underneath seem to climb into darkness. The stone is drawn in the atlas' own stone colours.
## Run: <godot> --path . --headless --script scripts/tools/make_hall_arch.gd

const OUT := "res://assets/hall_arch.png"
const W := 80
const H := 112
const CX := 40.0
const SPRING := 40  # y where the round top ends and the jambs begin
const R_IN := 32.0
const R_OUT := 40.0
const VOID := Color(0.0314, 0.0549, 0.0863)
const OUTLINE := Color(0.1137, 0.1059, 0.1059)
const STONE_A := Color(0.3686, 0.3098, 0.2588)
const STONE_B := Color(0.3216, 0.2706, 0.2275)
const LIGHT := Color("948271")
const FADE_FROM := 48
const FADE_BANDS := [1.0, 0.8, 0.6, 0.4, 0.2]
const FADE_BAND_H := 6


func _init() -> void:
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in H:
		for x in W:
			var px := _pixel(x, y)
			if px.a > 0.0:
				img.set_pixel(x, y, px)
	img.save_png(ProjectSettings.globalize_path(OUT))
	print("saved ", OUT)
	quit()


func _pixel(x: int, y: int) -> Color:
	var fx := x + 0.5 - CX
	if y < SPRING:
		var fy := y + 0.5 - float(SPRING)
		var d := sqrt(fx * fx + fy * fy)
		if d > R_OUT:
			return Color(0, 0, 0, 0)
		if d < R_IN:
			return VOID
		return _ring_stone(fx, fy, d)
	# jambs and the void between them
	if x < 8 or x >= W - 8:
		return _jamb_stone(x, y)
	if y < FADE_FROM:
		return VOID
	var band := (y - FADE_FROM) / FADE_BAND_H
	if band >= FADE_BANDS.size():
		return Color(0, 0, 0, 0)
	return Color(VOID.r, VOID.g, VOID.b, FADE_BANDS[band])


func _ring_stone(fx: float, fy: float, d: float) -> Color:
	# angle measured from straight up, 0 at the keystone's centre; joints every 15 degrees.
	var ang := rad_to_deg(atan2(fx, -fy))
	var block := int(floor((ang + 7.5) / 15.0))
	var into := fmod(ang + 7.5 + 360.0, 15.0)
	var arc_px := into / 180.0 * PI * d
	if d >= R_OUT - 1.0 or d < R_IN + 1.0 or arc_px < 1.0:
		return OUTLINE
	if d < R_IN + 2.0:
		return LIGHT
	return STONE_A if (block % 2 == 0) else STONE_B


func _jamb_stone(x: int, y: int) -> Color:
	var lx := x if x < 8 else W - 1 - x  # 0 = outer edge, 7 = inner edge
	if lx == 0 or lx == 7:
		return OUTLINE
	if lx == 6:
		return LIGHT
	var row := (y - SPRING) % 12
	if row == 0 or (y - SPRING) < 0:
		return OUTLINE
	var course := (y - SPRING) / 12
	return STONE_A if course % 2 == 0 else STONE_B
