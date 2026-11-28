# Act 1 first version: review

Reviewer pass over the uncommitted Act 1 work, checked against
[act1-first-version.md](act1-first-version.md) section 7, the owner's requirements (intro, sections 1 to 4),
CLAUDE.md and docs/godot.md. No project files were changed by this review.

## What was checked

- **Tests:** all 30 test scripts were run headless. Every one prints `DONE fails=0`. The windowed
  `test_dialogue_choices` also passes, including C15: every line fits in 3 lines, and the worst case is 2.
  The headless smoke run (`--quit-after 1`) exits 0.
- **Screenshots:** each Act 1 room was rendered windowed, before and after its puzzle, plus four views
  of the gate. They were compared with the Mad Father references in `asset refereces/`.
- **Code:** every Act 1 room script, the puzzle scripts, item_spot/pickup, main.gd's area and ending
  code, game_state/save_system, the chase changes and exit.gd were read against the frozen contract in
  section 5.

## Verdict on the reported deviations

| Deviation | Verdict |
|---|---|
| Study and schoolroom have no doors | **Acceptable, keep as is.** Both rooms are reached through real door sprites on the gallery's north wall (gallery.tscn: StudyDoor, SchoolDoor). Inside each room the way back is a south opening, which is the plan's own rule (2.0: doors only on the north wall, south exits are openings). The owner's rule is about door *art*: no coloured boxes standing in for doors. That rule is met in all 12 rooms. Adding a door inside these rooms would show a second door that the player cannot use. If the owner wants a door in view, add a closed decorative door on the north wall with an "It won't budge." line, as was done in the prologue hall. |
| Edrin and some furniture moved | Acceptable. Edrin is at about (216,168) instead of (232,120); the study fireplace is at x 176 instead of 160; the annex furniture was rearranged. Every exit and spawn still works, and the layout tests pass. Update the plan's numbers so they match the rooms. |
| Mirror and library state stored as text | Correct and needed: saves turn whole numbers into decimals, and text avoids that. `act1.library_pulls` and `act1.mirror.<piece>` = "x,y" round-trip in the tests. |
| Some save, inventory and menu tests not extended | Real gap; see S7. |

Other deviations found:
- an extra "To be continued" card, `a1_card_tbc` (main.gd end_chapter);
- extra flags `act1.mirror_twin_heard` and `act1.shrine_grille_heard`;
- extra dialogue keys `a1_nook_after`, `a1_mirror_done` and `a1_shrine_grille_again`;
- two room-building tool scripts.

All of these are harmless. List them in the plan's contract section so the next person knows they exist.

## Blocking

None. No softlocks, no broken saves, every room can be reached, and every test passes.

## Should-fix

**S1. Four tests crash while closing, after they pass.**
Affected: `tests/test_area_framing.gd`, `tests/test_maren_room.gd`, `tests/test_prologue_gate_hall.gd`,
`tests/test_prologue_to_act1.gd`.
Each prints `DONE fails=0`, then exits with code 139 (segfault) and leak errors. docs/godot.md promises
"exit code 1 on any failure", so a crash can't be told apart from a real failure in a batch run.
Fix: before `quit()`, free the main scene and the area cache (`main._clear_cache()`, `main.queue_free()`,
wait one frame), then quit with `fails > 0 ? 1 : 0`.

**S2. Floor shadows stay behind when a bookcase slides.**
Affected: `scripts/areas/act1/library.gd:26-49` and `scripts/areas/act1/library_annex.gd:18-43`.
The case moves (48 px in the library, 32 px in the annex) but the shadow does not
(`library.tscn:214` ShelfEShadow, `library_annex.tscn:188` CrookedCaseShadow). In the after-solve
screenshots this leaves a dark patch where the case used to stand, next to the case.
Fix: tween `Floor/ShelfEShadow` and `Floor/CrookedCaseShadow` by the same offset in the slide, and set
them to the moved position in `apply_state`.

**S3. Chapel light pieces can be pushed before the player knows about the puzzle.**
Affected: `scripts/areas/act1/mirror_room_base.gd:59-90`.
There is no check for `act1.chase_done`. On a first visit the player can shove the candle, banner or
table around, and the "twin" or "scrape through the grille" line can play before the shrine has been
found. This is not a softlock, because Edrin can reset the pieces, but it spoils the reveal.
Fix: at the top of the push handler, if `act1.chase_done` is not set, show a short line such as "It's
too heavy to move alone." and return.

**S4. The passage key is very hard to see.**
Affected: `scenes/areas/act1/passage.tscn:193` (Overhead Lantern at (120,72)) and `:241` (Key at (112,74)).
The lantern draws over half the key, and the key is dark on a dark wall. This is the first item in the
act, so the player must not miss it.
Fix: move the lantern to about x 152, and add a small glint sprite in Glows over the key that hides once
the key is taken.

**S5. The chapel grille is hidden behind the organ.**
Affected: `scenes/areas/act1/chapel.tscn:271` (WallDecor/Grille) and `:331` (Props/Organ).
The grille is how the player first learns about the twin room, but the organ covers it.
Fix: move the grille, both its sprite and its `:525` Interactables area, along the wall to clear space,
or move the organ 32 px sideways (its `:210` OrganShadow too).

**S6. Small placement errors that show in screenshots.**
- `scenes/areas/act1/schoolroom.tscn:233`: Banner at x 256 hangs over the east wall edge. Move it to
  about x 232.
- `scenes/areas/act1/bound_nook.tscn:157`: Lantern floats above its Plinth (`:144`). Lower its offset
  until it rests on the top surface.
- `scenes/areas/act1/crypt1.tscn:257` and `:285`: both Candle sprites float about 10 px above their
  plinths. Lower them by about 10 px.
- `scenes/areas/act1/shrine.tscn:382`: FallenStone overlaps the green table piece's starting cell.
  Move the stone, and its `:254` shadow, one tile away from the piece.
- `scenes/areas/act1/lower_hall.tscn:231`: Torch256 sits behind the statue. Move it to x 224 or 288.
  The plan put both items at the same spot, so update the plan too.
- `scenes/areas/act1/lower_hall.tscn:141-149`: the runner (Runner40/Runner43) is a plain strip. The
  plan asked for a copy of the gallery runner, which has a gold border (`gallery.tscn:218-226`, Runner
  plus RunnerInner). Copy that two-layer build.

**S7. Gaps in test coverage.**
- No test saves at a crow in Act 1 and loads into the lower hall with the puzzle progress intact
  (library pulls, mirror pieces, chase done). Add one in `tests/test_save_crow.gd` or
  `tests/test_save_system.gd`. The save, load and re-entry code is correct by reading, but the test
  would protect it.
- `tests/test_inventory.gd` and `tests/test_game_menu.gd` don't cover the Act 1 items (key, charcoal)
  appearing on the Items page. Add one check each.

**S8. The Bound's nook is too dark to read.**
Affected: `scenes/areas/act1/bound_nook.tscn` (Glows has no light on the Bound).
The screenshot shows a near-black room, and the Bound, the point of the scene, barely shows.
Fix: add a soft pulsing glow sprite in Glows behind the Bound, and hide it after `act1.bound1_freed`.

## Nits

- `scenes/areas/act1/study.tscn:221`: the Deer head overlaps the top of the narrow bookcase. Raise it
  8 px or move it to the side.
- `scenes/areas/act1/library.tscn:306` and `:314`: the torches sit right on top of the narrow
  bookcases. Move each one 16 px toward the room's centre.
- The middle of the library floor is quite empty compared with the references, which cluster small
  items. Add a reading table, or a rug and a stool.
- `scenes/areas/act1/crypt1.tscn`: the carving reads as a flat panel. This is a known placeholder;
  swap in real art later.
- Shrine and chapel after the solve: the pieces sit on top of the altar. Shift the target cell's
  sprite offsets so they stand in front of it.
- Plan 2.8 says Edrin "doesn't look up" after the solve. He currently faces the player. Set his
  facing in `scripts/areas/act1/chapel.gd`'s post-solve state.
- `scenes/areas/act1/vestry.tscn`: the chain after the chase runs along the base of the wall,
  through the furniture. Shorten it, or route it above the furniture line.
- `scripts/main.gd` end_chapter: the extra `a1_card_tbc` card answers plan open question 6. Confirm
  with the owner.

## Checked and fine

- **All 12 rooms can be reached.** Every exit leads to a spawn that exists in the target room, in both
  directions. AREAS lists all 12 rooms. The only "missing spawn" warning comes from a test stub in
  `test_maren_room`, not from the game.
- **No softlocks:**
  - Library rhyme: a wrong pull resets progress and can be retried forever.
  - Portrait riddle: can be retried.
  - Mirror: Edrin can reset the pieces from the chapel and from the shrine grille.
  - Chase: retry rebuilds the vestry fresh, and the charcoal stays in the room afterwards.
  - Crypt ending: runs in the plan's 5.7 order.
- **Old saves still load:** the save version is unchanged, new sections are filled with defaults, and
  missing journal entries are added on load (test S8).
- **Dialogue:** every key used in the scripts exists. No ids are duplicated across files, Act 1 files
  use only `a1_` keys, every line is at most 110 characters, and every line fits in 3 lines.
- **Doors and art:** every room uses real door sprites, with no coloured boxes standing in for doors.
  Wall tiles are never used as floor. Furniture sorts correctly when Maren walks behind and in front
  of it.
- **Gate:**
  - the trees now draw over the castle's edges;
  - the flat dark shadow bands are gone;
  - the Cathedral outline moved with the castle front.
- **After-puzzle states:** the lower hall shows the open vestry door, the chain and the teal torches,
  and the vestry route works after the chase.

## Summary

Act 1 is in good shape. Nothing blocks it: all 12 rooms can be reached, none of the puzzles can trap
the player, old saves still load, and all 30 tests pass. The missing doors in the study and schoolroom
are fine. The player walks in through proper doors in the gallery, and leaves through an open archway,
which is how the plan describes it. The fixes worth making are small: shadows left behind by sliding
bookcases, a hard-to-see key, a grille hidden behind the organ, a few floating candles, a very dark nook,
four tests that crash after passing, and a few missing tests.
