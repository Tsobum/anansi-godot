class_name StressTown
extends RefCounted
## Builds the two G1 test towns from master data v2 (real ids, footprints, durability).

static func build(data: MasterData, n: int, rule: EnemyPaths.Rule, seed_value: int) -> Town:
	var t := Town.new(n)
	var rng := SimRng.new(seed_value)
	var c := n / 2
	if rule == EnemyPaths.Rule.MAZE:
		_core(t, data, rng, c, 9)
		# square rings with one gap each, on alternating sides: a long but always open maze
		var side := 0
		for r in range(11, c - 7, 4):
			_ring(t, c, r, [side], 1)
			for k in range(-r + 3, r - 2, 7):
				for p: Vector2i in [Vector2i(c + k, c - r + 1), Vector2i(c + k, c + r - 2), Vector2i(c - r + 1, c + k), Vector2i(c + r - 2, c + k)]:
					if rng.next() < 0.45:
						t.place("tower", Town.Kind.TOWER, Rect2i(p, Vector2i.ONE), 30, rng.range_i(1, 10))
			side = (side + 2) % 4 if side < 2 else (side + 3) % 4
	else:
		_core(t, data, rng, c, 17)
		var wall := 20
		_ring(t, c, wall, [0, 1, 2, 3], 2)
		for k in range(-wall + 2, wall - 1, 5): # towers behind the parapet
			for p: Vector2i in [Vector2i(c + k, c - wall + 1), Vector2i(c + k, c + wall - 2), Vector2i(c - wall + 1, c + k), Vector2i(c + wall - 2, c + k)]:
				t.place("tower", Town.Kind.TOWER, Rect2i(p, Vector2i.ONE), 30, rng.range_i(1, 10))
		for i in 400: # fields outside the wall
			var p := Vector2i(rng.range_i(c - 32, c + 31), rng.range_i(c - 32, c + 31))
			if maxi(absi(p.x - c), absi(p.y - c)) > wall + 2 and _roomy(t, Rect2i(p, Vector2i(2, 2))):
				t.place("farm", Town.Kind.FIELD, Rect2i(p, Vector2i(2, 2)), 10, rng.range_i(1, 10))
	return t

static func _ring(t: Town, c: int, r: int, gaps: Array, half_gap: int) -> void:
	for k in range(-r, r):
		var gap := absi(k) <= half_gap - 1 or k == -half_gap
		if not (gap and 0 in gaps): t.place("wall", Town.Kind.WALL, Rect2i(c + k, c - r, 1, 1), 40)
		if not (gap and 1 in gaps): t.place("wall", Town.Kind.WALL, Rect2i(c + r - 1, c + k, 1, 1), 40)
		if not (gap and 2 in gaps): t.place("wall", Town.Kind.WALL, Rect2i(c + k, c + r - 1, 1, 1), 40)
		if not (gap and 3 in gaps): t.place("wall", Town.Kind.WALL, Rect2i(c - r, c + k, 1, 1), 40)

## Every building line in the game, spaced so there is a street between them.
static func _core(t: Town, data: MasterData, rng: SimRng, c: int, r: int) -> void:
	var lines: Array = data.rows("Buildings").filter(func(b: Dictionary) -> bool: return b.in_game and not b.id in ["farm", "tree", "tower", "mine"])
	for i in 3000:
		var b: Dictionary = lines[i % lines.size()]
		var f: PackedStringArray = str(b.get("footprint", "2x2")).split("x")
		var size := Vector2i(int(f[0]), int(f[1]))
		var p := Vector2i(rng.range_i(c - r, c + r - size.x), rng.range_i(c - r, c + r - size.y))
		var rect := Rect2i(p, size)
		if rect.grow(1).intersects(Rect2i(c - 2, c - 2, 4, 4)) or not _roomy(t, rect):
			continue
		var level := rng.range_i(1, 10)
		var col := "durability_l%d" % (1 if level < 4 else 4 if level < 7 else 7)
		t.place(b.id, Town.Kind.BUILDING, rect, float(b.get(col, 10)), level)

static func _roomy(t: Town, rect: Rect2i) -> bool:
	return t.can_place(rect) and t.can_place(rect.grow(1))
