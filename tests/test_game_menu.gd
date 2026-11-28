extends SceneTree
## The in-game menu: opens only in free roam, pauses, Journal (entry list + book)/Items/Options/Close (no Save), Items and Options pages, Return to Title.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_game_menu.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

var M: Node
var P: CharacterBody2D
var G: Node
var S: Node
var menu: Node
var fails := 0


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


## Sends one pressed action to the menu the way the engine would: _input first, then _unhandled_input.
func press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	menu._input(e)
	await process_frame


func press_open(action := "menu") -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	menu._unhandled_input(e)
	await process_frame


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	G = root.get_node("GameState")
	S = root.get_node("Settings")
	menu = M.get_node("GameMenu")
	var old_path: String = S.settings_path
	var old_music: int = S.get_value("music")
	S.settings_path = "user://test_menu_settings.cfg"
	G.reset()

	# On the title screen the menu stays shut.
	check("M1 title is open at start", M._title.is_open)
	await press_open()
	check("M2 menu does not open on the title", not menu.is_open and not paused)

	M.enter_directly("gate", "start")
	await frames(5)
	check("M3 free roam: player not frozen", not P.frozen and P.can_interact and not M.busy)
	await press_open()
	check("M4 menu opens in free roam and pauses", menu.is_open and paused)
	check("M5 commands are Journal / Items / Options / Close, no Save",
			menu.command_ids() == ["journal", "items", "options", "close"]
			and menu.command_labels().size() == 4 and not "Save" in str(menu.command_labels()))
	await press_open()  # a second open call while open does nothing
	check("M6 still one open menu", menu.is_open)
	var held := []
	menu.closed.connect(func(): held.append(P.hold_until_release))
	await press("menu")
	check("M7 the same key closes it and unpauses", not menu.is_open and not paused)
	check("M8 hold_until_release set when the menu closes", held == [true], str(held))

	# Blockers.
	P.frozen = true
	await press_open()
	check("B1 blocked while the player is frozen", not menu.is_open)
	P.frozen = false
	P.can_interact = false
	await press_open()
	check("B2 blocked during a chase (can_interact false)", not menu.is_open)
	P.can_interact = true
	M._save_menu.is_open = true
	await press_open()
	check("B3 blocked while the save list is open", not menu.is_open)
	M._save_menu.is_open = false
	M.busy = true
	await press_open()
	check("B4 blocked while Main is busy", not menu.is_open)
	M.busy = false
	var D = root.get_node("Dialogue")
	D.is_open = true
	await press_open()
	check("B5 blocked while a dialogue is open", not menu.is_open)
	D.is_open = false
	await press_open()
	check("B6 opens again once everything is clear", menu.is_open)

	# Command list navigation.
	check("N1 cursor starts on Journal", menu.cursor_index() == 0)
	await press("move_up")
	check("N2 up from the top wraps to Close", menu.cursor_index() == 3)
	await press("ui_down")
	check("N3 down from Close wraps to Journal", menu.cursor_index() == 0)
	await press("move_down")
	check("N4 on Items", menu.cursor_index() == 1)

	# Items page, empty.
	await press("interact")
	check("I1 Items section opened", menu.current_section() == "items")
	var items = menu.page("items")
	check("I2 empty list shows Nothing.", items.empty_shown() and items.row_texts().is_empty())
	# Esc fires both menu and ui_cancel; each is one event and goes back exactly one level.
	await press("ui_cancel")
	check("I3 back returns to the command list", menu.current_section() == "" and menu.is_open)
	check("I4 cursor remembers Items", menu.cursor_index() == 1)
	await press("interact")
	G.add_item("debug_pebble", 2)
	await process_frame
	var rows: Array = items.row_texts()
	check("I5 pebble row appears live", rows.size() == 1 and "Smooth Pebble" in rows[0] and "x2" in rows[0], str(rows))
	check("I6 description shows", "placeholder" in items.description_text().to_lower(), items.description_text())
	await press("menu")
	check("I7 menu key also goes back", menu.current_section() == "")
	await press("menu")
	check("I8 back again closes the menu", not menu.is_open and not paused)
	G.remove_item("debug_pebble", 2)

	# Act 1 items (the servants' key and the charcoal) show on the Items page with their own text.
	await press_open()
	await press("move_down")
	await press("interact")
	G.add_item("servant_key")
	G.add_item("charcoal")
	await process_frame
	var a1_rows: Array = items.row_texts()
	check("I9 key and charcoal rows appear", a1_rows.size() == 2 and "Small Iron Key" in a1_rows[0]
			and "Charcoal Stick" in a1_rows[1], str(a1_rows))
	check("I9b the selected row (the key) shows its description", "nail" in items.description_text().to_lower(), items.description_text())
	await press("menu")
	await press("menu")
	check("I9c menu closed again", not menu.is_open and not paused)
	G.remove_item("servant_key")
	G.remove_item("charcoal")

	# Journal: a list of entries, each opening in the book.
	await press_open()
	await press("interact")
	check("R1 Journal section opens the entry list, not the book", menu.current_section() == "journal"
			and not menu.book_is_open() and menu.page("journal").visible and not menu.book().visible)
	var jl = menu.page("journal")
	check("R2 the real journal lists the shadow dog", jl.row_texts().size() == 1 and "The Shadow Dog" in jl.row_texts()[0]
			and not jl.empty_shown(), str(jl.row_texts()))
	await press("interact")
	check("R3 choosing opens the book on that entry", menu.book_is_open() and menu.book().visible and not jl.visible
			and menu.book().title_label.text == "The Shadow Dog")
	check("R3b the book is playing its opening animation, and left/right are ignored meanwhile",
			menu.book().animation_name() == "open" and menu.book().is_animating())
	await press("ui_right")
	check("R3c still opening after a key press", menu.book().animation_name() == "open")
	await press("ui_cancel")
	check("R4 back returns to the list (even mid-animation), cursor kept, menu still on Journal", not menu.book_is_open() and not menu.book().is_animating() and jl.visible
			and not menu.book().visible and menu.current_section() == "journal" and jl.cursor_id() == "childhood_shadow_dog")
	await press("menu")
	check("R5 back from the list returns to the menu list on Journal", menu.current_section() == "" and menu.cursor_index() == 0)
	await press("menu")
	check("R6 and closes it", not menu.is_open)
	# Several entries, plus an empty journal.
	var JDB = load("res://scripts/core/journal_db.gd")
	var jfile := "user://test_menu_journal.json"
	var jf := FileAccess.open(jfile, FileAccess.WRITE)
	jf.store_string(JSON.stringify({"entries": [
		{"id": "a", "title": "Alpha", "heading": "First", "start": true, "text": "One."},
		{"id": "b", "title": "Beta", "heading": "Second", "start": true, "text": "Two."},
		{"id": "c", "title": "Gamma", "heading": "Third", "text": "Three."},
	]}))
	jf.close()
	var real_jpath: String = JDB.data_path
	JDB.data_path = jfile
	JDB._loaded = false
	G.reset()
	await press_open()
	await press("interact")
	check("R7 only unlocked entries are listed", jl.row_texts().size() == 2 and "Alpha" in jl.row_texts()[0], str(jl.row_texts()))
	await press("move_down")
	check("R8 down moves the cursor and shows the heading", jl.cursor_id() == "b" and jl.description_text() == "Second")
	await press("interact")
	check("R9 the book shows only the chosen entry", menu.book().title_label.text == "Beta" and menu.book().left_body.text == "Two.")
	await press("move_right")
	await press("ui_cancel")
	check("R10 back lands on the same entry in the list", jl.cursor_id() == "b" and jl.row_texts()[1].begins_with(">"))
	G.add_journal_entry("c")
	await press("menu")
	await press("interact")
	check("R11 reopening starts at the top with all entries", jl.cursor_id() == "a" and jl.row_texts().size() == 3)
	await press("menu")
	await press("menu")
	G.journal = []
	await press_open()
	await press("interact")
	check("R12 an empty journal shows Nothing. and accept does nothing", jl.empty_shown() and jl.row_texts().is_empty())
	await press("interact")
	check("R13 no book from an empty list", not menu.book_is_open() and jl.visible)
	await press("move_down")
	menu.close()
	check("R14 closing the menu from anywhere resets the book", not menu.book_is_open() and not jl.visible)
	JDB.data_path = real_jpath
	JDB._loaded = false
	G.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(jfile))

	# Options page.
	await press_open()
	await press("move_down")
	await press("move_down")
	await press("interact")
	check("O1 Options section opened", menu.current_section() == "options")
	var opts = menu.page("options")
	var setting_rows: int = S.options().size()
	check("O2 one row per setting plus three actions", opts.row_count() == setting_rows + 3,
			str(opts.row_count()))
	var texts: Array = opts.row_texts()
	check("O3 rows named from Settings", "Music" in texts[1] and "Return to Title" in texts[setting_rows + 1], str(texts))
	await press("move_down")  # Music (second row)
	var before: int = S.get_value("music")
	await press("move_left")
	check("O4 left lowers music", S.get_value("music") == clampi(before - 1, 0, 10), str(S.get_value("music")))
	await press("move_right")
	check("O5 right raises it back", S.get_value("music") == before)
	for i in setting_rows - 1:
		await press("move_down")
	await press("interact")  # Controls
	check("O6 Controls panel opens", opts.mode() == "controls")
	await press("menu")
	check("O7 back closes the controls panel only", opts.mode() == "rows" and menu.current_section() == "options")
	await press("move_down")  # Return to Title
	await press("interact")
	check("O8 confirm asks", opts.mode() == "confirm")
	await press("interact")  # defaults to No
	check("O9 No goes back to the rows", opts.mode() == "rows" and menu.is_open)
	await press("interact")
	await press("move_left")  # Yes
	await press("interact")
	check("O10 Yes closes the menu and unpauses", not menu.is_open and not paused)
	await frames(70)  # let the fade out and in finish
	check("O10b the title is open", M._title.is_open)
	check("O11 Main is not busy afterwards", not M.busy)

	S.set_value("music", old_music)
	S.settings_path = old_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_menu_settings.cfg"))
	check("Z1 ends unpaused", not paused)
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
