extends PanelContainer
## The "Belongings" page: what Maren carries, with a description of the highlighted item.
## Choosing an item (accept) emits item_chosen; the menu closes and Maren tries it on what she faces.

signal back_requested
signal item_chosen(item_id: String)
signal section_requested(section: String)

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const VISIBLE_ROWS := 8

var _list: Array = []
var _cursor := 0
var _top := 0
var _name_labels: Array[Label] = []
var _count_labels: Array[Label] = []
var _row_boxes: Array[HBoxContainer] = []

@onready var _rows: VBoxContainer = $Margin/VBox/Rows
@onready var _empty: Label = $Margin/VBox/Empty
@onready var _desc: Label = $Margin/VBox/Description


func _ready() -> void:
	UiTheme.apply(self)
	for i in VISIBLE_ROWS:
		var box := HBoxContainer.new()
		var n := Label.new()
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := Label.new()
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		box.add_child(n)
		box.add_child(c)
		_rows.add_child(box)
		_row_boxes.append(box)
		_name_labels.append(n)
		_count_labels.append(c)
	UiTheme.dim(_empty)
	if GameState.has_signal("inventory_changed"):
		GameState.inventory_changed.connect(_on_inventory_changed)
	visible = false


func open() -> void:
	_cursor = 0
	_top = 0
	_reload()
	visible = true


func close() -> void:
	visible = false


func handle_input(event: InputEvent) -> bool:
	match UiTheme.nav(event):
		"up":
			_move(-1)
		"down":
			_move(1)
		"back":
			back_requested.emit()
		"accept":
			if not _list.is_empty():
				item_chosen.emit(str(_list[_cursor].get("id", "")))
		"left", "right":
			pass
		_:
			return false
	return true


## The visible rows as plain text, e.g. "> Smooth Pebble  x2" (for tests and screenshots).
func row_texts() -> Array:
	var out: Array = []
	for i in VISIBLE_ROWS:
		if _row_boxes[i].visible:
			out.append(_name_labels[i].text + "  " + _count_labels[i].text)
	return out


func description_text() -> String:
	return _desc.text


func empty_shown() -> bool:
	return _empty.visible


func _on_inventory_changed(_id: String, _count: int) -> void:
	if visible:
		_reload()


func _reload() -> void:
	_list = GameState.inventory_list() if GameState.has_method("inventory_list") else []
	_cursor = clampi(_cursor, 0, maxi(_list.size() - 1, 0))
	_scroll()
	_refresh()


func _move(step: int) -> void:
	if _list.is_empty():
		return
	_cursor = posmod(_cursor + step, _list.size())
	_scroll()
	_refresh()


func _scroll() -> void:
	if _cursor < _top:
		_top = _cursor
	elif _cursor >= _top + VISIBLE_ROWS:
		_top = _cursor - VISIBLE_ROWS + 1
	_top = clampi(_top, 0, maxi(_list.size() - VISIBLE_ROWS, 0))


func _refresh() -> void:
	_empty.visible = _list.is_empty()
	for i in VISIBLE_ROWS:
		var idx := _top + i
		var has := idx < _list.size()
		_row_boxes[i].visible = has
		if not has:
			continue
		var it: Dictionary = _list[idx]
		var sel := idx == _cursor
		_name_labels[i].text = (UiTheme.CURSOR if sel else UiTheme.NO_CURSOR) + str(it.get("name", ""))
		_count_labels[i].text = "x%d" % int(it.get("count", 0))
		for l in [_name_labels[i], _count_labels[i]]:
			l.add_theme_color_override("font_color", UiTheme.COL_TEXT if sel else UiTheme.COL_DIM)
	_desc.text = str(_list[_cursor].get("description", "")) if not _list.is_empty() else ""
