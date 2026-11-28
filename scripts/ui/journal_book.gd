extends Control
## One journal entry drawn as an open book (Humble Pixel paper pack) on its desk.
## The entry is a run of numbered pages: with a picture, page 1 is the picture and title and pages 2, 3, ...
## are text sheets; without one, page 1 is the first text sheet (title and heading on top). The book shows
## two pages at a time: spread 1 = pages 1 and 2, spread 2 = pages 3 and 4, and so on (the page number is
## printed at the foot of each page). Left/right turn a whole spread; Esc steps back to the entry list.
## Opening an entry plays the book-opening animation; turning plays a page-flip animation (flip 1, 2, 3, 1, ...
## restarting at 1 each time the book opens). While one plays, the page text fades out as the flip starts and
## the new text fades in as the page lands. Left/right are ignored while animating; Esc always works.
## All positions and frames come from journal_art.gd.

signal back_requested
signal animation_finished(anim: String)
## The "book turns on her" scare (play_scare) has played to its end.
signal scare_finished

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const JournalArt := preload("res://scripts/ui/journal_art.gd")
const TextPager := preload("res://scripts/ui/text_pager.gd")
const JournalDB := preload("res://scripts/core/journal_db.gd")

## Seconds the old text takes to fade out when a flip starts, and the longest the new text takes to fade in.
const FADE_OUT := 0.15
const FADE_IN := 0.25
## Vertical layout inside a page (page-local pixels).
const HEAD_Y := 4.0
const SUB_Y := 26.0
const BODY_Y := 30.0
const BODY_Y_TITLED := 46.0

## One per page of the open entry: {kind: "cover"|"text", entry, chunk, chunk_index, chunk_count, first, titled}.
var pages: Array = []
## The spread the book is on (0 = pages 1 and 2). During a flip this is already the destination.
var current_spread := 0
## Which flip animation plays next (index into JournalArt.FLIP_ORDER).
var flip_counter := 0

var _anim := ""
var _steps: Array = []
var _step := 0
var _step_t := 0.0
var _elapsed := 0.0
var _total := 0.0
var _fade_in_at := 0.0
var _shown_spread := 0
var _lines := 1
var _lines_titled := 1
var _body_w := 0.0
# The scare: "" (not running), "wait", "overwrite", "shake" or "slam".
var _scare := ""
var _scare_t := 0.0
var _scare_orig := ""
var _scare_over := ""
var _scare_style: Dictionary = {}
var _scare_node: Control = null  # the page whose text is being overwritten
var _speed := 1.0

@onready var desk: TextureRect = $Desk
@onready var book: TextureRect = $Book
@onready var left_page: Control = $LeftPage
@onready var right_page: Control = $RightPage
@onready var title_label: Label = $LeftPage/Title
@onready var picture: TextureRect = $LeftPage/Picture
@onready var left_heading: Label = $LeftPage/Heading
@onready var left_body: Label = $LeftPage/Body
@onready var left_more: Label = $LeftPage/More
@onready var left_no: Label = $LeftPage/PageNo
@onready var right_title: Label = $RightPage/Title
@onready var right_heading: Label = $RightPage/Heading
@onready var right_body: Label = $RightPage/Body
@onready var right_more: Label = $RightPage/More
@onready var right_no: Label = $RightPage/PageNo


func _ready() -> void:
	UiTheme.apply(self)
	_layout()
	visible = false


func _process(delta: float) -> void:
	if _anim != "":
		advance(delta)
	if _scare != "":
		advance_scare(delta)


## Opens the book on one unlocked entry and plays the opening animation (the pages stay blank until
## it ends). False (and blank pages, no animation) if that entry is not unlocked.
func open_entry(id: String) -> bool:
	current_spread = 0
	flip_counter = 0
	_anim = ""
	_build_pages(id)
	_show_spread(0)
	_set_alpha(1.0)
	visible = true
	if pages.is_empty():
		_rest()
		return false
	_start("open", false)
	return true


func close() -> void:
	_anim = ""
	_steps = []
	_scare = ""
	_speed = 1.0
	_set_alpha(1.0)
	_reset_shake()
	visible = false


func handle_input(event: InputEvent) -> bool:
	if _scare != "":
		return true  # the book is not hers to close right now
	match UiTheme.nav(event):
		"left":
			_turn(-1)
		"right":
			_turn(1)
		"up", "down", "accept":
			pass
		"back":
			back_requested.emit()
		_:
			return false
	return true


func page_count() -> int:
	return pages.size()


func spread_count() -> int:
	return (pages.size() + 1) / 2


## "" when idle, otherwise "open", "flip_1", "flip_2" or "flip_3".
func animation_name() -> String:
	return _anim


func is_animating() -> bool:
	return _anim != ""


## How visible the page text is right now (0 hidden, 1 fully shown).
func text_alpha() -> float:
	return left_page.modulate.a


## Moves the running animation on by delta seconds (the game calls this every frame; tests call it directly).
func advance(delta: float) -> void:
	if _anim == "":
		return
	delta *= _speed
	_elapsed += delta
	_step_t += delta
	while _anim != "":
		var dur: float = _steps[_step][1]
		if _step_t < dur:
			break
		_step_t -= dur
		if _step + 1 >= _steps.size():
			finish_animation()
			return
		_step += 1
		_apply_step()
	_update_text()


## Skips to the end of the running animation: the open book at rest with the page text showing.
func finish_animation() -> void:
	if _anim == "":
		return
	var done := _anim
	_anim = ""
	_steps = []
	_speed = 1.0
	if _scare == "slam":
		# The book has slammed shut: leave the closed frame, the page text gone.
		_scare = ""
		_set_alpha(0.0)
		animation_finished.emit(done)
		scare_finished.emit()
		return
	_show_spread(current_spread)
	_rest()
	animation_finished.emit(done)


# --- The scare ---------------------------------------------------------------------------------

## Seconds the page sits unchanged, the red overwrite takes, and the shake lasts.
const SCARE_WAIT := 1.2
const SCARE_OVERWRITE := 1.5
const SCARE_SHAKE := 0.3
const SCARE_SHAKE_PX := 3
const SCARE_COLOR := Color("#8a1212")


func is_scaring() -> bool:
	return _scare != ""


## "", "wait", "overwrite", "shake" or "slam".
func scare_phase() -> String:
	return _scare


## The book turns on her. On the page that is open (its first spread): wait 1.2 s, then the text goes
## red and is overwritten character by character over 1.5 s by the leak entry's text in the leak hand,
## the book shakes 3 px for 0.3 s, and the opening animation plays backward at double speed (the book
## slams shut). Input is ignored throughout. Awaitable; the game drives it from _process, tests may call
## advance_scare(). The leak entry need not be unlocked.
func play_scare(leak_entry_id: String) -> void:
	if _scare != "":
		return
	if _anim != "":
		await animation_finished
	var leak: Dictionary = JournalDB.get_entry(leak_entry_id)
	_scare_style = JournalArt.hand_style("leak")
	var orig := ""
	if not pages.is_empty():
		for p in pages:
			if p["kind"] == "text":
				orig = str(p["chunk"])
				break
	_scare_orig = orig
	_scare_node = null
	for node in [left_page, right_page]:
		if _scare_node == null and orig != "" and (node.get_node("Body") as Label).text == orig:
			_scare_node = node
	var source := str(leak.get("text", "")).replace("\n\n", " ").to_upper()
	if source == "":
		source = "STAY"
	_scare_over = _overwrite_text(orig, source)
	_scare = "wait"
	_scare_t = 0.0
	await scare_finished


## Moves the scare on by delta seconds.
func advance_scare(delta: float) -> void:
	if _scare == "" or _scare == "slam":
		return
	_scare_t += delta
	if _scare == "wait":
		if _scare_t < SCARE_WAIT:
			return
		_scare_t -= SCARE_WAIT
		_scare = "overwrite"
		_scare_to_red()
	if _scare == "overwrite":
		var p := clampf(_scare_t / SCARE_OVERWRITE, 0.0, 1.0)
		_scare_show(int(p * _scare_over.length()))
		if _scare_t < SCARE_OVERWRITE:
			return
		_scare_t -= SCARE_OVERWRITE
		_scare = "shake"
	if _scare == "shake":
		_shake(_scare_t)
		if _scare_t < SCARE_SHAKE:
			return
		_reset_shake()
		_scare = "slam"
		_speed = 2.0
		_start("open", true)


## The original text with its letters replaced, one for one, by the leak text (line breaks stay).
func _overwrite_text(orig: String, source: String) -> String:
	var out := ""
	var k := 0
	for i in orig.length():
		if orig[i] == "\n":
			out += "\n"
		else:
			out += source[k % source.length()]
			k += 1
	return out


func _scare_to_red() -> void:
	for node in [left_page, right_page]:
		var body: Label = node.get_node("Body")
		body.add_theme_color_override("font_color", SCARE_COLOR)
		body.add_theme_font_override("font", _scare_style["font"])


## Shows the first n characters overwritten (the page's original text from there on).
func _scare_show(n: int) -> void:
	if _scare_node != null:
		(_scare_node.get_node("Body") as Label).text = _scare_over.left(n) + _scare_orig.substr(n)


## The text now showing in the book's left page body (tests read it).
func shown_text() -> String:
	return left_body.text


func _shake(t: float) -> void:
	var step := int(t / 0.04)
	var off := Vector2(SCARE_SHAKE_PX if step % 2 == 0 else -SCARE_SHAKE_PX, 0)
	book.position = JournalArt.FRAME_POS + off
	left_page.position = JournalArt.LEFT_PAGE.position + off
	right_page.position = JournalArt.RIGHT_PAGE.position + off


func _reset_shake() -> void:
	book.position = JournalArt.FRAME_POS
	left_page.position = JournalArt.LEFT_PAGE.position
	right_page.position = JournalArt.RIGHT_PAGE.position


func _start(anim: String, backward: bool) -> void:
	_anim = anim
	_steps = JournalArt.steps(anim, backward)
	_step = 0
	_step_t = 0.0
	_elapsed = 0.0
	_total = 0.0
	var reveal_at := 0.0
	var reveal := JournalArt.reveal_step(anim, backward)
	for i in _steps.size():
		if i == reveal:
			reveal_at = _total
		_total += float(_steps[i][1])
	# The new text starts to appear when the page lands, but never later than FADE_IN before the end.
	_fade_in_at = maxf(minf(reveal_at, _total - FADE_IN), 0.0 if anim == "open" else FADE_OUT)
	_apply_step()
	_update_text()


func _apply_step() -> void:
	var strip: String = JournalArt.ANIMS[_anim]["strip"]
	book.texture = JournalArt.frame(strip, int(_steps[_step][0]))


## Text fade for the running animation: the old spread fades out, the new one is swapped in while
## invisible and fades in. (The opening animation just fades the first spread in.)
func _update_text() -> void:
	if _anim == "":
		return
	if _scare == "slam":
		_set_alpha(clampf(1.0 - _elapsed / 0.15, 0.0, 1.0))
		return
	var a := 0.0
	if _anim != "open" and _elapsed < FADE_OUT:
		a = 1.0 - _elapsed / FADE_OUT
	elif _elapsed >= _fade_in_at:
		a = clampf((_elapsed - _fade_in_at) / maxf(_total - _fade_in_at, 0.001), 0.0, 1.0)
	if _shown_spread != current_spread and _elapsed >= FADE_OUT:
		_show_spread(current_spread)
	_set_alpha(a)


func _set_alpha(a: float) -> void:
	left_page.modulate.a = a
	right_page.modulate.a = a


## The open book with the page text showing.
func _rest() -> void:
	book.texture = JournalArt.static_frame()
	_set_alpha(1.0)


func _layout() -> void:
	var pad := float(JournalArt.PAGE_PAD)
	var dscale := maxf(640.0 / JournalArt.DESK_SIZE.x, 360.0 / JournalArt.DESK_SIZE.y)
	desk.size = JournalArt.DESK_SIZE * dscale
	desk.position = (Vector2(640, 360) - desk.size) / 2.0
	desk.texture = JournalArt.texture(JournalArt.DESK)
	desk.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	book.position = JournalArt.FRAME_POS
	book.size = Vector2(JournalArt.FRAME_SIZE) * JournalArt.SCALE
	book.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	book.texture = JournalArt.static_frame()
	left_page.position = JournalArt.LEFT_PAGE.position
	left_page.size = JournalArt.LEFT_PAGE.size
	right_page.position = JournalArt.RIGHT_PAGE.position
	right_page.size = JournalArt.RIGHT_PAGE.size
	var w := JournalArt.LEFT_PAGE.size.x - pad * 2.0
	var h := JournalArt.LEFT_PAGE.size.y
	for page in [left_page, right_page]:
		var title: Label = page.get_node("Title")
		var pic: TextureRect = page.get_node("Picture")
		var head: Label = page.get_node("Heading")
		var text: Label = page.get_node("Body")
		var more: Label = page.get_node("More")
		var no: Label = page.get_node("PageNo")
		for l in [title, no]:
			l.add_theme_font_override("font", JournalArt.font())
		_rect(title, pad, HEAD_Y, w, 22.0)
		_ink(title, JournalArt.COL_INK, JournalArt.FONT_TITLE)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.autowrap_mode = TextServer.AUTOWRAP_OFF
		title.clip_text = true
		_rect(pic, pad, 32.0, w, h - 32.0 - 24.0)
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_rect(head, pad, HEAD_Y, w, 22.0)
		_ink(head, JournalArt.COL_INK_SOFT, JournalArt.FONT_NOTE)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.autowrap_mode = TextServer.AUTOWRAP_OFF
		head.clip_text = true
		_rect(text, pad, BODY_Y, w, h - BODY_Y - 40.0)
		_ink(text, JournalArt.COL_INK, JournalArt.FONT_PAGE)
		text.add_theme_constant_override("line_spacing", 0)
		text.autowrap_mode = TextServer.AUTOWRAP_OFF
		text.clip_text = true
		_rect(more, pad, h - 38.0, w, 16.0)
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_ink(more, JournalArt.COL_INK_SOFT, JournalArt.FONT_NOTE)
		_rect(no, pad, h - 20.0, w, 16.0)
		_ink(no, JournalArt.COL_INK_SOFT, JournalArt.FONT_NUM)
		no.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# The pasted scrap of paper for the "verse" hand (behind the text) and the per-line labels of the
		# "leak" hand (each line nudged by a fixed jitter); both stay hidden until an entry needs them.
		var paper := Panel.new()
		paper.name = "Paper"
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paper.visible = false
		page.add_child(paper)
		page.move_child(paper, 0)
		var lines := Control.new()
		lines.name = "Lines"
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(lines)
	_body_w = w
	var f := JournalArt.body_font()
	_lines = TextPager.lines_that_fit(f, JournalArt.FONT_PAGE, h - BODY_Y - 40.0)
	_lines_titled = TextPager.lines_that_fit(f, JournalArt.FONT_PAGE, h - BODY_Y_TITLED - 40.0)


func _rect(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)


func _ink(l: Label, col: Color, size: int) -> void:
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", size)


func _build_pages(id: String) -> void:
	pages.clear()
	var entries: Array = GameState.journal_list() if GameState.has_method("journal_list") else []
	for entry in entries:
		if str(entry.get("id", "")) != id:
			continue
		var has_picture := str(entry.get("image", "")) != ""
		var has_title := str(entry.get("title", "")) != ""
		if has_picture:
			pages.append({"kind": "cover", "entry": entry})
		var st: Dictionary = JournalArt.hand_style(str(entry.get("hand", "maren")))
		var inset := _inset(st)
		var text := str(entry.get("text", ""))
		if st["upper"]:
			text = text.to_upper()
		var first_titled: bool = has_title and not has_picture
		var chunks := TextPager.paginate(text, st["font"], int(st["size"]), _body_w - inset * 2.0,
				_lines_for(st, false), _lines_for(st, first_titled))
		for c in chunks.size():
			pages.append({"kind": "text", "entry": entry, "chunk": chunks[c], "chunk_index": c,
					"chunk_count": chunks.size(), "first": c == 0, "titled": c == 0 and first_titled, "style": st})
		break


## Sideways room the text keeps clear of the page edge: more on pasted paper, a little for slanted ink.
func _inset(st: Dictionary) -> float:
	if st["paper"] != null:
		return 6.0
	return 2.0 if st["font"] is FontVariation else 0.0


## How many text lines of this hand fit on a page (the paper takes 12 px of height off).
func _lines_for(st: Dictionary, titled: bool) -> int:
	var h := JournalArt.LEFT_PAGE.size.y - (BODY_Y_TITLED if titled else BODY_Y) - 40.0
	if st["paper"] != null:
		h -= 12.0
	return TextPager.lines_that_fit(st["font"], int(st["size"]), h)


## Applies a hand's font, ink, paper and per-line jitter to the body of one page.
func _style_body(node: Control, text: Label, page: Dictionary, top: float) -> void:
	var st: Dictionary = page["style"]
	var inset := _inset(st)
	var paper: Panel = node.get_node("Paper")
	var lines: Control = node.get_node("Lines")
	for ch in lines.get_children():
		ch.queue_free()
	text.add_theme_font_override("font", st["font"])
	text.add_theme_font_size_override("font_size", int(st["size"]))
	text.add_theme_color_override("font_color", st["color"])
	var body_h: float = JournalArt.LEFT_PAGE.size.y - top - 40.0
	_rect(text, JournalArt.PAGE_PAD + inset, top + (6.0 if st["paper"] != null else 0.0), _body_w - inset * 2.0, body_h)
	text.pivot_offset = text.size / 2.0
	text.rotation = deg_to_rad(float(st["tilt"]))
	text.self_modulate.a = 1.0
	paper.visible = st["paper"] != null
	if st["paper"] != null:
		var sb := StyleBoxFlat.new()
		sb.bg_color = st["paper"]
		sb.border_color = (st["paper"] as Color).darkened(0.25)
		sb.set_border_width_all(1)
		paper.add_theme_stylebox_override("panel", sb)
		var n_lines := str(page["chunk"]).split("\n").size()
		var plh: float = (st["font"] as Font).get_height(int(st["size"]))
		_rect(paper, JournalArt.PAGE_PAD + 2.0, top - 2.0, _body_w - 4.0, n_lines * plh + 16.0)
		paper.pivot_offset = paper.size / 2.0
		paper.rotation = deg_to_rad(float(st["tilt"]))
	if int(st["jitter"]) > 0:
		# One label per line, each shifted by a fixed pseudo-random amount (the same every time it opens).
		text.self_modulate.a = 0.0
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var lh: float = (st["font"] as Font).get_height(int(st["size"]))
		var i := 0
		for ln in str(page["chunk"]).split("\n"):
			var l := Label.new()
			l.text = ln
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			l.add_theme_font_override("font", st["font"])
			l.add_theme_font_size_override("font_size", int(st["size"]))
			l.add_theme_color_override("font_color", st["color"])
			l.position = Vector2(JournalArt.PAGE_PAD + rng.randi_range(-int(st["jitter"]), int(st["jitter"])), top + i * lh)
			lines.add_child(l)
			i += 1


func _turn(step: int) -> void:
	if _anim != "":
		return
	var n := clampi(current_spread + step, 0, maxi(spread_count() - 1, 0))
	if n == current_spread:
		return
	current_spread = n
	var anim: String = JournalArt.FLIP_ORDER[flip_counter]
	flip_counter = (flip_counter + 1) % JournalArt.FLIP_ORDER.size()
	_start(anim, step < 0)


## Puts the two pages of a spread on the book (blank where there is no page).
func _show_spread(s: int) -> void:
	_shown_spread = s
	if pages.is_empty():
		_fill(left_page, null, false, 1)
		title_label.text = "—"
		_fill(right_page, null, true, 2)
		return
	var l := 2 * s
	_fill(left_page, pages[l] if l < pages.size() else null, false, l + 1)
	_fill(right_page, pages[l + 1] if l + 1 < pages.size() else null, true, l + 2)


func _fill(node: Control, page, is_right: bool, number: int) -> void:
	var title: Label = node.get_node("Title")
	var pic: TextureRect = node.get_node("Picture")
	var head: Label = node.get_node("Heading")
	var text: Label = node.get_node("Body")
	var more: Label = node.get_node("More")
	var no: Label = node.get_node("PageNo")
	title.text = ""
	pic.texture = null
	pic.visible = false
	head.text = ""
	text.text = ""
	text.self_modulate.a = 1.0
	text.rotation = 0.0
	more.text = ""
	no.text = ""
	(node.get_node("Paper") as Control).visible = false
	for ch in node.get_node("Lines").get_children():
		ch.queue_free()
	if page == null:
		return
	no.text = str(number)
	var e: Dictionary = page["entry"]
	if page["kind"] == "cover":
		title.text = str(e.get("title", ""))
		pic.texture = JournalArt.texture(str(e.get("image", "")))
		pic.visible = true
		return
	if page["titled"]:
		title.text = str(e.get("title", ""))
		_rect(head, JournalArt.PAGE_PAD, SUB_Y, _body_w, 18.0)
	else:
		_rect(head, JournalArt.PAGE_PAD, HEAD_Y, _body_w, 22.0)
	if page["first"]:
		head.text = str(e.get("heading", ""))
	var top := BODY_Y_TITLED if page["titled"] else BODY_Y
	text.text = page["chunk"]
	_style_body(node, text, page, top)
	# The "…" shows where the entry runs on past the facing spread, i.e. at the foot of a right-hand page.
	more.text = "…" if is_right and int(page["chunk_index"]) < int(page["chunk_count"]) - 1 else ""
