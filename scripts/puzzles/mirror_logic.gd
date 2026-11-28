extends RefCounted
## The mirror puzzle's rules, with no scenes: a 7x4 grid of slots shared by two rooms that mirror each
## other left to right (the Old Faith shrine and the chapel). State is kept in SHRINE coordinates; the
## chapel shows a piece at chapel slot (6 - x, y). Slot (x, y) is the walk cell (6 + x, 7 + y) in both
## rooms, so its centre is at px (104 + 16x, 120 + 16y). y = 0 is the row next to the altar.
##
## Pieces: candle and banner are light (Maren pushes them), the table is heavy (only Edrin moves it).
## A push moves a piece one slot. It fails if the slot is off the grid, blocked in either room, or holds
## another piece. When Maren pushes, she must also have a free slot to stand on behind the piece, so a
## piece pushed along the altar row needs the slot behind it empty (this is what makes the table go last).
## Edrin's pushes need no standing slot. No class_name: preload this file.

const W := 7
const H := 4
## Slots blocked in both rooms, in shrine coordinates: the fallen stone (3,1) in the shrine and the two
## pews, which sit at chapel slots (5,2) and (1,2).
const BLOCKED: Array[Vector2i] = [Vector2i(3, 1), Vector2i(1, 2), Vector2i(5, 2)]
const PIECES: Array[String] = ["candle", "banner", "table"]
const HEAVY: Array[String] = ["table"]
const START := {"candle": Vector2i(2, 3), "banner": Vector2i(4, 2), "table": Vector2i(3, 2)}
const TARGET := {"candle": Vector2i(1, 0), "banner": Vector2i(5, 0), "table": Vector2i(3, 0)}
const FLAG_PREFIX := "act1.mirror."
## Shrine directions (y grows away from the altar).
const NORTH := Vector2i(0, -1)  # toward the altar
const SOUTH := Vector2i(0, 1)
const WEST := Vector2i(-1, 0)
const EAST := Vector2i(1, 0)

var pos := {}
var twin_moved := false  # true once any twin has moved (the "something scrapes in the other room" line)


func _init() -> void:
	reset()


func reset() -> void:
	pos = START.duplicate()


static func is_heavy(piece: String) -> bool:
	return piece in HEAVY


static func in_grid(slot: Vector2i) -> bool:
	return slot.x >= 0 and slot.x < W and slot.y >= 0 and slot.y < H


## A slot's walk cell in either room, and its centre in pixels.
static func slot_cell(slot: Vector2i) -> Vector2i:
	return Vector2i(6 + slot.x, 7 + slot.y)


static func slot_center(slot: Vector2i) -> Vector2:
	return Vector2(104 + 16 * slot.x, 120 + 16 * slot.y)


## The chapel slot that shows a piece held in a shrine slot (and the other way round).
static func mirror_slot(slot: Vector2i) -> Vector2i:
	return Vector2i(W - 1 - slot.x, slot.y)


## A direction seen in the chapel, as the shrine direction it moves the piece in.
static func chapel_to_shrine(dir: Vector2i) -> Vector2i:
	return Vector2i(-dir.x, dir.y)


## The direction words Edrin offers, as chapel directions (what the player sees in the chapel).
static func chapel_dir(word: String) -> Vector2i:
	match word:
		"left":
			return Vector2i(-1, 0)
		"right":
			return Vector2i(1, 0)
		"toward":
			return NORTH
		"away":
			return SOUTH
	return Vector2i.ZERO


func piece_at(slot: Vector2i) -> String:
	for p in PIECES:
		if pos[p] == slot:
			return p
	return ""


func is_blocked(slot: Vector2i) -> bool:
	return slot in BLOCKED


## Why a push would fail ("" if it would work): "off", "blocked", "piece", "stand" or "heavy".
func why_not(piece: String, dir: Vector2i, by_edrin := false) -> String:
	if not pos.has(piece) or dir == Vector2i.ZERO:
		return "off"
	if is_heavy(piece) and not by_edrin:
		return "heavy"
	var to: Vector2i = pos[piece] + dir
	if not in_grid(to):
		return "off"
	if is_blocked(to):
		return "blocked"
	if piece_at(to) != "":
		return "piece"
	if not by_edrin:
		var stand: Vector2i = pos[piece] - dir
		if is_blocked(stand) or piece_at(stand) != "":
			return "stand"
	return ""


func can_push(piece: String, dir: Vector2i, by_edrin := false) -> bool:
	return why_not(piece, dir, by_edrin) == ""


## Moves the piece one slot in `dir` (shrine direction). Returns false and changes nothing if it cannot.
func push(piece: String, dir: Vector2i, by_edrin := false) -> bool:
	if not can_push(piece, dir, by_edrin):
		return false
	pos[piece] = pos[piece] + dir
	twin_moved = true
	return true


func is_solved() -> bool:
	for p in PIECES:
		if pos[p] != TARGET[p]:
			return false
	return true


func on_target(piece: String) -> bool:
	return pos[piece] == TARGET[piece]


## All legal moves from the current state as [piece, dir, by_edrin], for the solvability search.
func moves() -> Array:
	var out := []
	for p in PIECES:
		for d in [NORTH, SOUTH, WEST, EAST]:
			if can_push(p, d, is_heavy(p)):
				out.append([p, d, is_heavy(p)])
	return out


## True if some sequence of legal moves reaches the solved state (breadth-first over the small state space).
func solvable() -> bool:
	var original := pos.duplicate()
	var seen := {_key(): true}
	var queue: Array = [pos.duplicate()]
	var head := 0
	var found := false
	while head < queue.size() and not found:
		pos = queue[head]
		head += 1
		if is_solved():
			found = true
			break
		for m in moves():
			var saved := pos.duplicate()
			pos[m[0]] = pos[m[0]] + m[1]
			var k := _key()
			if not seen.has(k):
				seen[k] = true
				queue.append(pos.duplicate())
			pos = saved
	pos = original
	return found


## "candle:2,3 banner:4,2 table:3,2" (a stable key for one arrangement).
func _key() -> String:
	var parts := []
	for p in PIECES:
		parts.append("%s:%d,%d" % [p, pos[p].x, pos[p].y])
	return " ".join(parts)


# --- Saving: positions are "x,y" strings (JSON turns numbers into floats) ---------------------------

static func slot_to_string(slot: Vector2i) -> String:
	return "%d,%d" % [slot.x, slot.y]


static func slot_from_string(s: Variant, fallback: Vector2i) -> Vector2i:
	var parts := str(s).split(",")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return fallback
	var v := Vector2i(int(parts[0]), int(parts[1]))
	return v if in_grid(v) and not v in BLOCKED else fallback


## {"act1.mirror.candle": "2,3", ...}
func to_flags() -> Dictionary:
	var d := {}
	for p in PIECES:
		d[FLAG_PREFIX + p] = slot_to_string(pos[p])
	return d


## Loads positions from a flag getter (a Callable taking the flag id). Missing or bad values mean the start slot.
## Two pieces claiming one slot (a hand-edited save) fall back to the start layout.
func from_flags(get_flag: Callable) -> void:
	var loaded := {}
	for p in PIECES:
		var raw = get_flag.call(FLAG_PREFIX + p)
		loaded[p] = slot_from_string(raw, START[p]) if raw is String else START[p]
	var used := {}
	for p in PIECES:
		if used.has(loaded[p]):
			reset()
			return
		used[loaded[p]] = true
	pos = loaded


## Writes the positions through a flag setter (Callable taking id and value).
func save_flags(set_flag: Callable) -> void:
	var f := to_flags()
	for k in f:
		set_flag.call(k, f[k])


func to_dict() -> Dictionary:
	return to_flags()


func from_dict(d: Dictionary) -> void:
	from_flags(func(id): return d.get(id))
