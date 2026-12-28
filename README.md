# Anansi (Godot build)

Godot **4.8** stable, GDScript, Compatibility renderer. Steam PC first. The earlier HTML game (separate repo `anansi`) is frozen and stays the balance reference.

## Folders
- `data/v2/` - master data v2, a copy from the `anansi` repo (`tools/sync_data.sh`). Never edit by hand; the sheet is the source.
- `sim/` - rules only: no nodes, no drawing, runs headless. Same seed, same result.
- `game/` - scenes, drawing, input.
- `tests/` - GUT tests. `tools/test.sh` runs them (it fetches GUT the first time).
- `tools/sim_speed.gd` - CPU cost of the simulation. `tools/shots.sh <folder>` - screenshots.

## G2 rules (in progress)
- **Part 1, done:** heroes, gear numbers, the effect system, raids without bosses, Towers/Barracks/University fire, breaching. `sim/raid.gd` plays a raid step by step.
- **Next:** bosses and path classes, then economy, quests, crafting and loot.
- **Same as the HTML game:** `tests/test_parity.gd` compares 280 heroes and 41 recorded raids of HTML v0.14.j, second by second and dice roll by dice roll. Record again with `tools/make_combat_fixture.js`.
- **Numbers:** `data/html_parity.json` lists every value where the HTML game differs from the sheet or the sheet has none. `MasterData.new(false)` uses the sheet's own values.
- **Effects** (`sim/effect.gd`): races, classes, jobs, gear, abilities and buildings all add bonuses the same way, written as data: `DEX+2; dodge+5%; damage+10%; immune:sleep`. Same kind adds, different kinds multiply. A recast refreshes and never stacks with itself. Race bonuses can't lift a new hero above the score cap.
  - Races: `Races` tab with `id`, `name`, `effects`. Used as soon as `data/v2/Races.json` exists.
  - Jobs and classes: an `effects` column in their tabs.
  - Abilities: the existing `buff=name:value:seconds`.
- `tools/raid_speed.gd` measures the cost of a step.

## G1 speed test (`game/spike.tscn`, the main scene)
100x100 3D map, 40 heroes, 300 units (or 480, every hero at the cap), 150 raiders and a boss that never run out.
- Wheel/pinch = zoom from realm to hero, drag = pan, right-drag or two-finger turn = rotate, WASD/QE.
- "Maze / open town" swaps the enemy rule: Skirmish maze, or Permanent beeline-and-raze with walls and automatic roads.
- "Run speed test" (top left, or T) plays 10 fixed views in about 70 seconds and shows fps per view; "Copy result" copies it.
- In a browser, phone included: https://tsobum.github.io/anansi-godot/
- Headless machines: `Anansi.exe -- --bench --out=speed.json`.

`sim/stress_*.gd` and `game/spike*` are throwaway; `rng`, `master_data`, `flow_field`, `town`, `enemy_paths`, `auto_roads`, `terrain` and `squads` are meant to stay.
`tests/fixtures/html_flow.json` comes from the HTML game's own path code (`tools/make_flow_fixture.js`).
