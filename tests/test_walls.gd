extends GutTest
## Owner: buildings are never destroyed while a road is open. Only a boxed-in town is broken into.

var data: MasterData

func before_all() -> void:
	data = MasterData.new(false)

## Rows of Guest Houses and Towers with one free tile between them; closed = a ring of Towers around the Monolith.
func _dense(cycle: int, slot: int, closed := false) -> Campaign:
	var c := Campaign.new_game(data, 900 + slot, 80)
	c.rank = 8
	c.cycle = cycle
	c.field.rank = 8
	c.field.set_cycle(cycle)
	c.field.reach = c.known_tiles() * Raid.TILE
	c.field.trees.clear()
	for b in c.town.living():
		c.town.remove(b)
	var k := c.known_tiles()
	for y in range(40 - k + 1, 40 + k - 3, 3):
		for x in range(40 - k + 1, 40 + k - 3, 3):
			if maxi(absi(x + 1 - 40), absi(y + 1 - 40)) > 5:
				_put(c, "inn" if (x + y * 3) % 5 != 0 else "tower", Vector2i(x, y))
	if closed:
		for i in range(36, 44):
			for t: Vector2i in [Vector2i(i, 36), Vector2i(i, 43), Vector2i(36, i), Vector2i(43, i)]:
				_put(c, "tower", t)
	c.town.changed()
	c.wave = 9
	c.bosses_beaten = slot if cycle == 1 else 7
	c.cycle_bosses = slot
	c.start_raid()
	return c

func _put(c: Campaign, id: String, t: Vector2i) -> void:
	if c.why_not(id, t) == "":
		var b := c._place(id, t)
		b.built = true
		b.level = 7
		b.durability = 70.0
		b.max_durability = 70.0

## Runs until everyone has been at the Monolith; returns how many never came.
func _walk(c: Campaign, seconds: int, shove := false) -> Dictionary:
	var f := c.field
	var dice := SimRng.new(5)
	var out := {"razed": 0, "late": 0, "enraged": false}
	var home := {}
	var all := f.raiders.duplicate()
	for i in seconds * 20:
		for r in f.raiders:
			r.hp = r.max_hp # nobody dies on the way
			if shove and dice.next() < 0.004:
				r.x += dice.range_f(-70.0, 70.0)
				r.y += dice.range_f(-70.0, 70.0)
			if f.gap(r.x, r.y, 0, 0) < 75.0:
				home[r] = true
		f.act(0.05)
		f.monolith = 1500.0
		for b in c.town.living():
			if not shove and b.durability > 0.0 and b.durability < 70.0 and not b == null and f.raiders.all(func(r: Raider) -> bool: return r.breaching == null):
				b.durability = 70.0 # shock waves at the Monolith are another matter
		for e in f.events:
			out.razed += int(e.what == "razed")
		f.events.clear()
		if all.all(func(r: Raider) -> bool: return home.has(r)):
			break
	for r: Raider in all:
		out.late += int(not home.has(r))
		out.enraged = out.enraged or r.enraged
	return out

func test_no_building_falls_while_a_road_is_open() -> void:
	for cycle in [1, 6]:
		var c := _dense(cycle, cycle)
		assert_true(c.field.spare)
		c.heroes.clear()
		var got := _walk(c, 110)
		assert_eq(got.razed, 0, "cycle %d" % cycle)
		assert_eq(got.late, 0, "everybody still arrives, cycle %d" % cycle)

func test_thrown_about_they_find_the_road_again() -> void:
	var c := _dense(1, 3)
	c.heroes.clear()
	var got := _walk(c, 130, true)
	assert_eq([got.razed, got.late], [0, 0])

func test_every_boss_walks_in_without_breaking_anything() -> void:
	for cycle in [1, 2, 3]:
		for slot in 7:
			var c := _dense(cycle, slot)
			c.heroes.clear()
			c.field.raiders.clear()
			c.field.call_boss()
			var boss := c.field.boss
			var got := _walk(c, 75)
			assert_eq([got.razed, got.late], [0, 0], boss.boss_id)

func test_a_boxed_in_town_is_still_broken_into() -> void:
	var c := _dense(1, 6, true)
	c.heroes.clear()
	c.field.raiders.clear()
	c.field.call_boss()
	var got := _walk(c, 120)
	assert_eq(got.late, 0, "it gets in")
	assert_between(got.razed, 1, 3)
	assert_true(got.enraged)

## One long corridor, back and forth: several hundred steps.
func _snake() -> Campaign:
	var c := _dense(6, 2)
	for b in c.town.living():
		c.town.remove(b)
	for ring in [20, 17, 14, 11, 8, 5]: # squares inside each other, each with one gap, on opposite sides
		var gap_at := Vector2i(40 - ring, 40) if (ring / 3) % 2 == 0 else Vector2i(40 + ring - 1, 40)
		for i in range(40 - ring, 40 + ring):
			for t: Vector2i in [Vector2i(i, 40 - ring), Vector2i(i, 40 + ring - 1), Vector2i(40 - ring, i), Vector2i(40 + ring - 1, i)]:
				if t != gap_at:
					_put(c, "tower", t)
	c.town.changed()
	return c

func test_a_very_long_maze_is_walked_to_the_end() -> void:
	var c := _snake()
	c.heroes.clear()
	c.field.paths.refresh()
	var longest := 0
	var start := Vector2i.ZERO
	for name_: String in c.lanes:
		var at := Vector2i((Vector2(40, 40) + Raid.DIRS[name_].normalized() * (c.known_tiles() - 0.6)).floor())
		var steps := 0
		var t := at
		while steps < 5000:
			var nxt := c.field.paths.route.step_from(t.x, t.y)
			if nxt == t or nxt.x < 0:
				break
			t = nxt
			steps += 1
		assert_true(c.town.in_core(t), "the road goes all the way")
		if steps > longest:
			longest = steps
			start = at
	gut.p("longest road: %d steps" % longest)
	assert_gt(longest, 260)
	c.field.raiders.clear()
	c.field.call_boss()
	var got := _walk(c, 900)
	assert_eq([got.razed, got.late], [0, 0], "no wall is touched, however long it takes")

func test_the_dots_reach_the_monolith_too() -> void:
	var c := _snake()
	var view := TownView.new()
	add_child_autofree(view)
	view.show_campaign(c, 3)
	view.show_routes(true)
	var near := INF
	for d in view.dots:
		near = minf(near, (d[0] as Vector2).distance_to(Vector2(40, 40)))
	assert_gt(view.dots.size(), 520)
	assert_lt(near, 2.5)
