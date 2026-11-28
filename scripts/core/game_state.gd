extends Node
## Story memory: what has happened so far (flags), who Maren has talked to, play time,
## the hidden devotion tally, what she carries (items) and her diary (journal).
## Autoload "GameState". Saved/loaded via to_dict/from_dict.

const ItemDB := preload("res://scripts/core/item_db.gd")
const JournalDB := preload("res://scripts/core/journal_db.gd")

signal flag_changed(id: String, value: Variant)
signal inventory_changed(item_id: String, count: int)  # count after the change (0 = gone)
signal journal_changed(entry_id: String)  # emitted when an entry is newly unlocked

var flags: Dictionary = {}
var talked: Dictionary = {}
var devotion: int = 0
var crow_pool_index: Dictionary = {}  # crow_id -> next repeat line to play
var items: Dictionary = {}  # item_id -> int, insertion order = pickup order
var journal: Array = []  # unlocked entry ids (Strings), unlock order
var playtime_sec: float = 0.0
var counting: bool = false  # play time only advances while true


func _init() -> void:
	_sync_journal()


func _process(delta: float) -> void:
	if counting:
		playtime_sec += delta


func reset() -> void:
	flags = {}
	talked = {}
	devotion = 0
	crow_pool_index = {}
	items = {}
	journal = []
	_sync_journal()
	playtime_sec = 0.0
	counting = false


func set_flag(id: String, value: Variant = true) -> void:
	if flags.has(id) and flags[id] == value:
		return
	flags[id] = value
	flag_changed.emit(id, value)
	if value:
		for entry_id in JournalDB.ids_for_flag(id):
			add_journal_entry(entry_id)


func get_flag(id: String, default: Variant = false) -> Variant:
	return flags.get(id, default)


func mark_talked(key: String) -> void:
	talked[key] = true


func has_talked(key: String) -> bool:
	return talked.get(key, false)


# --- Items -------------------------------------------------------------------

## False for an unknown id or count < 1. Clamps to the item's max_stack.
func add_item(id: String, count: int = 1) -> bool:
	if count < 1 or not ItemDB.has(id):
		return false
	var cap: int = ItemDB.get_def(id)["max_stack"]
	var have: int = item_count(id)
	var now := mini(have + count, cap)
	if now != have:
		items[id] = now
		inventory_changed.emit(id, now)
	return true


## False (and no change) if fewer than count are held.
func remove_item(id: String, count: int = 1) -> bool:
	if count < 1 or item_count(id) < count:
		return false
	var now := item_count(id) - count
	if now <= 0:
		items.erase(id)
		now = 0
	else:
		items[id] = now
	inventory_changed.emit(id, now)
	return true


func has_item(id: String, count: int = 1) -> bool:
	return count >= 1 and item_count(id) >= count


func item_count(id: String) -> int:
	return int(items.get(id, 0))


## For the view: [{id, name, description, count, icon}] in pickup order.
func inventory_list() -> Array:
	var out: Array = []
	for id in items:
		var def: Dictionary = ItemDB.get_def(id)
		if def.is_empty():
			continue
		out.append({"id": id, "name": def["name"], "description": def["description"],
			"count": int(items[id]), "icon": def["icon"]})
	return out


# --- Journal -----------------------------------------------------------------

## False for an unknown id or an entry that is already unlocked.
func add_journal_entry(id: String) -> bool:
	if not JournalDB.has(id) or journal.has(id):
		return false
	journal.append(id)
	journal_changed.emit(id)
	return true


func has_journal_entry(id: String) -> bool:
	return journal.has(id)


## For the view: [{id, title, heading, text, image, hand}] for unlocked entries, in journal.json order.
func journal_list() -> Array:
	var out: Array = []
	for id in JournalDB.ids():
		if journal.has(id):
			out.append(JournalDB.get_entry(id))
	return out


## Silently adds the start entries and the entries whose unlock flag is already set.
func _sync_journal() -> void:
	for id in JournalDB.start_ids():
		if not journal.has(id):
			journal.append(id)
	for flag_id in flags:
		if typeof(flag_id) == TYPE_STRING and flags[flag_id]:
			for id in JournalDB.ids_for_flag(flag_id):
				if not journal.has(id):
					journal.append(id)


# --- Saving ------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {
		"flags": flags.duplicate(true),
		"talked": talked.duplicate(true),
		"devotion": devotion,
		"crow_pool_index": crow_pool_index.duplicate(true),
		"items": items.duplicate(),
		"journal": journal.duplicate(),
	}


## Restores state from to_dict() output (also tolerates JSON round-trips, where ints become floats).
## Never throws: a wrong-typed section becomes empty, bad entries are dropped. Emits no signals.
func from_dict(d: Dictionary) -> void:
	flags = _sanitize_dict(d.get("flags"))
	talked = _sanitize_dict(d.get("talked"))
	var dev: Variant = d.get("devotion", 0)
	devotion = int(dev) if typeof(dev) in [TYPE_INT, TYPE_FLOAT] else 0
	crow_pool_index = _sanitize_int_dict(d.get("crow_pool_index"))
	items = _sanitize_items(d.get("items"))
	journal = _sanitize_journal(d.get("journal"))
	_sync_journal()


static func _sanitize_dict(v: Variant) -> Dictionary:
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	return (v as Dictionary).duplicate(true)


static func _sanitize_int_dict(v: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(v) != TYPE_DICTIONARY:
		return out
	for k in v:
		if typeof(v[k]) in [TYPE_INT, TYPE_FLOAT]:
			out[k] = int(v[k])
	return out


static func _sanitize_items(v: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(v) != TYPE_DICTIONARY:
		return out
	for k in v:
		if typeof(k) != TYPE_STRING or not ItemDB.has(k):
			continue
		if typeof(v[k]) not in [TYPE_INT, TYPE_FLOAT] or v[k] < 1:
			continue
		out[k] = mini(int(v[k]), int(ItemDB.get_def(k)["max_stack"]))
	return out


static func _sanitize_journal(v: Variant) -> Array:
	var out: Array = []
	if typeof(v) != TYPE_ARRAY:
		return out
	for id in v:
		if typeof(id) == TYPE_STRING and JournalDB.has(id) and not out.has(id):
			out.append(id)
	return out
