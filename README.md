# Anansi (Godot build)

Godot **4.8** stable, GDScript, Compatibility renderer. Steam PC first. The earlier HTML game (separate repo `anansi`) is frozen and stays the balance reference.

## Folders
- `data/v2/` - master data v2, a copy from the `anansi` repo (`tools/sync_data.sh`). Never edit by hand; the sheet is the source.
- `sim/` - rules only: no nodes, no drawing, runs headless. Same seed, same result.
- `game/` - scenes, drawing, input.
- `tests/` - GUT tests. `tools/test.sh` runs them (it fetches GUT the first time).
- `tools/sim_speed.gd` - CPU cost of the simulation. `tools/shots.sh <folder>` - screenshots.

## G1 speed test (`game/spike.tscn`, the main scene)
100x100 3D map, 40 heroes, 300 units (or 480, every hero at the cap), 150 raiders and a boss that never run out.
- Wheel/pinch = zoom from realm to hero, drag = pan, right-drag or two-finger turn = rotate, WASD/QE.
- "Maze / open town" swaps the enemy rule: Skirmish maze, or Permanent beeline-and-raze with walls and automatic roads.
- "Run speed test" (top left, or T) plays 10 fixed views in about 65 seconds and shows fps per view; "Copy result" copies it.
- In a browser, phone included: https://tsobum.github.io/anansi-godot/
- Headless machines: `Anansi.exe -- --bench --out=speed.json`.

`sim/stress_*.gd` and `game/spike*` are throwaway; `rng`, `master_data`, `flow_field`, `town`, `enemy_paths`, `auto_roads`, `terrain` and `squads` are meant to stay.
`tests/fixtures/html_flow.json` comes from the HTML game's own path code (`tools/make_flow_fixture.js`).
