extends PanelContainer
## The Options page: volumes, fullscreen, text speed (from the Settings autoload), a list of the
## controls, Return to Title and Quit Game. Never mentions saving.

signal back_requested
signal section_requested(section: String)

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
## Actions listed after the settings rows.
const ACTION_ROWS := [["controls", "Controls"], ["title", "Return to Title"], ["quit", "Quit Game"]]
const CONTROL_LINES := [
	["Move", ["move_up", "move_down", "move_left", "move_right"]],
	["Interact / choose", ["interact"]],
	["Run", ["sprint"]],
	["Menu / back", ["menu"]],
]

var _setting_rows: Array = []  # [{key, kind}]
var _row_names: Array[Label] = []
var _row_values: Array[Label] = []
var _cursor := 0
var _mode := "rows"  # rows | controls | confirm
var _confirm_kind := ""
var _confirm_choice := 1  # 0 = Yes, 1 = No (starts on No)

@onready var _title: Label = $Margin/VBox/Title
@onready var _rows: VBoxContainer = $Margin/VBox/Rows
@onready var _hint: Label = $Margin/VBox/Hint
@onready var _controls: PanelContainer = $Margin/VBox/ControlsPanel
@onready var _controls_list: VBoxContainer = $Margin/VBox/ControlsPanel/Margin/List
@onready var _confirm: PanelContainer = $Margin/VBox/Confirm
@onready var _question: Label = $Margin/VBox/Confirm/Margin/VBox/Question
@onready var _choices: Label = $Margin/VBox/Confirm/Margin/VBox/Choices


func _ready() -> void:
	UiTheme.apply(self)
	_title.add_theme_font_size_override("font_size", UiTheme.FONT_TITLE)
	UiTheme.hint(_hint)
	_build_rows()
	visible = false


func open() -> void:
	_cursor = 0
	_mode = "rows"
	_refresh()
	visible = true


func close() -> void:
	visible = false


func row_count() -> int:
	return _row_names.size()


## "Music  < 8 >" style text for each row, for tests and screenshots.
func row_texts() -> Array:
	var out: Array = []
	for i in _row_names.size():
		out.append((_row_names[i].text + "  " + _row_values[i].text).strip_edges())
	return out


func mode() -> String:
	return _mode


func cursor_index() -> int:
	return _cursor


func handle_input(event: InputEvent) -> bool:
	var cmd := UiTheme.nav(event)
	if cmd == "":
		return false
	match _mode:
		"controls":
			if cmd in ["back", "accept"]:
				_mode = "rows"
				_refresh()
		"confirm":
			_confirm_input(cmd)
		_:
			_rows_input(cmd)
	return true


func _rows_input(cmd: String) -> void:
	match cmd:
		"up":
			_cursor = posmod(_cursor - 1, _row_names.size())
			_refresh()
		"down":
			_cursor = posmod(_cursor + 1, _row_names.size())
			_refresh()
		"left", "right":
			if _cursor < _setting_rows.size():
				Settings.adjust(_setting_rows[_cursor]["key"], -1 if cmd == "left" else 1)
				_refresh()
		"accept":
			_choose()
		"back":
			back_requested.emit()


func _choose() -> void:
	if _cursor < _setting_rows.size():
		if _setting_rows[_cursor]["kind"] != "volume":
			Settings.adjust(_setting_rows[_cursor]["key"], 1)
			_refresh()
		return
	var action: String = ACTION_ROWS[_cursor - _setting_rows.size()][0]
	if action == "controls":
		_mode = "controls"
		_refresh()
	else:
		_confirm_kind = action
		_confirm_choice = 1
		_mode = "confirm"
		_refresh()


func _confirm_input(cmd: String) -> void:
	match cmd:
		"left", "up":
			_confirm_choice = 0
			_refresh()
		"right", "down":
			_confirm_choice = 1
			_refresh()
		"back":
			_mode = "rows"
			_refresh()
		"accept":
			if _confirm_choice == 1:
				_mode = "rows"
				_refresh()
			elif _confirm_kind == "title":
				_mode = "rows"
				section_requested.emit("__title")
			else:
				get_tree().quit()


func _build_rows() -> void:
	_setting_rows.clear()
	for r in Settings.options():
		_setting_rows.append({"key": str(r["key"]), "label": str(r["label"]), "kind": str(r["kind"])})
	var names: Array = []
	for r in _setting_rows:
		names.append(r["label"])
	for a in ACTION_ROWS:
		names.append(a[1])
	for n in names:
		var box := HBoxContainer.new()
		var l := Label.new()
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := Label.new()
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		box.add_child(l)
		box.add_child(v)
		_rows.add_child(box)
		l.text = n
		_row_names.append(l)
		_row_values.append(v)
	_build_controls()


func _build_controls() -> void:
	for c in _controls_list.get_children():
		c.queue_free()
	for line in CONTROL_LINES:
		var box := HBoxContainer.new()
		var l := Label.new()
		l.text = line[0]
		l.custom_minimum_size = Vector2(110, 0)
		var k := Label.new()
		k.text = keys_for(line[1])
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiTheme.dim(k)
		box.add_child(l)
		box.add_child(k)
		_controls_list.add_child(box)


## Key names for these input actions, without repeats, e.g. "W, Up, S, Down".
static func keys_for(actions: Array) -> String:
	var names: Array = []
	for a in actions:
		if not InputMap.has_action(a):
			continue
		for ev in InputMap.action_get_events(a):
			var n := event_name(ev)
			if n != "" and n not in names:
				names.append(n)
	return ", ".join(names)


static func event_name(ev: InputEvent) -> String:
	if ev is InputEventKey:
		var k := ev as InputEventKey
		var code: int = k.keycode
		if code == 0 and k.physical_keycode != 0:
			# A headless run has no keyboard layout to ask; the physical code is the key's name there.
			if DisplayServer.get_name() != "headless":
				code = DisplayServer.keyboard_get_keycode_from_physical(k.physical_keycode)
			if code == 0:
				code = k.physical_keycode
		return OS.get_keycode_string(code)
	if ev is InputEventJoypadButton:
		var b := (ev as InputEventJoypadButton).button_index
		return "Pad Start" if b == JOY_BUTTON_START else "Pad %d" % b
	return ""


func _refresh() -> void:
	_rows.visible = _mode == "rows"
	_controls.visible = _mode == "controls"
	_confirm.visible = _mode == "confirm"
	match _mode:
		"controls":
			_hint.text = "Esc: back"
		"confirm":
			_hint.text = "Left/Right: choose    Interact: confirm"
			_question.text = "Return to the title?" if _confirm_kind == "title" else "Leave Hollowmere?"
			_choices.text = (UiTheme.CURSOR if _confirm_choice == 0 else UiTheme.NO_CURSOR) + "Yes     " \
					+ (UiTheme.CURSOR if _confirm_choice == 1 else UiTheme.NO_CURSOR) + "No"
		_:
			_hint.text = "Left/Right: change    Esc: back"
	for i in _row_names.size():
		var sel := i == _cursor
		var is_setting := i < _setting_rows.size()
		_row_names[i].text = (UiTheme.CURSOR if sel else UiTheme.NO_CURSOR) + (
				_setting_rows[i]["label"] if is_setting else ACTION_ROWS[i - _setting_rows.size()][1])
		_row_values[i].text = ("< %s >" % Settings.value_label(_setting_rows[i]["key"])) if is_setting else ""
		for l in [_row_names[i], _row_values[i]]:
			l.add_theme_color_override("font_color", UiTheme.COL_TEXT if sel else UiTheme.COL_DIM)
