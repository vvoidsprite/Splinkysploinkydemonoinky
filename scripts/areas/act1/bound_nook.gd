extends "res://scripts/areas/act1/room_base.gd"
## Hidden Nook: the Bound in its lantern. Opening the little door frees it (act1.bound1_freed, which
## also unlocks the pasted-in spell verse in the journal). The Bound's art is a placeholder; the owner
## replaces assets/act1/upper/bound_placeholder.png and nothing here changes.

const FLAG := "act1.bound1_freed"

var _pulse: Tween


func _ready() -> void:
	$Interactables/LanternTalk.talked.connect(_on_lantern_talked)
	_pulse = create_tween().set_loops()
	_pulse.tween_property($Props/Plinth/Bound, "modulate:a", 0.6, 0.6)
	_pulse.tween_property($Props/Plinth/Bound, "modulate:a", 1.0, 0.6)
	_pulse.tween_property($Glows/BoundGlow, "modulate:a", 0.5, 0.6)
	_pulse.tween_property($Glows/BoundGlow, "modulate:a", 1.0, 0.6)
	GameState.flag_changed.connect(func(id: String, _v: Variant):
		if id == FLAG and is_inside_tree():
			apply_state())
	apply_state()


func apply_state() -> void:
	var freed: bool = GameState.get_flag(FLAG)
	$Props/Plinth/Lantern.flip_h = freed
	$Props/Plinth/Lantern.modulate = Color(0.7, 0.7, 0.7) if freed else Color.WHITE
	$Props/Plinth/Bound.visible = not freed
	$Glows/TealGlow.visible = freed
	$Glows/BoundGlow.visible = not freed
	$Interactables/LanternTalk.conversation_id = "a1_nook_after" if freed else "a1_nook_lantern"


func _on_lantern_talked(_conversation: String) -> void:
	if Dialogue.last_choice != "open" or GameState.get_flag(FLAG):
		return
	GameState.set_flag(FLAG)
	Dialogue.play("a1_nook_free")
	await Dialogue.finished
