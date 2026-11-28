extends SceneTree
## Generates the two PLACEHOLDER pictures the lower rooms need (original work, no third-party art):
##   assets/act1/lower/crypt1_carving.png  64x36, worn grey-teal glyph rows cut into a stone panel
##   assets/act1/lower/charcoal.png        6x2, a stick of charcoal
## Run: <godot> --path . --headless --script scripts/tools/make_crypt_carving.gd
## The owner will draw the real carving later; these are flagged PLACEHOLDER in NOTICE.md.

const OUT := "res://assets/act1/lower/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_carving()
	_charcoal()
	quit()


func _carving() -> void:
	var img := Image.create(64, 36, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var stone := Color(0.30, 0.34, 0.37)
	var dark := Color(0.12, 0.16, 0.19)
	var rim := Color(0.40, 0.45, 0.47)
	img.fill(Color(0, 0, 0, 0))
	for y in range(1, 35):
		for x in range(1, 63):
			var n := rng.randf() * 0.05
			img.set_pixel(x, y, Color(stone.r + n, stone.g + n, stone.b + n))
	for x in range(1, 63):
		img.set_pixel(x, 1, rim)
		img.set_pixel(x, 34, dark)
	for y in range(1, 35):
		img.set_pixel(1, y, rim)
		img.set_pixel(62, y, dark)
	# Three rows of small marks; the middle row holds one larger glyph that curls back into itself.
	for row in 3:
		var y0 := 5 + row * 11
		for g in 7:
			var x0 := 6 + g * 8
			if row == 1 and g == 3:
				_curl(img, 32, 18, dark)
				continue
			if row == 1 and g >= 2 and g <= 4:
				continue
			_mark(img, x0, y0, rng, dark)
	# Wear: pits and chipped marks.
	for i in 90:
		var px := rng.randi_range(2, 61)
		var py := rng.randi_range(2, 33)
		var c := img.get_pixel(px, py)
		img.set_pixel(px, py, c.lerp(stone, 0.7))
	img.save_png(ProjectSettings.globalize_path(OUT + "crypt1_carving.png"))


func _mark(img: Image, x0: int, y0: int, rng: RandomNumberGenerator, c: Color) -> void:
	var stem := rng.randi_range(5, 8)
	for y in stem:
		img.set_pixel(x0 + 2, y0 + y, c)
	var kind := rng.randi_range(0, 3)
	if kind == 0:
		for x in 4:
			img.set_pixel(x0 + x, y0, c)
	elif kind == 1:
		for x in 4:
			img.set_pixel(x0 + x, y0 + stem - 1, c)
		img.set_pixel(x0, y0 + 2, c)
	elif kind == 2:
		img.set_pixel(x0 + 1, y0 + 1, c)
		img.set_pixel(x0 + 3, y0 + 2, c)
		img.set_pixel(x0 + 4, y0 + 3, c)
	else:
		img.set_pixel(x0, y0 + 1, c)
		img.set_pixel(x0 + 1, y0, c)
		img.set_pixel(x0 + 3, y0 + 1, c)
		img.set_pixel(x0 + 4, y0 + 2, c)


func _curl(img: Image, cx: int, cy: int, c: Color) -> void:
	for i in 40:
		var t := i / 40.0 * TAU * 1.6
		var r := 7.0 - t * 0.9
		if r < 1.0:
			break
		img.set_pixel(cx + int(round(cos(t) * r)), cy + int(round(sin(t) * r)), c)
	for y in range(cy - 9, cy - 1):
		img.set_pixel(cx - 1, y, c)


func _charcoal() -> void:
	var img := Image.create(6, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in 6:
		img.set_pixel(x, 0, Color(0.14, 0.13, 0.14))
		img.set_pixel(x, 1, Color(0.06, 0.06, 0.07))
	img.set_pixel(5, 0, Color(0.3, 0.3, 0.32))
	img.save_png(ProjectSettings.globalize_path(OUT + "charcoal.png"))
