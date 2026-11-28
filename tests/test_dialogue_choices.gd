extends SceneTree
## Dialogue box choices test. Run:
##   <godot> --path . --headless --fixed-fps 60 --script res://tests/test_dialogue_choices.gd

var fails := 0


func _initialize() -> void:
	_run()


func report(label: String, ok: bool) -> void:
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	await process_frame


func _run() -> void:
	var box = (load("res://scenes/ui/dialogue_box.tscn") as PackedScene).instantiate()
	root.add_child(box)
	await process_frame
	box._conversations["t_choice"] = [
		{"speaker": "Crow", "text": "Shall I keep this one?",
		 "choices": [{"text": "Keep it", "value": "save"}, {"text": "Not now", "value": "no"}]},
		{"speaker": "Crow", "text": "Done."},
	]
	box._conversations["t_plain"] = [{"speaker": "", "text": "One."}, {"speaker": "", "text": "Two."}]
	var got: Array = []
	var done := [false]
	box.chose.connect(func(v): got.append(v))
	box.finished.connect(func(): done[0] = true)

	# C1 mashing interact: first press finishes typing, line is not skipped
	box.play("t_choice")
	await _press("interact")
	report("C1 first press finishes typing, choices shown", box.is_open and box._choosing and box.choice_label.visible and got.is_empty())
	await _press("interact")
	report("C2 second press selects first choice", got == ["save"] and box.last_choice == "save")
	# C3 chose fires before finished
	await _press("interact")
	await _press("interact")
	report("C3 conversation finished afterward", done[0] and not box.is_open)

	# C4 cursor down then confirm
	got.clear()
	done[0] = false
	box.play("t_choice")
	await _press("interact")
	await _press("ui_down")
	await _press("interact")
	report("C4 ui_down picks second choice", got == ["no"] and box.last_choice == "no")
	box.close()

	# C5 wraps and move_up works
	box.play("t_choice")
	await _press("interact")
	await _press("move_up")
	report("C5 move_up wraps to last", box._cursor == 1)
	box.close()

	# C6 plain conversations unchanged
	got.clear()
	done[0] = false
	box.play("t_plain")
	await _press("interact")
	report("C6 plain line has no choices", not box._choosing and not box.choice_label.visible)
	await _press("interact")
	await _press("interact")
	await _press("interact")
	report("C7 plain conversation finishes with no chose", done[0] and got.is_empty())
	box.close()

	# C8 side logic: Maren left, anyone else right, narration none
	var Style = load("res://scripts/ui/dialogue_style.gd")
	report("C8 side_for", Style.side_for("Maren") == "left" and Style.side_for("maren") == "left"
		and Style.side_for("Edrin") == "right" and Style.side_for("Crow") == "right" and Style.side_for("") == "")
	box.show_line("Hello.", "Maren")
	report("C9 Maren: left tab and portrait", box.side == "left" and box.name_tab.visible and box.portrait.visible
		and box.portrait.position.x < Style.BOX_W / 2.0 and box.name_tab.position.x < Style.BOX_W / 2.0)
	box.show_line("Hello.", "Edrin")
	report("C10 Edrin: right tab and portrait", box.side == "right" and box.name_tab.visible and box.portrait.visible
		and box.portrait.position.x > Style.BOX_W / 2.0 - 1 and box.name_tab.position.x > Style.BOX_W / 2.0 and box.name_label.text == "Edrin")
	box.show_line("Wind.", "")
	report("C11 narration: no tab, no portrait", box.side == "" and not box.name_tab.visible and not box.portrait.visible)
	box.close()

	# C12 portrait falls back to the placeholder; a per-speaker file would be picked up by name
	var ph = load(Style.PLACEHOLDER)
	report("C12 unknown speaker uses placeholder", ph != null and Style.portrait_for("Nobody At All") == ph)
	report("C13 portrait path is per speaker, lowercase", Style.portrait_path("Maren") == "res://assets/portraits/maren.png")

	# C14 box is narrower than the screen, centred, and every written line fits in 3 lines
	var rect: Rect2 = box.box.get_global_rect()
	report("C14 box ~70-75% wide and centred", absf(rect.size.x / 640.0 - 0.72) < 0.04 and absf(rect.get_center().x - 320.0) < 1.0)
	var worst := 0
	for id in box._conversations:
		for ln in box._conversations[id]:
			var tp := TextParagraph.new()
			tp.width = box.text_label.size.x
			tp.break_flags = TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_MANDATORY
			tp.add_string(str(ln.get("text", "")), Style.font(), Style.FONT_SIZE)
			worst = maxi(worst, tp.get_line_count())
	# the headless text server cannot measure text, so there the check only counts as skipped
	var measurable: bool = Style.font().get_string_size("WWWW", HORIZONTAL_ALIGNMENT_LEFT, -1, Style.FONT_SIZE).x > 0.0
	report("C15 every dialogue line fits in 3 lines (worst %d%s)" % [worst, "" if measurable else ", skipped: headless"], worst <= 3 or not measurable)
	box.close()

	# C16 ids are unique across every dialogue file, and every key in an act1_* file starts with a1_
	var seen := {}
	var dups := []
	var bad_prefix := []
	var long_lines := []
	for path in [box.DATA_PATH] + box.EXTRA_FILES:
		if not FileAccess.file_exists(path):
			continue
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(path)) != OK or typeof(json.data) != TYPE_DICTIONARY:
			dups.append(path + " does not parse")
			continue
		var convs: Dictionary = json.data.get("conversations", {})
		var is_act1: bool = path.get_file().begins_with("act1_")
		for id in convs:
			if seen.has(id):
				dups.append("%s (%s and %s)" % [id, seen[id], path.get_file()])
			seen[id] = path.get_file()
			if is_act1 and not str(id).begins_with("a1_"):
				bad_prefix.append(str(id))
			for ln in convs[id]:
				# C17 every text is at most 110 characters (the headless guard for the 3-line rule)
				if str(ln.get("text", "")).length() > 110:
					long_lines.append(str(id))
	report("C16 no duplicate ids across files; act1 files use a1_ keys only [%s %s]" % [", ".join(dups), ", ".join(bad_prefix)], dups.is_empty() and bad_prefix.is_empty())
	report("C17 every line is at most 110 characters [%s]" % ", ".join(long_lines), long_lines.is_empty())
	report("C18 the merged data has the Act 1 files' keys and text_of works",
		box._conversations.has("a1_card_start") and box.text_of("a1_card_end") == "End of Act One" and box.text_of("no_such_key") == "")

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
