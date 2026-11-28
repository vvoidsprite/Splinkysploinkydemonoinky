extends SceneTree
## A watchable tour of Act 1 in a real game window: the rooms in order, with the puzzles solved through
## the game's own rules and every line of dialogue read out automatically. Not a test.
## Run: <godot> --path . --script scripts/tools/act1_demo.gd   (add "-- fast" for short pauses)

var Clock: Script
var Shelves: Script

var M: Node
var G: Node
var D: Node
var P: Node
var caption: Label
var pace := 1.0


func _initialize() -> void:
	Clock = load("res://scripts/puzzles/clock_puzzle.gd")
	Shelves = load("res://scripts/puzzles/library_shelves.gd")
	pace = 0.15 if "fast" in OS.get_cmdline_user_args() else 1.0
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	tour.call_deferred()


func wait(s: float) -> void:
	await create_timer(s * pace).timeout


## Reads every open line: presses the interact key about three times a second (first choice).
func reader() -> void:
	while true:
		await create_timer(0.35 * maxf(pace, 0.3)).timeout
		if D.is_open:
			var e := InputEventAction.new()
			e.action = "interact"
			e.pressed = true
			D._input(e)


func say(text: String) -> void:
	caption.text = text
	print(text)


func room(id: String, spawn: String, text: String, secs := 3.0) -> void:
	say(text)
	M.enter_directly(id, spawn)
	await wait(secs)
	# let any first-visit line finish
	while D.is_open or M.busy:
		await create_timer(0.2).timeout


func talk(conversation: String) -> void:
	D.play(conversation)
	await D.finished
	await wait(0.4)


func tour() -> void:
	M = root.get_node("Main")
	G = root.get_node("GameState")
	D = root.get_node("Dialogue")
	P = M.get_node("World/Player")
	var layer := CanvasLayer.new()
	layer.layer = 100
	caption = Label.new()
	caption.position = Vector2(8, 4)
	caption.add_theme_font_size_override("font_size", 10)
	caption.add_theme_color_override("font_color", Color(1, 0.95, 0.7))
	caption.add_theme_color_override("font_outline_color", Color.BLACK)
	caption.add_theme_constant_override("outline_size", 4)
	layer.add_child(caption)
	root.add_child(layer)
	reader.call_deferred()
	G.reset()

	await room("act1_passage", "from_mirror", "1/12  Servants' passage: Maren arrives; she finds the key on the nail", 4)
	G.add_item("servant_key")
	G.set_flag("act1.servant_key_taken")
	G.set_flag("act1.passage_door_open")
	say("1/12  ...and unlocks the door with it from the Items menu")
	await talk("a1_passage_door_open")
	M.enter_directly("act1_passage", "from_mirror")
	await wait(2)

	await room("act1_gallery", "from_passage", "2/12  Long gallery: the register says four names, five portraits. The clock is stopped.", 4)
	await talk("a1_gallery_register")
	await talk("a1_gallery_clock")
	await room("act1_study", "from_gallery", "3/12  Study: the letter gives the minutes (a quarter past)", 2)
	await talk("a1_study_letter")
	await room("act1_schoolroom", "from_gallery", "4/12  Schoolroom: the tutor's letter gives the hour (nine)", 2)
	await talk("a1_school_primer")
	await room("act1_gallery", "from_study", "2/12  Back at the clock: nine, a quarter past", 2)
	await Clock.set_hand("hour", "9", self)
	await Clock.set_hand("minute", "15", self)
	await wait(1.5)
	G.set_flag("act1.library_door_open")
	say("The ribbon key opens the library door")
	await talk("a1_gallery_library_open")

	await room("act1_library", "from_gallery", "5/12  Library: moon, then star, then sun", 3)
	for shelf in ["e", "w", "m"]:
		var r: String = Shelves.pull(shelf)
		await talk(Shelves.line_for(r))
	await wait(1)

	G.set_flag("act1.annex_lore_read")
	await room("act1_library_annex", "from_library", "6/12  Annex (optional): Brother Anselm's notes point at the last case", 3)
	await talk("a1_annex_lore")
	G.set_flag("act1.annex_case_moved")
	await room("act1_library_annex", "from_library", "The last case rolls aside onto a hidden nook", 3)
	await room("act1_bound_nook", "from_annex", "7/12  Hidden nook: Maren frees the first Bound", 3)
	await talk("a1_nook_free")
	G.set_flag("act1.bound1_freed")

	await room("act1_lower_hall", "from_stair", "8/12  Lower hall: the crow, the chapel and the vestry", 4)
	await room("act1_chapel", "from_hall", "9/12  Chapel: Edrin", 4)
	await room("act1_vestry", "from_hall", "10/12  Vestry: the reliquary is opened and something comes out", 3)
	G.add_item("charcoal")
	var kit: Node = M.current_area.get("kit")
	if kit != null:
		kit.get_node("Cabinet").opened.emit()
		await wait(3)
	G.set_flag("act1.chase_done")
	await room("act1_shrine", "from_vestry", "11/12  Shrine: the mirror puzzle (shown here already solved)", 3)
	G.set_flag("act1.mirror_solved")
	await room("act1_shrine", "from_vestry", "The pieces are home: the altar changes and a stair opens", 4)

	await room("act1_crypt1", "from_shrine", "12/12  Crypt: the rubbing, the scare, and the end of Act One", 3)
	await talk("a1_crypt_rubbing")
	await M.current_area.run_ending()
	await wait(6)
	say("End of the tour")
	await wait(3)
	quit()
