extends RefCounted
## One place for the dialogue box's look and layout: font, colours, sizes, which side a speaker
## stands on, and which portrait picture to show. To reskin the box (e.g. with the UI pack),
## change box_style() / tab_style() and the numbers here only.
## Preload it; it has no class_name on purpose.

## Classic RPG Maker window text: clear sans-serif, white with a dark outline on the dark blue window.
## FONT_PATH "" = the font Godot bundles (a clean smooth sans). Put a .ttf path here to use another one.
const FONT_PATH := ""
const FONT_SMOOTH := true  ## false = crisp, unsmoothed pixel rendering (for pixel fonts)
const FONT_SIZE := 14
const LINE_SPACING := 2
const OUTLINE_SIZE := 2
const COL_OUTLINE := Color("#0a0c1c")

const COL_TEXT := Color("#f4f6ff")
const COL_PANEL := Color(0.03, 0.05, 0.2, 0.9)
const COL_BORDER := Color("#e6eaf8")
const COL_CHOICE_TEXT := Color("#f4f6ff")

## Message window: about 72% of the 640px width, centred, 3 lines tall, near the bottom.
const BOX_W := 456
const BOX_H := 86
const BOX_BOTTOM_GAP := 10
const PAD_X := 12
const PAD_Y := 8
const BORDER := 2
const CORNER := 5

## Name tab sits on the box's top edge, on the speaker's side.
const TAB_H := 24
const TAB_MIN_W := 72
const TAB_PAD_X := 10
const TAB_INSET := 10

## Portrait stands on the box's top edge at the speaker's corner; it never overlaps the text.
const PORTRAIT_W := 128
const PORTRAIT_H := 160
const PORTRAIT_OUT := 24  ## how far the picture sticks out past the box side
const PORTRAIT_DIR := "res://assets/portraits/"
const PLACEHOLDER := "res://assets/portraits/placeholder.png"
const LEFT_SPEAKER := "maren"

const CHOICE_GAP := 4
const CHOICE_PAD := 8

static var _font: Font


## The dialogue font (same for every line: speech, narration, choices, name tab).
static func font() -> Font:
	if _font == null:
		_font = ThemeDB.fallback_font
		if FONT_PATH != "":
			var f := load(FONT_PATH) as FontFile
			if f != null:
				if not FONT_SMOOTH:
					f = f.duplicate() as FontFile
					f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
					f.hinting = TextServer.HINTING_NONE
					f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
					f.generate_mipmaps = false
				_font = f
	return _font


static func style_label(l: Label) -> void:
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", FONT_SIZE)
	l.add_theme_constant_override("line_spacing", LINE_SPACING)
	l.add_theme_color_override("font_color", COL_TEXT)
	l.add_theme_color_override("font_outline_color", COL_OUTLINE)
	l.add_theme_constant_override("outline_size", OUTLINE_SIZE)


static func box_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = COL_PANEL
	s.set_border_width_all(BORDER)
	s.border_color = COL_BORDER
	s.set_corner_radius_all(CORNER)
	return s


static func tab_style() -> StyleBoxFlat:
	return box_style()


## "left" for Maren, "right" for any other named speaker, "" for narration.
static func side_for(speaker: String) -> String:
	var s := speaker.strip_edges()
	if s == "":
		return ""
	return "left" if s.to_lower() == LEFT_SPEAKER else "right"


static func portrait_path(speaker: String) -> String:
	return PORTRAIT_DIR + speaker.strip_edges().to_lower().replace(" ", "_") + ".png"


## assets/portraits/<speaker lowercase>.png if it exists, else the placeholder silhouette.
static func portrait_for(speaker: String) -> Texture2D:
	var p := portrait_path(speaker)
	if speaker.strip_edges() != "" and ResourceLoader.exists(p):
		var t := load(p) as Texture2D
		if t != null:
			return t
	return load(PLACEHOLDER) as Texture2D
