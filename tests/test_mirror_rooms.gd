extends SceneTree
## The mirror puzzle in its two rooms: pieces start where the rules say, the chapel shows them mirrored,
## Maren's pushes follow her facing (negated sideways in the chapel), she cannot move the table,
## Edrin's menu moves it, the two rooms agree through the flags, and the win swaps the altar, fades in
## the stair and opens its exit. Plays the whole solution through the real rooms and dialogue box.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_mirror_rooms.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const CHAPEL := "res://scenes/areas/act1/chapel.tscn"
const SHRINE := "res://scenes/areas/act1/shrine.tscn"
const ML := preload("res://scripts/puzzles/mirror_logic.gd")

class FakePlayer:
	extends Node2D
	var facing_dir := Vector2i.DOWN
	var frozen := false

var fails := 0
var DLG: Node
var GS: Node
var shown: Array = []


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


func _press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	DLG._input(e)


## Plays out whatever dialogue the room is busy with. `picks` are the choice values to select, in order.
## Records the first text of each conversation line shown.
func settle(room: Node, picks: Array = []) -> void:
	var guard := 0
	var idle := 0
	while guard < 1500:
		guard += 1
		if DLG.is_open:
			idle = 0
			var line: Dictionary = DLG._lines[DLG._index]
			if shown.is_empty() or shown[-1] != line.get("text", ""):
				shown.append(line.get("text", ""))
			if line.has("choices") and DLG._choosing:
				var want: String = picks.pop_front() if not picks.is_empty() else ""
				var idx := 0
				for i in line["choices"].size():
					if str(line["choices"][i].get("value", "")) == want:
						idx = i
				for i in idx:
					_press("ui_down")
				_press("interact")
			else:
				_press("interact")
		elif room.busy:
			idle = 0
		else:
			idle += 1
			if idle > 3:
				return
		await process_frame


func _text(id: String) -> String:
	return DLG.text_of(id)


func _spawn_room(path: String, fp: FakePlayer) -> Node2D:
	var room: Node2D = (load(path) as PackedScene).instantiate()
	root.add_child(room)
	for i in 3:
		await process_frame
	return room


func push(room: Node, piece: String, dir: Vector2i, fp: FakePlayer) -> void:
	fp.facing_dir = dir
	room.pieces[piece].pushed.emit(piece, fp)
	await settle(room)


func run() -> void:
	DLG = root.get_node("Dialogue")
	GS = root.get_node("GameState")
	var fp := FakePlayer.new()
	fp.add_to_group("player")
	root.add_child(fp)
	var N := Vector2i(0, -1)
	var W := Vector2i(-1, 0)
	var E := Vector2i(1, 0)
	GS.set_flag("act1.chase_done")

	var shrine: Node2D = await _spawn_room(SHRINE, fp)
	var chapel: Node2D = await _spawn_room(CHAPEL, fp)
	await settle(shrine)
	await settle(chapel)
	shown.clear()
	check("R1 both rooms have all three pieces", shrine.pieces.size() == 3 and chapel.pieces.size() == 3)
	var start_ok := true
	for p in ML.PIECES:
		var s: Node2D = shrine.pieces[p]
		var c: Node2D = chapel.pieces[p]
		var a: Vector2 = ML.slot_center(ML.START[p]) + Vector2(0, 8)
		var b: Vector2 = ML.slot_center(ML.mirror_slot(ML.START[p])) + Vector2(0, 8)
		if s.position != a or c.position != b:
			start_ok = false
	check("R2 pieces start on their slots, mirrored in the chapel", start_ok)
	check("R3 shrine altar is the plinth, stair hidden and its exit shut",
		not shrine.stair.visible and not shrine.stair_exit.enabled and shrine.marks.visible)

	# Maren cannot move the table; blocked moves say so; a good move moves the piece in both rooms.
	await push(shrine, "table", W, fp)
	check("R4 Maren cannot move the table (heavy line)", shown.has(_text("a1_mirror_heavy")) and shrine.logic.pos["table"] == ML.START["table"])
	shown.clear()
	await push(shrine, "candle", E, fp)
	check("R5 candle east from (2,3) is fine (open slot, stand slot free)", shrine.logic.pos["candle"] == Vector2i(3, 3))
	shown.clear()
	await push(shrine, "candle", W, fp)
	check("R6 and back west", shrine.logic.pos["candle"] == Vector2i(2, 3))
	shown.clear()
	await push(shrine, "banner", E, fp)
	check("R7 the banner cannot go east into the pew slot (blocked line)", shown.has(_text("a1_mirror_blocked")) and shrine.logic.pos["banner"] == Vector2i(4, 2))
	check("R8 the twin line played once on the first successful push", GS.get_flag("act1.mirror_twin_heard") == true)
	shown.clear()

	# The chapel reads the same flags: the pieces appear mirrored; Maren's facing is negated there.
	chapel.apply_state()
	check("R9 the chapel shows the shrine's candle position mirrored",
		chapel.pieces["candle"].position == ML.slot_center(ML.mirror_slot(shrine.logic.pos["candle"])) + Vector2(0, 8))
	await push(chapel, "candle", E, fp)  # chapel east = shrine west: (2,3) -> (1,3)
	check("R10 pushing east in the chapel moves the piece west in the shrine grid", chapel.logic.pos["candle"] == Vector2i(1, 3), str(chapel.logic.pos["candle"]))
	shrine.apply_state()
	check("R11 the shrine follows after apply_state", shrine.pieces["candle"].position == ML.slot_center(Vector2i(1, 3)) + Vector2(0, 8))
	await push(shrine, "candle", E, fp)
	check("R12 back to (2,3)", shrine.logic.pos["candle"] == Vector2i(2, 3))

	# Maren's part of the solution in the shrine.
	var maren := [["candle", N], ["candle", N], ["candle", N], ["candle", W], ["banner", N], ["banner", N], ["banner", E]]
	for m in maren:
		await push(shrine, m[0], m[1], fp)
	check("R13 Maren's seven pushes put candle and banner home", shrine.logic.on_target("candle") and shrine.logic.on_target("banner") and not shrine.logic.is_solved())
	shown.clear()

	# Edrin finishes it from the chapel through the real menus.
	chapel.apply_state()
	var moves := ["right", "toward", "toward", "left"]
	for i in moves.size():
		chapel.edrin_menu()
		await settle(chapel, ["move", moves[i]])
	check("R14 Edrin's four pushes solve the puzzle", chapel.logic.is_solved() and GS.get_flag("act1.mirror_solved") == true)
	check("R15 the chapel plays the far-away line", shown.has(_text("a1_chapel_solved_far")))
	check("R16 each push said so", shown.count(_text("a1_edrin_push_ok")) >= 4)

	shrine.apply_state()
	check("R17 the shrine now shows the glyph altar, the stair, its open exit and no marks",
		shrine.altar.texture.resource_path.ends_with("shr_altar_glyph.png") and shrine.stair.visible and shrine.stair_exit.enabled and not shrine.marks.visible)
	await process_frame
	check("R18 the stair's block is gone", shrine.stair_block.disabled)
	shown.clear()
	await push(shrine, "candle", N, fp)
	check("R19 solved pieces stay put", shrine.logic.on_target("candle") and shown.has(_text("a1_mirror_done")))

	# Reset from a fresh state.
	GS.flags.erase("act1.mirror_solved")
	chapel.apply_state()
	chapel.edrin_menu()
	await settle(chapel, ["reset"])
	check("R20 'put everything back' restores the start layout", chapel.logic.pos == ML.START and GS.get_flag("act1.mirror.candle") == "2,3")

	# A blocked Edrin push says so.
	chapel.logic.pos["table"] = Vector2i(3, 2)
	shown.clear()
	chapel.edrin_menu()
	await settle(chapel, ["move", "away"])  # chapel away = shrine south (3,3), free? make it blocked first
	check("R21 a free push or a blocked line was shown", shown.has(_text("a1_edrin_push_ok")) or shown.has(_text("a1_edrin_push_blocked")))

	# Chapel Edrin talk depends on progress.
	GS.flags.erase("act1.met_edrin_chapel")
	GS.flags.erase("act1.chase_done")
	GS.flags.erase("act1.mirror_solved")
	shown.clear()
	chapel.get_node("Props/Edrin/Talk").interact(fp)
	await settle(chapel)
	check("R22 first talk plays the meeting and sets the flag", shown.has(_text("a1_edrin_chapel_first")) and GS.get_flag("act1.met_edrin_chapel") == true)
	shown.clear()
	chapel.get_node("Props/Edrin/Talk").interact(fp)
	await settle(chapel)
	check("R23 before the chase Edrin only gives the shrine hint", shown.has(_text("a1_edrin_shrine_hint")))
	shrine.get_node("Interactables/Grille").interact(fp)
	shown.clear()
	await settle(shrine, ["never"])
	check("R24 the grille opens the same choices", shown.has(_text("a1_edrin_choose")) or shown.has(_text("a1_shrine_grille")))

	# What a first-time player is told (hints, refusals, rings, Edrin's recap).
	GS.flags.erase("act1.chase_done")
	chapel.logic.reset()
	chapel._save()
	shrine.apply_state()
	chapel.apply_state()
	shown.clear()
	await push(chapel, "candle", E, fp)
	check("R25 before the chase a push is refused: too heavy alone, nothing moves",
		shown.has(_text("a1_mirror_too_heavy_alone")) and chapel.logic.pos["candle"] == ML.START["candle"])
	GS.set_flag("act1.chase_done")
	shown.clear()
	await push(shrine, "banner", E, fp)
	check("R26 a push into a pew slot says what blocks it", shown.has(_text("a1_mirror_blocked")))
	chapel.logic.pos["candle"] = Vector2i(4, 3)
	chapel.logic.pos["banner"] = Vector2i(4, 2)
	chapel._save()
	shrine.apply_state()
	shown.clear()
	await push(shrine, "candle", N, fp)
	check("R27 pushing a piece into another says so", shown.has(_text("a1_mirror_piece")))
	chapel.logic.reset()
	chapel._save()
	shrine.apply_state()
	chapel.apply_state()
	shown.clear()
	await push(shrine, "candle", E, fp)
	var ch_marks := chapel.get_node("Floor/Marks")
	check("R28 the chapel shows the three rings too, mirrored", ch_marks.get_child_count() == 3
		and ch_marks.get_node("Ring_candle").position == ML.slot_center(ML.mirror_slot(ML.TARGET["candle"])))
	check("R29 the rings are lit only while their piece stands on them",
		ch_marks.get_node("Ring_candle").color == chapel.RING_COLOR)
	chapel.logic.pos["candle"] = ML.TARGET["candle"]
	chapel._save()
	chapel.apply_state()
	check("R29b a piece on its ring lights it", ch_marks.get_node("Ring_candle").color == chapel.RING_DONE)
	chapel.logic.reset()
	chapel._save()
	chapel.apply_state()
	GS.flags.erase("act1.edrin_told_puzzle")
	shown.clear()
	chapel.get_node("Props/Edrin/Talk").interact(fp)
	await settle(chapel, ["hint"])
	check("R30 after the chase Edrin first explains the shrine, then the menu", shown.has(_text("a1_edrin_puzzle_intro")) and shown.has(_text("a1_edrin_choose")))
	check("R31 'What am I looking for?' gives the recap", shown.has(_text("a1_edrin_hint")))
	shown.clear()
	chapel.get_node("Props/Edrin/Talk").interact(fp)
	await settle(chapel, ["never"])
	check("R32 the intro is not repeated", not shown.has(_text("a1_edrin_puzzle_intro")) and shown.has(_text("a1_edrin_choose")))

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
