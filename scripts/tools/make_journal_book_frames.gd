extends SceneTree
## Builds the journal book's animation strips from the owner's reference GIFs (already decoded to PNGs by
## decode_journal_gifs.ps1). The GIFs show the pack's book on its desk at 2x with a preview banner; this
## halves them, cuts out the desk (pixels that match Book Desk/1.png become transparent, specks are dropped)
## and writes one horizontal strip per animation to assets/journal/book/. Re-run only if the reference changes.
## Run: <godot> --path . --headless --script scripts/tools/make_journal_book_frames.gd -- <decoded folder>
## Then run flatten_journal_book_frames.gd (removes the faint rectangle baked into the GIFs' paper).

const DESK := "res://assets/Humble Gift - Paper UI System v1.1/Sprites/Book Desk/1.png"
const OUT := "res://assets/journal/book/"
const GIF_OFFSET := Vector2i(232, 352) # where the 768x560 desk starts inside a 1998x1694 GIF frame
const CROP := Rect2i(48, 0, 672, 496) # the part of the desk image that holds the book, in every frame
const TOL := 0.12
const MIN_BLOB := 600
const ANIMS := {"journal_open": ["JOURNAL_OPEN", 7], "page_flip_1": ["PAGE_FLIP_1", 8],
	"page_flip_2": ["PAGE_FLIP_2", 8], "page_flip_3": ["PAGE_FLIP_3", 9]}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var dir: String = args[0] if args.size() > 0 else OS.get_environment("TEMP") + "/journal_gifs"
	var desk := Image.load_from_file(ProjectSettings.globalize_path(DESK))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var w := CROP.size.x
	var h := CROP.size.y
	for key in ANIMS:
		var n: int = ANIMS[key][1]
		var strip := Image.create(w * n, h, false, Image.FORMAT_RGBA8)
		for i in n:
			var src := Image.load_from_file("%s/%s_%d.png" % [dir, ANIMS[key][0], i])
			src.convert(Image.FORMAT_RGBA8)
			var on := PackedByteArray()
			on.resize(w * h)
			for y in h:
				for x in w:
					var c := src.get_pixel(GIF_OFFSET.x + (CROP.position.x + x) * 2, GIF_OFFSET.y + (CROP.position.y + y) * 2)
					var d := desk.get_pixel(CROP.position.x + x, CROP.position.y + y)
					on[y * w + x] = 1 if absf(c.r - d.r) + absf(c.g - d.g) + absf(c.b - d.b) >= TOL else 0
			_drop_specks(on, w, h)
			var frame := Image.create(w, h, false, Image.FORMAT_RGBA8)
			for y in h:
				for x in w:
					if on[y * w + x] == 1:
						var c := src.get_pixel(GIF_OFFSET.x + (CROP.position.x + x) * 2, GIF_OFFSET.y + (CROP.position.y + y) * 2)
						frame.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
			strip.blit_rect(frame, Rect2i(0, 0, w, h), Vector2i(i * w, 0))
		strip.save_png(ProjectSettings.globalize_path(OUT + key + ".png"))
		print("wrote ", key)
	quit()


## Clears connected groups of "on" pixels smaller than MIN_BLOB (desk texture noise next to the book).
func _drop_specks(on: PackedByteArray, w: int, h: int) -> void:
	var seen := PackedByteArray()
	seen.resize(w * h)
	for start in w * h:
		if on[start] == 0 or seen[start] == 1:
			continue
		var blob := PackedInt32Array([start])
		seen[start] = 1
		var k := 0
		while k < blob.size():
			var p := blob[k]
			k += 1
			var px := p % w
			var py := p / w
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var nx := px + dx
					var ny := py + dy
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					var q := ny * w + nx
					if on[q] == 1 and seen[q] == 0:
						seen[q] = 1
						blob.append(q)
		if blob.size() < MIN_BLOB:
			for p in blob:
				on[p] = 0
