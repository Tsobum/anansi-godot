extends GutTest
## The game screen, played without a display: every page opens, orders work, raids run and dialogs can be answered.

var play: Node3D

func before_each() -> void:
	DirAccess.remove_absolute("user://test_town.json")
	play = load("res://game/play.tscn").instantiate()
	play.save_path = "user://test_town.json"
	play.settings_path = "user://test_settings.json"
	add_child_autofree(play)
	await wait_process_frames(2)
	_answer_all()

## Presses the first button of every open dialog.
func _answer_all() -> void:
	var guard := 0
	while play.hud.busy() and guard < 12:
		guard += 1
		var b: Array[Node] = play.hud._shade.find_children("*", "Button", true, false).filter(func(x: Node) -> bool: return not x.is_queued_for_deletion())
		assert_gt(b.size(), 0, "a dialog needs a button")
		if b.is_empty():
			return
		(b[0] as Button).pressed.emit()

func _run(seconds: float) -> void:
	for i in int(seconds / 0.4):
		play._process(0.4)
		_answer_all()

func _texts() -> String:
	return " ".join(play.hud._content.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))

func test_every_page_opens() -> void:
	for page: String in ["build", "tavern", "heroes", "quests", "menu", "wheel"]:
		play.hud.open(page)
		assert_eq(play.hud.page, page)
		assert_gt(_texts().length(), 20, page)
		play.hud.close()
	play.hud.open("hero", play.campaign.heroes[0])
	assert_string_contains(_texts(), "Health")
	play.hud.open("building", play.campaign.town.buildings[0])
	assert_string_contains(_texts(), "food per tick")
	play.hud.open("quest", play.campaign.quests.board[0])
	assert_string_contains(_texts(), "success")

func test_every_building_has_a_model_and_grows() -> void:
	for row: Dictionary in play.data.rows("Buildings"):
		if not row.in_game:
			continue
		assert_true(BuildingModels.new().has_method(row.id), "%s has its own model" % row.id)
		var size: Vector2i = play.campaign.footprint(row.id)
		var last := 0
		for t in [1, 2, 3]:
			var m := BuildingModels.mesh(row.id, t, size)
			var box := m.get_aabb()
			assert_true(box.size.x <= size.x + 0.45 and box.size.z <= size.y + 0.45, "%s %d stays on its tiles: %s" % [row.id, t, box.size])
			var now := m.surface_get_array_len(0)
			assert_true(now >= last, "%s %d has no less to show" % [row.id, t])
			last = now

func test_building_and_moving() -> void:
	play.campaign.gold = 5000
	play.start_build("inn")
	assert_true(play.hud._place.visible)
	assert_eq(play._why(), "", "it starts on a spot that fits")
	var n: int = play.campaign.town.living().size()
	play.confirm_place()
	assert_eq(play.campaign.town.living().size(), n + 1)
	assert_false(play.hud._place.visible)
	var inn: Town.Building = play.campaign.town.living()[-1]
	_run(10.0)
	assert_true(inn.built)
	play.start_move(inn)
	assert_eq(play._why(), "same")
	play._spot = inn.rect.position + Vector2i(1, 0)
	if play._why() == "":
		var was := inn.rect.position
		play.confirm_place()
		assert_eq(inn.rect.position, was + Vector2i(1, 0))
	play.stop_placing()
	play._spot = Vector2i(2, 2)
	play._placing = "farm"
	assert_eq(play._why(), "fog")
	play.stop_placing()

func test_orders_from_the_pages() -> void:
	var c: Campaign = play.campaign
	c.gold = 5000
	play.order("hire", c.tavern[0])
	assert_eq(c.heroes.size(), 3)
	play.hud.open("building", c.town.buildings[0])
	play.order("assign", [c.town.buildings[0], c.heroes[0]])
	assert_eq(c.managed_by(c.heroes[0]), c.town.buildings[0])
	assert_string_contains(_texts(), c.heroes[0].name)
	play.order("upgrade", c.town.buildings[0])
	assert_true(c.town.buildings[0].upgrading)
	play.order("send_all")
	assert_gt(c.quests.trips.size(), 0)
	play.hud.open("quests")
	assert_string_contains(_texts(), "Active Quests")
	assert_string_contains(_texts(), "Success: ")

func _button(text: String) -> Button:
	for b: Button in play.hud._panel.find_children("*", "Button", true, false):
		if b.text.begins_with(text) and b.is_visible_in_tree():
			return b
	return null

func test_building_management_lists_the_town_and_leads_back() -> void:
	var c: Campaign = play.campaign
	var first: Town.Building = c.town.living()[0]
	first.durability = 1.0
	play.hud.open("build")
	_button("Building Management").pressed.emit()
	assert_eq(play.hud._head.text, "Building Management")
	assert_eq(play.hud._content.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Manage").size(), c.town.living().size())
	assert_string_contains(_texts(), "damaged")
	_button("Manage").pressed.emit()
	assert_eq(play.hud.about, first, "the most damaged one comes first")
	_button("Back").pressed.emit()
	assert_eq(play.hud._head.text, "Building Management", "Back leads to the list")
	for i in 3:
		await get_tree().process_frame
	play.hud._scroll.scroll_vertical = 90
	var was: int = play.hud._scroll.scroll_vertical
	play.show_building(first)
	_button("Back").pressed.emit()
	for i in 3:
		await get_tree().process_frame
	assert_eq(play.hud._scroll.scroll_vertical, was, "at the place it was left")
	assert_false(play.hud._back.visible)
	_button("Build").pressed.emit()
	assert_eq(play.hud._head.text, "Build")

func test_building_managers_puts_the_best_hero_in_charge() -> void:
	var c: Campaign = play.campaign
	var b: Town.Building = c.town.living().filter(func(x: Town.Building) -> bool: return x.built and x.id != "tree" and Ledger.job_of(c.data, x.id) != "")[0]
	for x in c.town.living():
		x.manager = null
	for h in c.heroes: # jobs are random at the start: nobody else may know the work
		h.set_job("")
	c.heroes[1].set_job(Ledger.job_of(c.data, b.id))
	assert_eq(c.best_fit(b, c.idle_heroes()), c.heroes[1], "who knows the work comes first")
	play.hud.open("heroes")
	_button("Building Managers").pressed.emit()
	assert_string_contains(_texts(), "no manager")
	_button("Best fit").pressed.emit()
	assert_eq(c.town.living().filter(func(x: Town.Building) -> bool: return x.manager != null).size(), 1)
	c.assign(b, c.heroes[1])
	assert_eq(c.best_fit(b, c.idle_heroes()), c.heroes[1], "a master stays")
	assert_false(c.heroes[1] in c.idle_heroes(), "nobody is taken from another building")
	play.hud.rebuild()
	_button("Change").pressed.emit()
	assert_string_contains(_texts(), "Who runs it?")
	_button("Nobody").pressed.emit()
	assert_false(_texts().contains("Who runs it?"), "the choice closes after it is made")

func test_heroes_are_sorted_by_level_class_and_job() -> void:
	var c: Campaign = play.campaign
	c.gold = 5000
	play.order("hire", c.tavern[0])
	for h in c.heroes:
		h.job = ""
	var worker: Hero = c.heroes[-1]
	worker.set_job("Farmer")
	c.heroes[0].level = 7
	play.hud.open("heroes")
	var first := func() -> Hero:
		_button("Open").pressed.emit()
		var h: Hero = play.hud.about
		play.hud.back()
		return h
	assert_eq(first.call(), c.heroes[0], "highest level first")
	_button("Job").pressed.emit()
	assert_eq(first.call(), worker, "those without a job come last")
	assert_string_contains(_texts(), "Farmer (1)")
	assert_string_contains(_texts(), "No job yet (%d)" % (c.heroes.size() - 1))
	_button("Class").pressed.emit()
	var names: Array = c.heroes.map(func(h: Hero) -> String: return Pages.class_label(h))
	names.sort()
	assert_eq(Pages.class_label(first.call()), names[0])
	assert_string_contains(_texts(), "%s (%d)" % [names[0], names.count(names[0])])

func test_a_boss_is_counted_down() -> void:
	var c: Campaign = play.campaign
	c.rank = 3
	c.start_raid()
	c.field.raiders.clear()
	assert_false(play.hud._alarm.visible)
	var seen: Array[String] = []
	for i in 80:
		play._process(0.1)
		if c.field.boss != null:
			break
		if play.hud._alarm.visible and (seen.is_empty() or seen[-1] != play.hud._alarm_number.text):
			seen.append(play.hud._alarm_number.text)
			play.hud.show_numbers()
			assert_string_contains(play.hud._strip_text.text, "Boss arriving in " + seen[-1])
	assert_eq(seen, ["3", "2", "1"] as Array[String])
	assert_not_null(c.field.boss, "then the boss is there")
	play._process(0.01)
	assert_false(play.hud._alarm.visible, "and the red is gone")
	assert_eq(play.hud._alarm.mouse_filter, Control.MOUSE_FILTER_IGNORE, "taps go through it")

func test_a_raid_is_shown_and_won() -> void:
	play.campaign.next_raid = 1
	_run(14.4)
	assert_true(play.campaign.in_raid())
	_run(2.0)
	assert_gt(play.crowd._sheets.size() + play.crowd.bodies._groups.size(), 2)
	_who_dies_falls_over(play.crowd)
	assert_string_contains(play.hud._strip_text.text, "Raid from the")
	assert_true(play.hud._raid_bar.visible)
	_run(70.0)
	assert_eq(play.campaign.raids_survived, 1)

func test_picks_and_cycles() -> void:
	var c: Campaign = play.campaign
	c.rank = 4
	c.razed.assign(["sh_1", "sh_2"])
	for h in c.heroes:
		h.level = 20
		h.units = 150
		h.free = false
	c._check_rank()
	assert_eq(c.rank, 5)
	play.after_order()
	_answer_all()
	assert_ne(c.subclass, "", "the path was picked in the dialog")
	c.rank = 8
	c.won = true
	c.event("cycle_won", {"cycle": 1})
	play.after_order()
	_answer_all()
	assert_eq([c.cycle, c.won], [2, false])
	assert_eq(c.paths.size(), 1)
	assert_eq(c.known_tiles(), 19)
	c.over = true
	c.event("game_over")
	play.after_order()
	_answer_all()
	assert_eq(play.campaign.raids_survived, 0, "a new game has begun")

func test_the_wheel_keeps_its_secret_until_it_stands_still() -> void:
	play.hud.open("wheel")
	var spin: Button = play.hud._content.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Spin")[0]
	spin.pressed.emit()
	assert_true(play.hud.spinning())
	play._town_events()
	assert_gt(play.campaign.events.size(), 0, "nothing is told yet")
	await wait_seconds(3.6)
	assert_false(play.hud.spinning())
	assert_ne(play.hud.pages._wheel_text, "")

func _touch(i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = down
	play.rig._unhandled_input(e)

func _drag(i: int, from: Vector2, to: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = to
	e.relative = to - from
	play.rig._unhandled_input(e)

func test_the_view_stays_put_when_a_pinch_ends() -> void:
	var rig: CameraRig = play.rig
	_touch(0, Vector2(200, 300), true)
	_touch(1, Vector2(300, 300), true)
	_drag(1, Vector2(300, 300), Vector2(360, 300))
	rig._two_fingers()
	assert_lt(rig.distance, 24.0, "zoomed in")
	assert_almost_eq(rig.yaw, play.VIEW_YAW, 1e-6, "a pinch does not turn the view")
	assert_almost_eq(rig.tilt, 0.0, 1e-6, "nor tilt it")
	var focus := rig.focus
	var far := rig.distance
	_touch(1, Vector2(360, 300), false)
	_drag(0, Vector2(200, 300), Vector2(260, 420)) # the last finger slides as it leaves
	_touch(0, Vector2(260, 420), false)
	for i in 30:
		rig._process(0.05)
	assert_eq(rig.focus, focus)
	assert_almost_eq(rig.distance, far, 1e-4)
	assert_true(rig.gesture, "so letting go is no tap")
	_touch(0, Vector2(200, 300), true)
	_drag(0, Vector2(200, 300), Vector2(240, 300))
	assert_ne(rig.focus, focus, "one finger still moves the map")
	assert_false(rig.gesture)

func test_the_compass_agrees_with_the_camera() -> void:
	for yaw: float in [0.0, 0.42, 1.9, -2.5]:
		play.rig.yaw = yaw
		play.rig.place()
		var mid: Vector3 = play.rig.focus
		var a: Vector2 = play.rig.unproject_position(mid)
		var b: Vector2 = play.rig.unproject_position(mid + Vector3(0, 0, -0.5)) # half a tile North
		var shown := Compass.on_screen(Vector2(0, -1), yaw)
		assert_gt((b - a).normalized().dot(shown), 0.75, "yaw %.2f" % yaw)

func test_a_tap_places_and_picks_what_is_under_the_finger() -> void:
	play.campaign.gold = 9000
	play.campaign.field.trees.clear()
	for size_id: String in ["farm", "tower", "university"]:
		play.start_build(size_id)
		var size: Vector2i = play.campaign.footprint(size_id)
		for at: Vector2 in [Vector2(41.0, 46.0), Vector2(33.5, 44.5)]:
			var screen: Vector2 = play.rig.unproject_position(Vector3(at.x, play.view.ground(at), at.y))
			play._aim(screen)
			assert_lt((Vector2(play._spot) + Vector2(size) * 0.5).distance_to(at), 0.75, "%s under the finger" % size_id)
		play.stop_placing()
	var tower: Town.Building = play.campaign.build("tower", play.campaign.free_tile("tower"))
	tower.built = true
	var c := tower.centre()
	var top: Vector2 = play.rig.unproject_position(Vector3(c.x, play.view.ground(c) + 1.1, c.y))
	assert_eq(play.view.building_on_ray(play.rig.project_ray_origin(top), play.rig.project_ray_normal(top)), tower, "its body, not the tile behind it")

## Every triangle asked one by one: slow, and written apart from the code it checks.
func _seen_on(from: Vector3, dir: Vector3) -> Town.Building:
	var best: Town.Building = null
	var near := INF
	for b: Town.Building in play.campaign.town.buildings:
		if not b.alive:
			continue
		var mesh: ArrayMesh = play.view._model(b)
		var lies: Transform3D = play.view._stands(b, mesh)
		if (lies * mesh.get_aabb()).grow(0.01).intersects_ray(from, dir) == null:
			continue
		var f := mesh.get_faces()
		for i in range(0, f.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(from, dir, lies * f[i], lies * f[i + 1], lies * f[i + 2])
			if hit != null and from.distance_to(hit) < near:
				near = from.distance_to(hit)
				best = b
	return best

func test_a_tap_picks_the_building_that_is_seen() -> void:
	play.test_town()
	var seen := {}
	var wrong := 0
	for yaw: float in [0.0, 2.2]:
		play.rig.yaw = play.rig.yaw + yaw
		play.rig.focus = Vector3(play.guild_row.x + 1.0, 0.0, play.guild_row.y + 6.0)
		play.rig.place()
		var screen := play.get_viewport().get_visible_rect().size
		for y in 14:
			for x in 22:
				var at := screen * Vector2((x + 0.5) / 22.0, (y + 0.5) / 14.0)
				var b := _seen_on(play.rig.project_ray_origin(at), play.rig.project_ray_normal(at))
				if b != null:
					seen[b] = true
					if play.building_under(at) != b:
						wrong += 1
	assert_gt(seen.size(), 15, "a crowded town is on the screen")
	assert_eq(wrong, 0, "taps that open another building than the one under the finger")
	play.leave_test_town()

func test_trees_wheel_and_badges_are_told() -> void:
	var c: Campaign = play.campaign
	assert_true(play.hud._badges.wheel.visible, "a spin is ready")
	assert_eq(play.hud._badges.wheel.text, "1")
	assert_true(play.hud._badges.quests.visible or play.hud.pages.ready_quests() == 0)
	var n := c.field.trees.size()
	var tile := c._tile(c.field.trees[0])
	play.hud.open("wild", tile)
	assert_string_contains(_texts(), "Forester")
	play.order("chop", tile)
	assert_eq(c.field.trees.size(), n - 1)
	assert_eq(play.hud.page, "")

func test_quest_cards_say_it_all() -> void:
	play.hud.open("quests")
	var t := _texts()
	assert_string_contains(t, "%")
	assert_string_contains(t, "food")
	assert_string_contains(t, "XP")
	assert_true(["Very likely", "Likely", "Risky", "Unlikely"].any(func(w: String) -> bool: return w in t))
	for q: Dictionary in play.campaign.quests.board: # sorted by chance on the page
		assert_true(play.hud.pages.plans.has(q.id))

func test_the_town_is_saved_and_comes_back() -> void:
	var c: Campaign = play.campaign
	c.gold = 7777
	play.start_build("inn")
	play.confirm_place()
	assert_true(FileAccess.file_exists("user://test_town.json"))
	var again: Node3D = load("res://game/play.tscn").instantiate()
	again.save_path = "user://test_town.json"
	add_child_autofree(again)
	await wait_process_frames(1)
	assert_eq([again.campaign.gold, again.campaign.town.living().size(), again.campaign.lanes], [c.gold, c.town.living().size(), c.lanes])
	again.campaign.over = true
	again.save()
	assert_false(FileAccess.file_exists("user://test_town.json"), "a lost town is not loaded again")

func test_tower_models() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("tower", tier, Vector2i.ONE)
		assert_true(BuildingArt.is_art(near), "tower %d" % tier)
		var count := func(m: ArrayMesh) -> int: return m.get_faces().size() / 3
		assert_lte(count.call(near), 580)
		for d: Array in [[10.0, 580], [30.0, 300], [90.0, 80]]: # nearer versions may cost more
			var m := BuildingArt.version(near, d[0])
			assert_lte(count.call(m), d[1], "tower %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "tower %d stays on its tile" % tier)
	var bare := ArrayMesh.new()
	var lighter := ArrayMesh.new()
	bare.set_meta("mid", lighter)
	assert_eq(BuildingArt.version(bare, 90.0), lighter, "no far version: the mid one stays")

func test_season_hour_and_weather() -> void:
	# The year: a new game starts in spring, then each season comes in slowly
	assert_eq(Weather.turn_of(3.0, 20.0), Vector3(0, 0, 1))
	assert_eq(Weather.turn_of(20.0, 20.0), Vector3(0, 1, 0))
	assert_eq(Weather.turn_of(75.0, 20.0), Vector3(2, 3, 1))
	assert_eq(Weather.turn_of(80.0, 20.0), Vector3(3, 0, 0))
	# The day: starts in the morning, nights are the shorter part
	assert_between(Weather.clock_of(0.0), 0.25, 0.40)
	var dark := 0
	for i in 1000:
		var t := Weather.clock_of(i * Weather.DAY_TICKS / 1000.0)
		dark += int(t < 0.22 or t > 0.78)
	assert_almost_eq(dark / 1000.0, Weather.NIGHT_SHARE, 0.02)
	# The weather: the same town has the same, rain never in winter, snow only then, all kinds do come
	var seen := {}
	for i in 400:
		var season := i % 4
		var kind := Weather.kind_of(5, i * Weather.SPELL, season)
		assert_eq(kind, Weather.kind_of(5, i * Weather.SPELL + 1.0, season))
		assert_ne(kind, "rain" if season == 3 else "snow")
		seen[kind] = seen.get(kind, 0) + 1
	assert_eq(seen.size(), 4)
	assert_gt(seen.clear, 180, "clear most of the time")
	assert_eq(Weather.kind_of(9, 3.0, 0), "clear", "a new town starts under a clear sky")

func test_every_tree_has_leaves_that_follow_the_seasons() -> void:
	for id: String in ["tree_1", "tree_2", "tree_3", "wild_tree_1", "wild_tree_2", "wild_tree_3", "wild_pine_1", "wild_maple_1", "wild_blossom_1", "wild_willow_1", "wild_palm_1", "wild_birch_1"]:
		var kind := -2.0 if id in ["wild_pine_1", "wild_palm_1"] else -3.0 if id == "wild_maple_1" else -4.0 if id == "wild_blossom_1" else -1.0
		for version: String in ["near", "mid", "far"]:
			var m: ArrayMesh = load("res://assets/buildings/%s_%s.res" % [id, version])
			var leaves := 0
			for i in m.get_surface_count():
				for uv: Vector2 in m.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV2]:
					if uv.y < -0.5:
						leaves += 1
						if absf(uv.y - kind) > 0.01:
							fail_test("wrong kind of leaf in " + id)
			assert_gt(leaves, 8, "%s %s" % [id, version])

func test_weather_only_changes_the_look() -> void:
	var w: Weather = play.view.weather
	var before := JSON.stringify([play.campaign.gold, play.campaign.food, play.campaign.ticks])
	for season in 4:
		for kind in ["clear", "rain", "fog"]:
			w.fixed_season = season
			w.fixed_kind = kind
			w.fixed_clock = 0.0
			play.look_at_sky()
			play.view._process(0.0)
			assert_eq(w.snow, 1.0 if season == 3 else 0.0)
			assert_eq(w._falls[0].visible, kind == "rain" and season != 3)
			assert_eq(w._falls[1].visible, kind == "rain" and season == 3)
			assert_gt(play.view.env.ambient_light_energy, 0.4, "nights stay readable")
	assert_lt(w.haze(20.0).x, 37.0, "mist comes closer")
	w.fixed_kind = ""
	w.fixed_clock = -1.0
	Weather.on = false
	play.look_at_sky()
	assert_eq(w.kind, "clear")
	assert_gt(w.clock, 0.25, "no nights when it is off")
	Weather.on = true
	w.fixed_season = -1
	w.fixed_clock = -1.0
	play.look_at_sky()
	assert_eq(JSON.stringify([play.campaign.gold, play.campaign.food, play.campaign.ticks]), before)

func test_trees() -> void:
	for kind: String in BuildingArt.TREES:
		var near := BuildingArt.tree(kind)
		var old: bool = kind in ["pine", "maple", "blossom", "willow", "palm", "birch"]
		assert_true(BuildingArt.is_art(near), kind)
		for d: Array in [[10.0, 900 if old else 480], [30.0, 240 if old else 120], [90.0, 40]]:
			assert_lte(BuildingArt.version(near, d[0]).get_faces().size() / 3, d[1], "%s at %d" % [kind, d[0]])
		assert_eq(BuildingArt.version(BuildingArt.far_tree(kind), 10.0).get_faces().size(), (near.get_meta("mid") as ArrayMesh).get_faces().size(), "trees in the unknown land start one version lighter")
		assert_eq(BuildingArt.version(BuildingArt.far_tree(kind), 30.0), near.get_meta("far"))
		assert_has(BuildingArt.WOOD, kind)
	assert_eq(BuildingArt.kind_at(Vector2(12.3, 40.9)), BuildingArt.kind_at(Vector2(12.3, 40.9)))
	for tier in [1, 2, 3]:
		assert_true(BuildingArt.is_art(BuildingModels.mesh("tree", tier, Vector2i.ONE)), "tree tier %d" % tier)

func test_bath_models() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("public_bath", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "bath %d" % tier)
		for d: Array in [[10.0, 5000], [30.0, 1900 if tier == 3 else 2800], [90.0, 300]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "bath %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "bath %d stays on its plot" % tier)
	assert_ne(BuildingModels.mesh("public_bath", 2, Vector2i(2, 2)), BuildingModels.mesh("public_bath", 3, Vector2i(2, 2)))

func test_halls_and_residences() -> void:
	for id: String in ["builders_hall", "fighter_house", "cleric_house", "mage_house"]:
		for tier in [1, 2, 3]:
			var near := BuildingModels.mesh(id, tier, Vector2i.ONE)
			assert_true(BuildingArt.is_art(near), "%s %d" % [id, tier])
			for d: Array in [[10.0, 650], [30.0, 480], [90.0, 120]]:
				var m := BuildingArt.version(near, d[0])
				assert_lte(m.get_faces().size() / 3, d[1], "%s %d at distance %d" % [id, tier, d[0]])
				var box := m.get_aabb()
				assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "%s %d stays on its plot" % [id, tier])
	play.test_town()
	var shown := {}
	for b: Town.Building in play.campaign.town.living():
		if b.rect.position.y == play.house_row.y + 2 or b.rect.position.y == play.cleric_row.y + 2 or b.rect.position.y == play.mage_row.y + 2:
			shown["%s %d" % [b.id, b.tier()]] = true
	for what: String in ["public_bath 1", "builders_hall 1", "builders_hall 2", "builders_hall 3", "fighter_house 1", "fighter_house 2", "fighter_house 3", "cleric_house 1", "cleric_house 2", "cleric_house 3", "mage_house 1", "mage_house 2", "mage_house 3"]:
		assert_has(shown, what, "the test town shows it")
	play.leave_test_town()

func test_gardens_in_the_trees() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("secret_garden", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "garden %d" % tier)
		for d: Array in [[10.0, [1800, 2300, 4500][tier - 1]], [30.0, [800, 900, 1700][tier - 1]], [90.0, 340]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "garden %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "garden %d stays on its plot" % tier)
	assert_ne(BuildingModels.mesh("secret_garden", 1, Vector2i(2, 2)), BuildingModels.mesh("secret_garden", 2, Vector2i(2, 2)), "an upgrade shows")
	assert_eq(BuildingArt.drawn_tier("secret_garden", 2), 2)
	assert_eq(BuildingArt.drawn_tier("secret_garden", 4), 3, "without art of its own a tier keeps the look of the tier before")

func test_enchanted_woods() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("enchanted_woods", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "woods %d" % tier)
		for d: Array in [[10.0, 4800], [30.0, 1700], [90.0, 540]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "woods %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "woods %d stay on their plot" % tier)
	play.test_town()
	assert_gte(play.wood_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_temples() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("temple", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "temple %d" % tier)
		for d: Array in [[10.0, [1000, 2400, 3600]], [30.0, [450, 1000, 1700]], [90.0, [200, 480, 540]]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1][tier - 1], "temple %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "temple %d stays on its plot" % tier)
	play.test_town()
	assert_gte(play.temple_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_air_docks() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("air_docks", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "air docks %d" % tier)
		for d: Array in [[10.0, 1400], [30.0, 640], [90.0, 260]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "air docks %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "air docks %d stay on their plot, ships and all" % tier)
	assert_eq(play.campaign.footprint("air_docks"), Vector2i(2, 2), "the sheet gives them four tiles")
	play.test_town()
	assert_gte(play.dock_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_airships_circle_the_docks_and_bomb_raiders() -> void:
	var near := BuildingArt.mesh("airship", 1)
	assert_true(BuildingArt.is_art(near))
	for d: Array in [[10.0, 1400], [30.0, 640], [90.0, 260]]:
		var m := BuildingArt.version(near, d[0])
		assert_lte(m.get_faces().size() / 3, d[1], "airship at distance %d" % d[0])
		assert_true(AABB(Vector3(-1.5, -1.0, -1.5), Vector3(3.0, 3.0, 3.0)).encloses(m.get_aabb()), "the airship keeps its size")
	play._begin(7) # always the same town: in a random one the share of near bombs is anything from half to all
	play._sample_town("town")
	var c: Campaign = play.campaign
	var air: Airships = play.airships
	var docks := c.town.living().filter(func(b: Town.Building) -> bool: return b.id == "air_docks")
	assert_gt(docks.size(), 0)
	var b: Town.Building = docks[0]
	for level: int in [1, 4]:
		b.level = level
		air.fly(0.1)
		assert_true(air.ship.is_empty(), "only the third tier has a ship")
	b.level = 7
	air.fly(0.1)
	assert_false(air.ship.is_empty())
	var ship := air.ship
	var turned := 0.0
	for i in 400:
		var was: Vector2 = ship.at - b.centre()
		air.fly(0.1)
		var now: Vector2 = ship.at - b.centre()
		turned += absf(was.angle_to(now))
		assert_between(now.length(), 1.8, 3.8, "in peace it stays near its docks")
	assert_gt(turned, TAU, "and flies round them")
	var still: Vector2 = ship.at
	air.fly(0.0)
	assert_eq(ship.at, still, "it stands still with the game")
	c.wave = 7
	c.bosses_beaten = 3
	c.start_raid()
	var close := 0
	var bombs := 0
	for i in 1000:
		c.frame(play.STEP)
		if not c.in_raid():
			break
		for e: Dictionary in c.field.events:
			if e.what == "bomb":
				assert_eq(e.by, b.idx, "the bomb says whose it is")
				bombs += 1
				var p: Vector3 = play.view.to_world(e.x, e.y)
				close += int((ship.at as Vector2).distance_to(Vector2(p.x, p.z)) < 6.0)
		play._field_events()
		air.fly(play.STEP)
	assert_gt(bombs, 5)
	assert_gt(close * 2, bombs, "most bombs fall from near above")
	b.alive = false
	air.fly(0.1)
	assert_true(air.ship.is_empty(), "no docks, no ship")
	assert_false(air.bomb(Vector3.ZERO))

## One ship for the town: every further dock adds 3% speed and 3% damage, and the cycle's gear counts as for the towers.
func test_air_docks_hit_slightly_harder_than_a_tower() -> void:
	var tower := float(play.campaign.field.params(play.campaign.field.abil.ab_bld_tower_shot).damage_per_tier)
	var docks: Array = play.campaign.field.params(play.campaign.field.abil.ab_bld_air_docks_shot).damage_by_tier
	for tier in [1, 2, 3]:
		assert_between(float(docks[tier]) / (tower * tier), 1.05, 1.15, "tier %d" % tier)

func test_more_air_docks_make_the_one_airship_stronger() -> void:
	var rates := []
	var harm := []
	var blows := []
	for docks: int in [1, 11]:
		play._sample_town("town")
		var c: Campaign = play.campaign
		c.town.buildings.filter(func(b: Town.Building) -> bool: return b.id == "air_docks").map(func(b: Town.Building) -> void: b.alive = false)
		for i in docks:
			var b := Town.Building.new()
			b.id = "air_docks"
			b.idx = c.town.buildings.size()
			b.rect = Rect2i(20 + 3 * i, 30, 2, 2)
			b.level = 7
			b.built = true
			b.alive = true
			c.town.buildings.append(b)
		c.wave = 7
		c.start_raid()
		c.frame(play.STEP) # raiders get their attack
		var raid := c.field
		var foe := raid.raiders[0]
		var foes: Array[Raider] = [foe]
		if docks == 1: # one bomb in each cycle
			for k in 3:
				raid.gear_tier = [1.0, 1.6, 2.4][k]
				foe.hp = 1e9
				raid._airship(c.town.airship_docks()[0], 1, foes, 9.0)
				blows.append(1e9 - foe.hp)
			raid.gear_tier = 1.0
		foe.max_hp = 1e9
		foe.hp = 1e9
		raid.events.clear()
		var ready := c.town.airship_docks()
		assert_eq(ready.size(), docks)
		for i in 6000: # five minutes
			raid._airship(ready[0], ready.size(), foes, 0.05)
		rates.append(raid.events.filter(func(e: Dictionary) -> bool: return e.what == "bomb").size())
		harm.append((1e9 - foe.hp) / raid.wave_average()[1] * (100.0 + foe.armor)) # no two raids are the same
		play.airships.fly(0.1)
		assert_eq(play.airships.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D).size(), 1, "never more than one ship")
		ready[0].upgrading = true
		assert_eq(c.town.airship_docks().size(), docks - 1, "docks being improved don't count")
		if docks > 1:
			assert_eq(play.airships.home(), ready[1], "and the ship sails from the next")
		ready[0].upgrading = false
	assert_almost_eq(float(rates[1]) / rates[0], 1.3, 0.02)
	assert_almost_eq(blows[1] / blows[0], 1.6, 0.001)
	assert_almost_eq(blows[2] / blows[0], 2.4, 0.001)
	assert_almost_eq(harm[1] / rates[1] / (harm[0] / rates[0]), 1.3, 0.001)

func test_bosses_shout_their_line_from_the_sheet() -> void:
	var c: Campaign = play.campaign
	c.start_raid()
	var lines := {}
	for row: Dictionary in play.data.rows("Bosses"):
		var boss := c.field.new_raider("goblin", 1000.0, 1.0, 0.0, 30.0)
		boss.boss = true
		boss.boss_id = row.id
		c.field.raiders = [boss] as Array[Raider]
		play.crowd.draw(0.05)
		c.field.events.clear()
		c.field.event("boss_cast", boss.x, boss.y, {"boss": boss})
		play._field_events()
		assert_eq(play.hud._speech_text.text, row.shout, row.id)
		lines[row.shout] = true
		if row.id == "goblin_king":
			play._speak(0.1)
			assert_eq(play.shouting, boss)
			play.hud.toast("A message")
			play._speak(0.1)
			assert_gt(play.hud._speech.position.y, play.hud._toasts.position.y + 20.0, "below the messages")
			play._speak(3.0)
			assert_eq(play.hud._speech_text.text, "", "and is quiet again")
	assert_eq(lines.size(), play.data.rows("Bosses").size(), "each has a line of its own")
	assert_false(lines.has(""))

func test_every_boss_and_raider_has_its_own_picture() -> void:
	for row: Dictionary in play.data.rows("Bosses"):
		if row.id in ["frost_giant", "tarasque"]: # the elder boss borrows the Frost Giant's until its own is drawn
			continue
		var r := Raider.new()
		r.boss = true
		r.boss_id = row.id
		assert_ne(Crowd.sprite_of(r), "boss_frost_giant", row.id)
	for row: Dictionary in play.data.rows("Monsters"):
		var r := Raider.new()
		r.kind = row.id
		assert_true(row.id == "goblin" or Crowd.sprite_of(r) != "r_goblin", row.id)

func test_granaries() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("granary", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "granary %d" % tier)
		for d: Array in [[10.0, 1100], [30.0, 650], [90.0, 150]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "granary %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "granary %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("granary"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.granary_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_barracks() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("barracks", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "barracks %d" % tier)
		for d: Array in [[10.0, 2000], [30.0, 1050], [90.0, 400]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "barracks %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "barracks %d stay on their plot" % tier)
	assert_eq(play.campaign.footprint("barracks"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.barracks_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_magic_mills() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("magic_mill", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "magic mill %d" % tier)
		for d: Array in [[10.0, 1400], [30.0, 750], [90.0, 200]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "magic mill %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "magic mill %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("magic_mill"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.mill_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_mage_schools() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("university", tier, Vector2i(3, 3))
		assert_true(BuildingArt.is_art(near), "university %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 3500], [30.0, 1500], [90.0, 250]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "university %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.5 and box.position.z >= -1.5 and box.end.x <= 1.5 and box.end.z <= 1.5, "university %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("university"), Vector2i(3, 3), "nine tiles")
	play.test_town()
	assert_gte(play.school_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_scribes() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("scribery", tier, Vector2i(1, 1))
		assert_true(BuildingArt.is_art(near), "scribery %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1100], [30.0, 650], [90.0, 160]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "scribery %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "scribery %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("scribery"), Vector2i(1, 1), "one tile")
	play.test_town()
	assert_gte(play.scribe_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_keeps() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("keep", tier, Vector2i(3, 3))
		assert_true(BuildingArt.is_art(near), "keep %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 3700], [30.0, 2200], [90.0, 290]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "keep %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.5 and box.position.z >= -1.5 and box.end.x <= 1.5 and box.end.z <= 1.5, "keep %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("keep"), Vector2i(3, 3), "nine tiles")
	play.test_town()
	assert_gte(play.keep_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_foresters_camps() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("foresters_camp", tier, Vector2i(1, 1))
		assert_true(BuildingArt.is_art(near), "foresters_camp %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1400], [30.0, 580], [90.0, 180]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "foresters_camp %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "foresters_camp %d stays on its plot" % tier)
	var tall := [1, 2, 3].map(func(t: int) -> float: return BuildingModels.mesh("foresters_camp", t, Vector2i(1, 1)).get_aabb().end.y)
	assert_true(tall[0] < tall[1] and tall[1] < tall[2], "the trees are taller in each tier")
	assert_eq(play.campaign.footprint("foresters_camp"), Vector2i(1, 1), "one tile")
	play.test_town()
	assert_gte(play.forester_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_thief_houses() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("thief_house", tier, Vector2i(1, 1))
		assert_true(BuildingArt.is_art(near), "thief_house %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1600], [30.0, 520], [90.0, 205]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "thief_house %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "thief_house %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("thief_house"), Vector2i(1, 1), "one tile")
	play.test_town()
	assert_gte(play.thief_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_thieves_guilds() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("thieves_guild", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "thieves_guild %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1800], [30.0, 640], [90.0, 230]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "thieves_guild %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "thieves_guild %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("thieves_guild"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.guild_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_gambling_halls() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("gambling_hall", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "gambling_hall %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1800], [30.0, 660], [90.0, 230]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "gambling_hall %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "gambling_hall %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("gambling_hall"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.gamble_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_reliquaries() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("reliquary", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "reliquary %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 2100], [30.0, 740], [90.0, 230]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "reliquary %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "reliquary %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("reliquary"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.relic_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_observatories() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("prism_array", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "prism_array %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 2450], [30.0, 880], [90.0, 270]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "prism_array %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "prism_array %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("prism_array"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.star_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_nexuses() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("elemental_nexus", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "elemental_nexus %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 2450], [30.0, 880], [90.0, 270]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "elemental_nexus %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "elemental_nexus %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("elemental_nexus"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.nexus_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_contracts() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("continental", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "continental %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 2450], [30.0, 880], [90.0, 270]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "continental %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "continental %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("continental"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.contract_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_buildings_turn() -> void:
	play.campaign.gold = 5000
	var turn_key := InputEventKey.new()
	turn_key.keycode = KEY_F
	turn_key.pressed = true
	# While it is placed
	play.start_build("inn")
	play.turn_building()
	play._unhandled_input(turn_key)
	assert_almost_eq(play.view._ghost.rotation.y, PI, 0.001, "the player sees it turn")
	play.confirm_place()
	var inn: Town.Building = play.campaign.town.living()[-1]
	assert_eq(inn.turn, 2)
	_run(10.0)
	# On its page, also when it can't be moved
	var at := inn.rect
	var gold: int = play.campaign.gold
	play.hud.open("building", inn)
	for b: Button in play.hud._content.find_children("*", "Button", true, false):
		if b.text == "Turn":
			b.pressed.emit()
			break
	assert_eq(inn.turn, 3)
	assert_eq(play.hud.page, "building", "its page stays open for one more")
	play._unhandled_input(turn_key)
	assert_eq(inn.turn, 0, "four turns and it is round")
	assert_eq([inn.rect, play.campaign.gold], [at, gold], "it stays where it is, for nothing")
	# While it is moved: turning alone is enough
	play.start_move(inn)
	assert_eq(play._why(), "same")
	play.turn_building()
	assert_eq(play._why(), "")
	play.confirm_place()
	assert_eq([inn.turn, inn.rect], [1, at])
	assert_false(play.hud._place.visible)
	play.start_move(inn)
	play.turn_building()
	play.stop_placing()
	assert_eq(inn.turn, 1, "cancelled")
	# It is saved, and older towns still open
	var d: Dictionary = JSON.parse_string(SaveGame.text(play.campaign))
	var again := SaveGame.unpack(play.data, d)
	assert_eq(again.town.living()[-1].turn, 1)
	for b: Dictionary in d.buildings:
		b.erase("turn")
	assert_eq(SaveGame.unpack(play.data, d).town.living()[-1].turn, 0)

func test_turned_buildings_look_and_feel_right() -> void:
	play.test_town()
	var n := 0
	for b: Town.Building in play.campaign.town.living():
		var before: Transform3D = play.view._stands(b, play.view._model(b))
		play.campaign.turn(b, 1 + n % 3)
		var after: Transform3D = play.view._stands(b, play.view._model(b))
		assert_almost_eq(after.basis.z, before.basis.z.rotated(Vector3.UP, (1 + n % 3) * PI * 0.5), Vector3.ONE * 0.01, b.id)
		assert_eq(before.origin, after.origin)
		n += 1
	play.view.refresh()
	# What lies around a turned building is lifted to the land that is under it now
	var slope := func(p: Vector2) -> float: return p.x
	var h := BuildingArt.spots(Vector2.ZERO, 0.0, slope, PI * 0.5)
	for i in 4:
		var s := BuildingArt.SPOTS[i]
		assert_almost_eq(h[i], (Basis(Vector3.UP, PI * 0.5) * Vector3(s.x, 0, s.y)).x, 0.001)
	# and a tap still finds what is seen
	play.rig.focus = Vector3(play.relic_row.x + 4.0, 0.5, play.relic_row.y + 3.6)
	play.rig._process(0.016)
	for x in range(300, 1000, 70):
		for y in range(200, 560, 60):
			var from: Vector3 = play.rig.project_ray_origin(Vector2(x, y))
			var dir: Vector3 = play.rig.project_ray_normal(Vector2(x, y))
			assert_eq(play.view.building_on_ray(from, dir), _seen_on(from, dir), "%d, %d" % [x, y])
	play.leave_test_town()

func test_the_test_town_menu_leads_to_every_row() -> void:
	play.test_town()
	play.hud.open("menu")
	var names: Array = play.hud._content.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Go to"))
	assert_eq(names.size(), Pages.ROWS.size() + 1)
	assert_eq(names[0].text, "Go to the assassins' houses", "the newest buildings come first")
	for b: Button in names:
		assert_false(b.disabled, b.text)
	names[0].pressed.emit()
	assert_eq(play.hud.page, "", "it closes the menu to show them")
	play.leave_test_town()

func test_jewelers() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("jeweler", tier, Vector2i(1, 1))
		assert_true(BuildingArt.is_art(near), "jeweler %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1060], [30.0, 400], [90.0, 100]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "jeweler %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "jeweler %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("jeweler"), Vector2i(1, 1), "one tile")
	play.test_town()
	assert_gte(play.jewel_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_mines() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("mine", tier, Vector2i(1, 1))
		assert_true(BuildingArt.is_art(near), "mine %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1250], [30.0, 660], [90.0, 190]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "mine %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -0.5 and box.position.z >= -0.5 and box.end.x <= 0.5 and box.end.z <= 0.5, "mine %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("mine"), Vector2i(1, 1), "one tile")
	play.test_town()
	assert_gte(play.mine_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_forges() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("forge", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "forge %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 1450], [30.0, 660], [90.0, 250]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "forge %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "forge %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("forge"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.forge_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_armories() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("armory", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "armory %d" % tier)
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
		for d: Array in [[10.0, 2050], [30.0, 850], [90.0, 250]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "armory %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "armory %d stays on its plot" % tier)
	assert_eq(play.campaign.footprint("armory"), Vector2i(2, 2), "four tiles")
	play.test_town()
	assert_gte(play.armory_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_item_pictures() -> void:
	var sheet := preload("res://assets/ui/items.png").get_size()
	for row: Dictionary in MasterData.new().rows("Equipment"):
		var id: String = row.id
		var pic := ItemArt.picture(id)
		assert_not_null(pic, "%s has a picture" % id)
		if pic != null:
			assert_true(Rect2(Vector2.ZERO, sheet).encloses(pic.region), "%s: its picture is on the sheet" % id)


func test_mills_turn() -> void:
	var middles := {20: Vector3(0.27716, 1.3125, 0.27716), 21: Vector3(-0.29139, 2.1125, 0.50861), 22: Vector3(0, 0.4375, 0), 23: Vector3(0, 0.4875, -0.275)}
	var code := (load("res://game/shaders/turning.gdshaderinc") as ShaderInclude).code
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("magic_mill", tier, Vector2i(2, 2)) as ArrayMesh
		for m: ArrayMesh in [near, near.get_meta("mid"), near.get_meta("far")]:
			var box := {}
			for s in m.get_surface_count():
				var a := m.surface_get_arrays(s)
				for i in a[Mesh.ARRAY_VERTEX].size():
					var k := roundi(a[Mesh.ARRAY_TEX_UV2][i].y)
					if k >= 20:
						box[k] = box.get(k, AABB(a[Mesh.ARRAY_VERTEX][i], Vector3.ZERO)).expand(a[Mesh.ARRAY_VERTEX][i])
			assert_eq(box.keys().size(), 2 if tier == 3 else 1, "mill %d has its turning parts" % tier)
			for k: int in box:
				assert_almost_eq((box[k] as AABB).get_center().y, (middles[k] as Vector3).y, 0.03, "part %d turns around its own middle" % k)
				assert_true(code.contains(["vec3(0.27716, 1.3125, 0.27716)", "vec3(-0.29139, 2.1125, 0.50861)", "vec3(0.0, 0.4375, 0.0)", "vec3(0.0, 0.4875, -0.275)"][k - 20]), "the shader knows that middle")

func test_no_ground_under_granaries_barracks_and_mills() -> void:
	for i in 9:
		var near := BuildingModels.mesh(["granary", "barracks", "magic_mill"][i / 3], i % 3 + 1, Vector2i(2, 2)) as ArrayMesh
		assert_true(BuildingArt.stands_free(near), "no ground and no base of its own")
		assert_lt(near.get_aabb().position.y, -0.95, "the feet reach deep enough for steep land")
	play.test_town()
	var view: TownView = play.view
	for b: Town.Building in play.campaign.town.buildings:
		if b.id in ["granary", "barracks", "magic_mill"] and b.alive:
			var h := BuildingArt.spots(b.centre(), view.base(b.rect), view.ground)
			for i in 4:
				assert_almost_eq(h[i] + view.base(b.rect), view.ground(b.centre() + BuildingArt.SPOTS[i]), 0.001, "things around it stand on the land")
	play.leave_test_town()

func test_inns() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("inn", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "inn %d" % tier)
		for d: Array in [[10.0, [800, 1300, 1800]], [30.0, [400, 550, 650]], [90.0, [160, 260, 340]]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1][tier - 1], "inn %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "inn %d stays on its plot" % tier)
	play.test_town()
	assert_gte(play.inn_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_markets() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("marketplace", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_art(near), "market %d" % tier)
		for d: Array in [[10.0, 2600], [30.0, 1450], [90.0, 520]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "market %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "market %d stays on its plot" % tier)
	play.test_town()
	assert_gte(play.market_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_arenas() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("arena", tier, Vector2i(4, 4))
		assert_true(BuildingArt.is_art(near), "arena %d" % tier)
		for d: Array in [[10.0, 3500], [30.0, 1700], [90.0, 480]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "arena %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -2.0 and box.position.z >= -2.0 and box.end.x <= 2.0 and box.end.z <= 2.0, "arena %d stays on its plot" % tier)
	play.test_town()
	assert_gte(play.arena_row.x, 0, "the test town has room for all three")
	play.leave_test_town()

func test_bases_follow_the_building() -> void:
	# On a slope a round arena stands on round stone, never on a square block
	for what: Array in [["arena", 1, 4], ["arena", 3, 4], ["public_bath", 1, 2], ["tower", 2, 1], ["builders_hall", 1, 1]]:
		var size := Vector2i.ONE * int(what[2])
		var near := BuildingModels.mesh(what[0], what[1], size)
		var line := BuildingArt.outline(near)
		assert_gt(line.size(), 5, "%s %d is no square" % [what[0], what[1]])
		var m := BuildingArt.plinth(size, near)
		assert_ne(m, BuildingArt.plinth(size))
		var box := m.get_aabb()
		assert_true(box.size.x <= size.x + 0.01 and box.size.z <= size.y + 0.01)
		var facing_out := 0
		var up := 0
		var a := m.surface_get_arrays(0)
		for i in range(0, a[Mesh.ARRAY_VERTEX].size(), 3):
			var n: Vector3 = a[Mesh.ARRAY_NORMAL][i]
			var c: Vector3 = (a[Mesh.ARRAY_VERTEX][i] + a[Mesh.ARRAY_VERTEX][i + 1] + a[Mesh.ARRAY_VERTEX][i + 2]) / 3.0
			var wound: Vector3 = (a[Mesh.ARRAY_VERTEX][i + 2] - a[Mesh.ARRAY_VERTEX][i]).cross(a[Mesh.ARRAY_VERTEX][i + 1] - a[Mesh.ARRAY_VERTEX][i])
			assert_gt(wound.dot(n), 0.0, "every face can be seen from its own side")
			if n.y > 0.9:
				up += 1
			elif n.dot(c - box.get_center()) > 0.0:
				facing_out += 1
		assert_eq(facing_out, line.size() * 2)
		assert_eq(up, line.size() - 2)

func test_smoke_and_steam() -> void:
	for key: String in Smoke.PLACES: # every place belongs to a finished model, and chimneys smoke from the top of something
		assert_true(ResourceLoader.exists("res://assets/buildings/%s_near.res" % key), key)
		var box := (load("res://assets/buildings/%s_near.res" % key) as ArrayMesh).get_aabb()
		for p: Array in Smoke.PLACES[key]:
			var at := Vector3(p[0], p[1], p[2]) / 8.0
			assert_true(box.grow(0.05).has_point(at), "%s smokes from inside its own shape" % key)
	play.test_town()
	play.view.refresh()
	var smoke: Smoke = play.view.smoke
	var n := smoke.multimesh.instance_count
	assert_gt(n, 100, "the test town has chimneys and pools")
	assert_lt(n, 1500)
	smoke.look_from(12.0)
	assert_true(smoke.visible)
	smoke.look_from(80.0)
	assert_false(smoke.visible, "nobody sees it from the realm view")
	for b: Town.Building in play.campaign.town.living(): # building sites are cold
		b.built = false
	play.view.refresh()
	assert_eq(smoke.multimesh.instance_count, 0)
	play.leave_test_town()

func test_watercolour_can_be_turned_off() -> void:
	var near := BuildingModels.mesh("tower", 1, Vector2i.ONE)
	assert_true(BuildingArt.is_terraced(BuildingModels.mesh("farm", 1, Vector2i(2, 2))), "the copy with ink directions keeps its marks")
	var mat: ShaderMaterial = near.surface_get_material(0)
	for wet: bool in [false, true]:
		Paint.turn(wet)
		assert_eq(mat.get_shader_parameter("wet"), wet)
		assert_eq(play.view._ground.get_shader_parameter("wet"), wet)
		assert_eq(mat.next_pass != null, wet, "ink only on wet paper")
		assert_string_contains((mat.get_shader_parameter("surfaces") as Resource).resource_path, "surfaces_wet" if wet else "surfaces.png")
	assert_null((near.get_meta("mid") as ArrayMesh).surface_get_material(0).next_pass, "no ink from afar")
	var a: TextureLayered = load("res://assets/buildings/surfaces.png")
	var b: TextureLayered = load("res://assets/buildings/surfaces_wet.png")
	assert_eq(a.get_layers(), b.get_layers(), "run tools/building_kit/tools/make_watercolour.py after changing the sheet")

func test_farms_follow_the_land() -> void:
	for tier in [1, 2, 3]:
		var near := BuildingModels.mesh("farm", tier, Vector2i(2, 2))
		assert_true(BuildingArt.is_terraced(near), "farm %d" % tier)
		for d: Array in [[10.0, 1050], [30.0, 600], [90.0, 240]]:
			var m := BuildingArt.version(near, d[0])
			assert_lte(m.get_faces().size() / 3, d[1], "farm %d at distance %d" % [tier, d[0]])
			var box := m.get_aabb()
			assert_true(box.position.x >= -1.0 and box.position.z >= -1.0 and box.end.x <= 1.0 and box.end.z <= 1.0, "farm %d stays on its plot" % tier)
	assert_eq(BuildingArt.lay(Vector2.ZERO, func(_p: Vector2) -> float: return 1.0)[0], 0.0, "flat land: not turned")
	for down: Vector2 in [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0), Vector2(0.3, 0.9)]:
		var land := func(p: Vector2) -> float: return -0.4 * p.dot(down)
		var lie := BuildingArt.lay(Vector2(5, 5), func(p: Vector2) -> float: return land.call(p - Vector2(5, 5)))
		var front := Basis(Vector3.UP, lie[0]) * Vector3(0, 0, 1)
		assert_gt(Vector2(front.x, front.z).dot(down), 0.7, "the front looks downhill")
		var h: Color = lie[1]
		assert_true(h.r > h.g and h.g > h.b and h.b > h.a, "the steps go down")
		for i in 4: # no hill sticks out of a field
			for x: float in [-1.0, 0.0, 1.0]:
				assert_lte(land.call(Vector2(x, BuildingArt.STEPS[i]).rotated(-lie[0])), h[i] + 0.05)

func test_buildings_stand_on_the_hills() -> void:
	for x in range(20, 58, 3):
		for size: Vector2i in [Vector2i.ONE, Vector2i(2, 2), Vector2i(4, 4)]:
			var r := Rect2i(Vector2i(x, 20), size)
			for corner: Vector2 in [Vector2(r.position), Vector2(r.end)]:
				assert_lte(play.view.ground(corner), play.view.base(r) + 0.001, "the uphill side is not buried")
	var home := Campaign.HOME
	for y in range(40 - home, 40 + home + 1, 4): # soft slopes only in the town of cycle 1
		for x in range(40 - home, 40 + home - 1, 4):
			assert_lt(absf(play.view.ground(Vector2(x, y)) - play.view.ground(Vector2(x + 2, y))), 0.70) # two tiles at 0.35, the limit test_land.gd keeps on 120 lands

func test_finished_models_and_the_test_town() -> void:
	var c: Campaign = play.campaign
	c.gold = 4321
	play.save()
	play.test_town(40)
	assert_true(play.testing)
	assert_gt(play.campaign.town.living().filter(func(b: Town.Building) -> bool: return b.id == "public_bath" and b.tier() == 3).size(), 10)
	var near := BuildingModels.mesh("public_bath", 3, Vector2i(2, 2))
	assert_true(BuildingArt.is_art(near))
	assert_lte(near.get_aabb().size.x, 2.0, "it stays on its plot")
	assert_false(BuildingArt.is_art(BuildingModels.mesh("cottage_only", 1, Vector2i(2, 2))), "no files, so it keeps its simple model")
	play.view.refresh()
	for d: Array in [[10.0, near], [40.0, near.get_meta("mid")]]:
		play.rig.zoom_to(d[0], true)
		play.view._process(0.0)
		assert_eq(play.view._art[near].mesh, d[1])
	play.order("order_nobody_knows")
	play.leave_test_town()
	assert_false(play.testing)
	assert_eq(play.campaign.gold, 4321, "the own town is back")

func test_music_follows_the_raid_and_sounds_are_made() -> void:
	play._process(0.02)
	assert_eq(play.music.playing, "peace")
	play.campaign.start_raid()
	play._process(0.02)
	assert_eq(play.music.playing, "raid")
	for what: String in Sfx.BOOK:
		var w := Sfx.make(what)
		assert_eq(w.data.size(), int(Sfx.BOOK[what][2] * Sfx.RATE) * 2, what)
	for what: String in play.HEARD.values():
		assert_true(Sfx.BOOK.has(what), what)
	play.hud.open("menu")
	assert_string_contains(_texts(), "David Joiner, aka Talin")
	play.music.volume = 0.3
	play.sfx.volume = 0.0
	play.brightness = 0.8
	play.save_settings()
	play.music.volume = 1.0
	play.brightness = 1.0
	play.load_settings()
	assert_almost_eq(play.music.volume, 0.3, 1e-6)
	assert_eq(play.sfx.volume, 0.0)
	assert_almost_eq(play.view.env.adjustment_brightness, WorldView.LIGHT * 0.8, 1e-5, "one setting for the whole picture")
	play.sfx.play("hit")
	DirAccess.remove_absolute("user://test_settings.json")

func test_two_fingers_sliding_together_tilt_the_view() -> void:
	var rig: CameraRig = play.rig
	_touch(0, Vector2(200, 300), true)
	_touch(1, Vector2(300, 300), true)
	for i in 10:
		_drag(0, Vector2(200, 300 - i * 10), Vector2(200, 290 - i * 10))
		_drag(1, Vector2(300, 300 - i * 10), Vector2(300, 290 - i * 10))
		rig._two_fingers()
	assert_lt(rig.tilt, -3.0, "up: look at the mountains")
	assert_almost_eq(rig.distance, 24.0, 0.01)
	assert_almost_eq(rig.yaw, play.VIEW_YAW, 1e-6, "sliding is not turning")
	for i in 12:
		_drag(1, Vector2(300, 200), Vector2(200, 200) + Vector2(100, 0).rotated((i + 1) * 0.05))
		rig._two_fingers()
	assert_gt(absf(rig.yaw - play.VIEW_YAW), 0.2, "a real twist still turns it")
	rig.tilt = -999.0
	rig.place()
	assert_gt(rig.global_position.y, play.view.ground(Vector2(rig.global_position.x, rig.global_position.z)) + 1.0, "never inside a hill")

func test_a_lost_building_is_never_silent() -> void:
	var c: Campaign = play.campaign
	c.gold = 99999
	var b := c.build("inn", c.free_tile("inn"))
	b.built = true
	play.view.refresh()
	c.start_raid()
	c.town.damage(b, 9999.0)
	c.field.event("razed", 0, 0, {"building": b})
	play._field_events()
	play.view.refresh()
	var said := " ".join(play.hud._toasts.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	assert_string_contains(said, "Guest House destroyed")
	assert_string_contains(said, "no open road")
	assert_eq(play.view.ruins, [b.rect] as Array[Rect2i])
	play._count_losses()
	said = " ".join(play.hud._toasts.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	assert_string_contains(said, "1 x Guest House")

func test_the_screen_shows_every_building_through_a_boss_raid() -> void:
	var c: Campaign = play.campaign
	for y in range(26, 54, 3):
		for x in range(26, 54, 3):
			if c.why_not("inn", Vector2i(x, y)) == "":
				c.chop(Rect2i(x, y, 2, 2))
				var b := c._place("inn", Vector2i(x, y))
				b.built = true
	c.town.changed()
	c.rank = 8
	c.field.rank = 8
	var all := c.town.living().size()
	assert_gt(all, 50)
	c.start_raid()
	c.field.raiders.clear()
	c.field.call_boss()
	for i in 60 * 20:
		c.field.monolith = 1500.0
		c.field.boss.hp = c.field.boss.max_hp
		c.frame(0.05)
		if i % 40 == 0:
			play._field_events()
			play.view.refresh()
	assert_eq(c.town.living().size(), all)
	var inn := BuildingModels.mesh("inn", 1, Vector2i(2, 2))
	var drawn := 0
	for n: Node in play.view._batches:
		if is_instance_valid(n) and n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh.mesh == inn:
			drawn += (n as MultiMeshInstance3D).multimesh.instance_count
	assert_eq(drawn, c.town.living().filter(func(b: Town.Building) -> bool: return b.id == "inn" and b.built and b.tier() == 1).size(), "all of them are on the screen")
	assert_true(play.view.ruins.is_empty())
	var copy := SaveGame.unpack(play.data, JSON.parse_string(SaveGame.text(c)))
	assert_eq(copy.town.living().size(), all, "and come back when the town is loaded")

func _who_dies_falls_over(crowd: Crowd) -> void:
	var field := crowd.campaign.field
	var r: Raider = field.raiders[0]
	r.kind = "ogre"
	crowd._bodies.erase(r)
	crowd.draw(0.05)
	r.hp = r.max_hp * 0.7
	crowd.draw(0.05)
	assert_gt(crowd._bodies[r].hurt, 0.0, "a hard blow makes it reel")
	assert_true(crowd._bodies[r].act.clip.begins_with("hurt"))
	crowd._bodies[r].hurt = 0.0
	r.hp *= 0.7
	crowd.draw(0.05)
	assert_lte(crowd._bodies[r].hurt, 0.0, "but not at every blow")
	var before := crowd.fallen()
	r.hp = 0.0
	field.raiders.erase(r)
	crowd.draw(0.05)
	assert_eq(crowd.fallen(), before + 1)
	assert_true(crowd._fallen[-1].act.clip.begins_with("fall"))
	for i in 120:
		crowd.draw(0.05)
	assert_eq(crowd.fallen(), 0, "and is gone after a while")
	var boss := Raider.new()
	boss.boss = true
	boss.boss_id = "purger"
	boss.max_hp = 100.0
	boss.hp = 100.0
	field.raiders.append(boss)
	crowd.draw(0.05)
	crowd.call_out(boss)
	crowd.draw(0.05)
	assert_eq(crowd._bodies[boss].act.clip, "purger_call", "a boss calls when it uses its power")
	boss.hp = 0.0
	field.raiders.erase(boss)
	crowd.draw(0.05)
	assert_eq(crowd._fallen[-1].act.clip, "purger_fall", "and falls in its own way")
	var h: Hero = crowd.campaign.heroes[0]
	h.avatar_time = 30.0
	for i in 30:
		crowd.draw(0.05)
	assert_eq(crowd._bodies[h].grown, 2.0, "twice as tall in the form of the Reliquary")
	h.avatar_time = 0.0
	for i in 30:
		crowd.draw(0.05)
	assert_eq(crowd._bodies[h].grown, 1.0, "and back")

func test_a_or_an_before_a_name() -> void:
	assert_eq(Look.a("Oathsworn"), "an Oathsworn")
	assert_eq(Look.a("Smith"), "a Smith")
	assert_eq(Look.a("University"), "a University")
	var h: Hero = play.campaign.heroes[0]
	h.set_job("Oathsworn")
	play.hud.open("hero", h)
	assert_string_contains(_texts(), "Knows the work of an Oathsworn")

func test_sending_all_shows_the_chances_the_parties_really_have() -> void:
	var c: Campaign = play.campaign
	c.food = 9999
	for i in 6:
		c._join(HeroFactory.roll(play.data, c.rng, ["fighter", "cleric", "mage", "thief"][i % 4], "human", true))
	for h in c.heroes:
		h.level = 14
	var shown := c.quests.share_out()
	assert_gt(shown.size(), 1)
	var away := {}
	for one in shown:
		for h: Hero in one[1]:
			assert_false(away.has(h), "a hero goes only once")
			away[h] = true
	play.order("send_all")
	assert_eq(c.quests.trips.map(func(t: Quests.Trip) -> int: return t.chance), shown.map(func(one: Array) -> int: return one[2]))

func test_a_quest_succeeds_as_often_as_it_says() -> void:
	var c: Campaign = play.campaign
	var books := c.ledger()
	var won := 0
	for i in 4000:
		var t := Quests.Trip.new()
		t.quest = c.quests.board[0]
		t.chance = 98
		c.events.clear()
		c.quests._home(t, books)
		won += int(c.events[-1].won)
	assert_between(won / 40.0, 97.0, 99.0, "98% means 98 of 100")
	c.events.clear()
