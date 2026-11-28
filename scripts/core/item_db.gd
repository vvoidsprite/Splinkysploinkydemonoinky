extends RefCounted
## Item definitions from data/items.json. Static only, lazy-loaded. A broken file means "no items".

const DEFAULT_STACK := 99

static var data_path := "res://data/items.json"

static var _cache: Dictionary = {}
static var _loaded := false


static func reload_data() -> void:
	_cache = {}
	_loaded = true
	var raw := FileAccess.get_file_as_string(data_path)
	var json := JSON.new()
	if json.parse(raw) != OK:
		push_error("%s parse error at line %d: %s" % [data_path, json.get_error_line(), json.get_error_message()])
		return
	if typeof(json.data) != TYPE_DICTIONARY or typeof(json.data.get("items", {})) != TYPE_DICTIONARY:
		push_error("%s: expected an object with an \"items\" object" % data_path)
		return
	var items: Dictionary = json.data.get("items", {})
	for id in items:
		if typeof(id) != TYPE_STRING or typeof(items[id]) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = items[id]
		var stack := DEFAULT_STACK
		if typeof(d.get("max_stack")) in [TYPE_INT, TYPE_FLOAT]:
			stack = maxi(1, int(d["max_stack"]))
		_cache[id] = {
			"name": str(d.get("name", id)),
			"description": str(d.get("description", "")),
			"max_stack": stack,
			"icon": str(d.get("icon", "")),
		}


static func _ensure() -> void:
	if not _loaded:
		reload_data()


static func has(id: String) -> bool:
	_ensure()
	return _cache.has(id)


static func ids() -> Array:
	_ensure()
	return _cache.keys()


## Normalised {name, description, max_stack, icon}, or {} for an unknown id.
static func get_def(id: String) -> Dictionary:
	_ensure()
	if not _cache.has(id):
		return {}
	return (_cache[id] as Dictionary).duplicate()
