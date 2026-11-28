extends "res://scripts/areas/act1/room_base.gd"
## Library Annex: a quiet reading room that looks like nothing but shelves. One of the cases (the last one,
## beside the east torch) rolls aside (flag act1.annex_case_moved) onto the way to the hidden nook, but it
## only gives itself away once Brother Anselm's notes (one of the other cases) have been read
## (flag act1.annex_lore_read). The reading stand holds the rhyme in stitches.

const FLAG := "act1.annex_case_moved"
const LORE_FLAG := "act1.annex_lore_read"
const SLIDE := 32.0
const SLIDE_SECONDS := 0.6
const INTERACTABLE := preload("res://scripts/interaction/interactable.gd")
## Extra plain bookcases along the north wall: x of the centre and what the shelf says.
const CASES := [
	[44.0, "a1_annex_case_a"],
	[68.0, "a1_lib_narrow_1"],
	[96.0, "a1_annex_case_b"],
	[120.0, "a1_annex_lore"],
	[144.0, "a1_lib_narrow_2"],
]

var _base_x := {}


func _ready() -> void:
	_add_cases()
	_add_east_torch()
	$Interactables/CrookedCaseTalk.talked.connect(_on_case_talked)
	_base_x = {"Props": $Props/CrookedCase.position.x, "Spot": $Interactables/CrookedCaseTalk.position.x,
		"Shadow": $Floor/CrookedCaseShadow.position.x}
	GameState.flag_changed.connect(func(id: String, _v: Variant):
		if id == LORE_FLAG and is_inside_tree():
			apply_state())
	apply_state()


## The bookcases: the scene's own narrow case (x 96) is reused as the template for the others, so they
## all look the same as the one that moves.
func _add_cases() -> void:
	var template: StaticBody2D = $Props/Narrow
	var shadow: ColorRect = $Floor/NarrowShadow
	template.get_node("Shape").shape = rect_of(24, 16)
	for i in CASES.size():
		var x: float = CASES[i][0]
		var body: StaticBody2D = template
		var sh: ColorRect = shadow
		if x != template.position.x:
			body = template.duplicate()
			body.name = "Case%d" % i
			body.position.x = x
			$Props.add_child(body)
			sh = shadow.duplicate()
			sh.name = "CaseShadow%d" % i
			sh.offset_left = shadow.offset_left + (x - template.position.x)
			sh.offset_right = shadow.offset_right + (x - template.position.x)
			$Floor.add_child(sh)
		var talk := Area2D.new()
		talk.name = "CaseTalk%d" % i
		talk.set_script(INTERACTABLE)
		talk.collision_layer = 4
		talk.collision_mask = 0
		talk.position = Vector2(x, 104)
		talk.set("conversation_id", CASES[i][1])
		var shape := CollisionShape2D.new()
		shape.name = "Shape"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(32, 16)
		shape.shape = rect
		talk.add_child(shape)
		$Interactables.add_child(talk)
		if CASES[i][1] == "a1_annex_lore":
			talk.talked.connect(func(_id): GameState.set_flag(LORE_FLAG))
	


func rect_of(w: float, h: float) -> RectangleShape2D:
	var r := RectangleShape2D.new()
	r.size = Vector2(w, h)
	return r


## A second torch by the east wall, so the last case has a landmark ("the case beside the east torch").
func _add_east_torch() -> void:
	var t: Sprite2D = $WallDecor/TorchW.duplicate()
	t.name = "TorchE"
	t.position = Vector2(208, 64)
	$WallDecor.add_child(t)
	var g: Polygon2D = $Glows/GlowTorchW.duplicate()
	g.name = "GlowTorchE"
	g.position = Vector2(208, 62)
	$Glows.add_child(g)


func apply_state() -> void:
	var moved: bool = GameState.get_flag(FLAG)
	$Props/CrookedCase.position.x = _base_x["Props"] + (SLIDE if moved else 0.0)
	$Interactables/CrookedCaseTalk.position.x = _base_x["Spot"] + (SLIDE if moved else 0.0)
	$Floor/CrookedCaseShadow.position.x = _base_x["Shadow"] + (SLIDE if moved else 0.0)
	$Interactables/CrookedCaseTalk.set("conversation_id", "a1_annex_case" if GameState.get_flag(LORE_FLAG) else "a1_annex_case_plain")
	$WallDecor/NookDoorway.visible = moved
	$Exits/NookExit.enabled = moved


func _on_case_talked(_conversation: String) -> void:
	if Dialogue.last_choice != "push" or GameState.get_flag(FLAG):
		return
	GameState.set_flag(FLAG)
	Dialogue.play("a1_annex_case_push")
	await Dialogue.finished
	if not is_inside_tree():
		return
	# The flag is set first so a save mid-slide still loads with the case moved; the slide is cosmetic.
	$Props/CrookedCase.position.x = _base_x["Props"]
	$Interactables/CrookedCaseTalk.position.x = _base_x["Spot"]
	$Floor/CrookedCaseShadow.position.x = _base_x["Shadow"]
	$WallDecor/NookDoorway.visible = true
	var tw := create_tween().set_parallel()
	tw.tween_property($Props/CrookedCase, "position:x", _base_x["Props"] + SLIDE, SLIDE_SECONDS)
	tw.tween_property($Interactables/CrookedCaseTalk, "position:x", _base_x["Spot"] + SLIDE, SLIDE_SECONDS)
	tw.tween_property($Floor/CrookedCaseShadow, "position:x", _base_x["Shadow"] + SLIDE, SLIDE_SECONDS)
	await tw.finished
	$WallDecor/NookDoorway.visible = true
	$Exits/NookExit.enabled = true
