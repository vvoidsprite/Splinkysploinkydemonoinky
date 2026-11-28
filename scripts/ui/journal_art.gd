extends RefCounted
## Where the journal book's art lives (Humble Pixel "Paper UI System") and where its parts sit on the
## 640x360 screen. Change numbers here (never in the scene) to adjust or reskin the book.
## The book animations are strips of frames in assets/journal/book/ (built from the owner's reference
## GIFs by scripts/tools/make_journal_book_frames.gd): "journal_open" and "page_flip_1..3".
## Preload it; it has no class_name on purpose.

const PACK := "res://assets/Humble Gift - Paper UI System v1.1/Sprites/"
const DESK := PACK + "Book Desk/1.png"
const DESK_SIZE := Vector2(768, 560)

const STRIP_DIR := "res://assets/journal/book/"
## Every frame of every strip is this big (source pixels); the strips are laid out left to right.
const FRAME_SIZE := Vector2i(672, 496)
const SCALE := 0.8
## Top-left of a frame on the screen. Chosen so the open book is centred on the 640x360 screen.
const FRAME_POS := Vector2(51, -34)
const STATIC_STRIP := "journal_open"
## The resting frame: the open book the entry text sits on.
const STATIC_FRAME := 0

## Frames per strip, and the steps each animation plays: [frame index, seconds] (the GIFs' timings).
## "reveal" is the first step on which the page text may show again (the page has landed).
const STRIP_FRAMES := {"journal_open": 7, "page_flip_1": 8, "page_flip_2": 8, "page_flip_3": 9}
const ANIMS := {
	# The reference GIF closes then reopens; opening plays its second half, from closed to open.
	"open": {"strip": "journal_open", "reveal": 99,
		"steps": [[3, 0.1], [4, 0.3], [5, 0.1], [6, 0.1], [0, 0.3]]},
	"flip_1": {"strip": "page_flip_1", "reveal": 6,
		"steps": [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.2]]},
	"flip_2": {"strip": "page_flip_2", "reveal": 6,
		"steps": [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.2]]},
	"flip_3": {"strip": "page_flip_3", "reveal": 5,
		"steps": [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1], [8, 0.2]]},
}
## Page flips cycle through these, one per flip.
const FLIP_ORDER := ["flip_1", "flip_2", "flip_3"]

## Text areas on the two pages, in screen pixels.
const LEFT_PAGE := Rect2(77, 44, 226, 262)
const RIGHT_PAGE := Rect2(337, 44, 226, 262)
const PAGE_PAD := 6

const FONT_TITLE := 16
const FONT_PAGE := 12
const FONT_NOTE := 12
const FONT_NUM := 16
const COL_INK := Color("#3a2f2c")
const COL_INK_SOFT := Color("#7a6a5c")

const DialogueStyle := preload("res://scripts/ui/dialogue_style.gd")

static var _cache := {}


## The journal font (Darinia, the same crisp pixel font as the dialogue box).
static func font() -> Font:
	return DialogueStyle.font()


## Loads a picture. Uses the imported resource when there is one; otherwise reads the file straight
## from disk (tests, or before the editor has imported it). Null if there is no such file.
static func texture(path: String) -> Texture2D:
	if path == "":
		return null
	if _cache.has(path):
		return _cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	if tex == null and FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	if tex != null:
		_cache[path] = tex
	return tex


## One frame of a strip ("journal_open", "page_flip_1"...). Null if the strip or index is wrong.
static func frame(strip: String, index: int) -> AtlasTexture:
	if not STRIP_FRAMES.has(strip) or index < 0 or index >= int(STRIP_FRAMES[strip]):
		return null
	var sheet := texture(STRIP_DIR + strip + ".png")
	if sheet == null:
		return null
	var a := AtlasTexture.new()
	a.atlas = sheet
	a.region = Rect2(Vector2(index * FRAME_SIZE.x, 0), Vector2(FRAME_SIZE))
	return a


## The open book at rest.
static func static_frame() -> AtlasTexture:
	return frame(STATIC_STRIP, STATIC_FRAME)


## The steps of an animation ("open", "flip_1".."flip_3"); backward plays them in reverse order.
static func steps(anim: String, backward := false) -> Array:
	var s: Array = (ANIMS[anim]["steps"] as Array).duplicate()
	if backward:
		s.reverse()
	return s


## The step on which page text shows again.
static func reveal_step(anim: String, backward := false) -> int:
	var n: int = (ANIMS[anim]["steps"] as Array).size()
	return n - 1 if backward else mini(int(ANIMS[anim]["reveal"]), n - 1)


## The font for running text and headings: the project's smooth default, so a sheet holds plenty of
## words. Darinia (font()) is wide and all-capitals, so the book uses it only for the title and numbers.
static func body_font() -> Font:
	return ThemeDB.fallback_font


## Handwriting of a journal entry ("hand" in journal.json). Returns
## {font: Font, size: int, color: Color, upper: bool, paper: Color or null, jitter: int, cross: bool,
##  tilt: float (degrees, for the pasted paper)}. Unknown hands look like Maren's.
##   maren   : the book's normal ink.
##   caldris : slanted faded-violet ink, letters a little further apart.
##   verse   : dark ink on a pasted scrap of paper (inset, thin darker edge, tilted -1 degree).
##   leak    : red Darinia capitals, every line nudged left or right by a fixed jitter.
##   order   : like Maren's, plus a small cross by the title (not used in Act 1).
static func hand_style(hand: String) -> Dictionary:
	var s := {"font": body_font(), "size": FONT_PAGE, "color": COL_INK, "upper": false,
			"paper": null, "jitter": 0, "cross": false, "tilt": 0.0}
	match hand:
		"caldris":
			var fv := FontVariation.new()
			fv.base_font = body_font()
			fv.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.2, 1), Vector2.ZERO)
			fv.spacing_glyph = 1
			s["font"] = fv
			s["color"] = Color("#3f3550")
		"verse":
			s["color"] = Color("#2c2420")
			s["paper"] = Color("#e9dcc0")
			s["tilt"] = -1.0
		"leak":
			s["font"] = font()
			s["color"] = Color("#8a1212")
			s["upper"] = true
			s["jitter"] = 3
		"order":
			s["cross"] = true
	return s
