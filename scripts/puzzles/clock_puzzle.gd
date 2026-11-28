extends RefCounted
## The gallery clock: it stopped at the hour of the Rite. The hour (nine) is in the schoolroom, the
## minutes (a quarter past) in the study, so the puzzle cannot be solved from the gallery alone. Setting
## the right hour and minute opens the clock and gives the ribboned key. The hands stay where Maren left
## them (flags `act1.clock_hour`, `act1.clock_minute`, text numbers so they save and load). Static helpers,
## no class_name (preload it).

const JournalCue := preload("res://scripts/ui/journal_cue.gd")

const HOUR := "9"
const MINUTE := "15"
const HOUR_FLAG := "act1.clock_hour"
const MINUTE_FLAG := "act1.clock_minute"
const SOLVED_FLAG := "act1.clock_solved"
const KEY_ITEM := "library_key"
const CALDRIS_FLAG := "act1.caldris_page_1"


static func solved() -> bool:
	return GameState.get_flag(SOLVED_FLAG)


## Pure rule: is this setting the Rite's hour?
static func is_right(hour: String, minute: String) -> bool:
	return hour == HOUR and minute == MINUTE


## True once both hands have been turned at least once.
static func both_set() -> bool:
	return str(GameState.get_flag(HOUR_FLAG, "")) != "" and str(GameState.get_flag(MINUTE_FLAG, "")) != ""


## Turns a hand ("hour" or "minute") to `value`. Plays the line for it; when both hands are set, either
## opens the clock (right) or says nothing happens (wrong). Awaitable (play it from the room script).
## Returns true when this turn solved it.
static func set_hand(hand: String, value: String, tree: SceneTree) -> bool:
	if solved():
		return false
	GameState.set_flag(HOUR_FLAG if hand == "hour" else MINUTE_FLAG, value)
	Dialogue.play(("a1_clock_h_%s" if hand == "hour" else "a1_clock_m_%s") % value)
	await Dialogue.finished
	if not both_set():
		return false
	if not is_right(str(GameState.get_flag(HOUR_FLAG, "")), str(GameState.get_flag(MINUTE_FLAG, ""))):
		Dialogue.play("a1_clock_wrong")
		await Dialogue.finished
		return false
	Dialogue.play("a1_clock_solved")
	await Dialogue.finished
	GameState.add_item(KEY_ITEM)
	GameState.set_flag(SOLVED_FLAG)
	await JournalCue.caldris_page(tree, CALDRIS_FLAG)
	return true
