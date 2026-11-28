extends Node2D
## The lower hall: the way back up (the stair behind the library bookcase), the chapel and the vestry.
## After the chase the vestry door stands open with its chain slack on the floor; after the mirror
## puzzle the torch flames turn teal.

const CHASE_FLAG := "act1.chase_done"
const MIRROR_FLAG := "act1.mirror_solved"
const TEAL := Color(0.6, 1.0, 0.9)
const WARM := Color(1, 0.7, 0.35)


func _ready() -> void:
	_make_chapel_open_door()
	apply_state()


## The chapel door swings open when Maren walks into it (the open picture is the closed door's twin).
func _make_chapel_open_door() -> void:
	var closed: Sprite2D = $WallDecor/ChapelDoor
	var open := closed.duplicate() as Sprite2D
	open.name = "ChapelDoorOpen"
	open.region_rect = Rect2(448, 1039, 32, 49)
	open.visible = false
	$WallDecor.add_child(open)
	$WallDecor.move_child(open, closed.get_index() + 1)
	var chapel: Area2D = $Exits/ChapelExit
	chapel.door_closed = chapel.get_path_to(closed)
	chapel.door_open = chapel.get_path_to(open)
	var vestry: Area2D = $Exits/VestryExit
	vestry.door_closed = vestry.get_path_to($WallDecor/VestryDoorClosed)
	vestry.door_open = vestry.get_path_to($WallDecor/VestryDoorOpen)


## Matches the story flags (Main calls this after entering).
func apply_state() -> void:
	var chase := bool(GameState.get_flag(CHASE_FLAG))
	$WallDecor/ChapelDoor.visible = true
	$WallDecor/ChapelDoorOpen.visible = false
	$WallDecor/VestryDoorClosed.visible = not chase
	$WallDecor/VestryDoorOpen.visible = chase
	$Floor/Chain.visible = chase
	var teal := bool(GameState.get_flag(MIRROR_FLAG))
	for t in $WallDecor/Torches.get_children():
		var m := t.material as ShaderMaterial
		if m != null:
			m.set_shader_parameter("blue", 1.0 if teal else 0.0)
	for g in $Glows.get_children():
		var c: Color = TEAL if teal else WARM
		g.color = Color(c.r, c.g, c.b, g.color.a)
