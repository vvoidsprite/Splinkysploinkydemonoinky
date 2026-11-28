extends RefCounted
## The library rhyme: pull the moon, then the star, then the sun book. Progress is kept as a string in
## the flag `act1.library_pulls` ("moon,star"), so it saves and loads with everything else. Static
## helpers, no class_name (preload it). Shelf letters: W = star, M = sun, E = moon.

const ORDER := ["moon", "star", "sun"]
const BOOK_OF := {"w": "star", "m": "sun", "e": "moon"}
const PULLS_FLAG := "act1.library_pulls"
const SOLVED_FLAG := "act1.library_solved"


static func pulls() -> Array:
	var s := str(GameState.get_flag(PULLS_FLAG, ""))
	return [] if s == "" else Array(s.split(","))


static func solved() -> bool:
	return GameState.get_flag(SOLVED_FLAG)


## Pure rule: the result of pulling `book` after `so_far`: "first", "second", "solved" or "wrong".
static func result_of(so_far: Array, book: String) -> String:
	var seq := so_far.duplicate()
	seq.append(book)
	if seq.size() > ORDER.size() or seq != ORDER.slice(0, seq.size()):
		return "wrong"
	return ["first", "second", "solved"][seq.size() - 1]


## Pulls the book on `shelf` ("w", "m" or "e"), updating the flags. Returns the result string.
static func pull(shelf: String) -> String:
	if solved():
		return "done"
	var book: String = BOOK_OF.get(shelf, "")
	var r := result_of(pulls(), book)
	match r:
		"wrong":
			GameState.set_flag(PULLS_FLAG, "")
		"solved":
			GameState.set_flag(PULLS_FLAG, ",".join(ORDER))
			GameState.set_flag(SOLVED_FLAG)
		_:
			GameState.set_flag(PULLS_FLAG, ",".join(pulls() + [book]))
	return r


## The line to play for a result.
static func line_for(result: String) -> String:
	match result:
		"first":
			return "a1_lib_pull_1"
		"second":
			return "a1_lib_pull_2"
		"solved":
			return "a1_lib_solved"
		"wrong":
			return "a1_lib_pull_wrong"
	return "a1_sys_nothing"
