---
name: godot-rules
description: Work on the Godot build of Anansi - the game screen (game/, UI, 3D models, camera, input) and the rules (sim/, tests/, data/) - heroes, stats, races, jobs, buffs, gear, raids, bosses, class abilities, economy - and keep it identical to the HTML game. Use it for any change in sim/, a failing parity test, porting an HTML rule, adding a race/class/boss/ability, syncing data, or measuring speed.
---

# Godot rules

## Commands

```bash
tools/test.sh                          # everything, one process per file, 2 to 4 minutes (fetches GUT the first time)
tools/test.sh -gselect=test_effects    # one file
godot --headless -s tools/raid_speed.gd   # cost of a step
tools/shots.sh <folder>                # screenshots of the test scene (needs xvfb)
tools/sync_data.sh                     # data/v2 from the ../anansi repo
```

Cloud sessions start without Godot: the steps in `.github/workflows/ci.yml` download it from GitHub releases (godotengine.org is blocked). Put a `timeout` in front of your own debug scripts: after a script error a SceneTree script keeps running forever.

## Where things are

| Change | File |
|---|---|
| Stats, levels, gear on a hero | `sim/hero.gd` (`_recount`), `sim/item.gd` |
| Bonuses of any kind | `sim/effect.gd`, `sim/effect_pool.gd`, `sim/stat_holder.gd` |
| A step of a raid, damage, healing, shooting buildings | `sim/raid.gd` |
| Boss choice and strength / boss moves | `sim/boss_book.gd` / `sim/boss_kits.gd` |
| Subclass and path class moves | `sim/path_kits.gd` |
| The game around the raids: clock, ticks, Tavern, building, ranks, cycles | `sim/campaign.gd` |
| Fortune wheel | `sim/wheel.gd` |
| Income, upkeep, population / quests / gear, workshops, drops | `sim/ledger.gd` / `sim/quests.gd` / `sim/armoury.gd` |
| The game screen, orders, input | `game/play.gd` |
| Land, fog, buildings in 3D | `game/town_view.gd`, `game/building_models.gd` |
| Fighters, shots, words, who flinches, falls or calls | `game/crowd.gd` |
| 3D characters: looks, movements, weapons in hand | `game/bodies.gd`, armour and hair `game/wardrobe.gd`, makers in `tools/characters` (README) |
| Panels and their texts | `game/ui/pages.gd` (frame: `hud.gd`) |
| Pathing, breaching | `sim/flow_field.gd`, `sim/enemy_paths.gd`, `sim/town.gd` |

`sim/stress_*.gd`, `game/spike*` are the throwaway speed test.

## Bonuses are data

A race, job, buff or item bonus is text: `DEX+2; dodge+5%; damage+10%; immune:sleep`. Same kind adds, different kinds multiply; a recast refreshes and never stacks with itself. Stats are recounted once per step at most, only after a change. So add a line of data, not a special case. Races are read from `data/v2/Races.json` as soon as it exists; Jobs and Classes may have an `effects` column. Names are listed in `Effect.NAMES`.

## Same as the HTML game

`tests/test_parity.gd` replays fights recorded from the real HTML game and compares positions, HP and the number of dice rolls every few seconds. Until the port is finished, a mismatch is a bug here, not a tolerance to widen.

- **HTML rules changed?** `NODE_PATH=<playwright> node tools/make_combat_fixture.js ../anansi/dist/index.html` and the same with `make_campaign_fixture.js`, run the tests, port what differs. `git log -p` on the HTML `src/` shows what changed.
- **Finding a mismatch:** the test names the first second that differs. Print the same quantity per step on both sides (HP, then attack, then single hits) and look at the first step where they part. Guessing from the final result takes far longer.
- **Usual causes:** order of dice rolls (some HTML draws are only for ids and animation; they are marked), `Vector2` and `Packed*32Array` being 32-bit (use plain floats), an unstable sort (use `Raid.ranked`), a timer that ticks one step early, a stat read before `refresh()`.
- `tests/test_campaign.gd` replays whole recorded games, order by order (`tools/make_campaign_fixture.js`). `ANANSI_GAME=rich_1 tools/test.sh -gselect=test_campaign` runs one. A third argument to the recorder (`rich_1 3900-4600`) dumps every step of a stretch.
- `Campaign.sheet_rules` (on in the game) makes loot and jobs follow the sheet; the HTML game has older rules, so the comparison tests turn it off, like `real_sizes`.
- The recorders put a few HTML oddities right first (strolling heroes, the off-grid Mine rock, late unit HP); each is commented there.
- A new rule that the HTML game doesn't have gets its own test, not a parity test.

## The screen

- The view reads the campaign and gives it orders; it never changes it any other way. Strolling between raids is only drawn.
- After a UI change: `tools/test.sh -gselect=test_play`, then `tools/shots.sh <folder> phone raid` and look at the pictures. For the web build, export it and tap through it in a phone-sized Chromium (`--use-angle=swiftshader`): a wrapped label counts as very tall until its width is known, which only showed there.
- Orders from the menus go through `play.order()`, so that events are told and the open page is redrawn.

## Traps

- A MultiMesh without `use_colors` draws vertex colours black in this renderer.
- Setting a hero field that stats depend on needs `touch()`; `level`, `units` and `cycle` do it themselves.
- Iterating `raiders` while bosses append to it is intended: newcomers act in the same step, as in the HTML game.
