extends SceneTree
## The gate's layering: the forest and the castle share the world layer and are sorted by their feet,
## so trees in front of the castle draw over it; the castle's old flat shadow bands are gone and the
## east-side pieces carry shadow strips cast to the east (light comes from the upper left).
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_gate_layering.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const GATE := "res://scenes/areas/prologue/gate.tscn"
const FOOT_LINE := 352.0

var fails := 0


func check(label: String, cond: bool, extra := "") -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label + ("" if extra == "" else "  [" + extra + "]"))


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var gate: Node2D = load(GATE).instantiate()
	root.add_child(gate)
	for i in 3:
		await process_frame
	var tb: Node2D = gate.get_node("TreeBorder")
	var facade: Node2D = gate.get_node("Facade")

	check("G1 root is y-sorted", gate.y_sort_enabled)
	check("G2 TreeBorder is on the world layer (z 0) and y-sorted", tb.z_index == 0 and tb.y_sort_enabled)
	check("G3 Undergrowth is y-sorted", tb.get_node("Undergrowth").y_sort_enabled)
	check("G4 forest backing stays behind everything", tb.get_node("Backing").z_index == -3)
	check("G5 Facade is on the world layer (z 0), not y-sorted inside, at the foot line",
		facade.z_index == 0 and not facade.y_sort_enabled and facade.position == Vector2(0, FOOT_LINE), str(facade.position))

	var bad_nodes := []
	for n in gate.find_children("*", "", true, false):
		var nm := String(n.name)
		if nm == "FootShadow" or nm.begins_with("BaseShadow") or nm.begins_with("ParapetShadow"):
			bad_nodes.append(nm)
	check("G6 the flat shadow bands are gone", bad_nodes.is_empty(), ", ".join(bad_nodes))

	# Every flipped (east-side) piece has an east shadow polygon.
	var shadows: Node = facade.get_node_or_null("Shadows")
	check("G7 Facade has a Shadows group drawn first", shadows != null and shadows.get_index() == 0)
	var missing := []
	for s in facade.get_children():
		if s is Sprite2D and (s as Sprite2D).flip_h and not String(s.name).begins_with("Pine"):
			var poly: Polygon2D = shadows.get_node_or_null("Shadow" + String(s.name)) if shadows != null else null
			if poly == null:
				missing.append(String(s.name))
				continue
			var east: float = s.position.x + (s as Sprite2D).region_rect.size.x
			var xs: Array = Array(poly.polygon).map(func(p): return p.x)
			if xs.max() < east + 10.0 or poly.color.a > 0.3 or poly.color.r > 0.01:
				missing.append(String(s.name) + " (wrong shape)")
	check("G8 every flipped piece has an east shadow strip", missing.is_empty(), ", ".join(missing))

	# No castle piece sinks more than the portal steps (8 px) below the foot line.
	var below := facade.get_children().filter(func(c): return c is Sprite2D and c.position.y + c.region_rect.size.y > 10.0 and not String(c.name).begins_with("Torch") and not String(c.name).begins_with("Glow"))
	check("G9 no castle piece hangs below its foot line", below.is_empty(), str(below.size()))

	# A tree whose feet are below the foot line and that overlaps the facade in x sorts in front of it.
	var facade_x := Rect2(0, 0, 464, 1)
	var front := 0
	for s in tb.get_children():
		if not (s is Sprite2D):
			continue
		var sp := s as Sprite2D
		var w := sp.region_rect.size.x
		if sp.position.y > FOOT_LINE and Rect2(sp.position.x - w / 2.0, 0, w, 1).intersects(facade_x):
			front += 1
			if sp.global_position.y <= facade.global_position.y:
				front = -9999
	check("G10 trees in front of the castle sort after it", front > 0, str(front))
	# And a tree behind it (feet above the foot line) sorts before it.
	var behind := 0
	for s in tb.get_children():
		if s is Sprite2D and s.position.y < FOOT_LINE - 1.0 and s.global_position.y < facade.global_position.y:
			behind += 1
	check("G11 trees behind the castle sort before it", behind > 0, str(behind))

	var cat: Node2D = gate.get_node_or_null("Cat")
	check("G12 a sitting cat on the grass sorts with the world, has a body and an examine line",
		cat != null and cat.get_parent() == gate and cat.get_node("Block/Shape") != null and cat.get_node("Talk").conversation_id == "a1_gate_cat" and root.get_node("Dialogue").text_of("a1_gate_cat") != "" and cat.get_node("Art").scale == Vector2.ONE)

	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
