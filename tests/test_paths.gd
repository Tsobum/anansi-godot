extends GutTest
## Godot must walk and breach exactly like the HTML build (fixture: tools/make_flow_fixture.js).

var fx: Dictionary

func before_all() -> void:
	fx = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/html_flow.json"))

func _town(c: Dictionary) -> Town:
	var t := Town.new(int(fx.n))
	for w: Array in c.walls:
		t.place("wall", Town.Kind.WALL, Rect2i(int(w[0]) % t.n, int(w[0]) / t.n, 1, 1), w[1])
	return t

func test_rng_matches_html() -> void:
	var r := SimRng.new(7)
	for v: float in fx.rng:
		assert_almost_eq(r.next(), v, 1e-12)

func test_open_routes_match_html() -> void:
	for c: Dictionary in fx.cases:
		var t := _town(c)
		var p := EnemyPaths.new(t, EnemyPaths.Rule.MAZE, 10.0)
		var bad := 0
		for k in t.n * t.n:
			var d := p.route.distance(k % t.n, k / t.n)
			if (roundi(d * 1000.0) if d < FlowField.FAR else -1) != int(c.dist[k]):
				bad += 1
		assert_eq(bad, 0, "tiles with a different distance, %d walls" % c.walls.size())

func test_breach_costs_and_picks_match_html() -> void:
	for c: Dictionary in fx.cases:
		if c.breach.is_empty():
			continue
		var t := _town(c)
		var f := FlowField.new(t.n)
		f.build(PackedByteArray(), t.breach_costs(10.0))
		var bad := 0
		for k in t.n * t.n:
			if roundi(f.distance(k % t.n, k / t.n) * 1000.0) != int(c.breach[k]):
				bad += 1
		assert_eq(bad, 0)
		var p := EnemyPaths.new(t, EnemyPaths.Rule.MAZE, 10.0)
		for pick: Array in c.picks:
			var from := Vector2i(int(pick[0]) % t.n, int(pick[0]) / t.n)
			if p.route.reachable(from.x, from.y):
				assert_null(p.target_from(from), "an open maze is always walked")
			elif int(pick[1]) >= 0:
				var b := p.target_from(from)
				assert_eq(b.rect.position.y * t.n + b.rect.position.x, int(pick[1]), "breach wall from %s" % from)

func test_sliced_rebuild_equals_full_build() -> void:
	var t := _town(fx.cases[2])
	var a := FlowField.new(t.n)
	a.build(t.solid_mask())
	var b := FlowField.new(t.n)
	b.begin(t.solid_mask())
	var slices := 1
	while not b.advance(100):
		slices += 1
	assert_gt(slices, 3)
	assert_eq(a.dist, b.dist)

func test_update_swaps_field_after_a_wall_is_placed() -> void:
	var t := Town.new(32)
	var p := EnemyPaths.new(t, EnemyPaths.Rule.MAZE, 10.0)
	var before := p.route.distance(0, 15)
	for y in range(1, 32):
		t.place("wall", Town.Kind.WALL, Rect2i(5, y, 1, 1), 20)
	for i in 40:
		p.update(100)
	assert_gt(p.route.distance(0, 15), before, "the way round is longer")

func test_beeline_goes_straight_and_razes_what_it_meets() -> void:
	var t := Town.new(40)
	var wall := t.place("wall", Town.Kind.WALL, Rect2i(10, 5, 1, 30), 30)
	var field := t.place("farm", Town.Kind.FIELD, Rect2i(5, 18, 2, 2), 10)
	var side_wall := t.place("wall", Town.Kind.WALL, Rect2i(14, 18, 1, 1), 30)
	var p := EnemyPaths.new(t, EnemyPaths.Rule.BEELINE, 10.0)
	var pos := Vector2i(0, 20)
	var razed: Array[Town.Building] = []
	for i in 200:
		if t.in_core(pos):
			break
		var b := p.target_from(pos)
		if b != null:
			razed.append(b)
			t.damage(b, 1000)
		else:
			pos = p.step_from(pos)
	assert_true(t.in_core(pos), "reached the Monolith at %s" % pos)
	assert_eq(razed, [field, wall] as Array[Town.Building], "field beside the way, then the wall in the way")
	assert_true(side_wall.alive, "a wall that isn't in the way is left alone")
