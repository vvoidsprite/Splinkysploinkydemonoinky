extends SceneTree
## Gate (compact yard, cells per docs/plans/compact-areas.md) and entrance hall (vertical hall): scenes load, Edrin leads Maren in, flags are set, exits work.
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_prologue_gate_hall.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

var M: Node
var P: CharacterBody2D
var fails := 0


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func wait_until(cond: Callable, max_frames: int) -> bool:
	var n := 0
	while not cond.call() and n < max_frames:
		await frames(1)
		n += 1
	return cond.call()


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	root.add_child.call_deferred((load("res://scenes/main.tscn") as PackedScene).instantiate())
	await process_frame
	await process_frame
	run.call_deferred()


func run() -> void:
	M = root.get_node("Main")
	P = M.get_node("World/Player")
	var G = root.get_node("GameState")
	G.reset()
	M.enter_directly("gate", "start")
	await frames(5)
	check("F1 gate loads", M.current_id == "gate" and M.current_area.get_meta("area_label") == "Hollowmere, the gate")
	check("F2 gate spawn on a free tile facing up", P.cell == Vector2i(14, 37) and P.facing_dir == Vector2i.UP, str(P.cell))
	for s in ["Props/LilyCup/Interact", "Props/BellPost/Interact", "CathedralLook", "Edrin"]:
		check("F3 gate has " + s, M.current_area.get_node_or_null(s) != null)
	check("F4 gate exit locked until Edrin speaks", not M.current_area.get_node("Exit").enabled)
	check("F5 prologue.arrived unset", not G.get_flag("prologue.arrived"))
	# Walk up to Edrin and talk.
	var edrin: Area2D = M.current_area.get_node("Edrin")
	P.place_at(NavGrid.center_of(Vector2i(14, 24)))
	P.face("up")
	await frames(3)
	check("F6 Edrin is the front target", P._front_target() == edrin)
	edrin.interact(P)
	await frames(3)
	var D = root.get_node("Dialogue")
	var n := 0
	while D.is_open and n < 200:
		var e := InputEventAction.new()
		e.action = "interact"
		e.pressed = true
		root.push_input(e)
		var r := InputEventAction.new()
		r.action = "interact"
		r.pressed = false
		root.push_input(r)
		n += 1
		await frames(3)
	check("F7 arrival dialogue finished", not D.is_open)
	await frames(2)
	check("F8 prologue.arrived set", G.get_flag("prologue.arrived"))
	n = 0
	while M.current_id == "gate" and n < 600:
		await frames(1)
		n += 1
	await frames(5)
	# entrance_hall: Main.go_to may fade; wait for the area swap
	n = 0
	while M.current_id != "entrance_hall" and n < 120:
		await frames(1)
		n += 1
	check("F9 Edrin led her to the hall", M.current_id == "entrance_hall")
	await frames(20)
	check("F10 prologue.in_hall set", G.get_flag("prologue.in_hall"))
	var hall: Node2D = M.current_area
	check("F11 hall label", hall.get_meta("area_label") == "Hollowmere, the hall")
	check("F12 player frozen while Edrin walks", P.frozen)
	check("F13 room exit locked during the walk", not hall.get_node("RoomExit").enabled)
	n = 0
	while P.frozen and n < 900:
		await frames(1)
		n += 1
	check("F14 walk finished and player free", not P.frozen, str(n))
	check("F15 Edrin beside the stair", NavGrid.cell_of(hall.get_node("Edrin").global_position) == Vector2i(4, 8), str(hall.get_node("Edrin").global_position))
	check("F16 room exit enabled", hall.get_node("RoomExit").enabled)
	for s in ["Hooks", "FrontExit"]:
		check("F17 hall has " + s, hall.get_node_or_null(s) != null)
	# The front entrance is a south opening (no door leaf): an Exit back to the gate sits in the gap.
	check("F18 front entrance is an opening with an exit to the gate, and no door leaf", hall.get_node_or_null("FrontDoorLeaf") == null
		and hall.get_node("FrontExit").target_area == "gate" and hall.get_node("FrontExit").enabled)
	var hspace: PhysicsDirectSpaceState2D = hall.get_world_2d().direct_space_state
	check("F18b the opening cell (6,28) is open, its neighbours (5,28) and (7,28) are wall",
		not NavGrid.tile_blocked(hspace, Vector2i(6, 28)) and NavGrid.tile_blocked(hspace, Vector2i(5, 28)) and NavGrid.tile_blocked(hspace, Vector2i(7, 28)))
	# Hooks reachable
	P.place_at(NavGrid.center_of(Vector2i(3, 24)))
	P.face("left")
	await frames(3)
	check("F19 hooks are the target", P._front_target() == hall.get_node("Hooks"), str(P._front_target()))
	# Gate lookables reachable (re-enter the gate through the cache-free path)
	M.enter_directly("gate", "start")
	await frames(5)
	var gate: Node2D = M.current_area
	for t in [[Vector2i(9, 34), "up", "Props/LilyCup/Interact"], [Vector2i(8, 24), "up", "Props/BellPost/Interact"], [Vector2i(23, 22), "up", "CathedralLook"]]:
		P.place_at(NavGrid.center_of(t[0]))
		P.face(t[1])
		await frames(3)
		check("F21 gate target " + t[2], P._front_target() == gate.get_node(t[2]), str(P._front_target()))
	# Gate layout: size, forest ring, blocked castle front, open column 14 down the path.
	check("F22 gate is 464x624 with a tree border", gate.get_meta("area_size") == Vector2i(464, 624) and gate.get_meta("border") == "trees" and gate.get_node_or_null("TreeBorder") != null)
	var space: PhysicsDirectSpaceState2D = gate.get_world_2d().direct_space_state
	var bad_free := []
	for y in range(0, 21):
		for x in [0, 14, 28]:
			if not NavGrid.tile_blocked(space, Vector2i(x, y)):
				bad_free.append(Vector2i(x, y))
	for x in 29:
		if x != 14 and not NavGrid.tile_blocked(space, Vector2i(x, 21)):
			bad_free.append(Vector2i(x, 21))
	check("F23 castle front rows 0-20 and row 21 (except col 14) are blocked", bad_free.is_empty(), str(bad_free))
	var bad_open := []
	for y in range(21, 38):
		if NavGrid.tile_blocked(space, Vector2i(14, y), 1, [gate.get_node("Edrin/Block").get_rid()]):
			bad_open.append(y)
	check("F24 column 14 is walkable from row 21 to the spawn", bad_open.is_empty(), str(bad_open))
	check("F25 Edrin's gate route ends at the door cell", gate.EDRIN_ROUTE[-1] == Vector2i(14, 21))
	# --- Stair cutscene: slow climb, blue torches, Edrin follows, area change ---
	M.enter_directly("entrance_hall", "start")
	await frames(5)
	hall = M.current_area
	G.set_flag("prologue.in_hall")
	await wait_until(func(): return hall.get_node("RoomExit").enabled and not P.frozen, 1200)
	var tw: Sprite2D = hall.get_node("Torches/TorchW")
	var te: Sprite2D = hall.get_node("Torches/TorchE")
	check("C1 torches start orange, flag unset", not G.get_flag("prologue.torches_blue") and hall.torch_blue_amount() == 0.0
			and (tw.material as ShaderMaterial).get_shader_parameter("blue") == 0.0)
	check("C2 hall has the arch over the stair", hall.get_node_or_null("WallDecor/Arch") != null)
	hall.cutscene_speed = 6.0
	hall.get_node("RoomExit").enabled = true
	P.place_at(NavGrid.center_of(Vector2i(6, 7)))
	P.face("up")
	var started: bool = await wait_until(func(): return hall.cutscene_running, 30)
	check("C3 reaching the stair starts the cutscene and takes control", started and P.frozen and P.puppet)
	hall.start_stair_cutscene()  # a second start must do nothing
	check("C4 Maren still in the hall (no instant change)", M.current_id == "entrance_hall")
	var saw_mid := false
	var saw_dim := false
	n = 0
	while P.visible and n < 600:
		var y: float = P.global_position.y
		if y < 100.0 and y > 70.0:
			saw_mid = true
			saw_dim = saw_dim or P.modulate.a < 1.0
		await frames(1)
		n += 1
	check("C5 Maren climbed past mid-stair and faded into the dark", saw_mid and saw_dim and P.global_position.y < 62.0, str(P.global_position))
	check("C6 she is out of sight but torches are still orange at that moment", not P.visible and hall.torch_blue_amount() < 0.5)
	await wait_until(func(): return G.get_flag("prologue.torches_blue"), 120)
	check("C7 flag prologue.torches_blue set", G.get_flag("prologue.torches_blue"))
	await wait_until(func(): return hall.torch_blue_amount() >= 1.0, 240)
	var gw: Polygon2D = hall.get_node("Glows/GlowTorchW")
	check("C8 flames turn fully blue (shader) and glows turn blue", (tw.material as ShaderMaterial).get_shader_parameter("blue") == 1.0
			and (te.material as ShaderMaterial).get_shader_parameter("blue") == 1.0 and gw.color.b > gw.color.r)
	var edrin_h: Node2D = hall.get_node("Edrin")
	check("C9 Edrin still there when the fire turned", edrin_h.visible and M.current_id == "entrance_hall")
	var edrin_climbed := false
	n = 0
	while edrin_h.visible and n < 900:
		edrin_climbed = edrin_climbed or edrin_h.global_position.y < 100.0
		await frames(1)
		n += 1
	check("C10 Edrin followed up the stair and out of sight", edrin_climbed and not edrin_h.visible and edrin_h.global_position.y < 62.0)
	var changed: bool = await wait_until(func(): return M.current_id == "maren_room" and not M.busy, 300)
	check("C11 then the area changes to Maren's room", changed)
	check("C12 Maren is visible, unpuppeted and drawn normally again", P.visible and not P.puppet and P.modulate == Color.WHITE)
	# Revisit: the torches stay blue and Edrin stays gone.
	M.enter_directly("entrance_hall", "start")
	await frames(5)
	check("C13 revisiting the hall: torches blue, Edrin gone", hall.torch_blue_amount() == 1.0 and not edrin_h.visible)
	P.puppet = false
	# Skip path on a fresh hall: skip_cutscene() finishes everything at once and never leaves the player stuck.
	G.reset()
	G.set_flag("prologue.in_hall")
	M.register_area("hall_skip", "res://scenes/areas/prologue/entrance_hall.tscn")
	M.enter_directly("hall_skip", "start")
	await frames(5)
	var hall2: Node2D = M.current_area
	check("C14 fresh hall is orange with Edrin at the stair", hall2.torch_blue_amount() == 0.0 and hall2.get_node("Edrin").visible)
	P.place_at(NavGrid.center_of(Vector2i(6, 7)))
	await wait_until(func(): return hall2.cutscene_running, 30)
	await frames(10)
	hall2.skip_cutscene()
	var skipped: bool = await wait_until(func(): return M.current_id == "maren_room" and not M.busy, 300)
	check("C15 skipping jumps to the end: flag set, torches blue, Edrin hidden, room reached", skipped and G.get_flag("prologue.torches_blue")
			and hall2.torch_blue_amount() == 1.0 and not hall2.get_node("Edrin").visible)
	check("C16 player visible, not puppeted, not left frozen by the cutscene", P.visible and not P.puppet and P.modulate == Color.WHITE)
	print("DONE fails=%d" % fails)
	await finish()


## Frees the main scene and its area cache before quitting, so the process exits cleanly (code 0 or 1).
func finish() -> void:
	M._clear_cache()
	M.queue_free()
	await physics_frame
	await physics_frame
	quit(1 if fails > 0 else 0)
