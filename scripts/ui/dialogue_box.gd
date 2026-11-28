extends CanvasLayer

signal finished
signal chose(value: String)

const DATA_PATH := "res://data/dialogue.json"
## More conversation files, merged after DATA_PATH in this order (an explicit list, so exported builds
## behave the same as the editor). A missing file is skipped with a warning. A conversation id that
## appears twice keeps the first one and logs an error.
const EXTRA_FILES := [
	"res://data/dialogue/act1_system.json",
	"res://data/dialogue/act1_upper.json",
	"res://data/dialogue/act1_lower.json",
]
const CHARS_PER_SEC := 40.0
const Style := preload("res://scripts/ui/dialogue_style.gd")

var is_open := false
var last_choice := ""
## "left" (Maren), "right" (any other named speaker) or "" (narration) for the current line.
var side := ""

var _speakers := {}
var _conversations := {}
var _lines: Array = []
var _index := 0
var _typing := false
var _choosing := false
var _cursor := 0
var _progress := 0.0

@onready var box: Panel = $Box
@onready var portrait: TextureRect = $Box/Portrait
@onready var name_tab: PanelContainer = $Box/NameTab
@onready var name_label: Label = $Box/NameTab/NameLabel
@onready var text_label: Label = $Box/Margin/TextLabel
@onready var choice_box: PanelContainer = $Box/ChoiceBox
@onready var choice_label: Label = $Box/ChoiceBox/ChoiceLabel
@onready var marker: Polygon2D = $Box/ContinueMarker


func _ready() -> void:
	box.visible = false
	_apply_style()
	_load_data()


## Sizes, font and panel look all come from dialogue_style.gd.
func _apply_style() -> void:
	var w: int = Style.BOX_W
	box.offset_left = -w / 2.0
	box.offset_right = w / 2.0
	box.offset_bottom = -Style.BOX_BOTTOM_GAP
	box.offset_top = -Style.BOX_BOTTOM_GAP - Style.BOX_H
	box.add_theme_stylebox_override("panel", Style.box_style())
	var m: MarginContainer = $Box/Margin
	for k in ["left", "right"]:
		m.add_theme_constant_override("margin_" + k, Style.PAD_X)
	for k in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, Style.PAD_Y)
	for l in [text_label, name_label, choice_label]:
		Style.style_label(l)
	name_tab.add_theme_stylebox_override("panel", Style.tab_style())
	var cs := Style.box_style()
	cs.set_content_margin_all(Style.CHOICE_PAD)
	choice_box.add_theme_stylebox_override("panel", cs)
	portrait.size = Vector2(Style.PORTRAIT_W, Style.PORTRAIT_H)
	marker.color = Style.COL_TEXT
	marker.position = Vector2(w - 22, Style.BOX_H - 14)


func _load_data() -> void:
	_speakers = {}
	_conversations = {}
	_merge_file(DATA_PATH, true)
	for path in EXTRA_FILES:
		_merge_file(path, false)


## Reads one dialogue file into the merged tables. A missing optional file is only a warning.
func _merge_file(path: String, required: bool) -> void:
	if not FileAccess.file_exists(path):
		if required:
			push_error("%s is missing" % path)
		else:
			push_warning("%s is missing, skipped" % path)
		return
	var raw := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(raw) != OK:
		push_error("%s parse error at line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return
	if typeof(json.data) != TYPE_DICTIONARY:
		push_error("%s: top level must be an object" % path)
		return
	var sp = json.data.get("speakers", {})
	if typeof(sp) == TYPE_DICTIONARY:
		_speakers.merge(sp, true)
	var convs = json.data.get("conversations", {})
	if typeof(convs) != TYPE_DICTIONARY:
		return
	for id in convs:
		if _conversations.has(id):
			push_error("%s: conversation '%s' is already defined, the first one wins" % [path, id])
			continue
		_conversations[id] = convs[id]


## The first line's text of a conversation ("" if it does not exist). For card texts and screens.
func text_of(conversation_id: String) -> String:
	var c = _conversations.get(conversation_id)
	if c is Array and not c.is_empty() and typeof(c[0]) == TYPE_DICTIONARY:
		return str(c[0].get("text", ""))
	return ""


func play(conversation_id: String) -> void:
	if _conversations.get(conversation_id) is Array and not _conversations[conversation_id].is_empty():
		_lines = _conversations[conversation_id]
	else:
		_lines = [{"speaker": "", "text": "[missing conversation: %s]" % conversation_id}]
	_start()


func show_line(text: String, speaker := "") -> void:
	_lines = [{"speaker": speaker, "text": text}]
	_start()


func close() -> void:
	is_open = false
	_typing = false
	_choosing = false
	_set_choices_visible(false)
	box.visible = false


func _start() -> void:
	_index = 0
	last_choice = ""
	is_open = true
	box.visible = true
	_show_current()


func _show_current() -> void:
	var line = _lines[_index]
	var speaker := str(line.get("speaker", ""))
	text_label.text = str(line.get("text", ""))
	text_label.visible_characters = 0
	_progress = 0.0
	_typing = true
	_choosing = false
	_set_choices_visible(false)
	marker.visible = false
	_place_speaker(speaker)
	if _chars_per_sec() <= 0.0:  # instant text speed: the whole line at once
		_typing = false
		text_label.visible_characters = -1
		_begin_choosing()


## Name tab and portrait on the speaker's side; narration shows neither. Text style is the same for all.
func _place_speaker(speaker: String) -> void:
	side = Style.side_for(speaker)
	name_tab.visible = side != ""
	portrait.visible = side != ""
	if side == "":
		return
	name_label.text = speaker
	name_label.add_theme_color_override("font_color", Color(str(_speakers.get(speaker, Style.COL_TEXT.to_html()))))
	var name_w: float = Style.font().get_string_size(speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, Style.FONT_SIZE).x
	var tab_w: float = maxf(Style.TAB_MIN_W, name_w + Style.TAB_PAD_X * 2 + Style.BORDER * 2)
	name_tab.custom_minimum_size = Vector2(tab_w, Style.TAB_H)
	name_tab.size = name_tab.custom_minimum_size
	portrait.texture = Style.portrait_for(speaker)
	var left: bool = side == "left"
	var px: float = -Style.PORTRAIT_OUT if left else Style.BOX_W - Style.PORTRAIT_W + Style.PORTRAIT_OUT
	portrait.position = Vector2(px, -Style.PORTRAIT_H)
	var tx: float = Style.TAB_INSET if left else Style.BOX_W - tab_w - Style.TAB_INSET
	name_tab.position = Vector2(tx, -Style.TAB_H + Style.BORDER)


func _set_choices_visible(v: bool) -> void:
	choice_box.visible = v
	choice_label.visible = v


## Typing speed from the Settings autoload (0 = instant), or the default when it is absent.
func _chars_per_sec() -> float:
	var s := get_node_or_null("/root/Settings")
	if s != null and s.has_method("chars_per_sec"):
		return float(s.chars_per_sec())
	return CHARS_PER_SEC


func _process(delta: float) -> void:
	if not is_open:
		return
	if _typing:
		_progress += delta * _chars_per_sec()
		var n := int(_progress)
		if n >= text_label.text.length():
			_typing = false
			text_label.visible_characters = -1
			_begin_choosing()
		else:
			text_label.visible_characters = n
	marker.visible = not _typing and not _choosing and (Time.get_ticks_msec() / 400) % 2 == 0


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if _choosing:
		if event.is_echo():
			return
		if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
			get_viewport().set_input_as_handled()
			_move_cursor(-1)
			return
		if event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
			get_viewport().set_input_as_handled()
			_move_cursor(1)
			return
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _typing:
		_typing = false
		text_label.visible_characters = -1
		_begin_choosing()
		return
	if _choosing:
		_confirm_choice()
		return
	_advance()


func _begin_choosing() -> void:
	var choices = _lines[_index].get("choices", [])
	if choices is Array and choices.size() >= 2:
		_choosing = true
		_cursor = 0
		_set_choices_visible(true)
		_refresh_choices()


func _move_cursor(step: int) -> void:
	var count: int = _lines[_index]["choices"].size()
	_cursor = posmod(_cursor + step, count)
	_refresh_choices()


func _refresh_choices() -> void:
	var rows: PackedStringArray = []
	var choices: Array = _lines[_index]["choices"]
	for i in choices.size():
		rows.append(("> " if i == _cursor else "   ") + str(choices[i].get("text", "")))
	choice_label.text = "\n".join(rows)
	_place_choices(rows)


## Choice window above the box, on the side away from the portrait (right for narration).
func _place_choices(rows: PackedStringArray) -> void:
	var font := Style.font()
	var w := 0.0
	for r in rows:
		w = maxf(w, font.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, Style.FONT_SIZE).x)
	var line_h: float = font.get_height(Style.FONT_SIZE) + Style.LINE_SPACING
	var h: float = rows.size() * line_h + Style.CHOICE_PAD * 2
	var cw: float = w + Style.CHOICE_PAD * 2 + 4
	choice_box.custom_minimum_size = Vector2(cw, h)
	choice_box.size = choice_box.custom_minimum_size
	var on_left: bool = side == "right"
	var x: float = Style.TAB_INSET if on_left else Style.BOX_W - cw - Style.TAB_INSET
	choice_box.position = Vector2(x, -h - Style.CHOICE_GAP)


func _confirm_choice() -> void:
	last_choice = str(_lines[_index]["choices"][_cursor].get("value", ""))
	_choosing = false
	_set_choices_visible(false)
	chose.emit(last_choice)
	_advance()


func _advance() -> void:
	_index += 1
	if _index >= _lines.size():
		close()
		finished.emit()
	else:
		_show_current()
