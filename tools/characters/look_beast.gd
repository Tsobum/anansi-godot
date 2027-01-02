extends "res://tools/characters/look_raider.gd"
## A beast from all sides and in its movements:  godot --path . --script res://tools/characters/look_beast.gd -- OUT_FOLDER NAME     writes beast.png and beast_moves.png

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	out = args[0]
	from = "beasts"
	_studio()
	var who := args[1]
	var all := _read("raiders/../beasts/%s.glb" % (who if who in ["wyvern", "manticore", "kosmik", "purger", "waffy", "scorpion", "dire_wolf"] else "beasts"))
	moves = (all.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_library("")
	await process_frame
	var row := []
	var move := who if who in ["wyvern", "manticore", "kosmik", "purger", "waffy", "scorpion", "dire_wolf"] else "beast"
	for i in 4:
		row.append([all, ["body-" + who], who, ["near", [50.0, 0.0, 180.0, -90.0][i], [-3.3, -1.35, 0.35, 2.7][i], move + "_idle", 0.1], 1.0])
	await _row("beast", row, Vector2i(2200, 700), 2.6, 12.0)
	row = []
	for i in 10:
		var m: String = move + ["_walk", "_walk", "_walk", "_walk", "_strike_1", "_strike_1", "_strike_1", "_strike_2", "_strike_2", "_strike_2"][i]
		row.append([all, ["body-" + who], who, [["near", "raid", "far"][i % 3] if i < 3 else "near", 60.0, (i % 5 - 2) * 2.5, m, moves.get_animation(m).length * [0.0, 0.25, 0.5, 0.75, 0.28, 0.45, 0.6, 0.35, 0.52, 0.7][i], 0.9 if i < 5 else -1.1], 1.0])
	await _row("beast_moves", row, Vector2i(2200, 860), 4.8, 8.0)
	quit()
