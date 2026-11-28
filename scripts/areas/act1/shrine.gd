extends "res://scripts/areas/act1/mirror_room_base.gd"
## The Old Faith shrine: the other half of the mirror puzzle. Three rings on the floor mark where the
## pieces belong; the grille lets Maren talk to Edrin in the chapel. When the pieces are home the altar
## changes and a stair fades in.

const PLINTH := preload("res://assets/furniture_derived/shr_plinth.png")
const GLYPH := preload("res://assets/furniture_derived/shr_altar_glyph.png")
const GRILLE_FLAG := "act1.shrine_grille_heard"
const ENTERED_FLAG := "act1.shrine_entered"

@onready var altar: Sprite2D = $Props/Altar/Art
@onready var stair: Sprite2D = $WallDecor/CryptStair
@onready var stair_exit: Area2D = $Exits/CryptExit
@onready var stair_block: CollisionShape2D = $Walls/StairBlock/Shape
@onready var marks: Node2D = $Floor/Marks


func _ready() -> void:
	super._ready()
	$Interactables/Grille.pressed.connect(_talk_grille)
	_show_solved(false)


func _show_solved(animate: bool) -> void:
	_first_look.call_deferred()
	var solved := bool(GameState.get_flag(SOLVED_FLAG))
	var tex: Texture2D = GLYPH if solved else PLINTH
	altar.texture = tex
	altar.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
	marks.visible = not solved
	stair_exit.enabled = solved
	stair_block.set_deferred("disabled", solved)
	if solved and animate:
		stair.visible = true
		stair.modulate.a = 0.0
		create_tween().tween_property(stair, "modulate:a", 1.0, 1.0)
	else:
		stair.visible = solved
		stair.modulate.a = 1.0


## The first time Maren walks in, the room tells her what it is and how to push.
func _first_look() -> void:
	if GameState.get_flag(ENTERED_FLAG) or GameState.get_flag(SOLVED_FLAG):
		return
	var mgr := get_tree().get_first_node_in_group("area_manager")
	while mgr != null and mgr.busy and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree() or busy or GameState.get_flag(ENTERED_FLAG):
		return
	GameState.set_flag(ENTERED_FLAG)
	busy = true
	await _say("a1_shrine_enter")
	busy = false


func _talk_grille(_player) -> void:
	if busy:
		return
	busy = true
	if GameState.get_flag(GRILLE_FLAG):
		await _say("a1_shrine_grille_again")
	else:
		await _say("a1_shrine_grille")
		GameState.set_flag(GRILLE_FLAG)
	busy = false
	if not GameState.get_flag(SOLVED_FLAG):
		await edrin_menu()
