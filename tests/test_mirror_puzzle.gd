extends SceneTree
## The mirror puzzle's rules (scripts/puzzles/mirror_logic.gd), checked without any scene: start state,
## blocked slots, chapel->shrine mirroring, the heavy table, the full solution, the table-first dead end,
## reset, and the saved "x,y" strings.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_mirror_puzzle.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const ML := preload("res://scripts/puzzles/mirror_logic.gd")

var fails := 0


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


## Plays [piece, direction word, by_edrin] steps; stops and returns the index of the first refused move (-1 = all ok).
func play(m, steps: Array) -> int:
	for i in steps.size():
		var s: Array = steps[i]
		if not m.push(s[0], s[1], s[2]):
			return i
	return -1


func run() -> void:
	var N := ML.NORTH
	var S := ML.SOUTH
	var W := ML.WEST
	var E := ML.EAST
	var m = ML.new()

	check("M1 start layout", m.pos["candle"] == Vector2i(2, 3) and m.pos["banner"] == Vector2i(4, 2) and m.pos["table"] == Vector2i(3, 2))
	check("M2 not solved at the start", not m.is_solved())
	check("M3 grid is 7x4", ML.W == 7 and ML.H == 4)
	check("M4 slot (0,0) is walk cell (6,7), centre (104,120)", ML.slot_cell(Vector2i(0, 0)) == Vector2i(6, 7) and ML.slot_center(Vector2i(0, 0)) == Vector2(104, 120))
	check("M5 slot (6,3) is walk cell (12,10)", ML.slot_cell(Vector2i(6, 3)) == Vector2i(12, 10))

	# Blocked slots (union of both rooms) and the edges.
	check("M6 the fallen stone blocks (3,1)", m.is_blocked(Vector2i(3, 1)))
	check("M7 the pews block (1,2) and (5,2)", m.is_blocked(Vector2i(1, 2)) and m.is_blocked(Vector2i(5, 2)))
	check("M8 the table cannot go straight north into the stone", m.why_not("table", N, true) == "blocked")
	check("M9 the banner cannot go east into the pew at (5,2)", m.why_not("banner", E) == "blocked")
	check("M10 the candle cannot go south off the grid", m.why_not("candle", S) == "off")
	check("M11 a piece cannot push into another piece", m.why_not("banner", W) == "piece")

	# Mirroring.
	check("M12 chapel slot of shrine (2,3) is (4,3)", ML.mirror_slot(Vector2i(2, 3)) == Vector2i(4, 3))
	check("M13 mirrored twice is the same slot", ML.mirror_slot(ML.mirror_slot(Vector2i(1, 2))) == Vector2i(1, 2))
	check("M14 chapel Right is shrine west", ML.chapel_to_shrine(ML.chapel_dir("right")) == W)
	check("M15 chapel Left is shrine east", ML.chapel_to_shrine(ML.chapel_dir("left")) == E)
	check("M16 toward/away the altar keep their sense", ML.chapel_to_shrine(ML.chapel_dir("toward")) == N and ML.chapel_to_shrine(ML.chapel_dir("away")) == S)
	check("M17 the pews are the mirror of each other", ML.mirror_slot(Vector2i(1, 2)) == Vector2i(5, 2))

	# The heavy piece refuses Maren.
	check("M18 Maren cannot push the table", m.why_not("table", W) == "heavy" and not m.push("table", W))
	check("M19 the table did not move", m.pos["table"] == Vector2i(3, 2))
	check("M20 Edrin can push it west", m.can_push("table", W, true))

	# The full solution (shrine directions): candle N,N,N,W; banner N,N,E; table (Edrin) W,N,N,E.
	var sol := [
		["candle", N, false], ["candle", N, false], ["candle", N, false], ["candle", W, false],
		["banner", N, false], ["banner", N, false], ["banner", E, false],
		["table", W, true], ["table", N, true], ["table", N, true], ["table", E, true],
	]
	check("M21 the planned solution plays without a refused move", play(m, sol) == -1)
	check("M22 and solves the puzzle", m.is_solved())

	# The same solution written in chapel words for Edrin: Right, Toward, Toward, Left.
	m.reset()
	var chapel_sol := [
		["candle", N, false], ["candle", N, false], ["candle", N, false], ["candle", W, false],
		["banner", N, false], ["banner", N, false], ["banner", E, false],
		["table", ML.chapel_to_shrine(ML.chapel_dir("right")), true],
		["table", ML.chapel_to_shrine(ML.chapel_dir("toward")), true],
		["table", ML.chapel_to_shrine(ML.chapel_dir("toward")), true],
		["table", ML.chapel_to_shrine(ML.chapel_dir("left")), true],
	]
	check("M23 Edrin's chapel words (Right, Toward, Toward, Left) solve it", play(m, chapel_sol) == -1 and m.is_solved())

	# Either of the light pieces can go first.
	m.reset()
	var swapped := [
		["banner", N, false], ["banner", N, false], ["banner", E, false],
		["candle", N, false], ["candle", N, false], ["candle", N, false], ["candle", W, false],
		["table", W, true], ["table", N, true], ["table", N, true], ["table", E, true],
	]
	check("M24 banner first, then candle, also solves", play(m, swapped) == -1 and m.is_solved())

	# The table must go last: with it on the altar row, the light pieces' final pushes need its slot.
	m.reset()
	var table_first := [["table", W, true], ["table", N, true], ["table", N, true], ["table", E, true]]
	check("M25 the table can be pushed home first", play(m, table_first) == -1 and m.pos["table"] == Vector2i(3, 0))
	m.pos["banner"] = Vector2i(4, 0)
	check("M26 then the banner's last push east is refused (no room to stand)", m.why_not("banner", E) == "stand")
	m.reset()
	play(m, table_first)
	m.pos["candle"] = Vector2i(2, 0)
	check("M27 and the candle's last push west is refused too", m.why_not("candle", W) == "stand")
	check("M28 that arrangement can still be solved by Edrin moving the table away", m.solvable())

	# Whole-puzzle search: solvable from the start, and from a few awkward mid-states.
	m.reset()
	check("M29 solvable from the start", m.solvable())
	check("M30 the search leaves the state untouched", m.pos["candle"] == Vector2i(2, 3) and not m.is_solved())

	# Reset puts everything back.
	m.push("candle", N)
	m.push("banner", N)
	m.reset()
	check("M31 reset restores the start layout", m.pos == ML.START)

	# Twin flag.
	var t = ML.new()
	check("M32 twin flag is off at the start", not t.twin_moved)
	t.push("candle", N)
	check("M33 any push sets the twin flag", t.twin_moved)

	# Saving: positions as "x,y" strings.
	m.reset()
	play(m, sol.slice(0, 7))
	var flags: Dictionary = m.to_flags()
	check("M34 flags are strings 'x,y' under act1.mirror.*", flags["act1.mirror.candle"] == "1,0" and flags["act1.mirror.banner"] == "5,0" and flags["act1.mirror.table"] == "3,2", str(flags))
	var store := {}
	m.save_flags(func(id, v): store[id] = v)
	var again = ML.new()
	again.from_flags(func(id): return store.get(id))
	check("M35 state round-trips through flags", again.pos == m.pos)
	var json := JSON.stringify(m.to_dict())
	var parsed = JSON.parse_string(json)
	var third = ML.new()
	third.from_dict(parsed)
	check("M36 state round-trips through to_dict, JSON and from_dict", third.pos == m.pos)
	var blank = ML.new()
	blank.from_flags(func(_id): return null)
	check("M37 missing flags give the start layout", blank.pos == ML.START)
	var junk = ML.new()
	junk.from_flags(func(id): return "9,9" if id.ends_with("candle") else "x")
	check("M38 bad values fall back to the start slots", junk.pos == ML.START)
	var clash = ML.new()
	clash.from_flags(func(_id): return "0,0")
	check("M39 two pieces in one slot fall back to the start layout", clash.pos == ML.START)

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
