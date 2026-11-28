extends SceneTree
## Journal handwriting: every Act 1 entry has a hand, each hand has its own look, and the "journal
## taken" scare plays on the book (wait, overwrite to red, shake, slam shut) and gives the menu back.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_journal_hands.gd

var fails := 0


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	var DB: Script = load("res://scripts/core/journal_db.gd")
	var Art: Script = load("res://scripts/ui/journal_art.gd")
	var M: Node = root.get_node("Main")
	var G: Node = root.get_node("GameState")
	var P: Node = M.get_node("World/Player")
	var menu: Node = M.get_node("GameMenu")
	G.reset()

	var want := {"caldris_right_thing": "caldris", "spell_verse_1": "verse", "old_faith_crypt_1": "maren", "leak_1": "leak"}
	var ok := true
	for id in want:
		ok = ok and str(DB.get_entry(id).get("hand", "")) == want[id]
	check("H1 the four Act 1 entries have their hands", ok)
	check("H2 older entries default to Maren's hand", str(DB.get_entry("diary_1").get("hand", "")) == "maren" if not DB.get_entry("diary_1").is_empty() else true)
	var looks := {}
	for h in ["maren", "caldris", "verse", "leak", "order"]:
		looks[h] = Art.hand_style(h)
	check("H3 every hand has a style", looks.values().all(func(s): return s.has("font") and s.has("size") and s.has("color")))
	check("H4 Caldris is violet-grey, the leak is red and upper case", looks["caldris"]["color"] != looks["maren"]["color"] and looks["leak"]["color"].r > 0.4 and looks["leak"]["upper"] == true)
	check("H5 the verse is on its own paper", looks["verse"]["paper"] != looks["maren"]["paper"] if looks["maren"].has("paper") else looks["verse"]["paper"] != null)
	check("H6 the Order's page is crossed out", looks["order"]["cross"] == true)
	check("H7 an unknown hand falls back to Maren", Art.hand_style("zzz")["color"] == looks["maren"]["color"])

	# The scare.
	M.enter_directly("gate", "start")
	await frames(5)
	G.set_flag("act1.caldris_page_1")
	G.set_flag("act1.j1_done")
	var done := []
	var run_scare := func():
		await M.play_journal_scare("caldris_right_thing", "leak_1")
		done.append(true)
	run_scare.call()
	await frames(3)
	check("H8 the scare opens the book on the entry while the player is frozen", menu.is_open and menu.book_is_open() and P.frozen)
	var book: Node = menu.book()
	var original: String = book.shown_text()
	var scaring := false
	for i in 120:
		if book.is_scaring():
			scaring = true
			break
		await physics_frame
	check("H9 the scare starts once the book is open", scaring)
	var saw_red := false
	var saw_shake := false
	for i in 900:
		await physics_frame
		var ph: String = str(book.scare_phase())
		if ph == "overwrite" and book.shown_text() != original:
			saw_red = true
		if ph == "shake":
			saw_shake = true
		if not done.is_empty():
			break
	check("H10 the text is overwritten and the book shakes", saw_red and saw_shake)
	check("H11 the scare ends: menu closed, player free but holding input", done == [true] and not menu.is_open and not P.frozen and P.hold_until_release)
	check("H12 the book is idle again", not book.is_scaring())
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
