extends RefCounted
## Journal entry definitions from data/journal.json (file order = book order). Static only, lazy-loaded.

static var data_path := "res://data/journal.json"

static var _entries: Array = []  # normalised entries, file order
static var _by_id: Dictionary = {}
static var _loaded := false


static func reload_data() -> void:
	_entries = []
	_by_id = {}
	_loaded = true
	var raw := FileAccess.get_file_as_string(data_path)
	var json := JSON.new()
	if json.parse(raw) != OK:
		push_error("%s parse error at line %d: %s" % [data_path, json.get_error_line(), json.get_error_message()])
		return
	if typeof(json.data) != TYPE_DICTIONARY or typeof(json.data.get("entries", [])) != TYPE_ARRAY:
		push_error("%s: expected an object with an \"entries\" array" % data_path)
		return
	for e in json.data.get("entries", []):
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var id := str(e.get("id", ""))
		if id == "":
			push_warning("%s: entry without an id skipped" % data_path)
			continue
		if _by_id.has(id):
			push_warning("%s: duplicate entry id '%s' skipped" % [data_path, id])
			continue
		var t: Variant = e.get("text", "")
		var text := ""
		if typeof(t) == TYPE_ARRAY:
			var parts := PackedStringArray()
			for p in t:
				parts.append(str(p))
			text = "\n\n".join(parts)
		else:
			text = str(t)
		var entry := {
			"id": id,
			"title": str(e.get("title", "")),
			"heading": str(e.get("heading", "")),
			"text": text,
			"image": str(e.get("image", "")),
			"hand": _hand(e.get("hand", "maren")),
			"start": e.get("start", false) == true,
			"unlock_flag": str(e.get("unlock_flag", "")),
		}
		_entries.append(entry)
		_by_id[id] = entry


static func _ensure() -> void:
	if not _loaded:
		reload_data()


static func has(id: String) -> bool:
	_ensure()
	return _by_id.has(id)


## Entry ids in file order.
static func ids() -> Array:
	_ensure()
	var out: Array = []
	for e in _entries:
		out.append(e["id"])
	return out


## Normalised {id, title, heading, text, image, hand}, or {} for an unknown id.
static func get_entry(id: String) -> Dictionary:
	_ensure()
	if not _by_id.has(id):
		return {}
	var e: Dictionary = _by_id[id]
	return {"id": e["id"], "title": e["title"], "heading": e["heading"], "text": e["text"], "image": e["image"], "hand": e["hand"]}


static func start_ids() -> Array:
	_ensure()
	var out: Array = []
	for e in _entries:
		if e["start"]:
			out.append(e["id"])
	return out


static func ids_for_flag(flag: String) -> Array:
	_ensure()
	var out: Array = []
	if flag == "":
		return out
	for e in _entries:
		if e["unlock_flag"] == flag:
			out.append(e["id"])
	return out


## The handwriting of an entry: "maren" (default), "caldris", "verse", "leak" or "order". Unknown = maren.
static func _hand(v: Variant) -> String:
	var h := str(v)
	return h if h in ["maren", "caldris", "verse", "leak", "order"] else "maren"
