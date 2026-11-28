extends RefCounted
## One place for the menu's look: colours, font sizes, margins and the panel style.
## To reskin the menu with the UI pack later, change panel_style() (and build()) only.
## Preload it; it has no class_name on purpose.

const COL_TEXT := Color("#e8e4ee")
const COL_DIM := Color("#9a94a6")
const COL_OFF := Color("#5a5566")
const COL_PANEL := Color(0.07, 0.055, 0.086, 0.96)
const COL_BORDER := Color("#6b5f7a")
const COL_SCREEN_DIM := Color(0, 0, 0, 0.45)
const COL_INK := Color("#2f2735")
const COL_INK_SOFT := Color("#6b5f55")

const FONT_TITLE := 14
const FONT_BODY := 12
const FONT_HINT := 10
const FONT_PAGE := 11

const PAD := 8
const CURSOR := "> "
const NO_CURSOR := "  "

static var _theme: Theme


## The shared theme (cached): label colour and size, panel look, container margins.
static func build() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.set_color("font_color", "Label", COL_TEXT)
	t.set_font_size("font_size", "Label", FONT_BODY)
	t.set_stylebox("panel", "PanelContainer", panel_style())
	for side in ["left", "right"]:
		t.set_constant("margin_" + side, "MarginContainer", PAD + 2)
	for side in ["top", "bottom"]:
		t.set_constant("margin_" + side, "MarginContainer", PAD)
	_theme = t
	return t


static func apply(c: Control) -> void:
	c.theme = build()


## The dark bordered panel. Swap this for a StyleBoxTexture to reskin every menu panel at once.
static func panel_style() -> StyleBox:
	var s := StyleBoxFlat.new()
	s.bg_color = COL_PANEL
	s.set_border_width_all(1)
	s.border_color = COL_BORDER
	return s


## A thin ink outline with no fill, for the picture frame on the book page.
static func frame_style() -> StyleBox:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.set_border_width_all(1)
	s.border_color = COL_INK
	return s


static func dim(l: Label) -> void:
	l.add_theme_color_override("font_color", COL_DIM)


static func hint(l: Label) -> void:
	l.add_theme_color_override("font_color", COL_DIM)
	l.add_theme_font_size_override("font_size", FONT_HINT)


## Reads one input event as a menu command: "up", "down", "left", "right", "accept", "back" or "".
## Esc fires both `menu` and `ui_cancel`; being a single event it still counts as one "back".
## Echo (held key) repeats are ignored except on left/right, which may repeat for volume rows.
static func nav(event: InputEvent) -> String:
	if not event.is_pressed():
		return ""
	if event.is_action_pressed("ui_left", true) or event.is_action_pressed("move_left", true):
		return "left"
	if event.is_action_pressed("ui_right", true) or event.is_action_pressed("move_right", true):
		return "right"
	if event.is_echo():
		return ""
	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		return "up"
	if event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		return "down"
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		return "accept"
	if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
		return "back"
	return ""
