extends "res://scripts/interaction/interactable.gd"
## The save-point crow. A reusable Interactable: first visit plays first_conversation_id, later
## visits play the next line of repeat_pool (cycling), then it offers crow_save_prompt.
## Choosing "save" opens the save menu; the chosen slot gets the payload from the game.
## The crow never explains or warns about saving; all its words live in dialogue.json.
##
## Appearing/vanishing: set visible_flag (appears when set) and/or hidden_flag (vanishes when set)
## from the Interactable base. Empty = no condition.
##
## Save payload: the crow asks, in order, (1) SaveCrow.payload_provider (a Callable returning a
## Dictionary), (2) the current scene's build_save_data(). It then adds "save_point" = crow_id.
## Repeat position is kept in GameState.crow_pool_index[crow_id]: missing = first visit not yet
## done; N = next pool line to play (wraps).

signal saved(slot: int)

## Sprite sheet "Crow.png": 7 columns x 6 rows of 48x48 frames (frame = row * 7 + column), the crow
## faces right (into the room). Frame-to-action mapping used here:
##   0        resting, upright (the default pose)
##   1-6      small body/head/feet shifts of the upright pose (1 and 4 lean forward)
##   7-8      upright and alert, standing tall (7 is the "listening" pose while the crow talks)
##   9-13     crouching down to a flat loaf (not used)
##   14-17    flat, wings out (not used); 18-20 walking lean (not used)
##   21-24    leaning in and pecking (21 lean, 22-23 beak to the ground, 24 beak down, wing arched)
##   25       stretched tall, beak up; 26-28 head lifted, beak open to the sky
##   29-31    crumb, bread, fish props (not used)
##   32       head turned, looking about
##   33-34    low CAW pose, beak open (33) and closing (34)
##   35-39    wing flap / ruffle (35-38 wings spreading and beating, 39 flat landing)
## Each sequence is {frames, step seconds}; IDLE_MOVES are picked at random by weight.
const REST_FRAME := 0
const TALK_FRAME := 7
const SEQ_CAW := {"frames": [33, 34, 33, 34, 33, 7], "step": 0.14}
const SEQ_FLAP := {"frames": [35, 36, 37, 38, 36, 35, 37, 38, 36, 35, 7], "step": 0.09}
const IDLE_MOVES := {
	"peck": {"frames": [21, 22, 23, 22, 23, 22, 21, 0], "step": 0.16, "weight": 3},
	"look_about": {"frames": [32, 32, 32, 0, 32, 32, 0], "step": 0.45, "weight": 3},
	"glance_up": {"frames": [28, 26, 27, 26, 28, 0], "step": 0.22, "weight": 2},
	"shift": {"frames": [3, 7, 8, 7, 3, 0], "step": 0.25, "weight": 2},
	"ruffle": {"frames": [24, 25, 24, 25, 0], "step": 0.2, "weight": 1},
}
const IDLE_WAIT_MIN := 2.5
const IDLE_WAIT_MAX := 6.0

const SS := preload("res://scripts/core/save_system.gd")
const FADE_TIME := 0.5
## Said when the file could not be written. TODO: add to data/dialogue.json as "crow_save_failed"
## (it is used automatically once that id exists). Must never claim the memory was kept.
const SAVE_FAILED_LINE := "My claws slip. It will not hold. Ask me again."

## Optional override for the save payload (static, shared by all crows).
static var payload_provider := Callable()

@export var crow_id := "crow"
@export var first_conversation_id := "crow_room_first"
@export var repeat_pool: PackedStringArray = ["crow_room_repeat_1", "crow_room_repeat_2", "crow_room_repeat_3"]

var busy := false
## Sprite state: "idle" (rests, now and then a random move) or "play" (a reaction sequence).
## After any sequence the crow holds TALK_FRAME while busy talking, else rests.
var anim_state := "idle"
var anim_name := ""  ## the running sequence, "" while resting
var _frames: Array = []
var _step := 0.2
var _frame_i := 0
var _frame_t := 0.0
var _wait := 0.0
var _bird: Sprite2D = null


func _ready() -> void:
	super._ready()
	add_to_group("stateful")
	if not GameState.flag_changed.is_connected(_on_flag_changed):
		GameState.flag_changed.connect(_on_flag_changed)
	_bird = get_node_or_null("Bird") as Sprite2D
	if _bird != null:
		_bird.frame = REST_FRAME
		_wait = randf_range(IDLE_WAIT_MIN, IDLE_WAIT_MAX)
	apply_state()


func _process(delta: float) -> void:
	advance(delta)


## Steps the sprite animation by delta seconds (also called by tests).
func advance(delta: float) -> void:
	if _bird == null:
		return
	if anim_name == "":
		_wait -= delta
		if _wait <= 0.0:
			_start_sequence(_pick_idle_move(), "idle")
		return
	_frame_t -= delta
	while _frame_t <= 0.0 and anim_name != "":
		_frame_i += 1
		if _frame_i >= _frames.size():
			_end_sequence()
			return
		_bird.frame = _frames[_frame_i]
		_frame_t += _step


func _pick_idle_move() -> String:
	var total := 0
	for k in IDLE_MOVES:
		total += int(IDLE_MOVES[k]["weight"])
	var roll := randi() % total
	for k in IDLE_MOVES:
		roll -= int(IDLE_MOVES[k]["weight"])
		if roll < 0:
			return k
	return IDLE_MOVES.keys()[0]


## kind is "idle" for a random idle move, "play" for a reaction.
func _start_sequence(seq_name: String, kind: String) -> void:
	var seq: Dictionary = IDLE_MOVES.get(seq_name, {})
	if seq.is_empty():
		seq = {"caw": SEQ_CAW, "flap": SEQ_FLAP}[seq_name]
	anim_name = seq_name
	anim_state = kind
	_frames = seq["frames"]
	_step = float(seq["step"])
	_frame_i = 0
	_frame_t = _step
	_bird.frame = _frames[0]


func _end_sequence() -> void:
	anim_name = ""
	anim_state = "idle"
	_frames = []
	_wait = randf_range(IDLE_WAIT_MIN, IDLE_WAIT_MAX)
	_bird.frame = TALK_FRAME if busy else REST_FRAME


## Plays a reaction ("caw" or "flap"), cutting off any idle move that was running.
func play_reaction(seq_name: String) -> void:
	if _bird == null:
		return
	_start_sequence(seq_name, "play")


## Picks the line for this visit and advances the cycle.
func next_conversation_id() -> String:
	var pool: Dictionary = GameState.crow_pool_index
	if not pool.has(crow_id) or repeat_pool.is_empty():
		pool[crow_id] = 0
		return first_conversation_id
	var i: int = int(pool[crow_id])
	pool[crow_id] = i + 1
	return repeat_pool[i % repeat_pool.size()]


func build_payload() -> Dictionary:
	var data := {}
	if payload_provider.is_valid():
		data = payload_provider.call()
	else:
		var scene := get_tree().current_scene
		if scene != null and scene.has_method("build_save_data"):
			data = scene.build_save_data()
	data = data.duplicate(true)
	data["save_point"] = crow_id
	return data


func interact(player) -> void:
	if busy:
		return
	busy = true
	if player != null and "frozen" in player:
		player.frozen = true
	GameState.mark_talked(state_key())
	play_reaction("caw")
	await _say(next_conversation_id())
	await _say("crow_save_prompt")
	if Dialogue.last_choice == "save":
		await _do_save()
	else:
		await _say("crow_declined")
	if player != null and is_instance_valid(player) and "frozen" in player:
		player.frozen = false
	busy = false
	if _bird != null and anim_name == "":
		_bird.frame = REST_FRAME


func _say(id: String) -> void:
	Dialogue.play(id)
	await Dialogue.finished


func _do_save() -> void:
	var menu := get_tree().get_first_node_in_group("save_menu")
	if menu == null:
		push_warning("SaveCrow: no save_menu in the scene tree")
		return
	menu.open("save")
	var slot: int = await menu.closed
	if slot < 1:
		await _say("crow_declined")
		return
	if SS.save_slot(slot, build_payload()):
		saved.emit(slot)
		play_reaction("flap")
		await _say("crow_saved")
	else:
		push_warning("SaveCrow: could not write slot %d" % slot)
		await _say_save_failed()


## The write failed: the crow says so in its own voice and never claims it kept anything.
func _say_save_failed() -> void:
	if Dialogue._conversations.has("crow_save_failed"):
		await _say("crow_save_failed")
	else:
		Dialogue.show_line(SAVE_FAILED_LINE, "Crow")
		await Dialogue.finished


## Fades in when visible_flag turns on, fades out when hidden_flag turns on; otherwise instant.
func _on_flag_changed(_id: String, _value: Variant) -> void:
	var was_visible := visible
	apply_state()
	var now_visible := visible
	if now_visible and not was_visible:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, FADE_TIME)
	elif was_visible and not now_visible:
		visible = true
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, FADE_TIME)
		tw.tween_callback(func(): visible = false)
	else:
		modulate.a = 1.0 if now_visible else modulate.a
