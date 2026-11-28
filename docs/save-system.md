# Saving, story flags, areas and crows

## Game flow

The game opens on the title screen (New Game / Continue / Quit). New Game resets the story memory and starts at the gate (`gate`). Continue opens the list of 20 save files. `scripts/main.gd` owns this flow: `start_new_game()`, `load_game(data)`, `return_to_title()`, `build_save_data()`, and `enter_directly(area_id, spawn)` (a shortcut for tests that skips the title).

## Story memory (GameState)

`GameState` (an autoload, `scripts/core/game_state.gd`) remembers what has happened:

- **flags**: yes/no facts about the story, set with `GameState.set_flag(id)` and read with `get_flag(id)`. Names are dotted and grouped by part. The prologue uses `prologue.arrived`, `prologue.in_hall`, `prologue.edrin_left`, `prologue.candles_solved`, `prologue.done`.
- **talked**: which things Maren has already looked at or talked to (so repeat lines play).
- **devotion**: the hidden tally.
- **crow_pool_index**: how far through its repeat lines each crow is.
- **playtime**: only counts while a game is running (not on the title).

`flag_changed` is emitted whenever a flag changes. `to_dict()` and `from_dict()` turn all of this into save data and back.

## Save files

`SaveSystem` (`scripts/core/save_system.gd`) reads and writes 20 slots as plain JSON, `slot_01.json` to `slot_20.json`, in the game's `user://saves/` folder. A slot is written to a temporary file and then renamed, so a crash cannot ruin it. A missing slot reads as empty. A damaged slot or one with an unknown version reads as "unreadable" and never crashes the game.

Each file holds: `version`, `saved_at`, `playtime_sec`, `area_id`, `area_label`, `cell`, `facing`, `save_point` (which crow), and `state` (the `GameState.to_dict()` output).

The save menu (`scripts/ui/save_menu.gd`) is the shared 20-slot list, used for saving (at a crow) and loading (from the title). Saving over a used slot does not ask for confirmation.

## Adding a new area

1. Make the scene under `scenes/areas/` and add it to `AREAS` in `scripts/main.gd` with an id.
2. On the area's root node set the metadata `area_size` and `area_label`. The label is the name shown in the save list.
3. Add a `Spawns/<name>` marker for each place the player can arrive (set `facing` metadata if needed). Exits take the target area id and spawn name.
4. If the area changes with the story (props that appear, doors that open), give the root an `apply_state()` method. `Main` calls it every time the area is entered, including after a load, so the area must rebuild itself from `GameState` flags only.
5. Things that should show or hide by flag can use the `visible_flag` / `hidden_flag` settings on an interactable instead of code.

Anything in the group `stateful` inside the area that has `apply_state()` is also refreshed on entry.

## Adding a save crow

Place `scenes/world/save_crow.tscn` in the area and set:

- `crow_id`: a unique name for this crow (it is stored in saves as `save_point`).
- `first_conversation_id` and `repeat_pool`: dialogue ids in `data/dialogue.json` for the first visit and later visits (the pool cycles).
- `visible_flag`: the crow appears (fades in) when this flag is set. Empty means always there.
- `hidden_flag`: the crow vanishes (fades out) when this flag is set. Empty means never.

The crow then offers `crow_save_prompt` (Keep it / Not now), opens the save menu, and writes the slot. The wording of all its lines lives in `data/dialogue.json`. The crow never explains saving or warns the player.

A dialogue line can carry `choices` (`[{"text": ..., "value": ...}]`); the picked value is available as `Dialogue.last_choice`.

## Items

`data/items.json` defines every item: `{"items": {"<id>": {"name", "description", "max_stack", "icon"}}}`. The id is lower_snake_case and never shown to the player. `max_stack` defaults to 99 and `icon` is reserved (empty string or a `res://` path). To add an item, add an entry to that file. `debug_pebble` is a test item and can be deleted.

`GameState` carries what Maren holds in `items` (id to count, in pickup order): `add_item(id, count)`, `remove_item(id, count)`, `has_item`, `item_count`, `inventory_list()` (for the Items page) and the signal `inventory_changed(item_id, count)`. Unknown ids and counts below 1 are refused, and counts are clamped to `max_stack`. Saves hold `state.items` as `{id: count}`. Old saves without it load with no items.

## Journal

`data/journal.json` holds Maren's diary entries, shown in file order: `{"entries": [{"id", "title", "heading", "image", "start", "unlock_flag", "text"}]}`. `text` is a string or an array of paragraphs (joined with a blank line). `heading` and `image` are optional. `start: true` unlocks the entry at New Game, and `unlock_flag` unlocks it as soon as that story flag is set. To add an entry, add it to the file; from code use `GameState.add_journal_entry(id)`. `journal_list()` feeds the book and `journal_changed(entry_id)` fires when an entry is newly unlocked. The journal is a diary of memories and observations, never a quest log.

Saves hold `state.journal` as a list of unlocked ids. Old saves without it load with the start entries plus any entries whose flag is already set. Loading never crashes on a hand-edited or damaged save: wrong-typed sections become empty and unknown or duplicate entries are dropped. A save whose `flags`, `talked`, `crow_pool_index` or `items` is not an object, whose `journal` is not a list, or whose `devotion` is not a number reads as unreadable.

## Settings

The `Settings` autoload (`scripts/core/settings.gd`) keeps master, music and sound volume (0 to 10), fullscreen and text speed (slow, normal, fast, instant) in `user://settings.cfg`, a separate file that is never part of a save. A missing or damaged value falls back to its default. `Settings.chars_per_sec()` drives the dialogue typing speed (0 means the whole line at once).

Note for scripts: the databases (`scripts/core/item_db.gd`, `scripts/core/journal_db.gd`) re-read their file with `reload_data()`. A function named `reload()` would clash with the engine's own `Script.reload()`.

## Act 1 state

Act 1 adds nothing to the save format (`SAVE_VERSION` stays 1): it is only new keys in `flags`, `items` and `journal`. Old saves lack them, and every reader treats "missing" as false or empty.

- **Flags (upper floor):** `act1.started`, `act1.servant_key_taken`, `act1.passage_door_open`, `act1.clock_hour`, `act1.clock_minute` (where Maren left the gallery clock hands, as text), `act1.clock_solved`, `act1.caldris_page_1` (unlocks the Caldris journal page), `act1.library_door_open`, `act1.library_pulls`, `act1.library_solved`, `act1.annex_lore_read` (Brother Anselm's notes were read), `act1.annex_case_moved`, `act1.bound1_freed` (unlocks the pasted-in spell verse). `ui.item_lesson_done` remembers that the "how to use an item" hint was shown.
- **Flags (lower floor):** `act1.met_edrin_chapel`, `act1.charcoal_taken`, `act1.chase_done`, `act1.mirror_solved`, `act1.crypt1_copied` (unlocks the crypt page), `act1.j1_done` (unlocks the leak page), `act1.done`.
- **Strings, not numbers.** JSON turns every number into a decimal, so flags that need a list or a position are stored as text: `act1.library_pulls` is e.g. `"moon,star"` (reset to `""` on a wrong pull), and the mirror puzzle keeps `act1.mirror.candle`, `.banner` and `.table` as `"x,y"` in the shrine's slot coordinates. A missing position means the piece is at its start.
- **Items:** `servant_key`, `library_key`, `charcoal` (all max stack 1; `data/items.json`).
- **Journal entries** (`data/journal.json`, with a `hand` field: maren, caldris, verse, leak or order): `caldris_right_thing`, `spell_verse_1`, `old_faith_crypt_1`, `leak_1`.
- **Crow:** both Act 1 crows (gallery and lower hall) share `crow_id = "act1_crow"`, so the repeat lines keep cycling across the two spots.
- **Dialogue** lives in `data/dialogue/act1_*.json`, merged into the main file by `dialogue_box.gd` (`EXTRA_FILES`).
