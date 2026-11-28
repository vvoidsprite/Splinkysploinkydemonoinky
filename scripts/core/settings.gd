extends Node
## Player options (volumes, fullscreen, text speed), kept in user://settings.cfg, apart from the saves.
## Autoload "Settings". A missing, damaged or out-of-range value falls back to its default.

signal changed(key: String, value: Variant)

const VOLUME_MIN := 0
const VOLUME_MAX := 10
const SPEEDS := ["slow", "normal", "fast", "instant"]
const SPEED_CPS := {"slow": 25.0, "normal": 40.0, "fast": 80.0, "instant": 0.0}
const DEFAULTS := {
	"master": 8,
	"music": 8,
	"sfx": 8,
	"fullscreen": false,
	"text_speed": "normal",
}
const SECTIONS := {
	"master": "audio", "music": "audio", "sfx": "audio",
	"fullscreen": "display", "text_speed": "game",
}
const ROWS := [
	{"key": "master", "label": "Master volume", "kind": "volume"},
	{"key": "music", "label": "Music", "kind": "volume"},
	{"key": "sfx", "label": "Sound", "kind": "volume"},
	{"key": "fullscreen", "label": "Fullscreen", "kind": "toggle"},
	{"key": "text_speed", "label": "Text speed", "kind": "choice"},
]

var settings_path := "user://settings.cfg"  # tests point this at a throwaway file

var _values: Dictionary = DEFAULTS.duplicate()


func _ready() -> void:
	load_settings()
	_apply_all()


## The rows the Options page shows, in order: [{key, label, kind}].
func options() -> Array:
	return ROWS.duplicate(true)


func get_value(key: String) -> Variant:
	return _values.get(key)


## Validates/clamps, applies, saves and emits changed. Unknown keys are ignored.
func set_value(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	_values[key] = _clean(key, value)
	_apply(key)
	save_settings()
	changed.emit(key, _values[key])


## Volume +-1 (clamped), toggle flips, choice cycles (wraps).
func adjust(key: String, dir: int) -> void:
	if not DEFAULTS.has(key):
		return
	match key:
		"fullscreen":
			set_value(key, not _values[key])
		"text_speed":
			var i := SPEEDS.find(_values[key])
			set_value(key, SPEEDS[posmod(i + (1 if dir >= 0 else -1), SPEEDS.size())])
		_:
			set_value(key, int(_values[key]) + (1 if dir >= 0 else -1))


func value_label(key: String) -> String:
	if not _values.has(key):
		return ""
	match key:
		"fullscreen":
			return "On" if _values[key] else "Off"
		"text_speed":
			return str(_values[key]).capitalize()
		_:
			return str(_values[key])


## Characters per second for dialogue; 0.0 means show the whole line at once.
func chars_per_sec() -> float:
	return SPEED_CPS[_values["text_speed"]]


func load_settings() -> void:
	_values = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) != OK:
		return
	for key in DEFAULTS:
		_values[key] = _clean(key, cfg.get_value(SECTIONS[key], key, DEFAULTS[key]))


func save_settings() -> bool:
	var cfg := ConfigFile.new()
	for key in DEFAULTS:
		cfg.set_value(SECTIONS[key], key, _values[key])
	var tmp := settings_path + ".tmp"
	if cfg.save(tmp) != OK:
		return false
	if DirAccess.rename_absolute(tmp, settings_path) != OK:
		DirAccess.remove_absolute(tmp)
		return false
	return true


func _clean(key: String, value: Variant) -> Variant:
	match key:
		"fullscreen":
			return value if typeof(value) == TYPE_BOOL else DEFAULTS[key]
		"text_speed":
			return value if typeof(value) == TYPE_STRING and value in SPEEDS else DEFAULTS[key]
		_:
			if typeof(value) in [TYPE_INT, TYPE_FLOAT]:
				return clampi(roundi(value), VOLUME_MIN, VOLUME_MAX)
			return DEFAULTS[key]


func _apply_all() -> void:
	for key in DEFAULTS:
		_apply(key)


func _apply(key: String) -> void:
	match key:
		"master":
			_set_bus_volume("Master", _values[key])
		"music":
			_set_bus_volume("Music", _values[key])
		"sfx":
			_set_bus_volume("SFX", _values[key])
		"fullscreen":
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_mode(
					DisplayServer.WINDOW_MODE_FULLSCREEN if _values[key] else DisplayServer.WINDOW_MODE_WINDOWED)


func _ensure_bus(bus_name: String) -> int:
	var i := AudioServer.get_bus_index(bus_name)
	if i == -1:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, bus_name)
		AudioServer.set_bus_send(i, "Master")
	return i


func _set_bus_volume(bus_name: String, v: int) -> void:
	var i := _ensure_bus(bus_name)
	AudioServer.set_bus_mute(i, v <= 0)
	AudioServer.set_bus_volume_db(i, linear_to_db(v / 10.0) if v > 0 else -80.0)
