# Anansi (Godot)

Godot 4.8, GDScript, Compatibility renderer. Steam PC first. `README.md` has the folders and what is done.

- **This repo is public.** No spreadsheet or hosting ids, keys, personal details or internal plans in files, commits or issues.
- `sim/` is rules only (no nodes, same seed = same result). `game/` draws. Keep them apart: it's why fights can be tested without a screen.
- Numbers come from `data/v2` (exported from the owner's sheet), never typed into code.
- Work on a branch, open a pull request and merge it once the tests pass. On `main` CI tests, exports and publishes the web build: https://tsobum.github.io/anansi-godot/
- Commit as `git -c user.email=noreply@anthropic.com -c user.name=Claude commit`; no model names.
- Changing rules, classes, bosses, races, buffs or tests: load the `godot-rules` skill.
