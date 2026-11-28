extends SceneTree
## The owner's reference GIFs have a faint darker rectangle baked into the paper (their paper is #e6d8bc
## inside it and #ecddc0 outside). This flattens every near-#e6d8bc pixel of the strips in
## assets/journal/book/ to the pack's real paper colour so the open book is uniform. Run it after
## make_journal_book_frames.gd (it is safe to run more than once).
## Run: <godot> --path . --headless --script scripts/tools/flatten_journal_book_frames.gd

const DIR := "res://assets/journal/book/"
const FROM := Color8(0xe6, 0xd8, 0xbc)
const TO := Color8(0xec, 0xdd, 0xc0)
const TOL := 3.0 / 255.0


func _init() -> void:
	for key in ["journal_open", "page_flip_1", "page_flip_2", "page_flip_3"]:
		var path := ProjectSettings.globalize_path(DIR + key + ".png")
		var img := Image.load_from_file(path)
		img.convert(Image.FORMAT_RGBA8)
		var changed := 0
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.99 and absf(c.r - FROM.r) <= TOL and absf(c.g - FROM.g) <= TOL and absf(c.b - FROM.b) <= TOL:
					img.set_pixel(x, y, TO)
					changed += 1
		img.save_png(path)
		print(key, ": ", changed, " pixels flattened")
	quit()
