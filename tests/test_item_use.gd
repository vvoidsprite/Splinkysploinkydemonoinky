extends SceneTree
## Items in play: ItemSpot (right item, wrong item, nothing in front, done flag), Pickup (adds the item,
## hides itself, the item lesson plays once), and the Items page relaying the chosen item to the player.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_item_use.gd

var ItemSpot: Script
var Pickup: Script

var M: Node
var P: CharacterBody2D
var G: Node
var D: Node
var fails := 0


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


## Closes any open conversation the way a player would (every line).
func drain() -> void:
	var guard := 0
	while D.is_open and guard < 30:
		D._advance()
		await frames(2)
		guard += 1


func make_spot(script: Script, cell: Vector2i) -> Area2D:
	var a: Area2D = script.new()
	a.collision_layer = 4
	a.collision_mask = 0
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(14, 14)
	s.shape = r
	a.add_child(s)
	M.current_area.add_child(a)
	a.owner = M.current_area
	a.global_position = NavGrid.center_of(cell)
	return a


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	ItemSpot = load("res://scripts/interaction/item_spot.gd")
	Pickup = load("res://scripts/interaction/pickup.gd")
	G = root.get_node("GameState")
	D = root.get_node("Dialogue")
	G.reset()
	M.enter_directly("gate", "start")
	await frames(5)
	var here: Vector2i = NavGrid.cell_of(P.global_position)
	P.face("down")
	var front: Vector2i = P.front_cell()

	# Nothing in front: the "nothing happens" line.
	P.use_item("servant_key")
	check("U1 nothing in front plays the nothing line", D.is_open and str(D._lines[0].text) == D.text_of("a1_sys_nothing"))
	await drain()

	# An ItemSpot in front.
	var spot: Area2D = make_spot(ItemSpot, front)
	spot.accepts = PackedStringArray(["servant_key"])
	spot.success_conversation_id = "a1_sys_item_lesson"
	spot.done_flag = "test.spot_done"
	await frames(3)
	check("U2 the spot is the front target", P._front_target() == spot)
	var used := []
	spot.used.connect(func(id): used.append(id))
	# Wrong item.
	G.add_item("debug_pebble")
	P.use_item("debug_pebble")
	await frames(2)
	check("U3 wrong item plays the wrong-item line and keeps the item", D.is_open and str(D._lines[0].text) == D.text_of("a1_sys_wrong_item") and G.has_item("debug_pebble") and used.is_empty())
	await drain()
	# Right item but not held.
	P.use_item("servant_key")
	await frames(2)
	check("U4 an item not in the satchel is refused", D.is_open and str(D._lines[0].text) == D.text_of("a1_sys_wrong_item") and used.is_empty())
	await drain()
	# Right item, held.
	G.add_item("servant_key")
	P.use_item("servant_key")
	await frames(2)
	await drain()
	await frames(2)
	check("U5 right item: consumed, flag set, used emitted", not G.has_item("servant_key") and G.get_flag("test.spot_done") and used == ["servant_key"], str(used))
	# Done: stops accepting.
	G.add_item("servant_key")
	P.use_item("servant_key")
	await frames(2)
	check("U6 a finished spot says nothing more and keeps the item", D.is_open and str(D._lines[0].text) == D.text_of("a1_sys_nothing") and G.has_item("servant_key"))
	await drain()
	# Frozen player cannot use items.
	P.frozen = true
	P.use_item("servant_key")
	await frames(2)
	check("U7 a frozen player ignores item use", not D.is_open)
	P.frozen = false
	spot.queue_free()
	await frames(2)

	# Pickup.
	G.reset()
	var pk: Area2D = make_spot(Pickup, front)
	pk.item_id = "library_key"
	pk.taken_flag = "test.key_taken"
	pk.conversation_id = "a1_sys_nothing"
	pk._ready()  # exports are normally set before the node enters the tree
	await frames(3)
	pk.interact(P)
	await frames(2)
	await drain()
	await frames(2)
	check("U8 pickup adds the item and sets its flag", G.has_item("library_key") and G.get_flag("test.key_taken"))
	check("U9 the item lesson played once and is remembered", G.get_flag("ui.item_lesson_done"))
	check("U10 a taken pickup hides itself", not pk.visible)
	pk.interact(P)
	await frames(2)
	check("U11 a taken pickup does nothing again", not D.is_open and G.item_count("library_key") == 1)
	var pk2: Area2D = make_spot(Pickup, front + Vector2i(1, 0))
	pk2.item_id = "charcoal"
	pk2.taken_flag = "test.coal_taken"
	pk2.interact(P)
	await frames(2)
	await drain()
	await frames(2)
	check("U12 second pickup has no second lesson (it only says its own line)", G.has_item("charcoal") and not D.is_open)

	# Items page relays the choice, with the menu closed first.
	var menu: Node = M.get_node("GameMenu")
	var got := []
	var closed_when := []
	menu.item_chosen.connect(func(id):
		got.append(id)
		closed_when.append(not menu.is_open))
	G.add_item("servant_key")
	menu.open()
	menu.open_section("items")
	var items_page: Node = menu.page("items")
	items_page.item_chosen.emit("servant_key")
	await frames(2)
	check("U13 choosing an item closes the menu, then relays it", got == ["servant_key"] and closed_when == [true] and not menu.is_open, str(got))

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
