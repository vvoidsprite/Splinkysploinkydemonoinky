extends SceneTree
## Journal checks (start entries, flag unlocks, order, text joining, real journal.json).
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_journal_state.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const JournalDB := preload("res://scripts/core/journal_db.gd")
const TEST_FILE := "user://test_journal.json"

var fails := 0


func check(label: String, cond: bool) -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label)


func _init() -> void:
	var real_path: String = JournalDB.data_path

	# The real file first
	JournalDB.reload_data()
	var e: Dictionary = JournalDB.get_entry("childhood_shadow_dog")
	check("real journal has childhood_shadow_dog", not e.is_empty() and e["title"] == "The Shadow Dog")
	check("real entry is a start entry", "childhood_shadow_dog" in JournalDB.start_ids())
	check("real entry text is non-empty and never names Caldris", e["text"] != "" and not (e["text"] as String).contains("Caldris"))
	check("real entry image exists", e["image"] != "" and FileAccess.file_exists(e["image"])
		and ResourceLoader.exists(e["image"]))
	check("real entry paragraphs joined with blank line", (e["text"] as String).contains("\n\n"))

	var f := FileAccess.open(TEST_FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"entries": [
		{"id": "a_start", "title": "A", "start": true, "text": ["one", "two"]},
		{"id": "b_flag", "title": "B", "heading": "H", "image": "res://x.png", "unlock_flag": "test.flag", "text": "single"},
		{"id": "c_plain", "title": "C", "text": "plain"},
		{"id": "c_plain", "title": "dup", "text": "dup"},
		{"title": "no id"},
	]}))
	f.close()
	JournalDB.data_path = TEST_FILE
	JournalDB.reload_data()
	check("db skips duplicate and id-less entries", JournalDB.ids() == ["a_start", "b_flag", "c_plain"]
		and JournalDB.get_entry("c_plain")["title"] == "C")
	check("db helper lists", JournalDB.start_ids() == ["a_start"] and JournalDB.ids_for_flag("test.flag") == ["b_flag"]
		and JournalDB.ids_for_flag("other").is_empty() and JournalDB.ids_for_flag("").is_empty())

	var G: Node = load("res://scripts/core/game_state.gd").new()
	var seen := []
	G.journal_changed.connect(func(id): seen.append(id))
	G.reset()
	check("reset unlocks only the start entry", G.journal == ["a_start"] and seen.is_empty())
	check("has_journal_entry", G.has_journal_entry("a_start") and not G.has_journal_entry("b_flag"))
	G.set_flag("test.flag")
	check("flag unlocks its entry, signal once", G.journal == ["a_start", "b_flag"] and seen == ["b_flag"])
	G.set_flag("test.flag", false)
	G.set_flag("test.flag", true)
	check("re-setting the flag does not unlock twice", G.journal == ["a_start", "b_flag"] and seen == ["b_flag"])
	check("unknown id refused", not G.add_journal_entry("nope"))
	check("repeat refused", not G.add_journal_entry("a_start") and not G.add_journal_entry("b_flag"))
	check("refused calls emit nothing", seen == ["b_flag"])
	check("add by code unlocks and signals", G.add_journal_entry("c_plain") and seen == ["b_flag", "c_plain"])

	G.reset()
	G.add_journal_entry("c_plain")
	G.add_journal_entry("b_flag")
	var list: Array = G.journal_list()
	check("list follows file order, not unlock order", list.size() == 3 and list[0]["id"] == "a_start"
		and list[1]["id"] == "b_flag" and list[2]["id"] == "c_plain")
	check("list fields", list[1] == {"id": "b_flag", "title": "B", "heading": "H", "text": "single", "image": "res://x.png", "hand": "maren"}
		and list[0]["heading"] == "" and list[0]["image"] == "")
	check("text array joined by blank line", list[0]["text"] == "one\n\ntwo")

	# Saved journal order is unlock order; a flag already set unlocks its entry on load
	var H: Node = load("res://scripts/core/game_state.gd").new()
	H.from_dict({"flags": {"test.flag": true}})
	check("old save: start entry plus set-flag entry", H.journal == ["a_start", "b_flag"] and H.items.is_empty())
	H.free()
	G.free()

	JournalDB.data_path = real_path
	JournalDB.reload_data()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FILE))
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
