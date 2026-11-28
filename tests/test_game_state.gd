extends SceneTree
## Story memory checks (flags, talked, devotion, play time, round trip, reset).
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_game_state.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

var fails := 0


func check(label: String, cond: bool) -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label)


func _init() -> void:
	var G: Node = load("res://scripts/core/game_state.gd").new()
	var seen := []
	G.flag_changed.connect(func(id, v): seen.append([id, v]))
	check("flag default false", G.get_flag("a.b") == false)
	check("flag custom default", G.get_flag("a.b", 5) == 5)
	G.set_flag("a.b")
	G.set_flag("a.b")
	check("flag set and signal once", G.get_flag("a.b") == true and seen.size() == 1)
	G.set_flag("n", 3)
	G.mark_talked("Room/Crow")
	check("talked", G.has_talked("Room/Crow") and not G.has_talked("Room/Edrin"))
	G.devotion = 2
	G.crow_pool_index["c"] = 1
	G._process(1.0)
	check("playtime frozen when not counting", G.playtime_sec == 0.0)
	G.counting = true
	G._process(1.5)
	check("playtime counts", is_equal_approx(G.playtime_sec, 1.5))
	var d: Dictionary = G.to_dict()
	var d2: Dictionary = JSON.parse_string(JSON.stringify(d))  # as a save file would
	var H: Node = load("res://scripts/core/game_state.gd").new()
	H.from_dict(d2)
	check("round trip via JSON", H.get_flag("a.b") == true and int(H.get_flag("n", 0)) == 3
		and H.has_talked("Room/Crow") and H.devotion == 2 and H.crow_pool_index["c"] == 1
		and int(H.crow_pool_index["c"]) == 1)
	var K: Node = load("res://scripts/core/game_state.gd").new()
	K.from_dict(d)
	check("direct round trip lossless", K.to_dict() == d)
	K.free()
	G.reset()
	check("reset clears", G.flags.is_empty() and G.talked.is_empty() and G.devotion == 0
		and G.playtime_sec == 0.0 and not G.counting and G.crow_pool_index.is_empty())
	G.free()
	H.free()

	# Items and journal in saves
	var A: Node = load("res://scripts/core/game_state.gd").new()
	A.reset()
	A.add_item("debug_pebble", 3)
	A.add_journal_entry("childhood_shadow_dog")  # already there from the start: refused
	var ad: Dictionary = A.to_dict()
	var ad2: Dictionary = JSON.parse_string(JSON.stringify(ad))
	var B: Node = load("res://scripts/core/game_state.gd").new()
	B.from_dict(ad2)
	check("items and journal survive a JSON round trip", B.item_count("debug_pebble") == 3
		and B.items["debug_pebble"] is int and B.journal == ["childhood_shadow_dog"])
	var C: Node = load("res://scripts/core/game_state.gd").new()
	C.from_dict(ad)
	check("items and journal direct round trip lossless", C.to_dict() == ad)
	var old: Node = load("res://scripts/core/game_state.gd").new()
	old.add_item("debug_pebble")
	old.from_dict({"flags": {"a": true}, "talked": {}, "devotion": 1, "crow_pool_index": {}})
	check("old save without the keys: no items, start entry", old.items.is_empty()
		and old.journal == ["childhood_shadow_dog"] and old.get_flag("a") == true and old.devotion == 1)
	old.from_dict({})
	check("empty dict loads clean", old.flags.is_empty() and old.items.is_empty() and old.devotion == 0
		and old.journal == ["childhood_shadow_dog"])
	var sig := []
	old.inventory_changed.connect(func(i, n): sig.append(i))
	old.journal_changed.connect(func(i): sig.append(i))
	old.from_dict(ad)
	old.reset()
	check("from_dict and reset emit no item/journal signals", sig.is_empty())

	var garbage := [
		{"flags": []},
		{"talked": "x"},
		{"items": "x"},
		{"items": {"debug_pebble": -2, "nope": 1, "debug_pebble2": "a"}},
		{"items": {"debug_pebble": 500}},
		{"items": {"debug_pebble": "3"}},
		{"journal": {}},
		{"journal": [1, "nope", "childhood_shadow_dog", "childhood_shadow_dog"]},
		{"crow_pool_index": {"c": "x"}},
		{"crow_pool_index": []},
		{"devotion": "high"},
		{"flags": 5, "talked": null, "items": [], "journal": "x", "crow_pool_index": 1, "devotion": []},
	]
	var clean := true
	var i := 0
	for g in garbage:
		var Z: Node = load("res://scripts/core/game_state.gd").new()
		Z.from_dict(g)
		var z: Dictionary = Z.to_dict()
		var good: bool = typeof(z["flags"]) == TYPE_DICTIONARY and typeof(z["talked"]) == TYPE_DICTIONARY \
			and typeof(z["items"]) == TYPE_DICTIONARY and typeof(z["journal"]) == TYPE_ARRAY \
			and typeof(z["crow_pool_index"]) == TYPE_DICTIONARY and typeof(z["devotion"]) == TYPE_INT \
			and z["journal"] == ["childhood_shadow_dog"]
		for k in z["items"]:
			good = good and k == "debug_pebble" and z["items"][k] is int and z["items"][k] >= 1 and z["items"][k] <= 99
		for k in z["crow_pool_index"]:
			good = good and z["crow_pool_index"][k] is int
		if not good:
			print("  garbage case %d came out dirty: %s" % [i, z])
			clean = false
		Z.free()
		i += 1
	check("garbage cases never throw and come out clean", clean)
	var P: Node = load("res://scripts/core/game_state.gd").new()
	P.from_dict({"items": {"debug_pebble": 500, "nope": 1}})
	check("counts clamp to max_stack, unknown ids dropped", P.items == {"debug_pebble": 99})
	P.from_dict({"items": {"debug_pebble": 2.9}})
	check("float counts cast to int", P.items == {"debug_pebble": 2} and P.items["debug_pebble"] is int)
	for n in [A, B, C, old, P]:
		n.free()
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
