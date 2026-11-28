extends Node2D
## The vestry: the cabinet chase. The kit is built here at runtime (so it is set up before it starts):
## the reliquary is a wardrobe, the chaser a dark Memao sprite that shudders, the hall door stays shut
## while the chase runs, and the nailed door opens when the cabinet does. Leaving through that door
## sets `act1.chase_done`; from then on the kit is gone and the room shows the aftermath.

const KIT := preload("res://scenes/chase/chase_kit.tscn")
const CHARACTER := preload("res://scripts/characters/character_sprite.gd")
const WARDROBE := preload("res://assets/furniture_derived/wardrobe.png")
const CHASER_SHEET := preload("res://assets/MemaoCharacterFantasySpritePack-v3/007.png")
const DONE_FLAG := "act1.chase_done"
const DOOR_X := 336.0
const CABINET_FEET := Vector2(80, 112)

var kit: Node2D
var _chaser_art: Sprite2D
var _jitter_t := 0.0


func _ready() -> void:
	if not GameState.get_flag(DONE_FLAG):
		_build_kit()
	apply_state()


func _build_kit() -> void:
	kit = KIT.instantiate()
	kit.name = "ChaseKit"
	kit.escaped_conversation_id = "a1_vestry_escaped"
	kit.retry_spawn = "from_hall"
	kit.locked_exit = NodePath("../../Exits/HallExit")
	var cab: Area2D = kit.get_node("Cabinet")
	cab.warning_conversation_id = "a1_vestry_cabinet_warn"
	cab.open_conversation_id = "a1_vestry_cabinet_open"
	cab.position = CABINET_FEET - Vector2(0, 19)
	cab.get_node("InteractShape").shape = _rect(36, 40)
	cab.get_node("InteractShape").position = Vector2(0, 6)
	cab.get_node("Body/Shape").shape = _rect(24, 16)
	cab.get_node("Body/Shape").position = Vector2(0, 11)
	cab.get_node("Body/Wood").free()
	cab.get_node("Body/Chain").free()
	var art := Sprite2D.new()
	art.name = "Art"
	art.texture = WARDROBE
	art.centered = false
	art.offset = Vector2(-12, -19)
	cab.get_node("Body").add_child(art)
	var chain := Line2D.new()
	chain.name = "Chain"
	chain.width = 2.0
	chain.default_color = Color(0.55, 0.55, 0.58, 1)
	chain.z_index = -1
	# Routed along the wall face, above the furniture line, so it does not run through the furniture.
	chain.points = PackedVector2Array([Vector2(10, -8.0), Vector2(DOOR_X - CABINET_FEET.x - 12.0, -14.0)])
	cab.get_node("Body").add_child(chain)
	var door: Node2D = kit.get_node("Door")
	door.position = Vector2(DOOR_X, 96)
	for n in ["Closed", "Open"]:
		var s: Sprite2D = door.get_node(n)
		s.region_rect = Rect2(544, 975 if n == "Closed" else 1039, 31 if n == "Closed" else 32, 49)
	var ex: Area2D = kit.get_node("Exit")
	ex.position = Vector2(DOOR_X, 88)
	ex.target_area = "act1_shrine"
	ex.target_spawn = "from_vestry"
	var note: Area2D = kit.get_node("LockedNote")
	note.position = Vector2(DOOR_X, 88)
	note.conversation_id = "a1_vestry_nailed"
	kit.get_node("ChaserSpawn").position = Vector2(80, 136)
	var chaser: CharacterBody2D = kit.get_node("Chaser")
	chaser.position = Vector2(80, 136)
	chaser.get_node("Edge").free()
	chaser.get_node("Body").free()
	_chaser_art = Sprite2D.new()
	_chaser_art.name = "Art"
	_chaser_art.texture = CHASER_SHEET
	_chaser_art.hframes = 8
	_chaser_art.vframes = 41
	_chaser_art.offset = Vector2(0, -17)
	_chaser_art.modulate = Color(0.22, 0.18, 0.28)
	_chaser_art.set_script(CHARACTER)
	chaser.add_child(_chaser_art)
	cab.opened.connect(_on_cabinet_opened)
	kit.escaped.connect(_on_escaped)
	$Props.add_child(kit)


func _rect(w: float, h: float) -> RectangleShape2D:
	var r := RectangleShape2D.new()
	r.size = Vector2(w, h)
	return r


func _on_cabinet_opened() -> void:
	$Walls/DoorBlock/Shape.set_deferred("disabled", true)


func _on_escaped() -> void:
	GameState.set_flag(DONE_FLAG)


func _process(delta: float) -> void:
	if kit == null or not is_instance_valid(kit) or _chaser_art == null:
		return
	var chaser: CharacterBody2D = kit.get_node_or_null("Chaser")
	if chaser == null or not chaser.visible:
		return
	_chaser_art.update_motion(chaser.velocity, true)
	_jitter_t += delta
	if _jitter_t >= 0.1:
		_jitter_t = 0.0
		_chaser_art.offset = Vector2(randi_range(-1, 1), -17 + randi_range(-1, 1))


## Matches the story flags (Main calls this after entering).
func apply_state() -> void:
	var done := bool(GameState.get_flag(DONE_FLAG))
	if done and kit != null and is_instance_valid(kit):
		kit.queue_free()
		kit = null
	$Static.visible = done
	$Static/DoorExit.enabled = done
	if done:
		$Walls/DoorBlock/Shape.set_deferred("disabled", true)
	$Exits/HallExit.enabled = done or kit == null or kit.state == kit.State.IDLE
