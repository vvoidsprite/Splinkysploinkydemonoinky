extends SceneTree
## Makes assets/castle_wing_low.png: the castle's lower wing with the tall ledged window replaced by a copy of
## the short arched one next to it, so every window on that wall matches. Run:
## <godot> --path . --headless --script scripts/tools/make_castle_wing_low.gd

func _initialize() -> void:
	var sheet: Image = load("res://assets/RPG_Buildings_CASTLE_v1.0/castle_outside.png").get_image()
	var wing := sheet.get_region(Rect2i(0, 480, 144, 110))
	wing.convert(Image.FORMAT_RGBA8)
	var base := wing.duplicate() as Image
	wing.blit_rect(base, Rect2i(0, 0, 56, 38), Vector2i(68, 0))     # plain brick over the top of the tall window
	wing.blit_rect(base, Rect2i(0, 38, 64, 72), Vector2i(62, 38))   # the short arch (with its wall) over the rest
	wing.save_png("res://assets/castle_wing_low.png")
	print("make_castle_wing_low: done")
	quit()
