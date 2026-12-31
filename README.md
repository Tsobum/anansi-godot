# Anansi (Godot build)

Godot **4.8** stable, GDScript, Compatibility renderer. Steam PC first. The earlier HTML game (separate repo `anansi`) stays the balance reference.

## Folders
- `data/v2/` - master data v2, a copy from the `anansi` repo (`tools/sync_data.sh`). Never edit by hand; the sheet is the source.
- `sim/` - rules only: no nodes, no drawing, runs headless. Same seed, same result.
- `game/` - scenes, drawing, input.
- `tests/` - GUT tests. `tools/test.sh` runs them (it fetches GUT the first time).
- `tools/sim_speed.gd` - CPU cost of the simulation. `tools/shots.sh <folder>` - screenshots.

## G3 game screen (`game/play.tscn`, the main scene)
Play it in a browser, phone included: https://tsobum.github.io/anansi-godot/
- `game/play.gd` runs a `Campaign` and turns taps, clicks and keys into its orders. The view only reads the rules.
- `game/town_view.gd` land, lanes, roads, fog, strongholds, buildings. `game/building_models.gd` has one simple 3D recipe per building, growing by tier; an artist's models can replace `mesh(id, tier, footprint)`.
- `game/crowd.gd` heroes with squads, raiders, bosses, shots, words. Sprite sheets (`assets/pix`) are shipped as plain WebP and unpacked when first needed.
- `game/ui/` `hud.gd` is the frame (upright phone or wide screen), `pages.gd` the panels, `look.gd` the theme, `wheel_disc.gd` the wheel.
- The map is 80x80, the strongholds in its corners; 32x32 is known in cycle 1 and the fog moves back 3 tiles a side in cycles 2 and 3 (`Campaign.known_tiles`). Raids come out of the fog.
- `tests/test_play.gd` plays the screen without a display. `tools/shots.sh <folder> [names]` takes screenshots.
- Not in yet: nights, art by an artist.

## G2 rules
- **Done:** heroes, gear numbers, the effect system, whole raids (wave, then boss), all 21 bosses, all classes and fighting buildings; and the game around them: gold and food, building and upgrading, the Tavern, jobs, training, workshops, quests, strongholds, loot, ranks, subclass and path picks, cycles.
- `sim/campaign.gd` is one game: `Campaign.new_game(data, seed)`, then `frame(dt)` and orders such as `build`, `upgrade`, `hire`, `assign`, `quests.send`. It keeps one `Raid` (`sim/raid.gd`) as its battlefield.
- The wheel's rules are in `sim/wheel.gd`. Still open: building levels between 1, 4 and 7. Cycle 10's last boss still fights like a Frost Giant.
- **Same as the HTML game (v0.14.k):** `tests/test_parity.gd` compares 280 heroes, 41 raids and 59 boss fights step by step; `tests/test_campaign.gd` replays 12 whole recorded games order by order. Record again with `tools/make_combat_fixture.js` and `tools/make_campaign_fixture.js`.
- **Numbers** come from `data/v2`. `data/html_parity.json` holds what the sheet has no place for (the raid recipe, prices of quest items) and the few values that still differ from the HTML game.
- **Effects** (`sim/effect.gd`): races, classes, jobs, gear, abilities and buildings all add bonuses the same way, written as data: `DEX+2; dodge+5%; damage+10%; immune:sleep`. Same kind adds, different kinds multiply. A recast refreshes and never stacks with itself. Race bonuses can't lift a new hero above the score cap.
  - Races: `Races` tab with `id`, `name`, `effects`. Used as soon as `data/v2/Races.json` exists.
  - Jobs and classes: an `effects` column in their tabs.
  - Abilities: the existing `buff=name:value:seconds`.
- `tools/raid_speed.gd` measures the cost of a step.

## G1 speed test (`game/spike.tscn`, from the menu)
100x100 3D map, 40 heroes, 300 units (or 480, every hero at the cap), 150 raiders and a boss that never run out.
- Wheel/pinch = zoom from realm to hero, drag = pan, right-drag or two-finger turn = rotate, WASD/QE.
- "Maze / open town" swaps the enemy rule: Skirmish maze, or Permanent beeline-and-raze with walls and automatic roads.
- "Run speed test" (top left, or T) plays 10 fixed views in about 70 seconds and shows fps per view; "Copy result" copies it.
- Headless machines: `Anansi.exe res://game/spike.tscn -- --bench --out=speed.json`.

`sim/stress_*.gd`, `game/spike*`, `figures.gd` and `speed_test.gd` are throwaway; `rng`, `master_data`, `flow_field`, `town`, `enemy_paths`, `auto_roads`, `terrain` and `squads` are meant to stay.
`tests/fixtures/html_flow.json` comes from the HTML game's own path code (`tools/make_flow_fixture.js`).
- Saving: `sim/save_game.gd` packs a Campaign into JSON; `game/play.gd` writes it once a tick and after every order, never during a raid. A new field in Campaign, Hero or Building that must survive goes into its lists there; `test_a_saved_game_goes_on_exactly_as_the_original` compares a copy with the original.
- Touch: after a two-finger gesture the last finger does nothing until it is lifted (`CameraRig.gesture`). Raids are shown at `RAID_PACE`; the rules don't know about it.
- Finished building models: `<id>_<tier>_near.res` and `_mid.res` in `assets/buildings` replace the simple model (`game/building_art.gd`); `_far.res` is optional, a very simple 3D shape for the realm view. They look right from every side (the camera turns), stay on their plot (1 tile = 1 unit) and share `surfaces.png`. Limits for the near version: about 500 triangles for a tower or house, about 1,000 for a farm, under 5,000 for a landmark. Done: `public_bath_1` to `_3`, `builders_hall_1` to `_3`, `fighter_house_1` to `_3`, `arena_1` to `_3`, `marketplace_1` to `_3`, `enchanted_woods_1` to `_3`, `temple_1` to `_3`, `cleric_house_1` to `_3`, `mage_house_1` to `_3`, `inn_1` to `_3`, `air_docks_1` to `_3`, `granary_1` to `_3`, `barracks_1` to `_3`, `magic_mill_1` to `_3`, `apothecary_1` to `_3`, `university_1` to `_3`, `scribery_1` to `_3`, `keep_1` to `_3`, `mine_1` to `_3`, `forge_1` to `_3`, `armory_1` to `_3`, `foresters_camp_1` to `_3`, `jeweler_1` to `_3`, `thief_house_1` to `_3`, `secret_garden_1` to `_3` (a tier without files keeps the look of the tier before), `tower_1` to `tower_3`, `farm_1` to `farm_3`, `tree_1` to `tree_3`, `wild_tree_1` to `_3`, `wild_pine_1`, `wild_maple_1`, `wild_blossom_1`, `wild_willow_1`, `wild_palm_1`, `wild_birch_1` (kinds, not tiers: `BuildingArt.TREES`). Menu > test town shows them, with a speed readout; `tools/shots.sh <folder> models models-back models-mid models-far houses houses-back houses-night houses-winter gardens gardens-back gardens-night gardens-autumn gardens-winter arenas arenas-back arenas-night arenas-winter markets markets-back markets-night markets-winter woods woods-back woods-night woods-autumn woods-winter temples temples-back temples-night temples-autumn temples-winter clerics clerics-back clerics-night clerics-autumn clerics-winter mages mages-back mages-night mages-autumn mages-winter inns inns-back inns-night inns-autumn inns-winter docks docks-back docks-night docks-autumn docks-winter scribes scribes-back scribes-night scribes-autumn scribes-winter (and the same five for granaries, barracks, mills, schools, keeps, mines, forges, armories) farms farms-back farms-mid farms-far` takes pictures.
- Hills: `TownView` makes them (looks only; the rules don't know about height). They stay under the fog plane (`FOG_Y`). A building stands at `TownView.base()` and gets a stone plinth where the land falls away below it. Farms are terraced instead: `BuildingArt.lay()` turns them downhill and gives the height of their four steps, which the `art_*` shaders apply, so one model fits every slope.
- Watercolour: `game/paint.gd` turns it on and off (button in the test town). `surfaces_wet.png` is the painted copy of the sheet (`tools/building_kit/tools/make_watercolour.py`, run it after any change to the sheet), `game/shaders/wash.gdshaderinc` lays washes over buildings, land and trees by place in the world, `ink.gdshader` outlines near models. `--dry` in the screenshot options shows the plain look.
- Seasons, day and night, rain, snow and fog: `game/weather.gd` (when and how strong; looks only, the same town has the same weather), `shaders/weather.gdshaderinc` (what it does to colours; shader globals in `project.godot`). Leaves are marked in the tree models (UV2.y = -1 leafy, -2 pine, -3 maple, -4 blossom) and change colour through the year. The menu turns day, night and weather off; the test town can hold season, hour and weather still. Screenshots: `--season=0..3 --clock=0..1 --sky=clear|rain|fog`.
- Chimney smoke, pool steam, light from a well and fireflies: `game/smoke.gd` lists the places for each finished model; one draw call for the town, faded out from afar.
- First 3D hero (plate armour), not used by the game yet, so `assets/characters` is hidden from the import: `tools/characters/paint.py` cuts the paint sheet from two reference pictures, `plate_hero.py` makes the model (Body, Head, Hair, Helmet, Sheath, Sword and Drawn as separate parts, each near, raid and far; show Sword on his back or Drawn in his hand), `look.gd` takes pictures of it. Shaders: `game/shaders/hero.gdshader`, and `hero_ink.gdshader` for the outline in close-up. `rig.py` holds the skeleton all heroes share, `moves.py` the movements in `hero_moves.glb`: `idle`, `walk` (feet hold the ground at 0.44 a second), `ready`, `strike_1` to `strike_3` (each starts and ends in `ready`). They come from the Universal Animation Library 1 and 2 by Quaternius (CC0), whose files are not in this repository. `template/hero_template.png` is the blank shared body from the front and back, to draw new heroes on; `template/hero_template_guide.png` shows where each part goes; `template.py` makes both from the skeleton. Second hero: `cleric.py` with a picture drawn on that template makes the cloth cleric (Body, Cape, Belt, Head, Hair, Circlet); such a picture stands straight on, so most paint is laid on from the front and the back. `paint.py` holds the two faces all humans share, `MAN` and `WOMAN`.
- New models are made in `tools/building_kit` (its README says how). `tools/fit_building.gd` only fits models from the older kit, like tier 2 of the bath.
- Balance: `tools/balance.gd` plays whole cycle 1 campaigns by itself and compares the classes; any number can be tried from the command line (its header shows how).
- Sound: `game/music.gd` plays "Brand New Day" in peace and "Battle Theme" in raids; in a browser the page streams `music/*.mp3` (CI copies them), elsewhere they come from `assets/music`. `game/sfx.gd` makes every sound itself from its `BOOK`; `HEARD` in `play.gd` says which event makes which. Loudness is in the menu.
- Item pictures: `assets/ui/items.png` and `game/ui/item_art.gd`, both written by `tools/make_item_icons.py`. Most are from "Low-Poly Fantasy RPG Loot" by Code-Built Props (CC0, made by an AI: the shop page must say so); katanas, pistols, cloaks, robes and the like are drawn by the script.
- Music credit, also in the game's menu: special thanks to David Joiner, aka Talin, for letting us use his music composition for game tracks such as "Brand New Day" and "Battle Theme". The recordings are for this game only and are not covered by any licence of this repository.
- Balance pass 1: `BOSS_HP_CYCLE_1` and the class columns `prime_stat`, `effects`. `data/html_parity.json` keeps the HTML game's values for the comparison tests.
- Land: `game/landscape.gd` shapes each game's hills, river, lake and mountains (looks only; `tests/test_land.gd` checks 40 lands: nothing wet or steep where one can build). `game/nature.gd` has the trees, rocks, plants and bridges, `TownView._make_wild` and `_plants` spread them. The river takes the side with the fewest roads. Paint is in `ground`, `water` and `sky.gdshader`.
- Tilt: slide two fingers up or down, or drag with the right mouse button.
- Brightness: one setting for the whole picture (`WorldView.set_brightness`, menu 70 to 120%); never tuned per building or model.
- Walls: buildings are never destroyed while a road is open (`Raid.spare`, `tests/test_walls.gd`); a raider thrown onto a building walks to the nearest free tile. The comparison tests with the HTML game run without this rule.
- A building that falls is named in a message with the reason, leaves rubble until the next raid, and is counted when the raid is won.
