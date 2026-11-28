extends RefCounted
## Small sound-effect helpers (static; preload it, no class_name).

const RUSTLE_PATH := "res://assets/audio/page_rustle.mp3"

## How many times a rustle was asked for (tests read it; it is also handy for debugging).
static var rustle_count := 0


## The recorded page rustle, or null when it is missing or not imported yet (then it is silent).
static func rustle_stream() -> AudioStream:
	if not ResourceLoader.exists(RUSTLE_PATH):
		return null
	return load(RUSTLE_PATH) as AudioStream


## Plays the rustle once on the "SFX" bus (Master if that bus does not exist), through a one-shot
## player added to the tree root that frees itself.
static func play_rustle(tree: SceneTree) -> void:
	rustle_count += 1
	if tree == null or tree.root == null:
		return
	var stream := rustle_stream()
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
