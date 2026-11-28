extends SceneTree
## Draws assets/portraits/placeholder.png: a black-outline head-and-shoulders silhouette
## (hair, face oval, neck, shoulders), transparent inside. 128x160.
## Run: <godot> --path . --headless --script scripts/tools/make_portrait_placeholder.gd

const OUT := "res://assets/portraits/placeholder.png"
const W := 128
const H := 160
const INK := Color(0, 0, 0, 1)

var img: Image


func _init() -> void:
	img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var c := 64.0
	# hair: arch over the head, falling down both sides
	_arc(Vector2(c, 62), 42, 48, PI, TAU)
	_line(Vector2(c - 42, 62), Vector2(c - 44, 112))
	_line(Vector2(c + 42, 62), Vector2(c + 44, 112))
	_line(Vector2(c - 44, 112), Vector2(c - 36, 118))
	_line(Vector2(c + 44, 112), Vector2(c + 36, 118))
	# face oval
	_arc(Vector2(c, 70), 27, 34, 0, TAU)
	# neck
	_line(Vector2(c - 11, 100), Vector2(c - 11, 122))
	_line(Vector2(c + 11, 100), Vector2(c + 11, 122))
	# shoulders: from the neck sloping out to the bottom corners
	_curve(Vector2(c - 11, 122), Vector2(c - 26, 126), Vector2(c - 50, 132), Vector2(c - 58, 159))
	_curve(Vector2(c + 11, 122), Vector2(c + 26, 126), Vector2(c + 50, 132), Vector2(c + 58, 159))
	img.save_png(ProjectSettings.globalize_path(OUT))
	print("saved ", OUT)
	quit()


func _dot(p: Vector2) -> void:
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var x := int(round(p.x)) + dx
			var y := int(round(p.y)) + dy
			if x >= 0 and x < W and y >= 0 and y < H:
				img.set_pixel(x, y, INK)


func _line(a: Vector2, b: Vector2) -> void:
	var n := int(a.distance_to(b)) * 2 + 1
	for i in n + 1:
		_dot(a.lerp(b, float(i) / n))


func _arc(ctr: Vector2, rx: float, ry: float, a0: float, a1: float) -> void:
	var n := 400
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		_dot(ctr + Vector2(cos(a) * rx, sin(a) * ry))


func _curve(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2) -> void:
	for i in 201:
		var t := float(i) / 200.0
		_dot(_bez(p0, p1, p2, p3, t))


func _bez(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return p0 * u * u * u + p1 * 3.0 * u * u * t + p2 * 3.0 * u * t * t + p3 * t * t * t
