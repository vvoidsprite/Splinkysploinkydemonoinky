extends SceneTree
## Inventory checks (add/remove/count, limits, signals, list order, real items.json).
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_inventory.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const ItemDB := preload("res://scripts/core/item_db.gd")
const TEST_FILE := "user://test_items.json"

var fails := 0


func check(label: String, cond: bool) -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label)


func _init() -> void:
	var real_path: String = ItemDB.data_path

	# The real file first
	ItemDB.reload_data()
	check("real items.json has debug_pebble", ItemDB.has("debug_pebble")
		and ItemDB.get_def("debug_pebble")["name"] != "" and ItemDB.get_def("debug_pebble")["max_stack"] == 99)
	check("real items.json has the Act 1 servant key and charcoal (single, with names)",
		ItemDB.has("servant_key") and ItemDB.has("charcoal") and ItemDB.get_def("servant_key")["max_stack"] == 1
		and ItemDB.get_def("charcoal")["name"] == "Charcoal Stick" and ItemDB.get_def("servant_key")["name"] == "Small Iron Key")

	var f := FileAccess.open(TEST_FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"items": {
		"apple": {"name": "Apple", "description": "Red.", "max_stack": 3, "icon": ""},
		"key": {"name": "Brass Key", "description": "Opens something."},
	}}))
	f.close()
	ItemDB.data_path = TEST_FILE
	ItemDB.reload_data()

	var G: Node = load("res://scripts/core/game_state.gd").new()
	var seen := []
	G.inventory_changed.connect(func(id, n): seen.append([id, n]))

	check("db normalises defaults", ItemDB.get_def("key") == {"name": "Brass Key", "description": "Opens something.", "max_stack": 99, "icon": ""}
		and ItemDB.get_def("nope").is_empty() and ItemDB.ids() == ["apple", "key"])
	check("starts empty", G.items.is_empty() and G.inventory_list().is_empty() and not G.has_item("apple"))
	check("add ok", G.add_item("apple") and G.item_count("apple") == 1 and G.has_item("apple"))
	check("add signal has new count", seen == [["apple", 1]])
	check("add several", G.add_item("apple", 1) and G.item_count("apple") == 2 and G.has_item("apple", 2) and not G.has_item("apple", 3))
	seen.clear()
	check("unknown id refused", not G.add_item("ghost") and not G.items.has("ghost"))
	check("count 0 refused", not G.add_item("apple", 0))
	check("negative count refused", not G.add_item("apple", -2) and G.item_count("apple") == 2)
	check("refused calls emit nothing", seen.is_empty())
	check("clamps to max_stack", G.add_item("apple", 10) and G.item_count("apple") == 3 and seen == [["apple", 3]])
	seen.clear()
	G.add_item("apple")
	check("already full: no change, no signal", G.item_count("apple") == 3 and seen.is_empty())
	check("remove more than held fails untouched", not G.remove_item("apple", 4) and G.item_count("apple") == 3 and seen.is_empty())
	check("remove unknown/unheld fails", not G.remove_item("key") and not G.remove_item("ghost"))
	check("remove some", G.remove_item("apple", 2) and G.item_count("apple") == 1 and seen == [["apple", 1]])
	seen.clear()
	check("remove count 0 refused", not G.remove_item("apple", 0))
	check("remove to zero erases", G.remove_item("apple") and not G.items.has("apple") and seen == [["apple", 0]])
	G.add_item("key", 2)
	G.add_item("apple", 1)
	G.add_item("key", 1)
	var list: Array = G.inventory_list()
	check("list order is pickup order", list.size() == 2 and list[0]["id"] == "key" and list[1]["id"] == "apple")
	check("list fields", list[0] == {"id": "key", "name": "Brass Key", "description": "Opens something.", "count": 3, "icon": ""}
		and list[1]["name"] == "Apple" and list[1]["count"] == 1)
	G.reset()
	check("reset empties items", G.items.is_empty())
	G.free()

	# A broken file means no items, not a crash
	f = FileAccess.open(TEST_FILE, FileAccess.WRITE)
	f.store_string("{ not json")
	f.close()
	ItemDB.reload_data()
	check("broken file reads as empty database", ItemDB.ids().is_empty() and not ItemDB.has("apple"))

	ItemDB.data_path = real_path
	ItemDB.reload_data()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FILE))
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
