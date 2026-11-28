# Plan: in-game menu, inventory and Maren's journal

## What the player gets

- Pressing **Esc** or **X** (or **Start** on a gamepad) while walking around pauses the game and opens a small menu: **Journal**, **Items**, **Options**, **Close**. The same key goes back one step and, from the main list, closes the menu (the RPG Maker habit).
- **Items** lists what Maren carries: name, how many, and a description of the highlighted item. She carries nothing yet. One test item exists in the data so the page can be tried, and it can be deleted later.
- **Journal** opens Maren's notebook as an open book drawn with the Pixel UI Free art. The left page has the entry's title, a picture, page arrows and an "entry 1/3" counter. The right page has a heading and the text. Long entries carry on over several pages. Tabs on the book's right edge jump to Items, Options or Close. The first entry, Maren's childhood note about the shadow dog, is there from the start of a new game.
- **Options** covers master, music and sound volume, fullscreen, text speed, a list of the controls, Return to Title and Quit Game. Choices are remembered between sessions in a settings file, apart from the save files.
- Items and journal entries are written into save files. Existing saves still load. They simply start with no items and with the first journal entry.

### Recommendation on Save in the menu: leave it out

The story bible says saving happens only at the crow, and the crow appearing and vanishing is part of the pacing before big puzzles and chases. A Save entry in the menu would make the crow pointless. A greyed-out Save row, as some RPG Maker games show, would quietly tell the player "you save somewhere else", which is the hand-holding the owner has ruled out. The menu therefore has no Save and no Load. The save list already has a "save" mode, so adding a Save row later is about 10 lines of work if the owner changes their mind.

### Small decisions taken (owner can overturn)

1. **No menu during chases.** If the menu could open mid-chase, pausing would make chases trivial. It opens only in free roam: not on the title, not during dialogue, not during scripted walks or cutscenes (Maren frozen), not during fades between areas, not while the crow's save list is open, and not during a chase.
2. **Play time stops while the menu is open.** It is a real pause.
3. **Return to Title** asks only "Return to the title?" with Yes or No. It never mentions saving or lost progress (the no-hand-holding rule). Quit Game asks the same way.
4. **The journal is a diary, not a quest log.** Entries hold Maren's memories and observations, never objectives, hints or a list of secrets found (story bible, "No hand-holding").
5. Controls are shown but cannot be changed yet. Rebinding can come later.

---

## Existing facts this plan relies on

- The `Main` scene (`scripts/main.gd`, group `area_manager`) owns the flow and holds `World/Player`, `Fade` (layer 30), `TitleScreen` and `SaveMenu` (layer 20, group `save_menu`).
- The player has `frozen` (set during walks, cutscenes, crow talks and area fades), `can_interact` (false during chases), `moving` and `hold_until_release`.
- `Dialogue` (autoload) has `is_open`, and its typing speed is the constant `CHARS_PER_SEC = 40`.
- The input map has `move_*`, `interact` (E, Enter, keypad Enter, Space) and `sprint` (Shift). **Esc and X are unused** by the game's own actions. Esc is the built-in `ui_cancel`, which the save list uses to back out. No gamepad bindings exist except Godot's built-in `ui_*` ones (D-pad, A = `ui_accept`, B = `ui_cancel`).
- `SaveSystem._valid_shape` checks only that `state` is a dictionary. `GameState.from_dict` uses `as Dictionary` casts that throw a script error if a save holds the wrong type (for example `"flags": []`). This plan hardens both.
- Tests are standalone `extends SceneTree` scripts that **preload** the scripts they test rather than relying on `class_name`. Keep it that way: new scripts get **no `class_name`**, because `--script` runs may not see newly registered global classes until the editor has re-scanned.
- `assets/Pixel UI Free/` holds `Ui.png` (984x640), `Ui.aseprite` and `Ui.psd`, and **no licence file**. `Ui.png` has **not been imported by Godot yet** (there is no import record). See Risks.

---

## Data formats

### `data/items.json` (new)

```json
{
  "items": {
    "debug_pebble": {
      "name": "Smooth Pebble",
      "description": "A placeholder for testing the satchel. Delete this entry from data/items.json when real items exist.",
      "max_stack": 99,
      "icon": ""
    }
  }
}
```

- The key is the item id: lower_snake_case, never shown to the player.
- `max_stack` is optional and defaults to 99. `icon` is optional, an empty string or a `res://` path; the view ignores it for now and it is reserved for the asset pack.

### `data/journal.json` (new)

```json
{
  "entries": [
    {
      "id": "childhood_shadow_dog",
      "title": "The Shadow Dog",
      "heading": "Copied from my old diary",
      "image": "res://assets/journal/shadow_dog_drawing.png",
      "start": true,
      "unlock_flag": "",
      "text": ["paragraph 1", "paragraph 2", "..."]
    }
  ]
}
```

- Entries appear in the book **in file order** (the author controls the chronology), showing only the unlocked ones.
- `text` is a string or an array of paragraph strings. An array is easier for the owner to edit, and the loader joins it with a blank line.
- `heading` and `image` are optional. A missing or empty `image` leaves an empty frame.
- `start: true` means the entry is unlocked at New Game. `unlock_flag` (optional) unlocks the entry automatically the moment that GameState flag is set. Entries can also be unlocked from code with `GameState.add_journal_entry(id)`.

### The first entry (final text, written by the planner)

Title **"The Shadow Dog"**, heading **"Copied from my old diary"**, image `res://assets/journal/shadow_dog_drawing.png`, `start: true`. Paragraphs:

1. "I was not allowed on the old stair behind the chapel. I went down anyway, because I wanted to know where the cold came from. Then my candle went out, and I was alone with the dark."
2. "Something in the dark was breathing. I tucked my thumbs into my fists, the way Mother says a Lichkin girl must not, and I did not cry. Not very much."
3. "Then it came out. A dog, tall as a pony, made all of shadow, with two small lights for eyes. I thought it had come to eat me. It lay down instead, and put its nose on my shoe, very gently, as if my shoe might break."
4. "I stayed until I was not frightened any more. It was warm. Shadows are not supposed to be warm. When I stood up it walked me back to the door at the top of the stair, and stopped there, and would not come through."
5. "I asked if it would be there tomorrow. It looked at the door for a long time."
6. "I drew it so I would not forget. I have not told Mother."
7. "(Underneath, in my hand as it is now:) I never forgot. I still have not told her."

Notes for the owner: the entry never names Caldris. It echoes the crow's "you still tuck your thumbs in" and the door motif ("don't close it behind you"). "The old stair behind the chapel" fits Maren having been at Hollowmere as a small child, which Edrin mentions.

### Placeholder picture

`res://assets/journal/shadow_dog_drawing.png` (new): a 96x64 PNG on a parchment colour (`#d6d0a8`) with a rough dark (`#2f2735`) dog-shaped blob and a smaller figure, made by a throwaway Godot script (`Image.create` + `save_png`; the script is not committed). It is clearly a placeholder, and the owner replaces the file with their drawing at any size, since the book scales it to fit.

### Settings file `user://settings.cfg` (new, a Godot ConfigFile)

| section | key | type | default | range |
|---|---|---|---|---|
| audio | master | int | 8 | 0..10 |
| audio | music | int | 8 | 0..10 |
| audio | sfx | int | 8 | 0..10 |
| display | fullscreen | bool | false | |
| game | text_speed | String | "normal" | slow / normal / fast / instant |

Text speeds in characters per second: slow 25, normal 40 (today's speed), fast 80, instant 0 (meaning show the whole line at once). A missing, damaged or out-of-range value falls back to the default and never crashes the game. The file is separate from the save slots, so it is never part of a save.

### Save files (backward compatible, `SAVE_VERSION` stays 1)

`state` (the output of `GameState.to_dict()`) gains two keys:

- `"items"`: `{item_id: count}`, a dictionary of strings to whole numbers of 1 or more, in the order the items were picked up.
- `"journal"`: `["entry_id", ...]`, the unlocked entry ids.

Old saves without these keys load with an empty inventory and with the `start` entries plus any flag-unlocked entries whose flag is already set.

**Safety:**
- `SaveSystem._valid_shape` additionally marks a file **unreadable** if `state.flags`, `state.talked` or `state.crow_pool_index` is present and not a dictionary, if `state.items` is present and not a dictionary, if `state.journal` is present and not an array, or if `state.devotion` is present and not a number.
- `GameState.from_dict` never throws, whatever it is handed. A wrong-typed section becomes empty. In `items`, entries are dropped when the id is not a string, is not in `items.json`, or has a non-number or < 1 count. Counts are cast to int and clamped to `max_stack`. In `journal`, entries are dropped when they are not strings, are unknown ids or are duplicates. Then the start and flag entries are added. For flags, a non-dictionary becomes `{}`, and the same applies to `talked` and `crow_pool_index` (whose values are cast to int, with non-numbers dropped).

---

## Input

The new action **`menu`** in `project.godot`:
- Key Escape (physical 4194305)
- Key X (physical 88)
- Joypad button 6 (Start), device -1

Inside the menu, these are accepted:

| Purpose | Accepted input |
|---|---|
| up / down | `ui_up`/`move_up`, `ui_down`/`move_down` |
| left / right (values, pages) | `ui_left`/`move_left`, `ui_right`/`move_right` |
| choose | `interact` or `ui_accept` |
| back | `menu` or `ui_cancel` |

Esc fires both `menu` and `ui_cancel`, so the handler must treat one event as one "back" and act once per event. Echo events are ignored, except that left/right on volume rows may repeat.

**Opening:** `GameMenu._unhandled_input` reacts to `menu` (not echo). This means the save list, which handles Esc in `_input` and marks it as handled, never lets Esc fall through and open the menu.

---

## Interface between the two chunks (frozen contract)

Chunk B codes only against the names below. Chunk A implements exactly these names and nothing B depends on beyond them.

### `GameState` (autoload, `scripts/core/game_state.gd`), owned by A

```gdscript
signal inventory_changed(item_id: String, count: int)   # count after the change (0 = gone)
signal journal_changed(entry_id: String)                # emitted when an entry is newly unlocked

var items: Dictionary     # item_id -> int, insertion order = pickup order
var journal: Array        # unlocked entry ids (Strings), unlock order

func add_item(id: String, count: int = 1) -> bool       # false: unknown id or count < 1. Clamps to max_stack.
func remove_item(id: String, count: int = 1) -> bool    # false (and no change) if fewer than count held
func has_item(id: String, count: int = 1) -> bool
func item_count(id: String) -> int
## For the view: [{id, name, description, count, icon}] in pickup order.
func inventory_list() -> Array

func add_journal_entry(id: String) -> bool              # false: unknown id or already unlocked
func has_journal_entry(id: String) -> bool
## For the view: [{id, title, heading, text, image}] for unlocked entries, in journal.json order.
## text is one String with paragraphs separated by "\n\n"; heading/image may be "".
func journal_list() -> Array
```

`reset()` empties items and sets `journal` to the start entries. `to_dict()` and `from_dict()` carry `items` and `journal` as described above. `set_flag()` also unlocks the entries whose `unlock_flag` matches.

### `Settings` (new autoload, `scripts/core/settings.gd`, registered **before** `Dialogue`), owned by A

```gdscript
signal changed(key: String, value: Variant)

var settings_path := "user://settings.cfg"   # tests point this at a throwaway file

## The rows the Options page shows, in order: [{key, label, kind}], kind = "volume" | "toggle" | "choice".
## Keys: "master", "music", "sfx", "fullscreen", "text_speed".
## Labels: "Master volume", "Music", "Sound", "Fullscreen", "Text speed".
func options() -> Array
func get_value(key: String) -> Variant
func set_value(key: String, value: Variant) -> void   # validates/clamps, applies, saves, emits changed
func adjust(key: String, dir: int) -> void            # volume +-1 (clamped), toggle flips, choice cycles (wraps)
func value_label(key: String) -> String               # "8", "On"/"Off", "Slow"/"Normal"/"Fast"/"Instant"
func chars_per_sec() -> float                         # 0.0 = instant
func load_settings() -> void                          # reads settings_path, falls back to defaults
func save_settings() -> bool
```

### `GameMenu` (new, `scenes/ui/game_menu.tscn`), owned by B

```gdscript
signal opened
signal closed
signal return_to_title_requested     # emitted after the menu has closed and unpaused

var is_open := false
var can_open := Callable()           # set by Main; returns bool. Empty = never opens.

func open() -> void                  # no-op if open or can_open says no; pauses the tree
func close() -> void                 # unpauses, emits closed
func open_section(name: String) -> void   # "journal" | "items" | "options"; "" = command list
func current_section() -> String
```

### `Main` additions, owned by B

```gdscript
func can_open_menu() -> bool:
	return (not busy and current_area != null and not _title.is_open
		and not _save_menu.is_open and not Dialogue.is_open
		and not _player.frozen and _player.can_interact and not get_tree().paused)
```

Main wires `_menu.can_open = can_open_menu`, connects `return_to_title_requested` to `return_to_title`, and connects `closed` to a handler that sets `_player.hold_until_release = true`, so that keys held while navigating do not make Maren walk.

---

## Chunk A: data, state, saving, settings (builder 1)

**Files it may touch (only these):**
- `scripts/core/game_state.gd` (edit)
- `scripts/core/save_system.gd` (edit: `_valid_shape` only)
- `scripts/core/item_db.gd` (new)
- `scripts/core/journal_db.gd` (new)
- `scripts/core/settings.gd` (new)
- `scripts/ui/dialogue_box.gd` (edit: text speed only)
- `project.godot` (edit: `menu` action, `Settings` autoload)
- `data/items.json`, `data/journal.json` (new)
- `assets/journal/shadow_dog_drawing.png` (new)
- `tests/test_inventory.gd`, `tests/test_journal_state.gd`, `tests/test_settings.gd` (new)
- `tests/test_game_state.gd`, `tests/test_save_system.gd` (edit: add checks, keep the existing ones)
- `docs/save-system.md`, `GLOSSARY.md` (docs)

**Work:**

1. **`item_db.gd`** (`extends RefCounted`, static only, no class_name):
   - `static var data_path := "res://data/items.json"`, with a lazy cache.
   - `static func reload()`, `has(id) -> bool`, `ids() -> Array`, `get_def(id) -> Dictionary` (returns normalised `{name, description, max_stack, icon}` or `{}`).
   - A parse error calls `push_error` and the database is treated as empty, without crashing (same pattern as `dialogue_box._load_data`).
2. **`journal_db.gd`** (same style): `data_path`, `reload()`, `has(id)`, `ids()` (file order), `get_entry(id) -> Dictionary` (normalised `{id, title, heading, text, image}`, with the `text` array joined by `"\n\n"`), `start_ids()`, and `ids_for_flag(flag) -> Array`. An entry without an `id` or with a duplicate `id` is skipped with a warning.
3. **`game_state.gd`:**
   - Preload both databases.
   - Add the API from the contract.
   - Add the `_sanitize_*` helpers and the hardened `from_dict`.
   - `_sync_journal()` adds the start ids plus the ids of every set flag, and is called from `reset()` and `from_dict()`.
   - `set_flag()` calls `add_journal_entry` for `ids_for_flag(id)` when the value is truthy.
   - `inventory_changed` and `journal_changed` are emitted only on real changes; `from_dict` and `reset` emit nothing.
4. **`save_system.gd`:** add the extra shape checks listed above.
5. **`settings.gd`** (`extends Node`, autoload):
   - Constants for defaults, ranges and the speed table.
   - `_ready()`: `load_settings()` then `_apply_all()`.
   - Audio: `_ensure_bus("Music")` and `_ensure_bus("SFX")` (add the bus if missing, send it to Master), then set each bus volume to `linear_to_db(v / 10.0)`, muted at 0.
   - Display: `DisplayServer.window_set_mode(FULLSCREEN or WINDOWED)`, skipped when `DisplayServer.get_name() == "headless"`.
   - Saving goes through a temp file and rename, like SaveSystem (ConfigFile `save` to `path + ".tmp"`, then rename).
6. **`dialogue_box.gd`:**
   - Replace the use of `CHARS_PER_SEC` with `_chars_per_sec()`, which returns `/root/Settings.chars_per_sec()` when that node exists and otherwise 40.
   - With 0 (instant), the line appears whole at once and goes straight to `_begin_choosing()`.
   - Keep `CHARS_PER_SEC` as the fallback constant.
7. **`project.godot`:** add the `menu` action (the three events above). In `[autoload]`, add `Settings="*res://scripts/core/settings.gd"` placed **before** `Dialogue`.
8. **Data:** both JSON files with the content above, and the placeholder PNG. Then run `<godot> --path . --headless --import` once so the PNG (and `Ui.png`, which chunk B needs) are imported.
9. **Docs:**
   - `docs/save-system.md` gains short "Items", "Journal" and "Settings" sections: formats, API, how to add an item or entry, and that old saves still load.
   - `GLOSSARY.md` gains "Journal" (Maren's diary; never a quest log).

**Tests (headless, `DONE fails=N`, run lines in the headers):**
- `test_inventory.gd`: uses a fresh `game_state.gd` `.new()` and `ItemDB.data_path` pointed at a throwaway `user://test_items.json` with two items (one with `max_stack` 3). It checks:
  - add, count and has
  - an unknown id is refused
  - count < 1 is refused
  - clamping to `max_stack`
  - removing more than held fails with no change
  - removing to 0 erases the item
  - the signal fires with the new count, and not on refused calls
  - `inventory_list()` fields and pickup order
  - the real `data/items.json` loads and contains `debug_pebble`
- `test_journal_state.gd`: uses a throwaway journal file with three entries: one `start`, one with `unlock_flag: "test.flag"`, and one plain. It checks:
  - `reset()` unlocks only the start entry
  - `set_flag("test.flag")` unlocks the flag entry and signals once
  - `add_journal_entry` with an unknown id or a repeat returns false
  - `journal_list()` follows file order, not unlock order
  - text arrays are joined with "\n\n"
  - the real `data/journal.json` has `childhood_shadow_dog` with `start` true, text that is not empty and does not contain "Caldris", and an image file that exists
- `test_game_state.gd` additions:
  - a JSON round trip with items and journal, and a lossless direct round trip
  - an old-style dict without the keys gives empty items and the start entry
  - garbage cases never throw and come out clean: `flags: []`, `items: "x"`, `items: {"debug_pebble": -2, "nope": 1, "debug_pebble2": "a"}`, `journal: {}`, `journal: [1, "nope", "childhood_shadow_dog", "childhood_shadow_dog"]`, `crow_pool_index: {"c": "x"}`
- `test_save_system.gd` addition **S8**: each of these is unreadable: `state.items` as an array, `state.journal` as a dict, `state.flags` as an array, `state.devotion` as a string. A v1 file with no items or journal is still loadable.
- `test_settings.gd`: uses its own `settings.gd` instance with `settings_path = "user://test_settings.cfg"`. It checks:
  - the defaults
  - `set_value` saves and a new instance reads it back
  - clamping (volume 15 becomes 10, -1 becomes 0, an unknown text speed becomes "normal")
  - `adjust` wraps text speed and flips fullscreen
  - a damaged cfg file gives the defaults and no crash
  - the Music and SFX buses exist and their volume_db matches
  - `chars_per_sec()` for each speed
  - the `Dialogue` autoload with an instant speed shows the whole line on the first frame
  - `InputMap.has_action("menu")` with Esc, X and joypad 6
  
  The test restores the real autoload's values and deletes its file at the end.

---

## Chunk B: menu shell, Items/Options/Journal views, Main wiring (builder 2)

**Files it may touch (only these):**
- `scripts/ui/ui_theme.gd`, `scripts/ui/journal_art.gd` (new)
- `scripts/ui/game_menu.gd` + `scenes/ui/game_menu.tscn` (new)
- `scripts/ui/items_page.gd` + `scenes/ui/items_page.tscn` (new)
- `scripts/ui/options_page.gd` + `scenes/ui/options_page.tscn` (new)
- `scripts/ui/journal_book.gd` + `scenes/ui/journal_book.tscn` (new)
- `scripts/ui/text_pager.gd` (new, pure pagination)
- `scripts/main.gd`, `scenes/main.tscn` (edit)
- `tests/test_game_menu.gd`, `tests/test_journal_book.gd` (new)
- `docs/godot.md` (test list, the `menu` key), `NOTICE.md` (UI pack credit)

**Reskin-friendly rules:**
- All colours, font sizes, margins and the panel look live in `ui_theme.gd`.
- All atlas rectangles and the book layout live in `journal_art.gd`.
- Scenes hold structure only. The pages call `UiTheme.apply(control)` / `UiTheme.build() -> Theme` (`StyleBoxFlat` panels for now; one function to swap for `StyleBoxTexture` later).
- No colours are typed into the `.tscn` files.

### `ui_theme.gd` (static constants, no class_name; preload it)

`COL_TEXT #e8e4ee`, `COL_DIM #9a94a6`, `COL_OFF #5a5566`, `COL_PANEL Color(0.07,0.055,0.086,0.96)`, `COL_BORDER #6b5f7a`, `COL_SCREEN_DIM Color(0,0,0,0.45)`, `COL_INK #2f2735`, `COL_INK_SOFT #6b5f55`, `FONT_TITLE 14`, `FONT_BODY 12`, `FONT_HINT 10`, `FONT_PAGE 11`, `PAD 8`, `CURSOR "> "`. These match the existing save list and title colours. `build() -> Theme` sets the Label font colour and size, the PanelContainer panel style and the margins.

### `journal_art.gd` (atlas regions in `res://assets/Pixel UI Free/Ui.png`, measured in this plan)

| name | Rect2 (source px) | use |
|---|---|---|
| BOOK | (125, 332, 266, 152) | open two-page book |
| ARROW_LEFT / ARROW_RIGHT | (808, 592, 32, 16) / (856, 592, 32, 16) | page arrows, usable |
| ARROW_LEFT_OFF / ARROW_RIGHT_OFF | (808, 624, 32, 16) / (856, 624, 32, 16) | faded, at the first/last page |
| TAB_ON_* (light parchment, 16x16) | journal "list" (40,336), items "bag" (8,400), options "gear" (24,352), close "X" (40,400) | highlighted tab |
| TAB_OFF_* (darker parchment, 16x16) | same icons at y + 96: (40,432), (8,496), (24,448), (40,496) | other tabs |

- `SCALE := 2`. The book is drawn at 532x304, placed at `BOOK_POS := Vector2(54, 28)` (centred in 640x360).
- Measured page frames in source px: left inner frame about x 139..245, y 335..472; right about x 270..376, y 335..472. In screen space that is `LEFT_PAGE := Rect2(82, 34, 212, 274)` and `RIGHT_PAGE := Rect2(344, 34, 212, 274)`, each with a 6px inner pad.
- Tabs form a column of 32x32 tiles at x = 578, starting y = 48, with a 4px gap, overlapping the book's right edge like the reference.
- The builder must eyeball every rectangle against a zoomed crop and adjust it by a pixel or two if needed.
- `static func texture(path) -> Texture2D` uses `load()` when `ResourceLoader.exists(path)`. Otherwise, if the file exists, it does `Image.load_from_file(ProjectSettings.globalize_path(path))` and wraps it in an `ImageTexture`. Otherwise it returns null. All art and the entry pictures go through this.
- `static func region(name) -> AtlasTexture`.

### Scene trees

**`scenes/ui/game_menu.tscn`**

```
GameMenu (CanvasLayer, layer 25, process_mode = ALWAYS, group "game_menu", script game_menu.gd)
└ Root (Control, full rect, visible=false)
  ├ Dim (ColorRect, full rect, mouse_filter ignore)
  ├ Commands (PanelContainer, at 16,16, min width 112)
  │   └ Margin (MarginContainer) / List (VBoxContainer)    # Labels built in code: Journal, Items, Options, Close
  ├ Status (PanelContainer, bottom-left 16, -16)            # area label + play time, like RPG Maker's gold window
  │   └ Margin / Label
  ├ ItemsPage (instance items_page.tscn, visible=false)
  ├ OptionsPage (instance options_page.tscn, visible=false)
  └ JournalBook (instance journal_book.tscn, visible=false)
```

- The command order is `["journal", "items", "options", "close"]` with labels "Journal", "Items", "Options", "Close".
- Each page script has `open()`, `close()`, `handle_input(event) -> bool` (true if consumed), `signal back_requested` and `signal section_requested(name: String)`.
- `GameMenu._input` (it is always processing) sends input to the active page, otherwise to the command list. It calls `set_input_as_handled()` on every event while open, so nothing reaches the paused world.
- Back on a page returns to the command list. Back on the command list closes the menu.
- The Commands and Status panels hide while the journal book is shown, because the book takes the whole screen.
- The Status text is the area label (from the `area_manager` node's `current_area` meta `area_label`) and play time `h:mm:ss`.

**`scenes/ui/items_page.tscn`**

```
ItemsPage (PanelContainer, offsets 140,16 .. -16,-16, script items_page.gd)
└ Margin / VBox
  ├ Title (Label "Belongings")
  ├ Rows (VBoxContainer, expand)        # VISIBLE_ROWS = 8 Labels built in code, scroll like save_menu
  ├ Empty (Label "Nothing.", dim)       # shown when the list is empty
  ├ Sep (HSeparator)
  └ Description (Label, autowrap, min height 36)
```

- A row reads `"> Smooth Pebble        x3"`.
- The page re-reads `GameState.inventory_list()` on `open()` and on `inventory_changed`.
- It does not use items yet; choose does nothing.

**`scenes/ui/options_page.tscn`**

```
OptionsPage (PanelContainer, offsets 140,16 .. -16,-16, script options_page.gd)
└ Margin / VBox
  ├ Title (Label "Options")
  ├ Rows (VBoxContainer)                 # one Label per Settings.options() row, then "Controls", "Return to Title", "Quit Game"
  ├ Hint (Label, dim)                    # "Left/Right: change    Esc: back"
  ├ ControlsPanel (PanelContainer, hidden) / Margin / List (VBoxContainer)
  └ Confirm (PanelContainer, hidden) / Margin / VBox: Question (Label), Choices (Label "> Yes / No")
```

- A setting row reads `"Music            < 8 >"`. Left/right calls `Settings.adjust(key, ±1)`, and choose on a toggle or choice row calls `adjust(key, 1)`.
- Controls lists Move (`move_up/down/left/right`), Interact / choose (`interact`), Run (`sprint`), Menu / back (`menu`), using the key names of each action's events from `InputMap`. Physical keys use `OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code))`, and joypad buttons show "Pad Start". Back closes the panel.
- Return to Title shows "Return to the title?". On Yes the page emits `section_requested("__title")`, and GameMenu then `close()`s and emits `return_to_title_requested`.
- Quit Game shows "Leave Hollowmere?". On Yes it calls `get_tree().quit()`.

**`scenes/ui/journal_book.tscn`**

```
JournalBook (Control, full rect, script journal_book.gd)
├ Book (TextureRect, position BOOK_POS, size 532x304, stretch SCALE, texture = JournalArt.region("BOOK") set in code)
├ LeftPage (Control, rect LEFT_PAGE)
│  ├ Title (Label, centred, ink, FONT_TITLE)
│  ├ Frame (Panel, ink 1px border style from UiTheme) / Picture (TextureRect, expand, keep aspect centred)
│  ├ PrevArrow (TextureRect 64x32)  ├ Counter (Label "1/3")  ├ NextArrow (TextureRect 64x32)
│  └ PageNo (Label, bottom centre, ink soft)
├ RightPage (Control, rect RIGHT_PAGE)
│  ├ Heading (Label, centred, ink)
│  ├ Body (Label, autowrap OFF, ink, FONT_PAGE)   # shows one pre-wrapped chunk
│  ├ More (Label "…", bottom right, shown when the entry continues)
│  └ PageNo (Label)
└ Tabs (VBoxContainer at (578, 48)) / JournalTab, ItemsTab, OptionsTab, CloseTab (TextureRect 32x32 each)
```

- **Paging model:** on `open()`, build `sheets`. For each entry from `GameState.journal_list()`, for each chunk from `TextPager.paginate(...)`, there is one sheet `{entry, chunk_index, chunk_count}`.
  - Left/right moves one sheet. The left page shows that entry's title, picture and counter `entry_no/entry_count`.
  - Page numbers are `2*i+1` (left) and `2*i+2` (right).
  - The arrows use the `_OFF` textures at the ends.
  - With no entries, the book shows blank pages with the title "—" and does not crash.
- **Tabs:** only a Close tab, in the top slot on the right edge. Choose (or accept) emits `section_requested("close")`; Esc emits `back_requested`.
- **Missing picture** (`JournalArt.texture` returns null): the frame stays empty.

### `text_pager.gd` (static, pure, no scene)

```gdscript
## Splits text into page chunks that fit width x max_lines at the given font size.
## Words are wrapped greedily using font.get_string_size(word, ...).x; "\n\n" starts a new paragraph
## (blank line between paragraphs, dropped at the top of a page); a single word wider than the line
## is split by characters. Returns chunks with "\n" line breaks, ready for a Label with autowrap off.
static func paginate(text: String, font: Font, font_size: int, width: float, max_lines: int) -> PackedStringArray
static func lines_that_fit(font: Font, font_size: int, height: float) -> int   # floor(height / font.get_height(size)), min 1
```

### `main.gd` / `main.tscn` edits

- Add `[node name="GameMenu" parent="." instance=...game_menu.tscn]` after SaveMenu.
- Add `@onready var _menu = $GameMenu`. In `_ready()`, set `_menu.can_open = can_open_menu` and connect the two signals.
- Add `can_open_menu()` (contract above) and `_on_menu_closed()`.
- Defensive: `return_to_title()`, `start_new_game()` and `load_game()` call `_menu.close()` if it is open.

**Tests:**
- `test_game_menu.gd` (loads `main.tscn` the way `test_prologue_gate_hall` does, `M.enter_directly("gate", "start")`, then presses `menu` with `InputEventAction` by calling `_menu._unhandled_input(e)` / `_menu._input(e)` directly). It checks:
  - The menu does not open on the title screen.
  - In free roam it opens, the tree is paused, and the commands are exactly Journal / Items / Options / Close (**no Save**).
  - The same key closes it and the tree is unpaused.
  - It is blocked while `Dialogue.is_open`, while the player is frozen, while `can_interact` is false (chase), while the save list is open, and while `M.busy`.
  - Down/up wraps.
  - From Items, back returns to the command list, and back again closes the menu.
  - Close (choose) closes it.
  - Once closed, `hold_until_release` is true.
  - Items shows "Nothing." when empty, and shows the pebble row and its description after `GameState.add_item("debug_pebble", 2)`.
  - Options shows one row per `Settings.options()` plus three actions. Right on "Music" changes `Settings.get_value("music")`. The test first points `Settings.settings_path` at a test file and restores it afterwards.
  - Return to Title then Yes means the title is open, the menu is closed and the tree is unpaused.
  - It ends unpaused.
- `test_journal_book.gd`:
  - `TextPager`: every chunk has at most max_lines lines; joining the chunks loses and reorders no words; a paragraph break is kept; an overlong word is split; empty text gives one empty chunk.
  - Every `JournalArt` rectangle lies inside 984x640, and the region textures are not null.
  - The book opens on entry 1 with the shadow dog title, and the picture is not null (the placeholder exists).
  - With a long test entry (a throwaway journal file plus `GameState.add_journal_entry`), right walks through its chunks and then to the next entry, and left walks back.
  - The arrows show the OFF texture at the first and last sheet, and the counter text is right.
  - A missing image path does not crash and leaves the picture empty.
  - Tab down then choose emits `section_requested("items")`.

---

## Order and integration

1. Run A and B in parallel. B may run its scenes before A lands by guarding calls with `has_method` checks; its tests are expected to pass only after A is merged.
2. After both are done: run the **whole** test list (the 11 existing tests plus the 5 new ones), then a headless smoke run. Then play by hand: open the menu in the gate, hall and Maren's room; check it is blocked in the chase test room and during the crow's save list; flip fullscreen; change text speed and talk to Edrin; restart the game to see that the settings stuck; save at the crow, quit, and continue to see that the journal is still there.
3. Reviewer checklist: no colours or rectangles in `.tscn` files; no `class_name`; no Save row; no saving wording anywhere in the menu.

## Risks

- **`Ui.png` and the new PNG are not imported yet.** `load()` fails in a `--script` run until Godot has imported them. Mitigations: chunk A runs `--headless --import` once, and `JournalArt.texture()` falls back to `Image.load_from_file` so tests and editor runs still work. Exported builds need the import step anyway (the editor does it).
- **Licence of Pixel UI Free.** There is no licence file in the folder. The owner should copy the licence text from the store page into `assets/Pixel UI Free/` and confirm that commercial use and use in a CC BY-NC-ND licensed repo are allowed. B adds a credit line to `NOTICE.md` marked "licence to confirm".
- **Pause side effects.** Anything Main does with tweens (fades) stalls while paused. That is why `GameMenu` unpauses **before** emitting `return_to_title_requested`, and why the menu cannot open while `busy`. Future systems that must keep running in the menu (music) need `process_mode = ALWAYS`.
- **Esc fires both `menu` and `ui_cancel`.** Without care, one press could go back two levels. The handler acts once per event.
- **The owner's real settings file affects tests.** The `Settings` autoload reads `user://settings.cfg` in every test run, so an "instant" text speed there could change dialogue timing in other tests. Existing dialogue tests skip typing with interact, so they are unaffected. New tests always set their own path and restore it.
- **Text measuring in headless runs.** Pagination uses the fallback font's metrics. If the headless text server reports zero sizes, `TextPager` treats a zero width as one unit per character so the tests stay deterministic; the visual fit still needs to be checked by eye in a normal run.
- **Atlas coordinates were measured from the sheet** (by scanning its connected pixel blocks). The tab icons have rounded corners on alternating sides; if a corner looks wrong on the right edge, use the icon from the neighbouring column or flip the tile horizontally.
- **Gamepad.** Only the menu, the `ui_*` navigation and back are bound. Walking and interacting on a pad are not mapped yet, which is a separate small task.
- **Story tone.** The first journal entry is draft text by the planner. The owner should read it and rewrite it freely, since it lives entirely in `data/journal.json`.
