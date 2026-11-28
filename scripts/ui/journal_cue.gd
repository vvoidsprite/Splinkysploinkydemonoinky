extends RefCounted
## The "journal moved" cue: a page appears in Maren's journal by itself. Static; preload it (no class_name).

const Sfx := preload("res://scripts/core/sfx.gd")


## Rustle, then a "!" over Maren, then the page unlocks (flag set) and Maren says her line. Awaitable.
## The player is frozen during the cue and free after it.
static func caldris_page(tree: SceneTree, unlock_flag: String, line_id := "a1_sys_journal_moved_1") -> void:
	var player := tree.get_first_node_in_group("player")
	if player != null:
		player.frozen = true
	Sfx.play_rustle(tree)
	await tree.create_timer(0.4).timeout
	if player != null and is_instance_valid(player) and player.has_method("show_exclaim"):
		await player.show_exclaim(0.8)
	GameState.set_flag(unlock_flag)
	Dialogue.play(line_id)
	await Dialogue.finished
	if player != null and is_instance_valid(player):
		player.frozen = false
