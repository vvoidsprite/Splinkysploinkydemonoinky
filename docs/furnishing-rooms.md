# Furnishing rooms and building maps

Where to look for art when you build or furnish a map:

- `assets/ALL FURNITURE ASSETS/`: every furniture asset the owner has added (GothicFurnitureSprites48x48, House Objects 1 Revised, furniturefornobles_mv_mz, and the Furniture Pack with its individual `furnitureN.png` files and sheets).
- `assets/RPG_Buildings_CASTLE_v1.0/`: castle tiles, interiors, decoratives and animated torches and lights.
- Other asset folders may be searched too whenever something fits (for example the forest pack for outdoors).

Rules the owner set:

- Furnish with the pieces that fit best aesthetically: dark, worn, gothic manor, matching the room's purpose and the pixel scale of the characters (48x48 character frames).
- Place things where they make sense. Never scatter props at random: windows belong on outer walls of rooms, not in the middle of a narrow vertical hall; beds, wardrobes and shelves stand against walls; rugs sit in open floor; nothing blocks doors or the walkable path.
- Keep corners and walls neat (see the mitred corner pieces in `assets/castle_wall_corners.png`).

Licences: see `NOTICE.md`. `House Objects 1 Revised.png` is by Janna, CC0.

Scale and recolouring: Maren is about 25 px tall, so House Objects pieces are used at 0.75x and Gothic pieces at 0.5x. Pieces are cut, recoloured to the warm dark wood and resized (nearest-neighbour) by `scripts/tools/make_furniture_derived.gd` into `assets/furniture_derived/`; add new pieces to its `PIECES` list and rerun it (then reimport) instead of scaling sprites in a scene.

## Layering convention (every room)

From back to front: `Tiles`, `Floor` and `WallDecor` sit at z -1 (flat things: floor marks, runners, prop shadows, doors, windows, banners, torches). `Props` is y-sorted at z 0, so Maren walks in front of or behind furniture by her feet. `Overhead` is z 1 (chandeliers) and `Glows` is z 2 (additive light). Furniture is a StaticBody2D whose feet are at its origin (`centered = false`, `offset = (-w/2, -h)`) with a collider covering its real footprint; its soft shadow goes in `Floor`, 2 to 3 px right and down, because light comes from the upper left. Never set `scale` on a sprite in a scene.

## Tiles: walls and floors

The tile legend lives in each room's `Tiles` node (`^ b B L R _` are wall pieces; `. g i m n q` are floors; a space is black void). Wall pieces never go in floor rows and floor pieces never in the wall rows or the bottom cap. This is tested (`tests/test_act1_lower_layouts.gd`). The four corners are the mitred sprites from `assets/castle_wall_corners.png`.

## Doors

Doors are real sprites, set into the wall, and only in the back (north) wall face: a closed door is `castle_interriors.png` `Rect2(x, 975, 32, 49)` and the open doorway `Rect2(x, 1039, 32, 49)`, centred on a tile column with the bottom edge on the floor line (y 96). The two cells under the door are left out of the wall collider and hold the Exit, so walking up into the door goes through it. A locked door adds a blocker on those cells. South exits are not doors: they are one blank tile in the bottom cap, a thin threshold strip and an Exit just inside. No coloured-rectangle doors.

## The Mad Father look (what to imitate)

Reference screenshots are in `asset refereces/`. Rooms are small and tightly furnished, walls are dark brick with a strong baseboard line, doors are in the back wall, floors are one worn stone or wood tile, light is warm pools from torches and candles over a cool dark tone, and shadows fall to one side. Furniture hugs the walls and leaves one clear route.

## New furniture pieces and treatments

`make_furniture_derived.gd` now also cuts the Act 1 pieces from the nobles sheet (`furniturefornobles_mv_mz.png`), the Furniture Pack sheets (furniture, furniture-2, shrines-altars) and the RPGFW rocks. Treatments: `neutral` (grey-brown stone ramp, red, gold and teal kept; for the Old Faith pieces), `noble` (the sheet's pink recoloured to the room wood and baked black shadow pixels removed) and `noble_keep` (shadow removal only). Re-run it after adding pieces, then `--import`.

## The gate

The forest and the castle now share the world layer and are sorted by their feet, so trees in front of the castle draw over it. The castle's flat shadow bands were removed; the east-side pieces carry a soft shadow strip to the east (`Facade/Shadows`). `tests/test_gate_layering.gd` guards this. A cat sits on the grass left of the path.

## Act 1 lower rooms

`scripts/tools/build_act1_lower_rooms.gd` regenerates the lower hall, chapel, vestry, shrine and crypt scenes from numbers in `docs/plans/act1-first-version.md`; change that script, not the scenes.
