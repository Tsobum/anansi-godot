extends SceneTree
## Triangles that the renderer draws for a big town in a raid (needs a screen, so xvfb):
##   xvfb-run -a godot --resolution 1280x720 -s tools/town_triangles.gd -- [buildings=100] [heroes=40] [tier=0 for a mix] [wave=30]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var want := int(a[0]) if a.size() > 0 else 100
	var heroes := int(a[1]) if a.size() > 1 else 40
	var tier := int(a[2]) if a.size() > 2 else 0
	var wave := int(a[3]) if a.size() > 3 else 30
	var play: Node = load("res://game/play.tscn").instantiate()
	play.save_path = "user://count.json"
	play.settings_path = "user://count_settings.json"
	root.add_child(play)
	await process_frame
	play.testing = true
	play._show(Campaign.new_game(play.data, 7, play.SIZE), 7)
	var c: Campaign = play.campaign
	c.cycle = 3
	var ids: Array[String] = []
	for row: Dictionary in play.data.rows("Buildings"):
		if row.in_game and row.placement != "rock_node" and row.id != "tree":
			ids.append(row.id)
	ids.append_array(["tower", "tower", "farm", "farm"])
	var rng := SimRng.new(4)
	var mid: Vector2 = Vector2.ONE * play.SIZE * 0.5
	for i in want * 4:
		if c.town.living().size() >= want:
			break
		var id: String = ids[i % ids.size()]
		var best := Vector2i(-1, -1)
		var score := INF
		for k in 400:
			var t := Vector2i(rng.range_i(18, 60), rng.range_i(18, 60))
			var s := Vector2(t).distance_to(mid) + rng.next() * 3.0
			if s < score and c.why_not(id, t) == "" and c.town.can_place(Rect2i(t, c.footprint(id))):
				score = s
				best = t
		if best.x >= 0:
			c.chop(Rect2i(best, c.footprint(id)))
			var b := c._place(id, best)
			b.built = true
			b.level = [1, 4, 7][tier - 1 if tier > 0 else rng.range_i(0, 2)]
	var classes := ["fighter", "cleric", "mage", "archer", "thief", "paladin", "astrologer", "fire_ranger", "red_wizard", "druid", "pirate", "assassin"]
	while c.heroes.size() < heroes:
		var h := HeroFactory.roll(play.data, c.rng, classes[c.heroes.size() % 12])
		h.level = 20
		h.units = 10
		c._join(h)
		h.refresh()
		h.hp = h.max_hp
	c.town.changed()
	c.wave = wave - 1
	c.bosses_beaten = 3
	c.start_raid()
	for i in 40: # the raid has just come in
		c.frame(play.STEP)
		play._field_events()
		play.crowd.draw(play.STEP)
	c.events.clear()
	play.view.refresh()
	play.set_process(false)
	print("COUNT town: %d buildings, %d heroes, %d raiders on the field" % [c.town.living().size(), c.heroes.size(), c.field.raiders.size()])
	for v: Array in [["close", 12.0], ["usual", 26.0], ["whole town", 45.0], ["realm", 70.0]]:
		play.rig.focus = Vector3(mid.x, play.view.ground(mid), mid.y)
		play.rig.zoom_to(v[1], true)
		play._process(0.0)
		play.crowd.visible = true
		var all := await _drawn()
		play.crowd.visible = false
		var still := await _drawn()
		var own := 0
		for b in c.town.living():
			var m := BuildingModels.mesh(b.id, 1 + (b.level - 1) / 3, c.footprint(b.id))
			own += BuildingArt.version(m, v[1]).get_faces().size() / 3
		print("COUNT %s (distance %d): %d in view + %d for shadows = %d; people %d; %d draw calls; all buildings together %d" % [v[0], v[1], all[0], all[1], all[0] + all[1], all[0] + all[1] - still[0] - still[1], all[2], own])
	quit()

func _drawn() -> Array:
	for i in 3:
		await process_frame
	var r := root.get_viewport_rid()
	var info := func(kind: int, what: int) -> int: return RenderingServer.viewport_get_render_info(r, kind, what)
	return [info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME),
		info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME) + info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)]
