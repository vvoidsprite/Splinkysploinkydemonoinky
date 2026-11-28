extends PanelContainer
## The "Journal" page: a list of the unlocked entries (same look as the Items page). Choosing one
## asks the menu to open it in the book. Esc goes back to the menu list.

signal back_requested
signal entry_chosen(id: String)

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const VISIBLE_ROWS := 8

var _list: Array = []
var _cursor := 0
var _top := 0
var _name_labels: Array[Label] = []

@onready var _rows: VBoxContainer = $Margin/VBox/Rows
@onready var _empty: Label = $Margin/VBox/Empty
@onready var _desc: Label = $Margin/VBox/Description


func _ready() -> void:
	UiTheme.apply(self)
	for i in VISIBLE_ROWS:
		var n := Label.new()
		_rows.add_child(n)
		_name_labels.append(n)
	UiTheme.dim(_empty)
	visible = false


## Opens the list with the cursor on the first entry.
func open() -> void:
	_cursor = 0
	_top = 0
	_reload()
	visible = true


## Shows the list again after the book was closed; the cursor stays where it was.
func show_again() -> void:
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
		"accept":
			if not _list.is_empty():
				entry_chosen.emit(str(_list[_cursor].get("id", "")))
		"back":
			back_requested.emit()
		"left", "right":
			pass
		_:
			return false
	return true


## The visible rows as plain text, e.g. "> The Shadow Dog" (for tests and screenshots).
func row_texts() -> Array:
	var out: Array = []
	for i in VISIBLE_ROWS:
		if _name_labels[i].visible:
			out.append(_name_labels[i].text)
	return out


func cursor_id() -> String:
	return str(_list[_cursor].get("id", "")) if not _list.is_empty() else ""


func description_text() -> String:
	return _desc.text


func empty_shown() -> bool:
	return _empty.visible


func _reload() -> void:
	_list = GameState.journal_list() if GameState.has_method("journal_list") else []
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
		_name_labels[i].visible = has
		if not has:
			continue
		var sel := idx == _cursor
		_name_labels[i].text = (UiTheme.CURSOR if sel else UiTheme.NO_CURSOR) + (str(_list[idx].get("title", "")) if str(_list[idx].get("title", "")) != "" else "…")
		_name_labels[i].add_theme_color_override("font_color", UiTheme.COL_TEXT if sel else UiTheme.COL_DIM)
	_desc.text = str(_list[_cursor].get("heading", "")) if not _list.is_empty() else ""
