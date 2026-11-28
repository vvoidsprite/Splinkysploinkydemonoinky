# Plan: Act 1, first version (the manor)

Status: plan only. Nothing here has been built yet. It is written for two implementers who work in parallel (chunk A and chunk B, section 6). Every file belongs to exactly one chunk.

Sources: [puzzle-design.md](../puzzle-design.md) (the Act 1 design and the rules for the whole game), [story-bible.md](../story-bible.md), [GLOSSARY.md](../../GLOSSARY.md), [creative-direction.md](../creative-direction.md), [furnishing-rooms.md](../furnishing-rooms.md), [compact-areas.md](compact-areas.md) (verified atlas regions), [menu-inventory-journal.md](menu-inventory-journal.md) (the contract format used in section 5).

All names, riddle wordings and verse texts below are **placeholders** that the owner can change later (section 7). They are written out in full so the implementers do not have to invent them.

---

## 1. What the player gets

Act 1 picks up exactly where the prologue stops. Maren has solved the candle puzzle, the cloth falls off the mirror, and she crawls into the passage behind it. Instead of the "End of the prologue" card, the player now sees a short "Act One: The Manor" card and keeps playing. Act 1 takes about 30 minutes. It ends with a scare in the journal and an "End of Act One" card, then the title screen.

### The rooms, in the order the player meets them

**Upper floor, the portrait and library chains (7 rooms):**

1. **Servants' Passage.** A narrow, dusty passage behind Maren's mirror. A small key hangs on a nail beside a locked door. Picking it up is the first item in the game, so a one-time hint explains that items are used from the Items menu. Maren stands at the door, opens Items and uses the key. This teaches the manual item rule in a safe place with only one door.
2. **Long Gallery.** The hub of the upper floor. Five portraits of past Lichkin heirs hang on the wall, and every nameplate has been polished blank. The Order's Register of Heirs lies on a stand and lists only four names. The crow waits here at first (save point). Doors lead to the study, the schoolroom and the library, which is locked. A sixth door, the main stair, stays locked and only adds flavor.
3. **Steward's Study.** A fireplace, a writing desk with an unsent letter (clue 1), a mounted deer head and a sofa.
4. **Old Schoolroom.** Small pupils' desks, a teacher's desk with a primer that hides a tutor's letter (clue 2), and a child's initial scratched into a desk.
5. **Library.** Three tall bookcases against the back wall, a long reading table and a chandelier. Each bookcase holds one special book.
6. **Library Annex.** Shelves and a reading stand with a faded bookmark (the in-world clue for the rhyme). One bookcase sits slightly crooked, with a book sticking out. Pushing it reveals a hidden nook.
7. **Hidden Nook** (optional). An iron Order lantern holds a small, bright, many-eared creature: the first Bound. Opening the lantern frees it, and it gives Maren a scrap of paper, "Spell verse (1)", which goes into her journal.

**Lower floor, the chase and the mirror chain (5 rooms):**

8. **Lower Hall.** A corridor with a stone Warden statue and a red runner. The crow moves here once the library is solved, so it is the save point right before the chase. Doors lead to the chapel and the vestry, and the stair leads back up to the library. A door to the grounds is barred from outside, which hints at Act 2.
9. **Chapel.** The Order's chapel: stained glass, an altar with a red cloth, an organ and pews. Edrin is here at prayer. He is startled that Maren got out, and he becomes her helper for heavy lifting.
10. **Vestry.** Wardrobes and vestment racks. A chained reliquary stands next to a nailed-shut door, and the chain runs through both. The first interaction warns the player; the second opens it, and that is the player's own choice. A Warped thing bursts out, the nailed door cracks open, and Maren must sprint around the furniture to reach it. This is the **plain sprint chase**. If she is caught, the vestry restarts at its entrance.
11. **Old Faith Shrine.** The older shrine the chapel was built over. It is a mirror twin of the chapel: the same layout, flipped left to right, with dust where the chapel has polish. Three worn teal circles on the floor show where its pieces once stood.
12. **Old Faith Crypt (1).** A tiny stone room under the shrine with a worn carving. With the charcoal stick from the vestry, Maren takes a rubbing and copies it into her journal. That is the first Old Faith word, "Love" (placeholder).

### The flow, in one breath

Key in the passage → gallery → read the portraits, the register and the two letters → find the lost heir's portrait (the one name missing from the register) → a key on a ribbon is hidden behind it. Right then the journal rustles, a "!" pops over Maren and she says "Did my journal just move?". A new page has appeared: "Doing the right thing?", a childlike rhyme in a different handwriting → use the ribbon key on the library door → pull the three books in the rhyme's order (moon, star, sun) → a bookcase rolls aside onto a back stair → (optional: the crooked case in the annex leads to the Bound) → Lower Hall (crow) → meet Edrin in the chapel → vestry: pick up the charcoal, open the chained reliquary, chase → escape into the shrine → **mirror puzzle**: Maren pushes the light pieces herself, and Edrin pushes the heavy stone table in the chapel when she asks through a small grille. Each piece moves together with its twin in the other room, mirrored → the shrine's original altar is uncovered and a stair opens → crypt: use the charcoal on the carving, and the journal gets "Old Faith crypt (1)" → Maren checks her journal and it turns on her (scare **J1**): her childhood page rewrites itself in red, "STAY STAY STAY", and the book slams shut → "End of Act One".

### The four puzzles, in plain words

- **Portrait riddle.** Five portraits, each described when you look at it: hair colour, eye colour and what the heir holds. The register names four heirs, and two letters tell you which portrait is which named heir. The one portrait left over is the heir the Order erased. Look behind that frame and you find the library key. Looking behind a wrong frame is harmless.
- **Library rhyme** (journal puzzle 1). The journal page says "Moon first, then leaf, sun last". The bookmark in the annex shows the same three symbols top to bottom, so a player who never reads the journal can still solve it. Pull the wrong book and all the books slide back.
- **Mirror puzzle.** A small block-pushing puzzle split across two rooms that mirror each other. Pushing a piece in one room moves its twin in the other, flipped left to right, and a piece is blocked if either twin is blocked. Pews in the chapel and a fallen stone in the shrine get in the way. The stone table is too heavy for Maren, so Edrin moves it, and he must move it last. Edrin can also put everything back if the player gets stuck.
- **Chase.** Triggered only by the player opening the reliquary, after a warning. It runs around two rows of furniture to the cracked door. It teaches sprinting (Shift).

### Where the crow sits, and why

There is one Act 1 crow (one save identity, "act1_crow") that **moves**:

- **In the Long Gallery** until the library is solved. It is the hub of the first two chains, so the player passes it often, and it gives a save early in the act. The prologue crow is gone by then, because it vanishes once Maren gets out.
- **In the Lower Hall** after the library is solved. A black feather is left on the gallery floor. The Lower Hall is the last safe room before the only danger in Act 1 (the chase), and the mirror chain keeps returning through it. A crow that follows her fits the story, since it is a Fragment of Caldris.

### Rooms that visibly change when Maren comes back

| Room | Change |
|---|---|
| Servants' Passage | The door stands open. |
| Long Gallery | The lost heir's portrait hangs turned to the wall. After the library is solved, the crow is gone and a feather lies there. |
| Library | The east bookcase stays rolled aside, showing the back stair. |
| Library Annex | The crooked case stays pushed aside. |
| Hidden Nook | The lantern is open and empty, with a faint glow in the stones. |
| Lower Hall | After the chase, the vestry door hangs open and the chain lies on the floor. After the mirror puzzle, the torches burn a faint teal. |
| Chapel | After the mirror puzzle, its furniture stands in the "wrong" places and Edrin will not look up. |
| Vestry | The reliquary is open and broken, and the cracked door stays open. |
| Shrine | The altar is uncovered, and the stair down stays open. |

---

## 2. Room-by-room spec

### 2.0 Shared rules for every Act 1 room

**Files.** Scenes go in `scenes/areas/act1/<id>.tscn` and scripts in `scripts/areas/act1/<id>.gd`. Area ids are listed below and registered in `AREAS` in `scripts/main.gd` by chunk A.

**Scene template.** This follows the names in `scenes/areas/prologue/maren_room.tscn`. Every room has:

| Node | Type | Purpose |
|---|---|---|
| root | Node2D | `y_sort_enabled = true`, its own script, and metadata `area_size = Vector2i(W*32, H*32)`, `area_label = "<Room name>"`, `border = "black"` |
| `Chill` | CanvasModulate | Room mood colour (given per room) |
| `Tiles` | TileMapLayer, `z_index = -1` | `scripts/world/tile_painter.gd` with `rows` and `legend`. It has four corner Sprite2D children, `CornerTL/TR/BL/BR`, cut from `assets/castle_wall_corners.png` regions `(0,0,32,32)`, `(32,0,32,32)`, `(64,0,32,32)` and `(96,0,32,32)`, placed exactly as in maren_room.tscn on the four blank corner cells. |
| `Floor` | Node2D, `z_index = -1`, no y-sort | Runners, rugs, floor marks, prop shadows, thresholds |
| `WallDecor` | Node2D, `z_index = -1`, no y-sort | Everything flat on the wall face: doors, windows, portraits, banners, sconces and torches |
| `Props` | Node2D, `y_sort_enabled = true`, z 0 | Furniture (StaticBody2D with an `Art` Sprite2D, feet at the origin), NPCs, the crow, pickups |
| `Overhead` | Node2D, `z_index = 1` | Chandeliers and hanging lanterns that must draw over Maren |
| `Glows` | Node2D, `z_index = 2` | Additive light sprites, using the same pattern as the torch glows in entrance_hall.tscn |
| `Interactables` | Node2D | Area2D interactables, ItemSpots and puzzle pieces' talk areas |
| `Exits` | Node2D | `scripts/world/exit.gd` Area2Ds |
| `Spawns` | Node2D | Marker2D children, with optional `facing` metadata |
| `Walls` | StaticBody2D bodies | Wall colliders: north, west, east and south, as in maren_room |

**Coordinates.** Tile = 32 px, walk cell = 16 px. Row 0 is the top cap, rows 1–2 are the wall face, and the floor starts at **y = 96** (the floor line). The last row is the bottom cap.

**Tile legend.** Atlas `castle_interriors.png`; `Rect2i` values are in 32 px atlas units. These were verified by eye on a 2× crop of the sheet.

| Char | Region | What it is |
|---|---|---|
| `^` | `Rect2i(2,4,1,1)` | top cap |
| `b` | `Rect2i(2,6,1,1)` | upper wall face |
| `B` | `Rect2i(2,8,1,1)` | lower wall face |
| `L` | `Rect2i(4,2,1,1)` | west side wall |
| `R` | `Rect2i(0,2,1,1)` | east side wall |
| `_` | `Rect2i(2,0,1,1)` | bottom cap |
| `.` | `Rect2i(15,14,2,2)` | warm wood floor (Maren's room) |
| `g` | `Rect2i(14,38,2,2)` | grey stone with a square inlay |
| `i` | `Rect2i(17,38,2,2)` | brown stone with a square inlay |
| `m` | `Rect2i(14,35,2,2)` | grey key-pattern ("maze") stone |
| `n` | `Rect2i(16,35,2,2)` | brown key-pattern stone |
| `q` | `Rect2i(18,35,2,2)` | small grey square flags (old stone) |
| space | | void (black), used for the corner cells and for south openings |

Rule (tested): wall characters (`^ b B L R _`) never appear in floor rows, and floor characters never appear in rows 0–2 or in the last row.

**Doors.** This is a hard rule from the owner: real door sprites, set into the wall.

- Doors sit **only in the north wall face**. A closed door is `castle_interriors.png` `Rect2(448,975,32,49)` (variants at x 496, 544 and 593). The matching open doorway is `Rect2(448,1039,32,49)` (variants at x 496, 544 and 592).
  - The Sprite2D goes in `WallDecor`, centred on a tile column (`x = 32*col + 16`), with its **bottom edge on the floor line (y = 96)**. Use `centered = false` and `offset = (-16, -49)`, with `position = (32*col+16, 96)`.
- The door's own cells are the two walk cells at `y 80–96` under the door. Leave them out of the `WallNorth` collider and put the door's `Exit` Area2D there, so walking up into the door goes through it, as in Mad Father.
  - A **locked** door adds a 32×16 StaticBody blocker on those cells, plus a door Interactable or ItemSpot on the same cells.
  - Unlocking removes the blocker, swaps the sprite to the open doorway and enables the Exit.
- **South exits are openings, not doors.** They are one blank tile in the bottom cap row, plus a 2 px threshold strip (copy `Threshold`/`ThresholdEdge` from maren_room.tscn), plus an Exit on the floor cells just inside. This matches the Mad Father reference, where only back walls carry doors.
- No ColorRect doors anywhere.

**Furniture.** Use only `assets/furniture_derived/*.png` pieces, made by chunk B (section 3), or castle atlas regions at scale 1.
- Never set `scale` on a Sprite2D in a scene.
- The feet sit at the node origin: `centered = false` and `offset = (-w/2, -h)`.
- The collider covers the piece's real footprint, rounded to 16 px. Wide pieces get wide colliders: a 48 px bookcase gets a 48×16 shape at `(0,-8)`.
- A soft shadow goes in `Floor`: a black ellipse or rect at alpha 0.25, offset 2–3 px **right and down**, because light comes from the upper left, as in the pack.

**Dialogue keys.** Every line is in data files (section 5.1). Key prefix `a1_<room>_…`.

**Area ids and sizes.**

| id | Name | Tiles (W×H) | px | Floor | Chunk |
|---|---|---|---|---|---|
| `act1_passage` | Servants' Passage | 5×8 | 160×256 | `.` | A |
| `act1_gallery` | Long Gallery | 18×7 | 576×224 | `g` | A |
| `act1_study` | Steward's Study | 10×7 | 320×224 | `.` | A |
| `act1_schoolroom` | Old Schoolroom | 9×7 | 288×224 | `i` | A |
| `act1_library` | Library | 16×9 | 512×288 | `n` | A |
| `act1_library_annex` | Library Annex | 8×7 | 256×224 | `n` | A |
| `act1_bound_nook` | Hidden Nook | 5×6 | 160×192 | `q` | A |
| `act1_lower_hall` | Lower Hall | 16×7 | 512×224 | `m` | B |
| `act1_chapel` | Chapel | 10×8 | 320×256 | `m` | B |
| `act1_vestry` | Vestry | 12×8 | 384×256 | `.` | B |
| `act1_shrine` | Old Faith Shrine | 10×8 | 320×256 | `q` | B |
| `act1_crypt1` | Old Faith Crypt | 7×7 | 224×224 | `q` | B |

**Placement notation.** Furniture is given as `piece @ (x, y)`, where (x, y) are the **feet** in room pixels. Wall items are given as `@ (x, bottom_y)`.

**Torches.** Wall torches reuse the entrance hall's torch, which is `frame_loop.gd` on the castle pack's `Anim/torch.png` with `torch_flame.gdshader` and a glow sprite. Copy the node group from `entrance_hall.tscn`.

### 2.1 `act1_passage`, Servants' Passage (chunk A)

```
rows = [" ^^^ ", "LbbbR", "LBBBR", "L...R", "L...R", "L...R", "L...R", " ___ "]
```

- **Chill:** `Color(0.62, 0.58, 0.70)`.
- **Door** (north, col 2, x 80): closed door `Rect2(448,975,32,49)`. Locked. ItemSpot `PassageDoor` accepts `servant_key`.
  - It plays `a1_passage_door` when examined and `a1_passage_door_open` on success.
  - Success also sets `act1.passage_door_open`, consumes the key and opens the Exit → `act1_gallery`, spawn `from_passage`.
- **Furniture:**
  - `house_shelf_slats` @ (60,112), with a `candlestick` (castle_decoratives `Rect2(43,81,8,15)`) on it at (52,86).
  - `stool` @ (112,200).
  - `lantern` (castle_decoratives `Rect2(458,256,11,31)`) in `Overhead` at (120,72).
- **Wall:** a key sprite, `assets/act1/upper/key_small.png` (PLACEHOLDER, 9×5, generated), on a nail at (112,74).
- **Interactables:**
  - `Pickup` KeyNail at cell (112,88): gives `servant_key`, plays `a1_passage_key` and sets `act1.servant_key_taken`. Being the first pickup, it also plays the lesson `a1_sys_item_lesson`. Its sprite is hidden while the flag is set.
  - `a1_passage_shelf` on the shelf.
  - `a1_passage_wall` on the south wall: "the mirror has swung shut behind her".
- **Spawns:** `from_mirror` (80,200) facing up.
- **Room script:** on the first entry it sets `act1.started` and plays `a1_passage_arrive`.
- **Exits:** only the north door. The south wall is solid, because the mirror closed behind her.

### 2.2 `act1_gallery`, Long Gallery (chunk A)

```
rows = [" ^^^^^^^^^^^^^^^^ ", "LbbbbbbbbbbbbbbbbR", "LBBBBBBBBBBBBBBBBR",
        "LggggggggggggggggR", "LggggggggggggggggR", "LggggggggggggggggR", " _ ______________ "]
```

- **Bottom cap:** the gap in it is at col 2 (x 64–96), the panel from the passage. Spawn `from_passage` is at (80,184), facing up. The Exit there leads back to `act1_passage` / `from_gallery` at (80,120).
- **Chill:** `Color(0.82, 0.78, 0.88)`.
- **Floor:** a red runner the whole length of row 4 (y 136–152, x 32–544), with a 1 px gold border. Copy the ColorRects of the entrance hall `Runner`.
- **North wall, left to right:**

| col / x | Item |
|---|---|
| 1 / 48 | Closed door `Rect2(496,975,32,49)`, main stair, locked forever. Interactable `a1_gallery_stair_door`. |
| 3–4 / 128 | `curtain_window` (45×46) @ (128,88) |
| 5 / 176 | Door to study `Rect2(448,975,32,49)`. Exit → `act1_study` / `from_gallery`. |
| x 216, 256, 296, 336, 376 | Heir portraits P1–P5: `assets/act1/upper/heir_1.png` … `heir_5.png` (PLACEHOLDER, 18×22, generated from the frame of `noble_portrait_lady`), bottom at y 84 |
| 12 / 400 | Door to schoolroom `Rect2(544,975,31,49)`. Exit → `act1_schoolroom` / `from_gallery`. |
| x 456 | `painting_land` (43×19) bottom at y 70; `sconce` at (432,80) and (480,80) |
| 16 / 528 | Library door `Rect2(593,975,31,49)`. Locked. ItemSpot `LibraryDoor` accepts `library_key`. Exit → `act1_library` / `from_gallery`. |
| x 96, 448 | Wall torches |

- **Props:**
  - `sideboard` @ (128,112), under the window.
  - `noble_chair` @ (100,118) and (156,118).
  - `noble_clock` @ (496,112).
  - `armchair` @ (440,120).
  - `noble_side_table` (register stand) @ (296,124), with a `candlestick` on it.
  - Save crow `act1_crow` @ (464,184): `hidden_flag = act1.library_solved`, `first_conversation_id = a1_crow_first`, `repeat_pool = [a1_crow_repeat_1, a1_crow_repeat_2, a1_crow_repeat_3]`.
- **Feather** (same sprite and node as maren_room's feather): Interactable `a1_gallery_feather` @ (464,184), `visible_flag = act1.library_solved`.
- **Overhead:** `chandelier` (35×34) at (176,150) and (424,150).
- **Interactables:**
  - Portraits P1–P5 on wall cells (x, 88), each running the portrait riddle (section 5.4): `a1_gallery_portrait_1` … `_5`.
  - `a1_gallery_register` (the stand).
  - `a1_gallery_plaque`, a brass plaque on the wall at (296,92) (Polygon2D 12×4 in a gold colour).
  - Flavor: `a1_gallery_window`, `a1_gallery_clock`.
- **Change on return:** when `act1.portrait_solved` is set, P3's sprite becomes `assets/act1/upper/portrait_back.png` (PLACEHOLDER, the back of a frame) and the portrait interactable plays `a1_gallery_portrait_3_after`.
- **Spawns:** `from_passage` (80,184) up; `from_study` (176,112) down; `from_schoolroom` (400,112) down; `from_library` (528,112) down.

### 2.3 `act1_study`, Steward's Study (chunk A)

```
rows = [" ^^^^^^^^ ", "LbbbbbbbbR", "LBBBBBBBBR", "L........R", "L........R", "L........R", " ___ ____ "]
```

- **Layout:** the opening is at col 4 (x 128–160). Exit → `act1_gallery` / `from_study`. Spawn `from_gallery` (144,184), up.
- **Chill:** `Color(0.85, 0.76, 0.70)`, warm, with a fire glow (`light1a.png` anim from the castle pack's Anim folder, as frame_loop) at (160,90).
- **Wall:**
  - `noble_deer` (28×29) bottom at (64,72).
  - `noble_painting_flowers` bottom at (256,70).
  - Wall torch at x 224.
- **Props:**
  - `fireplace` (40×66) @ (160,110).
  - `noble_bookcase_narrow` (24×48) @ (52,112).
  - `noble_desk_letters` (45×32) @ (240,140); `noble_chair` @ (240,158).
  - `noble_sofa` (39×24) @ (88,190).
  - `noble_chess` (22×23) @ (216,196).
  - Keep the x 128–160 column clear down to the opening.
- **Interactables:**
  - `a1_study_letter` (desk; clue 1)
  - `a1_study_ledger` (bookcase)
  - `a1_study_fireplace`
  - `a1_study_deer`
  - `a1_study_chess`

### 2.4 `act1_schoolroom`, Old Schoolroom (chunk A)

```
rows = [" ^^^^^^^ ", "LbbbbbbbR", "LBBBBBBBR", "LiiiiiiiR", "LiiiiiiiR", "LiiiiiiiR", " ___ ___ "]
```

- **Layout:** the opening is at col 4 (x 128–160). Exit → `act1_gallery` / `from_schoolroom`. Spawn `from_gallery` (144,184), up.
- **Chill:** `Color(0.78, 0.78, 0.84)`.
- **Wall:**
  - `arched_window` (19×27) bottom at (208,80).
  - `painting_small` at (96,70).
  - `banner_stripe` at (256,92).
- **Props:**
  - `fp_hearth` @ (56,112).
  - `fp_desk_book` (teacher's desk) @ (144,124).
  - `nightstand` (pupils' desks) @ (96,170) and (192,170).
  - `stool` @ (96,186) and (192,186).
  - `fp_bookcase_low` @ (240,112).
- **Interactables:**
  - `a1_school_primer` (teacher's desk; clue 2)
  - `a1_school_desk_carving` (left pupil's desk; extra fair-play hint)
  - `a1_school_window`
  - `a1_school_hearth`
  - `a1_school_shelf`

### 2.5 `act1_library`, Library (chunk A)

```
rows = [" ^^^^^^^^^^^^^^ ", "LbbbbbbbbbbbbbbR", "LBBBBBBBBBBBBBBR",
        "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", "LnnnnnnnnnnnnnnR", " _______ ______ "]
```

- **Layout:** the opening is at col 8 (x 256–288). Exit → `act1_gallery` / `from_library`. Spawn `from_gallery` (272,248), up.
- **Chill:** `Color(0.80, 0.74, 0.70)`.
- **Bookcases** (Props, each with a 48×16 collider):

| Name | Piece | Feet | Special book | Book sprite |
|---|---|---|---|---|
| `ShelfW` | `noble_bookcase_wide` (48×48) | (96,112) | deep-blue spine with a gold star | `assets/act1/upper/book_star.png` |
| `ShelfM` | `noble_bookcase_wide` | (256,112) | red spine with a gold sun | `book_sun.png` |
| `ShelfE` | `noble_bookcase_wide` | (416,112) | black spine with a white moon | `book_moon.png` |

  - The book sprites are PLACEHOLDERS, 3×8 each. They are child sprites at a shelf spot about 20 px above the feet.
  - Between the wide cases: `noble_bookcase_narrow` @ (176,112) and (320,112).
- **Hidden doorway:** an open doorway `Rect2(496,1039,32,49)` sits in WallDecor at x 416, bottom y 96, hidden behind `ShelfE`.
  - When `act1.library_solved` is set, `ShelfE` tweens to x 368 (0.8 s; instant in apply_state), the doorway's blocker goes and its Exit is enabled → `act1_lower_hall` / `from_stair`.
- **Annex door:** north col 14 (x 464), `Rect2(448,975,32,49)`, unlocked. Exit → `act1_library_annex` / `from_library`.
- **Props:**
  - `noble_long_table` (45×26) @ (256,200); `noble_chair` @ (224,206) and (288,206).
  - `armchair` @ (64,224).
  - `candelabra_standing` @ (48,160) and (464,160).
- **Overhead:** `chandelier` @ (256,170).
- **Interactables:**
  - `ShelfW` / `ShelfM` / `ShelfE`: the rhyme puzzle (section 5.5).
  - `a1_lib_table`
  - `a1_lib_narrow_1`, `a1_lib_narrow_2`
- **Spawns:** `from_gallery` (272,248) up; `from_annex` (464,112) down; `from_stair` (416,112) down.

### 2.6 `act1_library_annex`, Library Annex (chunk A)

```
rows = [" ^^^^^^ ", "LbbbbbbR", "LBBBBBBR", "LnnnnnnR", "LnnnnnnR", "LnnnnnnR", " __ ___ "]
```

- **Layout:** the opening is at col 3 (x 96–128). Exit → `act1_library` / `from_annex`. Spawn `from_library` (112,184), up.
- **Chill:** `Color(0.74, 0.70, 0.70)`.
- **Props:**
  - `house_shelf_empty` (48×48) @ (64,112).
  - `noble_bookcase_narrow` @ (128,112).
  - **`CrookedCase`** = `noble_bookcase_narrow` @ (176,115). It is 3 px lower than its neighbours, and a `book_moon`-sized grey book sprite sticks out 2 px.
  - `fp_low_shelf` @ (224,112).
  - Reading stand `noble_side_table` @ (96,170), with a `candlestick`.
- **Hidden opening:** behind `CrookedCase` there is an open doorway `Rect2(592,1039,32,49)` at x 176.
  - When `act1.annex_case_moved` is set, the case tweens to x 208 (on top of nothing; move `fp_low_shelf` to (232,112) so it fits) and the Exit → `act1_bound_nook` / `from_annex` is enabled.
- **Interactables:**
  - `a1_annex_bookmark` (reading stand: the in-world rhyme clue)
  - `CrookedCase` (`a1_annex_case` with a choice, then `a1_annex_case_push`)
  - `a1_annex_shelf`
- **Spawns:** `from_library` (112,184) up; `from_nook` (176,112) down.

### 2.7 `act1_bound_nook`, Hidden Nook (chunk A, optional room)

```
rows = [" ^^^ ", "LbbbR", "LBBBR", "LqqqR", "LqqqR", " _ _ "]
```

- **Layout:** the opening is at col 2 (x 64–96). Exit → `act1_library_annex` / `from_nook`. Spawn `from_annex` (80,152), up.
- **Chill:** `Color(0.55, 0.62, 0.70)`.
- **Props:**
  - `shr_plinth` @ (80,124), with the `lantern` sprite as its child at (0,-20).
  - Inside the lantern: the Bound's glow. This is a PLACEHOLDER: `assets/act1/upper/bound_placeholder.png`, a 10×8 round, pale-gold blob with four ear tips, generated. It pulses its alpha 0.6–1.0 every 1.2 s.
- **Interactables:** `Lantern` (`a1_nook_lantern` with a choice → `a1_nook_free`), then the journal page. It sets `act1.bound1_freed`.
- **Change:** when the flag is set, the lantern door shows open (flip the lantern sprite horizontally and lower its modulate to 0.7), the blob is hidden, and a faint teal glow (alpha 0.25) sits in the wall at (112,70).

### 2.8 `act1_lower_hall`, Lower Hall (chunk B)

```
rows = [" ^^^^^^^^^^^^^^ ", "LbbbbbbbbbbbbbbR", "LBBBBBBBBBBBBBBR", "LmmmmmmmmmmmmmmR", "LmmmmmmmmmmmmmmR", "LmmmmmmmmmmmmmmR", " ______________ "]
```

- **Chill:** `Color(0.70, 0.66, 0.76)`. After `act1.mirror_solved`, tint the torch glows teal `Color(0.6,1.0,0.9)`.
- **North wall:**

| col / x | Item |
|---|---|
| 1 / 48 | Grounds door `Rect2(593,975,31,49)`, barred. Interactable `a1_lh_grounds_door`. |
| 4 / 144 | Chapel door `Rect2(448,975,32,49)`. Exit → `act1_chapel` / `from_hall`. |
| 11 / 368 | Vestry door `Rect2(544,975,31,49)`. Exit → `act1_vestry` / `from_hall`. After `act1.chase_done` it shows the open doorway `Rect2(544,1039,32,49)`, plus a chain sprite (Line2D, 2 px grey) on the floor at (368,110). |
| x 432–496 | Back stair: castle `Rect2(512,896,64,64)` (stair in a brick alcove), bottom at y 96, left x 432. Exit (on cells x 448–480, y 80–96) → `act1_library` / `from_stair`. |
| x 96, 256, 416 | Wall torches |
| x 208, 304 | `banner_red` bottom at y 92 |

- **Props:**
  - `gargoyle` (Warden statue, 29×59) @ (256,118).
  - `house_long_dresser` (bench) @ (200,190).
  - Save crow `act1_crow` @ (304,184): `visible_flag = act1.library_solved`, with the same `first_conversation_id` and `repeat_pool` as the gallery crow.
- **Floor:** red runner along row 4, as in the gallery.
- **Interactables:**
  - `a1_lh_statue`
  - `a1_lh_grounds_door`
  - `a1_lh_bench`
- **Spawns:** `from_stair` (464,112) down; `from_chapel` (144,112) down; `from_vestry` (368,112) down.

### 2.9 `act1_chapel`, Chapel (chunk B)

```
rows = [" ^^^^^^^^ ", "LbbbbbbbbR", "LBBBBBBBBR", "LmmmmmmmmR", "LmmmmmmmmR", "LmmmmmmmmR", "LmmmmmmmmR", " ___ ____ "]
```

- **Layout:** the opening is at col 4 (x 128–160). Exit → `act1_lower_hall` / `from_chapel`. Spawn `from_hall` (144,216), up.
- **Chill:** `Color(0.86, 0.82, 0.78)`, the warmest room (the Order's light).
- **Wall:**
  - `stained_glass_a/b/c` (24×41) bottom at y 90, at x 72, 152, 232.
  - The squint grille: a castle medium window `Rect2(2,948,28,44)` cropped to its lower 20 px (`Rect2(2,972,28,20)`), modulated `Color(0.5,0.5,0.55)`, at (264,92). Interactable `a1_chapel_grille` (flavor only).
- **Props:**
  - `order_altar` (52×24) @ (152,110), with `candelabra_gold` @ (124,110) and (180,110).
  - `organ` (65×55) @ (256,136).
  - Decorative `pew` @ (72,208) and (232,208).
  - **Mirror puzzle grid (section 5.6):**
    - Pews (fixed) at chapel slots (1,2) and (5,2), i.e. feet at (120,160) and (184,160).
    - Puzzle pieces (`scripts/puzzles/mirror_piece.gd`), placed from flags: candle `fp_candle_white`, banner `fp_banner_dove`, table `shr_table_red` (heavy).
  - **Edrin** (Memao `004.png` through `character_sprite.gd`, set up as in `entrance_hall.tscn`) @ (232,120), facing down. He is here from the first visit onward.
- **Interactables:**
  - Edrin: talk. The conversation is picked by state (section 5.6).
  - `a1_chapel_altar`
  - `a1_chapel_organ`
  - `a1_chapel_window`
  - `a1_chapel_grille`

### 2.10 `act1_vestry`, Vestry (chunk B, the chase)

```
rows = [" ^^^^^^^^^^ ", "LbbbbbbbbbbR", "LBBBBBBBBBBR", "L..........R", "L..........R", "L..........R", "L..........R", " ____ _____ "]
```

- **Layout:** the opening is at col 5 (x 160–192). Exit `HallExit` → `act1_lower_hall` / `from_vestry`. It is **disabled while the chase runs**. Spawn `from_hall` (176,216), up.
- **Chill:** `Color(0.72, 0.68, 0.72)`.
- **ChaseKit** instance (`scenes/chase/chase_kit.tscn`):
  - `Cabinet`, the reliquary: art = `wardrobe` (24×38) @ (80,112), plus the chain as a 2 px grey Line2D from the cabinet handles to the escape door ring. It is the kit's `Body/Chain` node, so the controller frees it when opened.
  - `Door/Closed` = `Rect2(544,975,31,49)`, `Door/Open` = `Rect2(544,1039,32,49)`, at x 336 (col 10), bottom y 96.
  - `Exit` on the door cells → `act1_shrine` / `from_vestry`. `LockedNote` on the same cells (`a1_vestry_nailed`).
  - `ChaserSpawn` at (80,136).
- **Obstacles** (the sprint lesson): two furniture walls with gaps at opposite ends, so the route is an S. All of these have colliders the full width of their footprint.
  - Wall 1 at x 144–160, gap at the bottom: `wardrobe` @ (152,112), `commode` (33×24) @ (152,144), `house_chest_arch` @ (152,176).
  - Wall 2 at x 256–272, gap at the top: `vestment_curtain` @ (264,144), `wardrobe` @ (264,176), `commode` @ (264,208).
- **Other props:**
  - `nightstand` @ (216,112) with the charcoal `Pickup` on it (`a1_vestry_charcoal`, item `charcoal`, flag `act1.charcoal_taken`; sprite PLACEHOLDER `assets/act1/lower/charcoal.png`, 6×2).
  - `candelabra_standing` @ (48,208).
- **Wall:** torches at x 112 and 304.
- **Chaser:** the kit's Polygon2D body is replaced by a CharacterSprite on a free Memao sheet (`007.png` unless used elsewhere: 001 and 004 are taken), `modulate = Color(0.22,0.18,0.28)`, with a 1 px jitter on its `Art` offset every 0.1 s.
- **After `act1.chase_done`:** the room script frees the ChaseKit in `apply_state()` and shows the static versions instead: an open, broken reliquary (wardrobe sprite, modulate 0.6, rotated 0), the open doorway, and an enabled Exit → shrine. `HallExit` is re-enabled.
- **Interactables:**
  - Cabinet (`a1_vestry_cabinet_warn` → `a1_vestry_cabinet_open`)
  - `a1_vestry_nailed`
  - `a1_vestry_wardrobe`
  - `a1_vestry_charcoal`

### 2.11 `act1_shrine`, Old Faith Shrine (chunk B, the mirror puzzle)

```
rows = [" ^^^^^^^^ ", "LbbbbbbbbR", "LBBBBBBBBR", "LqqqqqqqqR", "LqqqqqqqqR", "LqqqqqqqqR", "LqqqqqqqqR", " ___ ____ "]
```

- **Layout:** the opening is at col 4 (x 128–160). Exit → `act1_vestry` / `from_shrine`. Spawn `from_vestry` (144,216), up.
- **Chill:** `Color(0.55, 0.64, 0.70)`. Teal glows (alpha 0.35) sit over each target mark.
- **Wall:**
  - The squint grille (same sprite as the chapel's) at (56,92). Interactable `a1_shrine_grille`, where Maren talks to Edrin (section 5.6).
  - No windows.
  - `banner_stripe` modulated grey at (264,92).
- **Props:**
  - Altar: `shr_plinth` @ (152,110) before solving, `shr_altar_glyph` after (swap in apply_state).
  - `shr_pillar_a` @ (88,112), `shr_pillar_b` @ (216,112).
  - `ankh` (19×42) @ (56,144).
  - **Fixed obstacle:** `fallen_stone` (RPGFW `rocks_no_shadows.png` `Rect2(774,73,20,18)`) at shrine slot (3,1), feet (152,144).
  - **Puzzle pieces** (placed from flags): candle `fp_candle_violet`, banner `fp_banner_green`, table `shr_table_green` (heavy).
- **Floor:** target marks are Polygon2D rings, teal `Color(0.35,0.75,0.7,0.45)`, outer radius 7, inner 5, centred on the target cells (section 5.6).
- **Crypt stair:** castle `Rect2(576,896,64,64)` at x 224–288, bottom y 96. It is hidden until `act1.mirror_solved` and fades in over 1 s. Exit on cells x 240–272, y 80–96 → `act1_crypt1` / `from_shrine`.
- **Spawns:** `from_vestry` (144,216) up; `from_crypt` (256,112) down.

### 2.12 `act1_crypt1`, Old Faith Crypt (1) (chunk B)

```
rows = [" ^^^^^ ", "LbbbbbR", "LBBBBBR", "LqqqqqR", "LqqqqqR", "LqqqqqR", " __ __ "]
```

- **Layout:** the opening is at col 3 (x 96–128). Exit → `act1_shrine` / `from_crypt`. Spawn `from_shrine` (112,184), up.
- **Chill:** `Color(0.42, 0.48, 0.56)`, the darkest room (but not the "one dark room": everything is visible).
- **Wall:** the carving is `assets/act1/lower/crypt1_carving.png`, PLACEHOLDER, 64×36, generated by `scripts/tools/make_crypt_carving.gd`: worn grey-teal glyph rows. Bottom at y 92, centred at x 112. A teal glow sits on it.
- **Props:**
  - `fp_tombstone` @ (48,128) and (176,128).
  - `shr_plinth` @ (48,184) and (176,184), each with a `candlestick`.
- **Interactables:** ItemSpot `Carving` on cells (104–120, 80–96):
  - accepts `charcoal` (consumed);
  - when examined, it plays `a1_crypt_carving`;
  - on success, it plays `a1_crypt_rubbing`, sets `act1.crypt1_copied` and runs the ending (section 5.7).

---

## 3. Art plan

### 3.1 The Mad Father look, and how we imitate it

What the references in `asset refereces/` show, and the rule each one becomes here:

1. **Walls are 2–3 tiles tall, with a cap line and a darker lower band.** Our wall is cap `^` plus face `b` (upper) and `B` (lower, darker). Always use both face rows. Never stack extra wall rows to make a tall room look tall.
2. **The sides and the south wall are only thin outlines, joined by mitred diagonal corners.** Use `L`, `R` and `_`, plus the four corner sprites from `castle_wall_corners.png`. Never leave a corner cell empty or square.
3. **Each room has its own floor, clearly different from the walls.** Stone floors in the halls and the chapel, wood or patterned stone in living rooms. Long red runners with gold edges in corridors (gallery and lower hall).
4. **Furniture lines the back wall, and the middle of the floor stays open.**
   - Groups of 2–3 pieces.
   - A walking route at least 2 cells (32 px) wide from every entrance to every door and interactable.
   - Moderate density: about one piece per two floor tiles of wall length.
5. **Doors sit in the back wall face:** one tile wide, about two tall, with a frame, flush with the floor line (section 2.0).
6. **Lights on the walls:**
   - a torch or sconce every 4–6 tiles;
   - chandeliers over large rooms;
   - every light has a soft glow sprite.
7. **Black void around the room, plus a mood tint.** Every Act 1 room has `border = "black"` and its own `Chill` colour. Darker towards the crypt.
8. **Small clutter tells the story** (letters, candles, a book left open), but never covers a walking cell unless it is a puzzle piece.
9. **Light comes from the upper left**, as in the castle pack. Prop shadows fall right and down: black at alpha 0.25.

### 3.2 New pieces in `scripts/tools/make_furniture_derived.gd` (chunk B owns this file)

- **New sheet constants:**
  - `NOBLE := "res://assets/ALL FURNITURE ASSETS/furniturefornobles_mv_mz.png"` (768×768)
  - `FP1 := ".../Furniture Pack/Sheets/furniture-24x24-5x4-sheet.png"` (120×96)
  - `FP2 := ".../Furniture Pack/Sheets/furniture-2-24x24-5x5-sheet.png"` (120×120)
  - `SHR := ".../Furniture Pack/Sheets/shrines-altars-24x24-5x4-sheet.png"` (120×96)
  - `ROCKS := "res://assets/RPGFW_Set1_v1.0/_PNG/rocks_no_shadows.png"` (928×352)
- **Scales,** chosen so pieces sit right next to Maren (25 px tall in a 48×48 frame):

| Sheet | Scale | Why |
|---|---|---|
| Gothic and Nobles | 0.5 | drawn for 48 px characters |
| House | 0.75 | as today |
| Furniture Pack, shrines, rocks, castle decor | 1.0 | already in a 24 px world |

- **Two new treatments** in the generator:
  - `"neutral"`: purple, black and grey become a neutral grey-brown stone ramp, by brightness. Red, gold, teal and green stay as they are.
  - `"noble"`: the Nobles sheet's pinkish-red wood (hue ≥ 0.9 or ≤ 0.03, saturation 0.2–0.6, value < 0.65) becomes the existing brown `_ramp`. Gold and purple upholstery stay.
  - Tune both with a contact-sheet screenshot. Look at them; do not trust the numbers.
- **Regions.**
  - "bbox" means the region came from an alpha connected-component scan of the sheet, so it is exact.
  - "eye" means it was read off a 2–3× crop. **Chunk B re-measures every "eye" region** with an alpha bounding-box scan before use.
  - The scan script is in the planner's scratchpad and is easy to rewrite: flood-fill alpha > 0.1, 8-connected, print rects.

| output name | sheet | region | scale | treatment | out size | used in | src |
|---|---|---|---|---|---|---|---|
| organ | GOTHIC | (248,655,129,110) | 0.5 | neutral | 65×55 | chapel | bbox |
| stained_glass_a | GOTHIC | (481,674,47,82) | 0.5 | "" | 24×41 | chapel | bbox |
| stained_glass_b | GOTHIC | (529,674,47,82) | 0.5 | "" | 24×41 | chapel | bbox |
| stained_glass_c | GOTHIC | (577,674,47,82) | 0.5 | "" | 24×41 | chapel | bbox |
| gargoyle | GOTHIC | (307,265,58,118) | 0.5 | neutral | 29×59 | lower hall | bbox |
| ankh | GOTHIC | (581,586,38,83) | 0.5 | neutral | 19×42 | shrine | bbox |
| order_altar | GOTHIC | (645,623,104,47) | 0.5 | "" | 52×24 | chapel | eye |
| curtain_window | GOTHIC | (4,195,89,91) | 0.5 | "" | 45×46 | gallery | bbox |
| arched_window | GOTHIC | (485,546,38,54) | 0.5 | neutral | 19×27 | schoolroom | bbox |
| sideboard | GOTHIC | (386,318,92,65) | 0.5 | wood | 46×33 | gallery | bbox |
| fireplace | GOTHIC | (200,336,80,131) | 0.5 | neutral | 40×66 | study | bbox |
| sconce | GOTHIC | (628,388,41,42) | 0.5 | "" | 21×21 | gallery | bbox |
| chandelier | GOTHIC | (685,493,70,67) | 0.5 | "" | 35×34 | gallery, library | bbox |
| chair_red | GOTHIC | (445,390,26,42) | 0.5 | wood | 13×21 | spare | bbox |
| painting_land | GOTHIC | (245,581,86,37) | 0.5 | "" | 43×19 | gallery | bbox |
| painting_small | GOTHIC | (344,584,32,32) | 0.5 | "" | 16×16 | schoolroom | bbox |
| banner_red | GOTHIC | (55,586,34,83) | 0.5 | "" | 17×42 | lower hall | bbox |
| banner_stripe | GOTHIC | (7,586,34,83) | 0.5 | "" | 17×42 | schoolroom, shrine | bbox |
| pew | GOTHIC | (0,684,48,30) | 0.5 | wood | 24×15 | chapel | eye |
| vestment_curtain | GOTHIC | (384,96,48,96) | 0.5 | "" | 24×48 | vestry | bbox |
| dresser_books | GOTHIC | (433,599,46,69) | 0.5 | wood | 23×35 | spare | bbox |
| noble_bookcase_wide | NOBLE | (0,336,96,96) | 0.5 | noble | 48×48 | library | eye |
| noble_bookcase_narrow | NOBLE | (96,336,48,96) | 0.5 | noble | 24×48 | study, library, annex | eye |
| noble_clock | NOBLE | (100,245,40,86) | 0.5 | noble | 20×43 | gallery | bbox |
| noble_desk_letters | NOBLE | (243,32,90,64) | 0.5 | noble | 45×32 | study | bbox |
| noble_long_table | NOBLE | (51,15,90,52) | 0.5 | noble | 45×26 | library | bbox |
| noble_sofa | NOBLE | (9,96,78,48) | 0.5 | noble | 39×24 | study | bbox |
| noble_chair | NOBLE | (107,96,26,48) | 0.5 | noble | 13×24 | gallery, study, library | bbox |
| noble_chess | NOBLE | (195,97,43,46) | 0.5 | noble | 22×23 | study | bbox |
| noble_side_table | NOBLE | (297,98,32,42) | 0.5 | noble | 16×21 | gallery, annex | bbox |
| noble_portrait_lady | NOBLE | (102,461,36,43) | 0.5 | "" | 18×22 | frame source for heir portraits | bbox |
| noble_deer | NOBLE | (21,439,55,57) | 0.5 | "" | 28×29 | study | bbox |
| noble_painting_flowers | NOBLE | (146,447,43,33) | 0.5 | "" | 22×17 | study | bbox |
| house_shelf_slats | HOUSE | (128,80,64,48) | 0.75 | "" | 48×36 | passage | eye |
| house_shelf_empty | HOUSE | (128,0,64,64) | 0.75 | "" | 48×48 | annex | bbox |
| house_chest_arch | HOUSE | (0,138,32,54) | 0.75 | "" | 24×41 | vestry | eye |
| house_long_dresser | HOUSE | (64,160,64,32) | 0.75 | "" | 48×24 | lower hall | eye |
| fp_hearth | FP1 | (24,24,24,24) | 1.0 | "" | 24×24 | schoolroom | grid |
| fp_desk_book | FP1 | (24,72,24,24) | 1.0 | "" | 24×24 | schoolroom | grid |
| fp_low_shelf | FP1 | (48,72,24,24) | 1.0 | "" | 24×24 | annex | grid |
| fp_bookcase_low | FP1 | (0,0,24,24) | 1.0 | "" | 24×24 | schoolroom | grid |
| fp_banner_dove | FP2 | (48,0,24,24) | 1.0 | "" | 24×24 | chapel piece B | grid |
| fp_banner_green | FP2 | (48,24,24,24) | 1.0 | "" | 24×24 | shrine piece B | grid |
| fp_candle_white | FP2 | (96,72,24,24) | 1.0 | "" | 24×24 | chapel piece A | grid |
| fp_candle_violet | FP2 | (96,96,24,24) | 1.0 | "" | 24×24 | shrine piece A | grid |
| fp_tombstone | FP2 | (48,96,24,24) | 1.0 | neutral | 24×24 | crypt | grid |
| shr_plinth | SHR | (0,0,24,24) | 1.0 | "" | 24×24 | shrine altar (before), nook, crypt | grid |
| shr_altar_glyph | SHR | (72,0,24,24) | 1.0 | "" | 24×24 | shrine altar (after) | grid |
| shr_table_red | SHR | (0,72,24,24) | 1.0 | "" | 24×24 | chapel piece C (heavy) | grid |
| shr_table_green | SHR | (72,72,24,24) | 1.0 | "" | 24×24 | shrine piece C (heavy) | grid |
| shr_pillar_a | SHR | (24,48,24,24) | 1.0 | "" | 24×24 | shrine | grid |
| shr_pillar_b | SHR | (48,48,24,24) | 1.0 | "" | 24×24 | shrine | grid |
| fallen_stone | ROCKS | (774,73,20,18) | 1.0 | neutral | 20×18 | shrine | bbox |
| lantern | DECOR | (458,256,11,31) | 1.0 | "" | 11×31 | passage, nook | verified |
| candlestick | DECOR | (43,81,8,15) | 1.0 | "" | 8×15 | several | verified |

- "grid" means a whole 24×24 cell of the Furniture Pack sheets. These were checked by eye on 4× crops.
  - The pairs used as mirror twins really share a silhouette: dove/green banner, white/violet candle post, red/green low table.
- **Existing pieces are reused as they are:** wardrobe, commode, armchair, candelabra_standing, candelabra_gold, nightstand, stool, desk, bookshelf, bed, washbowl.
- **Packs and what Act 1 uses from them:**

| Pack | Use in Act 1 |
|---|---|
| castle interior, decoratives and outside | walls, floors, doors, stairs, torches, the gate |
| Gothic, Nobles, House, Furniture Pack (all three sheets) | furniture (table above) |
| RPGFW | rocks |
| Memao | Edrin and the chaser |
| Crow | the save crow |
| Darinia | journal handwriting (5.3) |
| Humble Gift | the journal book, as today |

  - **Not used in Act 1, on purpose:**
    - Free pack Cats and Peacock: real animals would confuse the rule that Fragments take real-animal shapes. Kept for Act 2's grounds, if the owner wants.
    - Pixel UI Free: retired, no licence file.
    - magic-circles-3d-free: a Godot addon with 3D shaders, not needed for 2D floor rings.

### 3.3 Generated placeholders, clearly flagged

Each one is a small `extends SceneTree` tool script that is deterministic and writes PNGs. All are flagged **PLACEHOLDER** in the script header and in NOTICE.md as original art.

| Output | Tool | Chunk | Note |
|---|---|---|---|
| `assets/act1/upper/heir_1..5.png` (18×22) | `scripts/tools/make_act1_props.gd` | A | Frame cut from `noble_portrait_lady`. The inside is repainted: dark ground, a simple bust with the hair colour, two eye pixels in the eye colour, and the held object as a 3–4 px icon (candle, book or bird). Puzzle-critical. The traits are also spelled out in text, so the art may stay rough. |
| `assets/act1/upper/portrait_back.png` (18×22) | same | A | Back of a frame: dark wood with a cross brace |
| `assets/act1/upper/book_moon.png`, `book_star.png`, `book_sun.png` (3×8) | same | A | Book spines |
| `assets/act1/upper/key_small.png` (9×5) | same | A | Servant key |
| `assets/act1/upper/bound_placeholder.png` (10×8) | same | A | The Bound until real art exists |
| `assets/act1/lower/crypt1_carving.png` (64×36) | `scripts/tools/make_crypt_carving.gd` | B | Glyph rows. One glyph, centred, is cut deeper; that is the "Love" mark. |
| `assets/act1/lower/charcoal.png` (6×2) | same tool | B | Charcoal stick |
| Rustle sound | generated at runtime by `scripts/core/sfx.gd` | A | Filtered noise, two bursts, 0.35 s. To be replaced by a recorded sound. |

---

## 4. Layering convention, and the gate fix

### 4.1 Convention for every room (also written into docs/furnishing-rooms.md by chunk B)

| Layer | z | y-sort | Contents |
|---|---|---|---|
| Outside ground / void backing | −3 / −2 | no | Grass, the forest backing (`TreeBorder` backing child at −3) |
| Floor and walls | −1 | no | `Tiles` (walls and floor), `Corners`, `Floor` (runners, rugs, marks, **shadows**), `WallDecor` (doors, windows, portraits, banners, torches). Tree order decides what is drawn on top: Tiles, then Floor, then WallDecor. |
| World | 0 | **yes**, sorted by feet | Every standing thing: furniture, NPCs, Maren, the crow, pickups, trees, and **outdoor buildings** (each building is one sort item, sorted at its base line) |
| Overhead | 1 | no | Chandeliers, hanging lanterns, anything that must cover Maren |
| Light | 2 | no | Glows. CanvasModulate is the room's `Chill`. |
| UI | CanvasLayer | – | Dialogue, menu, cards |

**Rules:**
- A sprite's origin is its feet.
- A tall flat backdrop that people can walk in front of, such as a building facade, is one Node2D placed at its **base line**, with its art shifted up inside it. Then it sorts as one item against trees and characters.
- Shadows live on the floor layer, never on the world layer.

### 4.2 The gate: castle over the trees (chunk B; files `scenes/areas/prologue/gate.tscn` and `scripts/world/tree_border.gd`)

**Diagnosis.** `TreeBorder` has `z_index = -2` and `Facade` has `z_index = -1`. So the whole castle always draws over the whole forest, and canopies beside the castle are cut off by its straight side edges.

**Fix:**
1. `TreeBorder`: set `z_index = 0` and `y_sort_enabled = true`. In `tree_border.gd` `build()`:
   - set `y_sort_enabled = true` on the `Undergrowth` node it creates;
   - keep the backing at `z_index = -3`;
   - trees are already feet-anchored (`offset = (-w/2, -h)`), so they join the root's y-sort directly.
2. `Facade`: set `z_index = 0`, `y_sort_enabled = false`, `position = (0, 352)`, and move every child up by 352 px, so their on-screen positions are unchanged.
   - 352 is the castle's foot line, the y of today's `FootShadow`.
   - The castle now sorts as one item at y 352. Trees whose feet are below 352 draw over it, and trees behind it draw under it.
   - Maren can never stand above y 352, because the castle collider covers rows 0–20, so she always stays in front.
3. `Grass` stays at −2 and `Cobble` at −1. The gate leaves, posts and dead trees in `Props` are unchanged.

### 4.3 The gate: wrong castle shadow (chunk B)

**Diagnosis.** Today's shadows are flat ColorRect bands: `ParapetShadowW/E` at y 146–150, `FootShadow` at y 352–364 across the whole facade, and `BaseShadowRound/SlimW/E` at y 352–358 (alpha 0.22–0.3). They lie straight across the grass. The pack's own lighting does something else.
- Comparing `castle_outside.png` against `castle_outside_shadows.png` shows that the pack's shadows are black at alpha 0.251, cast **east** (light from the upper left).
- They are vertical strips about 17–18 px wide on the right of each piece: for example, the keep's strip at `(1000,416,17,95)` and a building's at `(160,119,18,137)`.
- There are small wedges at tower bases, for example `(139,966,43,22)`.

**Fix:**
1. Delete `ParapetShadowW`, `ParapetShadowE`, `FootShadow`, `BaseShadowRound*` and `BaseShadowSlim*`.
2. For every **unflipped** facade Sprite2D, switch the texture to `castle_outside_shadows.png` and widen the region east by 18 px, so it includes the pack's own cast shadow:

| Piece | Region |
|---|---|
| keep | `(823,196,196,328)` |
| wing upper | `(0,291,194,172)` |
| wing lower | `(0,480,162,110)` |
| round tower | `(2,832,78,202)` |
| slim tower | `(12,624,58,188)` |
| portal | `(1449,427,64,105)` |

   - Crop each one first with a bounding-box scan and check that no neighbouring art leaks into the extra 18 px. If it does, narrow the extension to the strip itself.
3. For every **flipped** (east-side, `flip_h`) piece, the baked shadow would point west, which is wrong. Keep `castle_outside.png` there and add a `Polygon2D` strip on the piece's **east** edge instead: black, alpha 0.25, 17 px wide, from the top of its wall face down to its base, plus a 40×20 base wedge. Put it in a new `Facade/Shadows` child that is drawn first.
4. Trees keep their baked oval shadows. Add no extra band under the castle.
5. Check by windowed screenshots: the spawn view, the top-left view and the gate view. Compare them with the shots in the planner's notes (gate_top showed the cut canopies).

---

## 5. Systems, and the frozen contract between the chunks

**Frozen** means both chunks code against exactly these names. A change needs both implementers to agree, and the plan must be updated.

### 5.1 Dialogue data files (chunk A builds the loader)

- **File layout:**

| File | Contents | Owner |
|---|---|---|
| `data/dialogue.json` | Prologue and older keys. Also holds the shared `speakers` map. | A |
| `data/dialogue/act1_system.json` | `a1_sys_*`, `a1_card_*`, `a1_crow_*` | A |
| `data/dialogue/act1_upper.json` | `a1_passage_*`, `a1_gallery_*`, `a1_study_*`, `a1_school_*`, `a1_lib_*`, `a1_annex_*`, `a1_nook_*` | A |
| `data/dialogue/act1_lower.json` | `a1_lh_*`, `a1_chapel_*`, `a1_edrin_*`, `a1_vestry_*`, `a1_chase_*`, `a1_shrine_*`, `a1_mirror_*`, `a1_crypt_*` | B |

- **Format:** every file has the same shape as dialogue.json: `{"speakers": {...}, "conversations": {...}}`. `speakers` may be omitted.
- **Loading:** `dialogue_box.gd` keeps `DATA_PATH` and gains `const EXTRA_FILES := ["res://data/dialogue/act1_system.json", "res://data/dialogue/act1_upper.json", "res://data/dialogue/act1_lower.json"]`.
  - It is an explicit list, not a folder scan, so exported builds behave the same.
  - Files are merged in order. A missing file gives `push_warning` and is skipped, so A can test before B's file exists.
  - A duplicate conversation id gives `push_error` and the **first** one wins. Speakers are merged.
- **New Dialogue method:** `func text_of(conversation_id: String) -> String`. It returns the first line's text, or "" if there is none. It is used for card texts and the chase screen.
- **Key naming:**
  - `a1_<room>_<thing>[_<n>|_after|_first]`, lowercase with underscores.
  - The `<room>` part is in the table above. Choice lines use the existing `{"choices":[{"text","value"}]}` form.
- **Writing rules:**
  - At most 3 rendered lines per line object. Keep each `text` at or under **110 characters**.
  - Narration uses speaker `""`. Maren speaks rarely and briefly.
  - Never "demon" outside the Order's voice.

### 5.2 Using items at spots (chunk A builds; B uses)

- **Menu → player:**
  - `items_page.gd`: pressing accept on a highlighted item emits `signal item_chosen(item_id: String)`. The "cannot be used yet" header text and comment go away.
  - `game_menu.gd` relays it as `signal item_chosen(item_id: String)` and **closes the menu first**.
  - `main.gd` connects `_menu.item_chosen` to `_player.use_item`.
- **`player.gd`:**
  ```
  func use_item(item_id: String) -> void
      # target := _front_target(); if target and target.has_method("use_item"): target.use_item(item_id, self)
      # else: Dialogue.play("a1_sys_nothing")
  func show_exclaim(seconds := 0.8) -> void   # awaitable; a "!" bubble 30 px above the feet
  ```
- **New `scripts/interaction/item_spot.gd`** (`extends "res://scripts/interaction/interactable.gd"`, no class_name). It is an Interactable, so examining it still plays `conversation_id`.
  ```
  signal used(item_id: String)
  @export var accepts: PackedStringArray = []
  @export var consume := true
  @export var success_conversation_id := ""
  @export var wrong_conversation_id := "a1_sys_wrong_item"
  @export var done_flag := ""            # set on success; once set, the spot stops accepting (examine still works)
  func use_item(item_id: String, player) -> bool   # always true (handled): plays success or wrong line
  ```
  On success it: removes the item if `consume`; sets `done_flag`; plays the success line; then emits `used` **after** the dialogue finishes.
- **New `scripts/interaction/pickup.gd`** (`extends "res://scripts/interaction/interactable.gd"`):
  ```
  @export var item_id := ""
  @export var taken_flag := ""          # also used as hidden_flag automatically
  func interact(player) -> void          # plays conversation_id, add_item, set taken_flag,
                                          # then once per game: plays a1_sys_item_lesson and sets ui.item_lesson_done
  ```

### 5.3 Journal (chunk A)

- **`data/journal.json` entries** gain an optional `"hand"` field: `"maren"` (default), `"caldris"`, `"verse"`, `"leak"` or `"order"`. An empty `"title"` is allowed: the list shows "…" and the page shows no heading.
- **`journal_art.gd`:** `static func hand_style(hand: String) -> Dictionary` returns `{font: Font, size: int, color: Color, upper: bool, paper: Color or null, jitter: int}`. Handwriting is feasible with what exists, so it is built:

| hand | Look |
|---|---|
| `maren` | today's look |
| `caldris` | `FontVariation` on the body font, with `variation_transform = Transform2D(Vector2(1,0), Vector2(0.2,1), Vector2.ZERO)` (a slant), `spacing_glyph = 1`, colour `#3f3550` (faded violet ink) |
| `verse` | colour `#2c2420` on a "pasted paper" rect `#e9dcc0`, inset 4 px, with a 1 px darker edge and rotated −1° (pasted-in look) |
| `leak` | Darinia (`JournalArt.font()`), colour `#8a1212`, upper case, each line shifted by a fixed-seed jitter of ±3 px |
| `order` | reserved, same as maren plus a small cross by the title; not used in Act 1 |

  - Pagination (`TextPager.paginate`) must use the hand's font, so the pages fit.
- **New `scripts/core/sfx.gd`** (static helpers, preload it): `static func play_rustle(tree: SceneTree) -> void`. It plays the owner-supplied `res://assets/audio/page_rustle.mp3` (silent if missing) on bus `"SFX"` through a one-shot `AudioStreamPlayer` added to `tree.root`.
- **New `scripts/ui/journal_cue.gd`** (static):
  ```
  static func caldris_page(tree: SceneTree, unlock_flag: String, line_id := "a1_sys_journal_moved_1") -> void   # awaitable
      # freeze player -> Sfx.play_rustle -> wait 0.4 s -> await player.show_exclaim(0.8)
      # -> GameState.set_flag(unlock_flag) (journal entry unlocks) -> Dialogue.play(line_id) -> await finished -> unfreeze
  ```
- **J1 scare.** Main exposes `func play_journal_scare(open_entry_id: String, leak_entry_id: String) -> void`, which is awaitable. B calls it from the crypt as `await main.play_journal_scare("childhood_shadow_dog", "leak_1")`. Main uses `game_menu.play_scare()` and `journal_book.play_scare()`. The sequence:
  1. Freeze the player. Open the menu straight to the book on `open_entry_id`, first page.
  2. Wait 1.2 s.
  3. The page text turns `#8a1212` while it is overwritten, character by character over 1.5 s, by the leak entry's text in the `leak` hand.
  4. Shake the book 3 px for 0.3 s.
  5. Play `journal_open` **backward** at double speed (the book slams).
  6. Close the menu and unfreeze. Return.
  - The input is ignored throughout. The caller sets `act1.j1_done` afterwards, and that unlocks `leak_1` as a page of its own. The Shadow Dog page itself is **not** changed in the save.

### 5.4 Chapter cards and the prologue hook (chunk A)

- **`main.gd`:** `func end_chapter(card_id: String, next_area := "", next_spawn := "") -> void`, awaitable.
  1. Freeze the player and fade in a black card showing `Dialogue.text_of(card_id)`.
  2. Wait for interact, or 4 s.
  3. Then either call `return_to_title()` if `next_area == ""`, or enter `next_area` with a fade.
  - Note: `go_to()` refuses while the player is frozen, so `end_chapter` must use `_enter()` and its own fade.
- **`maren_room.gd`:** `_end_prologue()` keeps setting `prologue.done`, then calls `end_chapter("a1_card_start", "act1_passage", "from_mirror")`. The hard-coded "End of the prologue" label is removed. The prologue's own end text becomes the key `prologue_card_end`, shown for 2 s before the Act 1 card.
- **Cards:** `a1_card_start` = "Act One\nThe Manor"; `a1_card_end` = "End of Act One".

### 5.5 State: flags, items, journal entries (frozen names)

- **Flags.** All are set through `GameState.set_flag`. Values are `true` unless the table says "string". Strings are used where a number would be needed, because JSON turns numbers into floats.

| Flag | Set by | Meaning |
|---|---|---|
| `act1.started` | A (passage) | Act 1 began |
| `act1.servant_key_taken` | A | |
| `act1.passage_door_open` | A | |
| `act1.portrait_solved` | A | the right frame was checked; library key taken |
| `act1.caldris_page_1` | A (via JournalCue) | unlocks `caldris_right_thing` |
| `act1.library_door_open` | A | |
| `act1.library_pulls` | A | string, e.g. `"moon,star"`; reset to `""` on a wrong pull |
| `act1.library_solved` | A | **B reads it**: the lower-hall crow and stair |
| `act1.annex_case_moved` | A | |
| `act1.bound1_freed` | A | unlocks `spell_verse_1` |
| `act1.met_edrin_chapel` | B | |
| `act1.charcoal_taken` | B | |
| `act1.chase_done` | B | the player escaped into the shrine |
| `act1.mirror.candle` / `.banner` / `.table` | B | string `"x,y"` in **shrine** slot coordinates |
| `act1.mirror_solved` | B | |
| `act1.crypt1_copied` | B | unlocks `old_faith_crypt_1` |
| `act1.j1_done` | B | unlocks `leak_1` |
| `act1.done` | B | Act 1 finished |
| `ui.item_lesson_done` | A (pickup.gd) | the lesson was shown once |

- **Items** (`data/items.json`, A writes all three; keep `debug_pebble`, which the tests use):
  - `servant_key`: "Small Iron Key". "From a nail in the servants' passage. Small, plain, well used." `max_stack` 1.
  - `library_key`: "Ribboned Key". "Found behind the portrait of the girl with the bird. The ribbon was blue once." `max_stack` 1.
  - `charcoal`: "Charcoal Stick". "For marking candle tallies. It blackens everything it touches." `max_stack` 1.
- **Journal entries** (`data/journal.json`; **A writes all of them**, including B's, using the texts below):
  - `caldris_right_thing`
    - hand `caldris`, title "Doing the right thing?", unlock `act1.caldris_page_1`, heading "".
    - text:
      1. "They tell you the right thing is the sun. They told her that too. The girl with the bird."
      2. "She had a game. You can say it like a song:"
      3. "Moon first, the one that's kind at night. Then star, that only comes out when it is dark. Sun last, though it shouts to be first."
      4. "Pull them that way. Was that wrong? Or was it the right thing?"
  - `spell_verse_1`
    - hand `verse`, title "Spell verse (1)", unlock `act1.bound1_freed`, heading "Pasted in".
    - text:
      1. "Love bars the door and keeps him in;"
      2. "her hand shall turn the key on him."
      3. "(The paper is soft as cloth and smells of candle smoke.)"
    - PLACEHOLDER: the tampered line.
  - `old_faith_crypt_1`
    - hand `maren`, title "Old Faith crypt (1)", unlock `act1.crypt1_copied`, heading "Copied by rubbing".
    - text:
      1. "From the wall of the little crypt under the old shrine."
      2. "The Order's books read this mark as OBEY. I was taught it that way. But the stem is wrong for that."
      3. "It curls back into itself, the way their old word for an open hand does. It does not say obey."
      4. "It says LOVE."
      5. "More marks follow, worn away. I think this is the first word of something."
    - PLACEHOLDER: Key line word 1 = "Love".
  - `leak_1`
    - hand `leak`, title "", unlock `act1.j1_done`.
    - text:
      1. "STAY STAY STAY STAY STAY STAY"
      2. "STAY STAY STAY STAY"
      3. "STAY STAY"
      4. "STAY"
- **Saves:**
  - `SAVE_VERSION` stays 1. Everything above is just new keys in the existing `flags`, `items` and `journal` dictionaries.
  - Old saves lack them, and every reader must treat "missing" as false or empty.
  - Mirror positions missing → the start layout.
  - Both crow instances share `crow_id = "act1_crow"`, so the repeat line keeps cycling across the two spots.

### 5.6 Puzzle logic (pure scripts, testable without scenes)

- **Portrait riddle** (`scripts/puzzles/portrait_riddle.gd`, A). `const LOST := 3`.
  - Each portrait Interactable plays `a1_gallery_portrait_<n>`, whose last line is the choice "Look behind the frame?" `[Look behind | Leave it]`.
  - On "look":
    - **n == 3:** play `a1_gallery_behind_right`, `add_item("library_key")`, set `act1.portrait_solved`, then `await JournalCue.caldris_page(tree, "act1.caldris_page_1")`.
    - **Any other n:** play `a1_gallery_behind_wrong`. Nothing else changes.
  - After the puzzle is solved, P3 plays `a1_gallery_portrait_3_after`.
  - **Traits** (spelled out in the lines and drawn on the placeholders):

| # | Hair | Eyes | Holds | Who |
|---|---|---|---|---|
| P1 | black | grey | candle | Odile |
| P2 | white | gold | book | Aldric |
| P3 | red | grey | bird on wrist | **the lost heir (Ysolde)** |
| P4 | black | green | bird on shoulder | Corvin |
| P5 | red | gold | candle stub | Briar |

  - **Deduction:**
    - The register names four heirs: Odile, Aldric, Corvin and Briar.
    - Letter 1 says Odile and Briar both carried the candle, so they are P1 and P5.
    - Letter 2 says Aldric always has his books, so he is P2. Corvin keeps a jackdaw and has green eyes, so he is P4, not P3, which also has a bird.
    - The schoolroom carving "Y. and a little bird" confirms it: P3 is the heir the Order erased.
- **Library rhyme** (`scripts/puzzles/library_shelves.gd`, A). `const ORDER := ["moon", "leaf", "sun"]`.
  - The shelf → book mapping is W = star, M = sun, E = moon.
  - A shelf plays `a1_lib_shelf_<w|m|e>`, ending in the choice "Pull the <x> book?" `[Pull it | Leave it]`.
  - Pulling appends the book to `act1.library_pulls`:
    - If the sequence so far is a prefix of `ORDER`: play `a1_lib_pull_1`, then `a1_lib_pull_2`.
    - When all three are in order: play `a1_lib_solved`, set `act1.library_solved` and run the shelf tween.
    - Otherwise: play `a1_lib_pull_wrong` and reset the pulls to "".
  - The shelf being locked until the door opens is not needed, since the room itself is locked.
- **Mirror puzzle** (`scripts/puzzles/mirror_logic.gd`, B, no class_name; `mirror_piece.gd` for the scene side).
  - **Grid.** 7×4 slots, `x` 0–6 and `y` 0–3, with `y = 0` next to the altar.
    - In **both** rooms, slot (x, y) is the walk cell `(6 + x, 7 + y)`, i.e. its centre is at px `(104 + 16x, 120 + 16y)`.
    - State is kept in **shrine coordinates**. The chapel shows a piece at chapel slot `(6 - x, y)`.
  - **Pieces:**

| Piece | Weight | Start (shrine) | Target (shrine) |
|---|---|---|---|
| `candle` | light | (2,3) | (1,0) |
| `banner` | light | (4,2) | (5,0) |
| `table` | heavy | (3,2) | (3,0) |

  - **Blocked slots** (union of both rooms, in shrine coordinates): `(3,1)` (fallen stone, shrine) plus `(1,2)` and `(5,2)` (pews at chapel slots (5,2) and (1,2)).
  - **Move rule.** `push(piece, dir_shrine) -> bool`. It fails if the target is outside the grid, blocked, or occupied by another piece.
    - In the shrine, `dir_shrine` is the player's facing.
    - In the chapel, the x of the facing is negated.
    - A light piece is pushed by Maren interacting with it; the direction is her facing.
    - A heavy piece cannot be pushed by her (`a1_mirror_heavy`). It moves only through Edrin.
  - **Edrin's choices.** In the chapel (talk) or at the shrine grille (after `act1.chase_done`), the first choice is `[Move the stone table | Put everything back | Never mind]`. Moving then offers `[Left | Right | Toward the altar | Away from the altar]`. These are chapel directions; the logic converts them.
    - Results: `a1_edrin_push_ok` / `a1_edrin_push_blocked`.
    - "Put everything back" resets all three pieces to the start: `a1_edrin_reset`.
  - **Win.** When every piece is on its target: set `act1.mirror_solved` and play `a1_shrine_solved` (in the shrine) or `a1_chapel_solved_far` (in the chapel). Swap the altar, fade in the stair.
  - **Solution** (verified by hand; the test must replay it), in shrine directions:
    1. candle N, N, N, W
    2. banner N, N, E
    3. table (Edrin) W, N, N, E — in chapel words: Right, Toward the altar, Toward the altar, Left.
    - The catch: the table must go last, because the banner's final east push needs Maren standing on (3,0). The stone at (3,1) forces the table to go round. The candle and banner can be done in either order.
  - The first time any twin moves, Maren gets `a1_mirror_twin_first` ("through the grille, something in the other room scrapes too").
  - Pieces tween 0.15 s per slot. Their StaticBody follows, so walls of pieces really block Maren.

### 5.7 The crypt ending (chunk B, using A's APIs)

After `a1_crypt_rubbing`, the crypt script runs:
1. Set `act1.crypt1_copied`.
2. Play `a1_crypt_maren_reads`.
3. Play `a1_crypt_check` (Maren: "I should check I copied it right.").
4. `await main.play_journal_scare("childhood_shadow_dog", "leak_1")`.
5. Set `act1.j1_done`.
6. Play `a1_crypt_after`.
7. Set `act1.done`.
8. `await main.end_chapter("a1_card_end")`, which returns to the title.

`main` is `get_tree().get_first_node_in_group("area_manager")`.

### 5.8 Chase changes (chunk B)

- `sealed_cabinet.gd`: add `@export var warning_conversation_id := "cabinet_warning"` and `@export var open_conversation_id := "cabinet_open"`. The vestry sets them to `a1_vestry_cabinet_warn` and `a1_vestry_cabinet_open`. The defaults keep `manor_room` working.
- `chase_controller.gd`: add `@export var escaped_conversation_id := "door_holds"` (the vestry uses `a1_vestry_escaped`), and `signal escaped` (the vestry sets `act1.chase_done` on it).
- `chase_screen.gd`:
  - "Maren was caught." / "Press E to try again" come from `Dialogue.text_of("a1_chase_caught")` / `"a1_chase_retry"`, with today's strings as the fallback.
  - **Retry no longer calls `reload_current_scene()`**, which would restart the whole game from main.tscn. If an `area_manager` exists, it calls `enter_directly(current_id, "from_hall")`, using a new `@export var retry_spawn := "from_hall"` on the kit. Otherwise it reloads as before, for manor_room's test scene.

### 5.9 Main changes (chunk A)

`AREAS` gains all twelve ids from 2.0, pointing at `res://scenes/areas/act1/<id without "act1_">.tscn`. For example, `"act1_vestry": "res://scenes/areas/act1/vestry.tscn"`. The files are `passage`, `gallery`, `study`, `schoolroom`, `library`, `library_annex`, `bound_nook`, `lower_hall`, `chapel`, `vestry`, `shrine` and `crypt1` (`.tscn`). `START_AREA` stays `"gate"`.

### 5.10 Dialogue keys and the texts that must be exact

Flavor keys not listed may be written by the implementer, in the creative-direction tone. Puzzle lines must be used exactly.

**act1_system.json (A)**

| Key | Speaker | Text |
|---|---|---|
| `a1_sys_item_lesson` | "" | "(To use something Maren carries, face the place you mean to use it, open the menu, and choose it under Items.)" |
| `a1_sys_wrong_item` | "" | "That doesn't fit here." |
| `a1_sys_nothing` | "" | "There's nothing here to use that on." |
| `a1_sys_journal_moved_1` | Maren | "Did my journal just move?" |
| `a1_sys_journal_moved_2` | Maren | "The journal..." (for later acts) |
| `a1_card_start` | | "Act One\nThe Manor" |
| `a1_card_end` | | "End of Act One" |
| `a1_crow_first` | Crow | "You found the way out. I knew you would." / "I'll keep this moment, if you like." |
| `a1_crow_repeat_1..3` | Crow | Short, tender, never explains saving |

`prologue_card_end` ("End of the prologue") goes into `data/dialogue.json`.

**act1_upper.json (A), puzzle-critical lines**

- `a1_gallery_plaque`:
  - "THE HEIRS OF LICHKIN, WHO KEPT THE LIGHT IN THIS HOUSE."
  - "The names under the frames have been polished away. Someone was very thorough."
- `a1_gallery_register`:
  - "The Order's Register of Heirs. Four names, in four different hands:"
  - "Odile. Aldric. Corvin. Briar."
  - "There are five portraits."
- `a1_gallery_portrait_1` … `_5`: one line each, then the shared choice line.

| Key | Text |
|---|---|
| `_1` | "A girl with black hair and grey eyes, holding a lit candle in both hands." |
| `_2` | "A boy with white hair and gold eyes. He holds a closed book against his chest." |
| `_3` | "A girl with red hair and grey eyes. A small bird sits on her wrist." |
| `_4` | "A boy with black hair and green eyes. A small bird sits on his shoulder." |
| `_5` | "A girl with red hair and gold eyes, holding a candle burned down to a stub." |

  - The choice line: `{"choices":[{"text":"Look behind the frame","value":"look"},{"text":"Leave it","value":"leave"}]}`.
- `a1_gallery_behind_right`:
  - "Behind the frame, a key hangs on a faded ribbon. A name is scratched into the wood: Ysolde."
  - "Nobody wrote her in the Register."
- `a1_gallery_behind_wrong`: "Only dust and the back of the canvas. The painted eyes seem to follow her hand."
- `a1_gallery_portrait_3_after`: "The girl with the bird hangs facing the wall now. It seems kinder than the alternative."
- `a1_study_letter`:
  - "An unsent letter on the desk, in a steward's careful hand:"
  - "\"Mistress Odile and young Briar both bore the candle at their Rites, as is proper. I have had both portraits cleaned.\""
  - "\"The other one I have not touched. I was told not to.\""
- `a1_school_primer`:
  - "A tutor's letter, folded into a primer:"
  - "\"Aldric will not lift his eyes from his books. Corvin keeps a jackdaw in his sleeve, and the Order allows it,\""
  - "\"since his eyes are green as the chapel glass, and the Prior calls that a blessing.\""
- `a1_school_desk_carving`: "Scratched small into the desk: Y. and a little bird with its wings out."
- `a1_lib_shelf_w`: "Order commentaries in brown leather. Among them, one deep-blue spine stamped with a gold star." Then the choice "Pull the star book" / "Leave it".
- `a1_lib_shelf_m`: "...one red spine with a gold sun." Same choice form.
- `a1_lib_shelf_e`: "...one black spine with a small white moon." Same choice form.
- `a1_lib_pull_1`: "The book tips forward and stays there. Something clicks inside the wall."
- `a1_lib_pull_2`: "Another click, deeper in."
- `a1_lib_pull_wrong`: "The books slide back into line on their own, all of them at once."
- `a1_lib_solved`: "The third click is loud. The east bookcase rolls aside on hidden wheels." / "Behind it, a narrow stair goes down."
- `a1_annex_bookmark`: "A faded silk bookmark. Three shapes are stitched down it, top to bottom:" / "a pale crescent, a gold star, and something round and red."
- `a1_annex_case`: "One book on this case sticks out a finger's width further than the rest. The whole case sits a little crooked." Then the choice "Push the case" / "Leave it".
- `a1_annex_case_push`: "It rolls aside far more easily than it should. There is a low space behind it."
- `a1_nook_lantern`: "An iron lantern with the Order's sun on its little door. Something inside glows, and the glow shrinks away from her." Then the choice "Open the little door" / "Leave it".
- `a1_nook_free`:
  - "The latch is stiff, and then it isn't."
  - "Something small and bright tumbles out, round as a dumpling, with far too many ears."
  - "It presses a folded scrap of paper into her hand, and is gone into the stones."
  - Maren: "Go on. Before anyone sees."
- Passage lines: `a1_passage_arrive`, `a1_passage_key`, `a1_passage_door`, `a1_passage_door_open`, as described in 2.1.

**act1_lower.json (B), puzzle- and story-critical lines**

- `a1_edrin_chapel_first`:
  - Edrin: "Sister? I-- The door was locked. I locked it, so you could rest. It isn't safe here at night."
  - Maren: "Another way opened."
  - Edrin: "...Then the Light wanted you up. I'll stay close. Call if you need hands."
  - It sets `act1.met_edrin_chapel`.
- `a1_edrin_shrine_hint` (Edrin talk before `act1.chase_done`): "The old shrine? It's behind the vestry wall. The Order nailed it shut before I was born. Please leave it be."
- `a1_edrin_choose`: the two choice lines from 5.6. It needs `act1.chase_done`; before that, Edrin plays `a1_edrin_shrine_hint`.
- `a1_edrin_push_ok`: "Edrin sets his shoulder to the stone table. It grinds one step."
- `a1_edrin_push_blocked`: Edrin: "It won't go that way, Sister. Something's in the way."
- `a1_edrin_reset`: "Edrin puts everything back where the Order wants it. He looks relieved."
- `a1_shrine_grille`:
  - "A small iron grille, low in the wall. Through it: candlelight, and the chapel."
  - Edrin (first time): "Sister? Is that you? Where are you?"
  - Then the same choices.
- `a1_mirror_heavy`: "Too heavy. It would take two strong arms. Edrin's, perhaps."
- `a1_mirror_blocked`: "It won't go any further that way."
- `a1_mirror_twin_first`: "Through the grille, something in the other room scrapes across the floor at the same moment."
- `a1_shrine_solved`:
  - "The last piece settles on its mark. The dust lifts off the altar all at once, as if blown."
  - "Under it is green stone, carved by no Order hand."
  - "Beside the altar, the wall opens on a stair going down."
- `a1_chapel_solved_far`: "Far off, through the wall, stone grinds on stone. Edrin stops praying."
- `a1_chapel_after` (Edrin after the solve): "The chapel looks... wrong now. I'll set it right in the morning. Don't tell the Prior."
- `a1_vestry_nailed`: "A low door, nailed shut. The nails are newer than the door. A chain runs through its ring."
- `a1_vestry_cabinet_warn`:
  - "A reliquary, chained. The chain runs on, through the ring of the nailed door beside it."
  - "The chain is warm. Something inside shifts its weight."
- `a1_vestry_cabinet_open`: "She lifts the chain off its hook."
- `a1_vestry_escaped`: "Behind her the opening grinds half shut. Whatever it was does not follow. Not here."
- `a1_chase_caught`: "Maren was caught."
- `a1_chase_retry`: "Press E to try again"
- `a1_vestry_charcoal`: "A stick of charcoal, for marking the candle tallies. She takes it."
- `a1_crypt_carving`: "Marks cut deep into the stone, worn soft. Too faint to read by one candle." / "A rubbing would bring them up."
- `a1_crypt_rubbing`: "She lays a page over the stone and rubs the charcoal across it." / "The marks come up black and clear. She copies them into her journal, slowly."
- `a1_crypt_maren_reads`: Maren: "Obey. That's how the Order reads it." / Maren: "...No. It doesn't say obey."
- `a1_crypt_check`: Maren: "I should check I copied it right."
- `a1_crypt_after`: "The book has shut itself. The cover is cold." / Maren: "..."
- `a1_lh_grounds_door`: "The door to the grounds. Barred from the outside. Not yet."

---

## 6. Chunks

**The rule:** each file below belongs to exactly one chunk. A chunk never edits a file owned by the other. Shared things (flags, keys, APIs, area ids) are only what section 5 freezes.

### Chunk A: systems, the prologue hook, the upper floor

**Files owned (edit or create):**

- **Core and UI:**
  - `scripts/main.gd`, `scenes/main.tscn`, `project.godot` (no change expected)
  - `scripts/ui/dialogue_box.gd`
  - `scripts/ui/items_page.gd`, `scripts/ui/game_menu.gd`
  - `scripts/ui/journal_book.gd`, `scripts/ui/journal_art.gd`, `scripts/ui/journal_list.gd`
  - `scripts/core/journal_db.gd`, `scripts/core/item_db.gd`
  - `scripts/player/player.gd`, `scenes/player/player.tscn`
- **New scripts:**
  - `scripts/interaction/item_spot.gd`, `scripts/interaction/pickup.gd`
  - `scripts/core/sfx.gd`, `scripts/ui/journal_cue.gd`
  - `scripts/puzzles/portrait_riddle.gd`, `scripts/puzzles/library_shelves.gd`
  - `scripts/tools/make_act1_props.gd`, and `assets/act1/upper/*`
- **Data:**
  - `data/dialogue.json`
  - `data/dialogue/act1_system.json`, `data/dialogue/act1_upper.json`
  - `data/items.json`, `data/journal.json`
- **Prologue:**
  - `scripts/areas/prologue/maren_room.gd`, `scenes/areas/prologue/maren_room.tscn`
  - `scenes/areas/prologue/entrance_hall.tscn` (door fixes, below)
- **Rooms:** `scenes/areas/act1/{passage,gallery,study,schoolroom,library,library_annex,bound_nook}.tscn` and `scripts/areas/act1/{same}.gd`
- **Tests:**
  - updated: `tests/test_dialogue_choices.gd`, `tests/test_game_menu.gd`, `tests/test_journal_book.gd`, `tests/test_journal_state.gd`, `tests/test_inventory.gd`, `tests/test_maren_room.gd`, `tests/test_prologue_gate_hall.gd`, `tests/test_save_system.gd`
  - new: `tests/test_item_use.gd`, `tests/test_journal_cue.gd`, `tests/test_journal_hands.gd`, `tests/test_portrait_riddle.gd`, `tests/test_library_rhyme.gd`, `tests/test_act1_upper_layouts.gd`, `tests/test_prologue_to_act1.gd`
- **Docs:** `docs/godot.md` (lists **all** new tests, B's included, by the names below), `docs/save-system.md`

**Steps:**

- **A1. Dialogue loader** (5.1): EXTRA_FILES, merging, `text_of`. Extend `test_dialogue_choices.gd`:
  - C16: no duplicate ids across files; every key in an `act1_*` file starts with `a1_`.
  - C17: every `text` ≤ 110 characters, as a headless guard. C15 keeps measuring real line counts in the windowed run.
- **A2. Item use** (5.2): `item_spot.gd`, `pickup.gd`, `player.use_item` and `show_exclaim`, the item_chosen relay in items_page/game_menu/main. `test_item_use.gd`:
  - accept, wrong, nothing, consume;
  - `done_flag` stops repeats;
  - the lesson plays exactly once across two pickups.
- **A3. Journal** (5.3): hands, `sfx.gd`, `journal_cue.gd`, `play_scare` in book/menu/main. `test_journal_cue.gd` checks the order: rustle requested → bubble shown → flag set → line id played; the player is frozen during and free after. `test_journal_hands.gd`:
  - every hand returns a style;
  - the caldris font differs from the body font;
  - pagination with the caldris hand fits;
  - an untitled entry renders.
- **A4. Chapter cards and the prologue hook** (5.4). Plus the door fixes:
  - **(a)** Maren's room: replace the brown placeholder door at the bottom with a real door in the **north** wall face. Use the closed door `Rect2(448,975,32,49)` on a free column, moving a wall piece if needed. Move the locked-door Interactable and Edrin's exit route there. Update `test_maren_room.gd`.
  - **(b)** Entrance hall: remove the `FrontDoorLeaf` ColorRect. The front entrance at the hall's south end becomes a proper south opening (a blank bottom-cap tile, a threshold, the Exit back to the gate) per 2.0. Update `test_prologue_gate_hall.gd`.
  - `test_prologue_to_act1.gd`: solving the candles and walking into the passage shows `a1_card_start`, then Maren is in `act1_passage` at `from_mirror`.
- **A5. Data** (5.5, 5.10): items, journal entries (all four), act1_system.json.
- **A6. Props tool:** `make_act1_props.gd`, run headless, and commit the PNGs.
- **A7. Rooms 2.1–2.7**, the puzzle scripts and act1_upper.json. **This waits for B1** (the derived furniture PNGs). Tests:
  - `test_portrait_riddle.gd`: only P3 gives the key; wrong guesses change nothing; the Caldris flag and entry unlock after the right guess; P3 shows its back after a reload from flags.
  - `test_library_rhyme.gd`: the moon/leaf/sun order solves it; any wrong pull resets; the progress string survives a `to_dict`/`from_dict` round trip.
  - `test_act1_upper_layouts.gd` (below).
- **A8. Docs:**
  - `docs/godot.md` test list, all 14 new test files.
  - `docs/save-system.md`: the flags, items and entries from 5.5, the string-encoded mirror positions, and the shared crow id.

### Chunk B: art pipeline, the gate fix, the lower floor

**Files owned (edit or create):**

- **Art:**
  - `scripts/tools/make_furniture_derived.gd`, and all of `assets/furniture_derived/*` (new and existing)
  - `scripts/tools/make_crypt_carving.gd`, and `assets/act1/lower/*`
- **Gate:** `scenes/areas/prologue/gate.tscn`, `scripts/world/tree_border.gd`
- **Chase:** `scripts/chase/chase_controller.gd`, `scripts/chase/chaser.gd`, `scripts/chase/chase_screen.gd`, `scripts/chase/sealed_cabinet.gd`, `scenes/chase/chase_kit.tscn`
- **New scripts:** `scripts/puzzles/mirror_logic.gd`, `scripts/puzzles/mirror_piece.gd`
- **Rooms:** `scenes/areas/act1/{lower_hall,chapel,vestry,shrine,crypt1}.tscn` and `scripts/areas/act1/{same}.gd`
- **Data:** `data/dialogue/act1_lower.json`
- **Tests:**
  - updated: `tests/test_area_framing.gd`, `tests/test_chaser_pathing.gd` (if the chaser changes)
  - new: `tests/test_gate_layering.gd`, `tests/test_mirror_puzzle.gd`, `tests/test_act1_chase.gd`, `tests/test_act1_lower_layouts.gd`, `tests/test_crypt1_end.gd`
- **Docs:** `docs/furnishing-rooms.md`, `NOTICE.md`

**Steps:**

- **B1. Furniture pipeline — do this first**, because A7 waits on it.
  - Re-measure the "eye" regions in 3.2 with an alpha bounding-box scan.
  - Add the sheets, pieces and the `neutral` and `noble` treatments.
  - Run `<godot> --path . --headless --script scripts/tools/make_furniture_derived.gd`.
  - Screenshot a contact sheet (all pieces next to Maren's 48×48 frame) and fix the colours.
  - Commit the PNGs and tell A.
- **B2. Gate fix** (4.2, 4.3), plus `test_gate_layering.gd`:
  - `TreeBorder.z_index == 0` and y-sorted; the `Undergrowth` is y-sorted;
  - `Facade.z_index == 0`, `Facade.position.y == 352`;
  - no `FootShadow`, `BaseShadow*` or `ParapetShadow*` nodes remain;
  - every flipped facade piece has an east shadow polygon;
  - a tree whose feet are below y 352 and which overlaps the facade's x range has a larger sort y than the facade.
  - Update `test_area_framing.gd` F6 if it checks z values.
  - Take windowed before and after screenshots.
- **B3. Chase changes** (5.8), plus `test_act1_chase.gd`:
  - with the cabinet ids set, the first interact warns and the second starts TELEGRAPH, then RUNNING;
  - `HallExit` is disabled while running;
  - escaping emits `escaped` and sets `act1.chase_done`;
  - retry calls the area manager instead of reloading;
  - the `manor_room` kit still uses its old ids.
- **B4. Mirror logic** (5.6), plus `test_mirror_puzzle.gd`:
  - start state; blocked slots;
  - chapel→shrine direction mirroring;
  - the heavy piece refuses Maren;
  - the full solution solves it, and the table-before-banner order dead-ends the banner;
  - reset;
  - the state round-trips through flags as `"x,y"` strings and through `to_dict`/`from_dict` with JSON.
- **B5. Rooms 2.8–2.12** and act1_lower.json. These use A's `pickup.gd`, `item_spot.gd`, `main.end_chapter` and `main.play_journal_scare` exactly as frozen. Until A2–A4 land, B tests with small stand-ins inside its own test files, never by editing A's files.
- **B6. Crypt carving tool**, plus `test_crypt1_end.gd`. It uses a stub area manager that records the calls: charcoal at the carving → `act1.crypt1_copied`, `play_journal_scare("childhood_shadow_dog","leak_1")`, `act1.j1_done`, `act1.done`, and `end_chapter("a1_card_end")`, in that order. With no charcoal → `a1_sys_wrong_item` or the examine line.
- **B7. Docs:**
  - `docs/furnishing-rooms.md`:
    - the layering convention (4.1);
    - the tile legend and wall/floor rule;
    - the door rule;
    - the Mad Father rules (3.1);
    - the new pieces and treatments;
    - the gate before/after.
  - `NOTICE.md`:
    - add the Nobles sheet, the Furniture Pack sheets (no licence file found for either: "confirm terms before release") and RPGFW rocks (its `license.txt`);
    - list the new derived files and their sources;
    - list the generated placeholders in `assets/act1/` as original work.

### What runs in parallel and what runs in order

```
A1 ─ A2 ─ A3 ─ A4 ─ A5 ─ A6 ──────────────┐
                                          ├─ A7 (upper rooms) ─ A8
B1 (furniture PNGs) ──────────────────────┘
B1 ─ B2 ─ B3 ─ B4 ─ B5 (lower rooms; full run needs A2–A4) ─ B6 ─ B7
Final: both chunks run every test, then one windowed play-through from the prologue's candle puzzle to "End of Act One".
```

### Shared test helpers (each chunk copies; neither imports the other's)

The `rect_cells`, `blocked_list`, `open_list` and `bodies_under` helpers and the `check()` style come from `tests/test_area_layouts.gd`. Each test prints `PASS`/`FAIL` and ends with `DONE fails=N`. Every test is a standalone `extends SceneTree` script that preloads what it tests.

**The layout tests** (`test_act1_upper_layouts.gd`, A; `test_act1_lower_layouts.gd`, B) check, for each of their rooms:
- `rows` width × 32 == `area_size.x`, and height × 32 == `area_size.y`;
- wall characters appear only in rows 0–2, the side columns and the last row (5.1 rule);
- all four corners are present;
- every door sprite's bottom is at y 96 and its x is a tile centre;
- every Exit's `target_area` is in `AREAS`, and its `target_spawn` exists in that scene;
- every spawn cell is open; every open door's cell is open, and every locked door's cell is blocked until unlocked;
- every Interactable's `conversation_id` (and, where set, `repeat_conversation_id` and the ItemSpot ids) exists in the merged Dialogue data;
- no Sprite2D in the room has a `scale` other than (1,1);
- a path of open cells joins every spawn to every Exit and every interactable's front cell, using a BFS over `open_list`.

---

## 7. Risks, open questions, reviewer checklist

### Risks

- **Licences.**
  - The Nobles sheet, the Furniture Pack, the Gothic sheet, Cats and Peacock have no licence files.
  - The Act 1 rooms lean on Nobles, the Furniture Pack and Gothic.
  - This is fine for development, but it is a real blocker for any public release. NOTICE.md must say so (B7).
- **Chase retry restarted the whole game.** `chase_screen.gd` calls `reload_current_scene()`, which inside main.tscn would throw the player back to the title. It is fixed in 5.8 and must be tested.
- **The 3-line limit can't be measured headless.** C15 skips in headless runs. Run `test_dialogue_choices.gd` once **windowed** (no `--headless`) after writing lines; C17's 110-character guard catches most problems early.
- **JSON turns numbers into floats.** That is why mirror positions and library progress are strings (5.5). Read every new flag with `str()` or `bool` casts.
- **Prop colliders.** The usual 16×16 collider at the feet is too small for wide pieces. The chase and the mirror puzzle need real footprints (2.0). A wrong collider makes the chase trivial or the puzzle unsolvable.
- **The Facade shift at the gate** moves every child's y by −352. If a child is a polygon with absolute points, its points must shift too, not just its position. Check `Cathedral` (Polygon2D) and the ColorRects.
- **Widened shadow regions** can pull in neighbouring art from the shadow sheet. B2 must crop and check each one.
- **Edrin's directions are mirrored**, which may confuse players. The chapel-word choices ("Left/Right") are relative to how the chapel looks on screen. Keep them consistent, and let Edrin's reset always be available.
- **Brute-forcing the portraits.** Looking behind all five frames solves the riddle with no thinking. It is accepted for the first version, as an open question below.
- **Pagination with a slanted font.** The slant may overhang the right margin by 1–2 px; inset the caldris text 2 px.
- **tile_painter** paints only when the layer has no saved cells. Do not save scenes from the editor with painted cells, or the `rows` in this plan stop being the source of truth.

### Open questions for the owner

1. Are the heir names (Odile, Aldric, Corvin, Briar, and the lost **Ysolde**) and the "she was erased for loving the shadow" hint all right as placeholders?
2. Should a wrong portrait guess cost something (a candle goes out, a scare line), or stay harmless as planned?
3. Doors: back walls get real doors, and south walls get open doorways, as in Mad Father. This means Maren's room door moves to her back wall, and the entrance hall's front door becomes an opening. Is that all right?
4. The Bound's look ("round as a dumpling, far too many ears") and its glow placeholder: should it be drawn properly before Act 1 counts as finished?
5. Placeholder wordings: Spell verse (1), the crypt's "Obey → Love", the rhyme, and the leak's "STAY".
6. After "End of Act One", should the game go back to the title (as planned) or show a "to be continued" card first?
7. Should the cats and the peacock appear on the grounds in Act 2, given the Fragments-are-real-animals rule?
8. The rustle sound is now the owner-supplied page_rustle.mp3 (licence to confirm, see NOTICE.md).

### Reviewer checklist

- [ ] No `class_name` in any new script. Every test is standalone and preloads what it tests.
- [ ] `SAVE_VERSION` is still 1. Loading an old prologue save still works, and an Act 1 save loads into the right room with puzzle state intact.
- [ ] All 12 Act 1 ids are in `AREAS`. `START_AREA` is still `"gate"`.
- [ ] No Sprite2D has a scale other than (1,1). Every new furniture piece comes from `make_furniture_derived.gd` (or the act1 tools).
- [ ] No ColorRect doors. Every north door's bottom sits on y 96, and every south exit is an opening.
- [ ] Wall tiles are never used as floor, and floor tiles never as wall (layout tests).
- [ ] Every room follows the 4.1 layers. Shadows are on the floor, falling right and down.
- [ ] Gate: trees in front of the castle draw over it, there are no flat shadow bands, and shadows fall east.
- [ ] Every Act 1 line is in `data/dialogue/act1_*.json` with an `a1_` key. Journal pages are in `data/journal.json`. There are no duplicate ids.
- [ ] A windowed `test_dialogue_choices.gd` passes C15 (≤ 3 lines).
- [ ] First pickup → the lesson line plays exactly once. Wrong item → "That doesn't fit here." Nothing in front → "There's nothing here to use that on."
- [ ] The Caldris page cue: rustle, then "!" over Maren, then "Did my journal just move?". The page shows in the slanted violet hand.
- [ ] The library can be solved from the bookmark alone (fair play) and from the journal alone.
- [ ] The mirror puzzle can be solved with the 5.6 sequence; it can dead-end and be reset by Edrin; the chapel visibly changes afterwards.
- [ ] The chase starts only after the player's second interaction with the reliquary. Caught → retry at the vestry entrance (not the title). Escape → shrine.
- [ ] The optional Bound gives "Spell verse (1)" in the pasted-paper look.
- [ ] Crypt → "Old Faith crypt (1)" → J1 (Shadow Dog page turns red, "STAY", the book slams) → "End of Act One". The Shadow Dog page reads normally afterwards, and the leak page exists.
- [ ] Rooms change on return as listed in section 1.
- [ ] `docs/godot.md` lists all new tests. `docs/save-system.md`, `docs/furnishing-rooms.md` and `NOTICE.md` are updated.
- [ ] Windowed screenshots of every Act 1 room and the gate, compared against the Mad Father rules in 3.1.
