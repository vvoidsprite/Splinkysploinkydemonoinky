extends SceneTree
## Settings checks (defaults, saving, clamping, adjust, damaged file, buses, text speed, menu key).
## Run: <godot> --path . --headless --fixed-fps 60 --script tests/test_settings.gd
## Prints PASS/FAIL per check and "DONE fails=N"; exit code 1 on any failure.

const SettingsScript := preload("res://scripts/core/settings.gd")
const TEST_PATH := "user://test_settings.cfg"

var fails := 0


func check(label: String, cond: bool) -> void:
	if not cond:
		fails += 1
	print(("PASS " if cond else "FAIL ") + label)


func _remove_test_files() -> void:
	for p in [TEST_PATH, TEST_PATH + ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame  # let the autoloads finish _ready
	_remove_test_files()
	var real: Node = root.get_node_or_null("Settings")
	check("Settings autoload exists", real != null)
	var real_path: String = real.settings_path
	var real_values := {}
	for k in SettingsScript.DEFAULTS:
		real_values[k] = real.get_value(k)
	real.settings_path = TEST_PATH  # so nothing below touches the owner's settings

	var S: Node = SettingsScript.new()
	S.settings_path = TEST_PATH
	var seen := []
	S.changed.connect(func(k, v): seen.append([k, v]))

	check("defaults", S.get_value("master") == 8 and S.get_value("music") == 8 and S.get_value("sfx") == 8
		and S.get_value("fullscreen") == false and S.get_value("text_speed") == "normal")
	var rows: Array = S.options()
	check("options rows in order", rows.size() == 5 and rows[0] == {"key": "master", "label": "Master volume", "kind": "volume"}
		and rows[1]["label"] == "Music" and rows[2]["label"] == "Sound" and rows[3] == {"key": "fullscreen", "label": "Fullscreen", "kind": "toggle"}
		and rows[4] == {"key": "text_speed", "label": "Text speed", "kind": "choice"})
	check("value labels", S.value_label("master") == "8" and S.value_label("fullscreen") == "Off"
		and S.value_label("text_speed") == "Normal")

	S.set_value("music", 3)
	S.set_value("text_speed", "fast")
	S.set_value("fullscreen", false)
	check("set_value emits changed", seen[0] == ["music", 3] and seen.size() == 3)
	check("set_value saves a file", FileAccess.file_exists(TEST_PATH) and not FileAccess.file_exists(TEST_PATH + ".tmp"))
	var T: Node = SettingsScript.new()
	T.settings_path = TEST_PATH
	T.load_settings()
	check("a new instance reads it back", T.get_value("music") == 3 and T.get_value("text_speed") == "fast"
		and T.get_value("master") == 8)
	T.free()

	S.set_value("master", 15)
	check("volume 15 clamps to 10", S.get_value("master") == 10)
	S.set_value("master", -1)
	check("volume -1 clamps to 0", S.get_value("master") == 0)
	S.set_value("text_speed", "turbo")
	check("unknown text speed becomes normal", S.get_value("text_speed") == "normal")
	S.set_value("music", "loud")
	check("non-number volume falls back to default", S.get_value("music") == 8)
	S.set_value("nonsense", 1)
	check("unknown key ignored", S.get_value("nonsense") == null)

	S.set_value("text_speed", "instant")
	S.adjust("text_speed", 1)
	check("adjust wraps text speed forward", S.get_value("text_speed") == "slow")
	S.adjust("text_speed", -1)
	check("adjust wraps text speed backward", S.get_value("text_speed") == "instant")
	S.adjust("fullscreen", 1)
	check("adjust flips fullscreen on", S.get_value("fullscreen") == true and S.value_label("fullscreen") == "On")
	S.adjust("fullscreen", 1)
	check("adjust flips fullscreen off", S.get_value("fullscreen") == false)
	S.set_value("sfx", 10)
	S.adjust("sfx", 1)
	check("adjust volume clamps at max", S.get_value("sfx") == 10)
	S.adjust("sfx", -1)
	check("adjust volume steps down", S.get_value("sfx") == 9)

	var cps := {"slow": 25.0, "normal": 40.0, "fast": 80.0, "instant": 0.0}
	var ok := true
	for k in cps:
		S.set_value("text_speed", k)
		ok = ok and is_equal_approx(S.chars_per_sec(), cps[k])
	check("chars_per_sec per speed", ok)

	S.set_value("music", 5)
	S.set_value("sfx", 0)
	var mi := AudioServer.get_bus_index("Music")
	var si := AudioServer.get_bus_index("SFX")
	check("Music and SFX buses exist", mi != -1 and si != -1)
	check("bus volumes match", is_equal_approx(AudioServer.get_bus_volume_db(mi), linear_to_db(0.5))
		and AudioServer.is_bus_mute(si) and not AudioServer.is_bus_mute(mi))
	S.set_value("master", 10)
	check("master bus at full volume", is_equal_approx(AudioServer.get_bus_volume_db(0), 0.0))

	# Damaged file -> defaults, no crash
	var f := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f.store_string("[audio\nmaster = = nope\n{{ garbage")
	f.close()
	var D: Node = SettingsScript.new()
	D.settings_path = TEST_PATH
	D.load_settings()
	check("damaged cfg gives defaults", D.get_value("master") == 8 and D.get_value("text_speed") == "normal"
		and D.get_value("fullscreen") == false)
	f = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	f.store_string("[audio]\nmaster=99\nmusic=\"x\"\n[game]\ntext_speed=5\n[display]\nfullscreen=\"yes\"\n")
	f.close()
	D.load_settings()
	check("out-of-range or wrong-typed values fall back", D.get_value("master") == 10 and D.get_value("music") == 8
		and D.get_value("text_speed") == "normal" and D.get_value("fullscreen") == false)
	D.free()

	# Dialogue with instant speed shows the whole line at once
	var dlg: Node = root.get_node_or_null("Dialogue")
	check("Dialogue autoload exists", dlg != null)
	real.set_value("text_speed", "instant")
	dlg.show_line("A fairly long line that would take a while to type out normally.", "Edrin")
	check("instant: whole line on the first frame", dlg.is_open and dlg.text_label.visible_characters == -1 and not dlg._typing)
	dlg.close()
	real.set_value("text_speed", "normal")
	dlg.show_line("Typing now.", "Edrin")
	await process_frame
	check("normal: line is typed progressively", dlg._typing and dlg.text_label.visible_characters >= 0)
	dlg.close()

	# Input action
	var has_esc := false
	var has_x := false
	var has_start := false
	check("menu action exists", InputMap.has_action("menu"))
	for ev in InputMap.action_get_events("menu"):
		if ev is InputEventKey and ev.physical_keycode == KEY_ESCAPE:
			has_esc = true
		if ev is InputEventKey and ev.physical_keycode == KEY_X:
			has_x = true
		if ev is InputEventJoypadButton and ev.button_index == JOY_BUTTON_START:
			has_start = true
	check("menu bound to Esc, X and joypad Start", has_esc and has_x and has_start)

	# Restore the real autoload and clean up
	for k in real_values:  # settings_path is still the throwaway file, so the owner's file is untouched
		real.set_value(k, real_values[k])
	real.settings_path = real_path
	S.free()
	_remove_test_files()
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
