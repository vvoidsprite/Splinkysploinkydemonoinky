extends CanvasLayer
## End-of-chase screen. Press interact to try again: inside the game (an area manager exists) the
## area is re-entered at the kit's retry spawn; in a standalone test scene the scene reloads.

@onready var _fade: ColorRect = $Fade
@onready var _title: Label = $Title
@onready var _hint: Label = $Hint

var _ready_for_input := false


func _ready() -> void:
	visible = false


func show_message(title: String, hint: String) -> void:
	_title.text = title
	_hint.text = hint
	_fade.color.a = 0.0
	_title.modulate.a = 0.0
	_hint.modulate.a = 0.0
	visible = true
	_ready_for_input = false
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.85, 0.6)
	tween.parallel().tween_property(_title, "modulate:a", 1.0, 0.6)
	tween.tween_property(_hint, "modulate:a", 1.0, 0.4)
	tween.tween_callback(func(): _ready_for_input = true)


func _unhandled_input(event: InputEvent) -> void:
	if not _ready_for_input or not InputMap.has_action("interact"):
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		retry()


## Starts over: back into the area at the kit's retry spawn, or a plain scene reload without a manager.
func retry() -> void:
	# The screen is part of the area that gets replaced, so keep the tree before it is detached.
	var tree := get_tree()
	var mgr := tree.get_first_node_in_group("area_manager")
	var kit := get_parent()
	if mgr != null and mgr.has_method("enter_directly") and str(mgr.get("current_id")) != "":
		var spawn := "from_hall"
		if kit != null and kit.get("retry_spawn") != null:
			spawn = str(kit.get("retry_spawn"))
		var id: String = mgr.current_id
		var old: Node = mgr.current_area
		# register_area drops the cached copy, so the area is rebuilt fresh (cabinet closed, chaser away).
		if old != null and old.scene_file_path != "":
			mgr.register_area(id, old.scene_file_path)
		mgr.enter_directly(id, spawn)
		if old != null and is_instance_valid(old) and old.get_parent() == null:
			old.queue_free()
		var p := tree.get_first_node_in_group("player")
		if p != null:
			p.frozen = false
			p.can_interact = true
	else:
		get_tree().reload_current_scene()
