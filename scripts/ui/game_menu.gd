extends CanvasLayer
## The in-game menu: Journal, Items, Options, Close. Opens with Esc / X / Start in free roam only
## (Main decides through can_open), pauses the game while open. There is deliberately no Save or Load:
## saving happens only at the crow.

signal opened
signal closed
## Emitted after the menu has closed and unpaused.
signal return_to_title_requested
## The player picked an item under Items. Emitted after the menu has closed and unpaused.
signal item_chosen(item_id: String)

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const COMMANDS := [["journal", "Journal"], ["items", "Items"], ["options", "Options"], ["close", "Close"]]

var is_open := false
## Set by Main; returns bool. Empty = never opens.
var can_open := Callable()

var _section := ""
var _cursor := 0
var _command_labels: Array[Label] = []
var _pages := {}
var _book: Control
var _book_open := false

@onready var _root: Control = $Root
@onready var _dim: ColorRect = $Root/Dim
@onready var _commands: PanelContainer = $Root/Commands
@onready var _list: VBoxContainer = $Root/Commands/Margin/List
@onready var _status: PanelContainer = $Root/Status
@onready var _status_label: Label = $Root/Status/Margin/Label


func _ready() -> void:
	add_to_group("game_menu")
	UiTheme.apply(_root)
	_dim.color = UiTheme.COL_SCREEN_DIM
	for c in COMMANDS:
		var l := Label.new()
		l.text = c[1]
		_list.add_child(l)
		_command_labels.append(l)
	_pages = {
		"items": $Root/ItemsPage,
		"options": $Root/OptionsPage,
		"journal": $Root/JournalList,
	}
	for key in _pages:
		var p: Node = _pages[key]
		p.back_requested.connect(_on_page_back)
		if p.has_signal("section_requested"):
			p.section_requested.connect(_on_section_requested)
	_pages["items"].item_chosen.connect(_on_item_chosen)
	_book = $Root/JournalBook
	_book.back_requested.connect(_on_book_back)
	_pages["journal"].entry_chosen.connect(_on_entry_chosen)
	_root.visible = false


func open() -> void:
	if is_open or not can_open.is_valid() or not can_open.call():
		return
	_open_now()


func _open_now() -> void:
	is_open = true
	_cursor = 0
	_root.visible = true
	get_tree().paused = true
	open_section("")
	opened.emit()


## The story takes the journal: opens straight to the book on open_entry_id (even though the player is
## frozen and the menu would normally refuse), lets the book play its scare with the leak entry's text,
## then closes the menu. Input is ignored throughout. Awaitable.
func play_scare(open_entry_id: String, leak_entry_id: String) -> void:
	if not is_open:
		_open_now()
	open_section("journal")
	_on_entry_chosen(open_entry_id)
	await _book.play_scare(leak_entry_id)
	close()


func close() -> void:
	if not is_open:
		return
	_close_pages()
	is_open = false
	_root.visible = false
	get_tree().paused = false
	closed.emit()


## "journal" | "items" | "options"; "" = the command list. Only works while the menu is open.
func open_section(section: String) -> void:
	if not is_open:
		return
	_close_pages()
	_section = section if _pages.has(section) else ""
	if _section != "":
		_cursor = _command_index(_section)
		_pages[_section].open()
	_set_chrome(true)
	_refresh_commands()
	_refresh_status()


func current_section() -> String:
	return _section


func command_ids() -> Array:
	var out: Array = []
	for c in COMMANDS:
		out.append(c[0])
	return out


func command_labels() -> Array:
	var out: Array = []
	for l in _command_labels:
		out.append(l.text)
	return out


func cursor_index() -> int:
	return _cursor


func status_text() -> String:
	return _status_label.text


func page(section: String) -> Node:
	return _pages.get(section)


## The open journal book (one entry); check book_is_open() first.
func book() -> Node:
	return _book


func book_is_open() -> bool:
	return _book_open


func _process(_delta: float) -> void:
	if is_open and _status.visible:
		_refresh_status()


func _unhandled_input(event: InputEvent) -> void:
	if is_open or event.is_echo() or not event.is_action_pressed("menu"):
		return
	open()
	if is_open:
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	get_viewport().set_input_as_handled()
	if _book_open:
		_book.handle_input(event)
		return
	if _section != "":
		_pages[_section].handle_input(event)
		return
	match UiTheme.nav(event):
		"up":
			_cursor = posmod(_cursor - 1, COMMANDS.size())
			_refresh_commands()
		"down":
			_cursor = posmod(_cursor + 1, COMMANDS.size())
			_refresh_commands()
		"accept":
			_choose()
		"back":
			close()


func _choose() -> void:
	var id: String = COMMANDS[_cursor][0]
	if id == "close":
		close()
	else:
		open_section(id)


func _on_page_back() -> void:
	open_section("")


func _on_section_requested(section: String) -> void:
	match section:
		"__title":
			close()
			return_to_title_requested.emit()
		"close":
			close()
		_:
			open_section(section)


## Closes the menu first, so the item is used with the game running again.
func _on_item_chosen(item_id: String) -> void:
	close()
	item_chosen.emit(item_id)


func _on_entry_chosen(id: String) -> void:
	_pages["journal"].close()
	_book_open = true
	_book.open_entry(id)
	_set_chrome(false)


## Back from the book: the entry list returns with the cursor still on that entry.
func _on_book_back() -> void:
	_book.close()
	_book_open = false
	_pages["journal"].show_again()
	_set_chrome(true)


## The command list and status panel are hidden while the book covers the screen.
func _set_chrome(shown: bool) -> void:
	_commands.visible = shown
	_status.visible = shown


func _close_pages() -> void:
	for key in _pages:
		_pages[key].close()
	_book.close()
	_book_open = false


func _command_index(id: String) -> int:
	for i in COMMANDS.size():
		if COMMANDS[i][0] == id:
			return i
	return 0


func _refresh_commands() -> void:
	for i in _command_labels.size():
		var sel := i == _cursor
		_command_labels[i].text = (UiTheme.CURSOR if sel else UiTheme.NO_CURSOR) + COMMANDS[i][1]
		var active := _section == "" or sel
		_command_labels[i].add_theme_color_override("font_color",
				UiTheme.COL_TEXT if sel else (UiTheme.COL_DIM if active else UiTheme.COL_OFF))


func _refresh_status() -> void:
	var area := ""
	var mgr := get_tree().get_first_node_in_group("area_manager")
	if mgr != null and mgr.get("current_area") != null:
		var a: Node = mgr.current_area
		area = str(a.get_meta("area_label", mgr.current_id))
	var t := int(GameState.playtime_sec)
	_status_label.text = "%s\n%d:%02d:%02d" % [area, t / 3600, (t / 60) % 60, t % 60]
