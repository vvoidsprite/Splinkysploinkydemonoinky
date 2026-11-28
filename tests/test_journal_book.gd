extends SceneTree
## The journal book: text pagination, art regions, two-page spreads, one entry per book, fade transition, back, missing pictures.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_journal_book.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const TextPager := preload("res://scripts/ui/text_pager.gd")
const JournalArt := preload("res://scripts/ui/journal_art.gd")
const JournalDB := preload("res://scripts/core/journal_db.gd")
const TEST_FILE := "user://test_book_journal.json"

var fails := 0
var book: Control
var back_seen := 0


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func press_raw(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	book.handle_input(e)
	await process_frame


## Settles any running animation first, so page-turning checks do not depend on it.
func press(action: String) -> void:
	book.finish_animation()
	await press_raw(action)
	book.finish_animation()


func _initialize() -> void:
	run.call_deferred()


func words(s: String) -> Array:
	var out: Array = []
	for w in s.replace("\n", " ").split(" ", false):
		out.append(w)
	return out


func run() -> void:
	var G = root.get_node("GameState")
	var font: Font = ThemeDB.fallback_font

	# TextPager
	var text := "The quick brown fox jumps over the lazy dog and keeps running far away.\n\nA second paragraph begins here and also runs on for a good while longer than one line."
	var chunks := TextPager.paginate(text, font, 11, 120.0, 4)
	var ok_lines := true
	for c in chunks:
		if c.split("\n").size() > 4:
			ok_lines = false
	check("P1 every chunk fits max_lines", ok_lines and chunks.size() > 1, str(chunks.size()))
	check("P2 no words lost or reordered", words(" ".join(chunks)) == words(text))
	var one := TextPager.paginate("aaa bbb\n\nccc ddd", font, 11, 400.0, 10)
	check("P3 paragraph break kept as a blank line", one.size() == 1 and one[0] == "aaa bbb\n\nccc ddd", str(one))
	var long_word := TextPager.paginate("x".repeat(80), font, 11, 60.0, 50)
	var wide_ok := true
	for ln in long_word[0].split("\n"):
		if font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x > 60.0:
			wide_ok = false
	check("P4 overlong word is split by characters", long_word[0].split("\n").size() > 1 and wide_ok
			and long_word[0].replace("\n", "") == "x".repeat(80))
	var empty := TextPager.paginate("", font, 11, 100.0, 5)
	check("P5 empty text gives one empty chunk", empty.size() == 1 and empty[0] == "")
	var top := TextPager.paginate("aa bb\n\ncc dd", font, 11, 30.0, 1)
	check("P6 blank line dropped at the top of a page", not top.has("") and top.size() >= 2, str(top))
	check("P7 lines_that_fit is at least 1", TextPager.lines_that_fit(font, 11, 0.0) == 1
			and TextPager.lines_that_fit(font, 11, 100.0) >= 1)

	# Art: strips, frames and animation tables
	var strips_ok := true
	for k in JournalArt.STRIP_FRAMES:
		var tex := JournalArt.texture(JournalArt.STRIP_DIR + k + ".png")
		if tex == null or tex.get_width() != JournalArt.FRAME_SIZE.x * int(JournalArt.STRIP_FRAMES[k]) \
				or tex.get_height() != JournalArt.FRAME_SIZE.y:
			strips_ok = false
	check("A1 every strip loads and is frame-count x frame-size", strips_ok)
	var anims_ok := true
	for a in JournalArt.ANIMS:
		var strip: String = JournalArt.ANIMS[a]["strip"]
		for s in JournalArt.ANIMS[a]["steps"]:
			if JournalArt.frame(strip, int(s[0])) == null or float(s[1]) <= 0.0:
				anims_ok = false
	check("A2 every animation step points at a real frame with a duration", anims_ok)
	check("A3 a missing picture gives null", JournalArt.texture("res://assets/journal/nope.png") == null)
	check("A4 flips cycle through three animations, backward is the same frames reversed",
			JournalArt.FLIP_ORDER == ["flip_1", "flip_2", "flip_3"]
			and JournalArt.steps("flip_1", true)[0] == JournalArt.steps("flip_1")[-1])
	check("A5 pack art loads (desk)", JournalArt.texture(JournalArt.DESK) != null)

	# TextPager: a shorter first page.
	var fp := TextPager.paginate("a b c d e f g h", font, 11, 4.0, 4, 2)
	check("P8 first page can hold fewer lines than the rest", fp.size() >= 2 and fp[0].split("\n").size() == 2
			and fp[1].split("\n").size() == 4, str(fp))

	# The book, opened on the real journal.
	G.reset()
	book = (load("res://scenes/ui/journal_book.tscn") as PackedScene).instantiate()
	root.add_child(book)
	await process_frame
	book.back_requested.connect(func(): back_seen += 1)
	check("J0 open_entry on a locked entry fails and shows blank pages", not book.open_entry("nope") and book.page_count() == 0)
	check("J1 opens the shadow dog entry", book.open_entry("childhood_shadow_dog") and book.title_label.text == "The Shadow Dog",
			book.title_label.text)
	check("J2 the picture is on the left page, no frame or arrows", book.picture.texture != null and book.picture.visible
			and book.get_node_or_null("LeftPage/Frame") == null and book.get_node_or_null("LeftPage/PrevArrow") == null
			and book.get_node_or_null("LeftPage/NextArrow") == null)
	check("J3 first spread, at least a cover and a text page", book.current_spread == 0 and book.page_count() >= 2, str(book.page_count()))
	check("J4 right page shows the first text sheet with the heading, left page has none",
			book.right_body.text != "" and book.right_heading.text == "Copied from my old diary" and book.left_heading.text == "")
	check("J5 no tabs and no entry counter in the book", book.get_node_or_null("Tabs") == null
			and book.get_node_or_null("LeftPage/Counter") == null)
	book.finish_animation()

	# A long test entry (with a picture), a long one without, and a short one.
	var f := FileAccess.open(TEST_FILE, FileAccess.WRITE)
	var para := "Words fill the page and keep going without any end in sight at all."
	var long_text: Array = []
	for i in 40:
		long_text.append(para + " Paragraph " + str(i))
	f.store_string(JSON.stringify({"entries": [
		{"id": "long_one", "title": "Long", "heading": "H", "image": "res://assets/journal/missing_picture.png", "start": true, "text": long_text},
		{"id": "plain_long", "title": "Plain", "heading": "PH", "start": true, "text": long_text},
		{"id": "short_two", "title": "Short", "text": "Just a line."},
	]}))
	f.close()
	var real_path: String = JournalDB.data_path
	JournalDB.data_path = TEST_FILE
	JournalDB._loaded = false  # force a re-read (a static reload() would clash with the built-in Script.reload)
	G.reset()
	G.add_journal_entry("short_two")
	book.open_entry("long_one")
	var n: int = book.spread_count()
	check("L1 long entry runs over several spreads, two pages each", n >= 5 and book.page_count() > 2 * (n - 1), str(n))
	check("L2 first spread: cover left (title, no text), text sheet 1 right with heading and more-mark",
			book.current_spread == 0 and book.title_label.text == "Long" and book.left_body.text == ""
			and book.right_body.text != "" and book.right_heading.text == "H" and book.right_more.text != "" and book.left_more.text == "")
	check("L3 missing picture leaves the page empty without crashing", book.picture.texture == null)
	check("L3b page numbers 1 and 2", book.left_no.text == "1" and book.right_no.text == "2")
	await press("move_right")
	check("L4 right turns to the next spread: two text sheets, no title, no heading", book.current_spread == 1
			and book.left_body.text != "" and book.right_body.text != "" and book.title_label.text == ""
			and book.left_heading.text == "" and book.right_heading.text == "" and book.left_body.text != book.right_body.text)
	check("L5 page numbers follow the spread", book.left_no.text == "3" and book.right_no.text == "4")
	for i in n + 2:
		await press("ui_right")
	check("L6 right stops at the entry's last spread, never entering another entry", book.current_spread == n - 1
			and book.left_body.text != "")
	check("L7 last spread: no more-mark on the last page", book.right_more.text == "" and book.left_more.text == "")
	var last_no: int = int(book.right_no.text if book.right_no.text != "" else book.left_no.text)
	check("L7b the last page number is the page count", last_no == book.page_count(), str(last_no))
	for i in n + 2:
		await press("move_left")
	check("L8 left walks all the way back", book.current_spread == 0 and book.left_no.text == "1")

	book.open_entry("plain_long")
	book.finish_animation()
	check("L9 no picture: spread 1 is text sheets 1 and 2, title and heading only on page 1",
			book.title_label.text == "Plain" and book.left_heading.text == "PH" and book.right_heading.text == ""
			and book.right_title.text == "" and book.left_body.text != "" and book.right_body.text != ""
			and book.left_no.text == "1" and book.right_no.text == "2" and not book.picture.visible)
	check("L10 no picture: the heading row costs the first page a few lines",
			book.left_body.text.split("\n").size() < book.right_body.text.split("\n").size(),
			str(book.left_body.text.split("\n").size()) + " vs " + str(book.right_body.text.split("\n").size()))

	# Animations. The book's own per-frame clock is switched off so time moves only when advance() is called.
	book.set_process(false)
	book.open_entry("long_one")
	check("N1 opening an entry plays the open animation, text hidden until it lands", book.is_animating()
			and book.animation_name() == "open" and book.text_alpha() == 0.0)
	check("N2 the text is already set while the book opens", book.title_label.text == "Long")
	var finished: Array = []
	book.animation_finished.connect(func(a): finished.append(a))
	await press_raw("move_right")
	check("N3 turning pages is ignored while animating", book.current_spread == 0 and book.animation_name() == "open")
	book.advance(0.2)
	check("N4 part-way through, still animating and text hidden", book.is_animating() and book.text_alpha() == 0.0)
	book.advance(0.5)
	check("N4b the text fades in as the book lands", book.is_animating() and book.text_alpha() > 0.0 and book.text_alpha() < 1.0,
			str(book.text_alpha()))
	var total := 0.0
	for s in JournalArt.steps("open"):
		total += float(s[1])
	book.advance(total)
	check("N5 open animation finishes: idle, text fully shown, resting frame", not book.is_animating() and book.text_alpha() == 1.0
			and finished == ["open"] and book.animation_name() == "")
	var rest := book.book.texture as AtlasTexture
	check("N6 it ends on the open-book frame", rest != null and rest.region == JournalArt.static_frame().region)

	var seen: Array = []
	for i in 4:
		await press_raw("move_right")
		seen.append(book.animation_name())
		var old_no: String = book.left_no.text
		check("N7.%d a flip starts with the old text still fully showing" % i, book.is_animating() and book.text_alpha() == 1.0
				and book.left_no.text == old_no)
		book.advance(0.075)
		var mid_fade: float = book.text_alpha()
		book.advance(0.225)
		check("N7.%d.b the old text fades out, then the new spread is in place while hidden" % i,
				mid_fade > 0.0 and mid_fade < 1.0 and book.text_alpha() == 0.0 and book.left_no.text == str(2 * book.current_spread + 1),
				str(mid_fade) + " " + book.left_no.text)
		book.advance(0.45)
		check("N7.%d.c the new text fades in as the page lands" % i, book.text_alpha() > 0.0 and book.text_alpha() < 1.0, str(book.text_alpha()))
		book.finish_animation()
		check("N7.%d.d and is fully shown at the end" % i, book.text_alpha() == 1.0)
	check("N8 flips cycle 1, 2, 3, 1", seen == ["flip_1", "flip_2", "flip_3", "flip_1"], str(seen))
	check("N9 each flip ended idle with the text shown", not book.is_animating() and book.text_alpha() == 1.0 and book.current_spread == mini(4, n - 1))
	var before: int = book.current_spread
	await press_raw("move_left")
	check("N10 flipping back plays the next flip in the cycle", book.is_animating() and book.animation_name() == "flip_2"
			and book.current_spread == before - 1, book.animation_name())
	book.advance(0.5)
	check("N10b backward flips fade the same way", book.text_alpha() == 0.0 or (book.text_alpha() > 0.0 and book.text_alpha() < 1.0))
	book.advance(5.0)
	check("N11 a long wait lands on idle with text shown", not book.is_animating() and book.text_alpha() == 1.0)
	book.open_entry("long_one")
	book.finish_animation()
	await press_raw("move_right")
	check("N12 the cycle starts again at flip 1 each time the book opens", book.animation_name() == "flip_1")
	book.finish_animation()
	book.open_entry("long_one")
	await press_raw("ui_cancel")
	check("N13 Esc works during the animation, and closing stops it", back_seen == 1 and book.is_animating())
	book.close()
	check("N14 close never leaves the book stuck animating, text restored", not book.is_animating() and book.text_alpha() == 1.0)
	book.open_entry("long_one")
	book.finish_animation()
	check("N15 the ends of the entry play no animation", (await press_raw("move_left")) == null and not book.is_animating()
			and book.current_spread == 0)
	book.set_process(true)
	back_seen = 0

	book.open_entry("short_two")
	check("S1 a one-page entry shows only that entry on the left page, right page blank", book.page_count() == 1 and book.spread_count() == 1
			and book.title_label.text == "Short" and book.left_body.text == "Just a line." and book.right_body.text == ""
			and book.right_no.text == "" and book.left_more.text == "" and book.right_more.text == "")
	await press("move_right")
	check("S2 turning with one spread is harmless", book.current_spread == 0)

	# Keys: up/down/accept do nothing, back asks to step back.
	await press("move_down")
	await press("move_up")
	await press("interact")
	check("T1 up/down/accept do nothing", back_seen == 0)
	await press("ui_cancel")
	check("T2 back is requested once per Esc", back_seen == 1)

	# No entries: blank book, no crash.
	G.journal = []
	book.open_entry("short_two")
	check("E1 a locked entry shows blank pages", book.page_count() == 0 and book.title_label.text == "—")
	await press("move_right")
	check("E2 turning pages on an empty book is harmless", book.current_spread == 0)

	JournalDB.data_path = real_path
	JournalDB._loaded = false  # force a re-read (a static reload() would clash with the built-in Script.reload)
	G.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FILE))
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
