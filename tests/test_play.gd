extends GutTest
## The game screen, played without a display: every page opens, orders work, raids run and dialogs can be answered.

var play: Node3D

func before_each() -> void:
	play = load("res://game/play.tscn").instantiate()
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
		assert_gt(_texts().length(), 40, page)
		play.hud.close()
	play.hud.open("hero", play.campaign.heroes[0])
	assert_string_contains(_texts(), "Health")
	play.hud.open("building", play.campaign.town.buildings[0])
	assert_string_contains(_texts(), "food per tick")
	play.hud.open("quest", play.campaign.quests.board[0])
	assert_string_contains(_texts(), "chance")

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
	assert_string_contains(_texts(), "On the way")

func test_a_raid_is_shown_and_won() -> void:
	play.campaign.next_raid = 1
	_run(14.4)
	assert_true(play.campaign.in_raid())
	_run(2.0)
	assert_gt(play.crowd._sheets.size(), 2)
	assert_string_contains(play.hud._strip_text.text, "Raid 1")
	_run(40.0)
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
