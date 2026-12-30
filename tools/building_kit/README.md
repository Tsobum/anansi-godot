# Building kit

One layout file per building and tier makes its three game versions. A separate Godot project, left out of the game (`.gdignore`).

    GODOT=/path/to/godot tools/build.sh tower_1        # add the plot width in tiles for larger ones: tools/build.sh inn_2 2

This bakes `out/<name>_near|mid|far.res`, takes pictures of them (`out/*.png`) and copies them to `assets/buildings`. It stops when a part leaves the plot.

- `buildings/<id>_<tier>.gd`: the layout. `lod` 0 = near, 1 = mid, 2 = far (plain shapes, under 80 triangles). 8 kit units = 1 tile, +Z is the front, walls start at `DEEP` because the land is not flat.
- `kit/building_kit.gd`: general parts. `kit/tower_parts.gd`: poles, blocks, buttresses, doors, torches, and the picture cells of the "extras" layer.
- `assets/buildings/surfaces.png` is the one texture sheet for all buildings: 5 x 9 layers of 512 px. `tools/make_tower_layer.py` draws layer 19 (thatch, timber walls, rubble, banner, shields...), `tools/make_farm_layers.py` layers 20 to 22 (soil, ploughed soil, crops and fences); each leaves the others alone. `tools/make_bath_layers.py` draws 23 and 24 (teal tiles; marble, gold, curtains). The sheet is full: one more layer means a sixth row, and `slices/vertical=6` in all three `.import` files. After any change run `python3 tools/make_watercolour.py`: it paints the copy the game shows (`surfaces_wet.png`).
- Draw a picture on a flat face with `pic` or `on_wall`: "extras" when it has see-through parts, "solid" for walls (cheaper, and it hides what is behind it).
- Round and curved marble buildings: `kit/bath_parts.gd`.
- Half-timbered houses, workshops, forts and villas: `kit/hall_parts.gd` (`yard` for the ground outline, `pitched` roofs, `timbered` storeys, `merlons`, `crane`, racks and shields), cells from `tools/make_hall_layers.py`. Run order of the sheet scripts: make_tower_layer, make_farm_layers, make_bath_layers, make_tree_cells, make_hall_layers, make_arena_layers, make_market_layers, make_woods_layers, make_chapel_layers, make_riad_layers, make_cottage_layers, make_inn_layers, make_dock_layers, make_granary_layers, make_barracks_layers, make_mill_layers, make_watercolour.
- Houses in trees: `kit/tree_house_parts.gd` (trunks with moss, limbs with crowns, round decks, rope bridges, winding stairs, swept and round roofs). Crowns are leaves of kind 1, so they follow the seasons. The sheet has eight rows (`slices/vertical` in the import settings); half of layer 38 and all of layer 39 are free.
- Round arenas: `kit/arena_parts.gd` (`band` lays a picture around a ring, `ledge`, `sand`, `pennant`), cells from `tools/make_arena_layers.py`.
- Stalls, tents and carts: `kit/market_parts.gd` (`ridge_stall`, `lean_stall`, `point_tent`, `counter`, `cloth`; `at_place` turns and moves what was built around the origin), cells from `tools/make_market_layers.py`.
- Magic woods: `kit/woods_parts.gd` (`crystal`, `trilithon`, `old_oak`, `boulder`, `fern`, `little_falls`), cells from `tools/make_woods_layers.py`. Whatever is drawn in the top 128 rows of layer 32 shines by itself, softly by day and strongly at night.
- Shrines, churches and temples: `kit/chapel_parts.gd` (`ridged` roofs, `ribbed` domes, `drum`, `bell_cote`, `pier`, `flyer`, `pergola`, `fountain`), cells from `tools/make_chapel_layers.py`. The coloured glass of layer 33 is lit at night.
- Plastered houses with flat roofs: `kit/riad_parts.gd` (`cube` with a crest, `portal`, `court`, `star_fountain`, `palm`, `awning_at`, `arbour`, `garden_wall`), cells from `tools/make_riad_layers.py`.
- Cottages and round towers: `kit/cottage_parts.gd` (`chimney_stack`, `stone_stairs` around a tower, `border`, `plant`, `stone`), cells from `tools/make_cottage_layers.py`.
- Inns: `kit/inn_parts.gd` (`framed` timber storeys from a plan of letters, `slate_roof`, `dormer`, `strut`, `table_`, `logs`, `rail_`), cells from `tools/make_inn_layers.py`.
- Air docks: `kit/dock_parts.gd` (`airship`, `sky_ship`, `pier_`, `ring_deck`, `shaft`, `tent_`, `pile`, `wreck`, `vessel`), cells from `tools/make_dock_layers.py`.
- Granaries: `kit/granary_parts.gd` (`staddle`, `slope`, `mossy_patch`, `ladder_`, `basket_`), cells from `tools/make_granary_layers.py`. They have no ground: with `free = true` a model gets no plinth, its feet reach a tile deep, and parts placed with `on_land(1 to 4, ...)` follow the land in that quarter of the plot (`BuildingArt.spots`).
- Barracks: `kit/barracks_parts.gd` (`mason` rubble walls that go on under the land, `battlement`, `prop_`, `rimmed_roof`, `storey`, `flight`, `rack`, `target`, `flag_`), cells from `tools/make_barracks_layers.py`. Also without ground.
- Mills: `kit/mill_parts.gd` (`cone` round walls that grow narrower, `on_cone`, `sails`, `water_wheel`, `axle_pier`, `pool_`, `flume`, `pour`, `loft`, `clad`), cells from `tools/make_mill_layers.py` (layer 40, the first of the ninth row of the sheet). Sails and wheels turn in the shader: set `turning` around the part and add its middle to `game/shaders/turning.gdshaderinc`. The mages' university (3x3 tiles) uses `kit/school_parts.gd` and `tools/make_school_layers.py` (layer 41); its palace and dome keep their places through all tiers. Also without ground.
- Give a new model with a chimney, forge or warm pool its place in `game/smoke.gd`.
- `tools/check.sh OUT NAME:TILES:SIZE ...` bakes several models at once and shows each from four corners, for a quick look while designing.
- Terraced buildings (`kit/farm_parts.gd`): set `step` (1 = back and highest, to 4 = front) before placing parts; `bank` and `stairs` join two steps and grow with the slope. Build on flat land; `out/<name>_slope.png` shows the result on a hill. The shaders are copied from `game/shaders` by `build.sh`.
- Design every side, not only the one in the picture: the base follows the building's own outline (no filled-up square), and the back gets windows, doors, bands or plants. `out/<name>_near.png` and `_back.png` show it.
- Farms: override `half`, `front` and `bends` for the outline of the fields. Old trees with painted foliage (blossom, maple, pine): `kit/old_tree_parts.gd`, cells from `tools/make_tree_cells.py`. Other trees: `kit/tree_parts.gd`, green towards +Z and amber and teal towards -Z.
- `tools/around.gd` shows models from four corners: `tools/godot.sh phone around.gd OUT NAME:SIZE[:mid|far] ...`. Look at it before a model is called done.
- `source/` holds models of the older kit; `take_over` and `cut_floors` reshape them.
