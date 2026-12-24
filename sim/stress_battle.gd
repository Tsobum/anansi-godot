class_name StressBattle
extends RefCounted
## G1 speed test, not the game rules (those are G2): the right number of fighters, pathing, target searches,
## towers and breaches at 20 Hz, so the CPU cost is realistic. The fallen come back, so the load stays constant.

const DT := 0.05
const PX := 32.0 ## px per tile in master data
const CELL := 4 ## tiles per search cell
const HERO := 0
const UNIT := 1
const RAIDER := 2
const BOSS := 3
const HERO_CLASSES: Array[String] = ["fighter", "cleric", "mage", "archer", "paladin"]
const RAIDERS: Array[String] = ["goblin", "hobgoblin", "ogre", "skeleton", "troll"]

var town: Town
var paths: EnemyPaths
var land: TerrainGen
var rng: SimRng
var count := 0
var kind: PackedByteArray
var sprite: Array[String] = []
var pos: PackedVector2Array
var prev: PackedVector2Array
var height: PackedFloat32Array
var prev_height: PackedFloat32Array
var face: PackedVector2Array
var hp: PackedFloat32Array
var max_hp: PackedFloat32Array
var atk: PackedFloat32Array
var speed: PackedFloat32Array
var reach: PackedFloat32Array
var cooldown: PackedFloat32Array
var down: PackedFloat32Array ## seconds until it comes back, 0 = standing
var target: PackedInt32Array
var post: PackedVector2Array ## heroes: guard post; units: offset from their hero
var leader: PackedInt32Array
var acting: PackedByteArray ## 0 idle, 1 walking, 2 attacking
var enraged := false
var squad_size: PackedInt32Array ## per hero (index = hero index)
var shots: Array[Array] = [] ## [from: Vector2, to: Vector2, time left]
var fallen: Array[Array] = [] ## [building, seconds until it is rebuilt]
var kills := 0
var breaches := 0
var step := 0

var _towers: Array[Town.Building] = []
var _foe_cells: Array[PackedInt32Array] = []
var _own_cells: Array[PackedInt32Array] = []
var _side: int
var _min_breach: Dictionary
var _enrage: float
var _gates: Array[Vector2] = []

func _init(data: MasterData, t: Town, terrain: TerrainGen, rule: EnemyPaths.Rule, heroes: int, units_of: PackedInt32Array, raiders: int, seed_value: int) -> void:
	town = t
	land = terrain
	rng = SimRng.new(seed_value)
	paths = EnemyPaths.new(t, rule, float(data.tuning("BREACH_DUR_PER_TILE")))
	_min_breach = data.tuning("BREACH_MIN_SEC")
	_enrage = 2.0
	_side = ceili(float(t.n) / CELL)
	var c := t.n * 0.5
	_gates = [Vector2(1.5, c), Vector2(c, 1.5), Vector2(t.n - 1.5, c + 3)]
	for b in t.buildings:
		if b.kind == Town.Kind.TOWER:
			_towers.append(b)
	squad_size = units_of
	var hero_ring := 13.0 if rule == EnemyPaths.Rule.MAZE else 22.5
	for h in heroes:
		var cls := HERO_CLASSES[h % HERO_CLASSES.size()]
		var row := data.row("Classes", cls)
		var a := TAU * h / heroes
		# guard posts on a square ring, in the corridor / outside the wall
		var d := Vector2.from_angle(a)
		var p := Vector2(c, c) + d / maxf(absf(d.x), absf(d.y)) * hero_ring
		_add(HERO, cls, p, row.base_hp, row.base_atk, row.move_spd, row.attack_range_px)
		post[count - 1] = p
	for h in heroes:
		var drawn := Squads.drawn(units_of[h])
		for u in drawn:
			var weight := Squads.weight(units_of[h])
			_add(UNIT, sprite[h], pos[h], 60.0 * weight, 4.0 * weight, 50, 28)
			leader[count - 1] = h
			var a := TAU * u / drawn
			post[count - 1] = Vector2.from_angle(a) * (0.9 + 0.5 * (u % 2))
	for r in raiders:
		var id := RAIDERS[r % RAIDERS.size()]
		var row := data.row("Monsters", id)
		_add(RAIDER, "r_" + id, _spawn_point(), row.base_hp, row.base_atk, row.move_spd, 28)
	var king := data.row("Bosses", "goblin_king")
	_add(BOSS, "boss_goblin_king", _gates[0], king.base_hp * 10.0, king.base_atk, king.move_spd, 45)
	# start mid-raid: spread the raiders along their way in
	for i in count:
		if kind[i] >= RAIDER:
			var walk := rng.range_i(0, int(route_length(pos[i]) * 0.8))
			for k in walk:
				var nxt := paths.step_from(Vector2i(pos[i]))
				if nxt.x < 0 or town.building_at(nxt) != null:
					break
				pos[i] = Vector2(nxt) + Vector2(0.5, 0.5)
		height[i] = land.height_at(pos[i].x, pos[i].y)
	prev = pos.duplicate()
	prev_height = height.duplicate()

func route_length(p: Vector2) -> float:
	if paths.rule == EnemyPaths.Rule.BEELINE:
		return 40.0
	var d := paths.route.distance(int(p.x), int(p.y))
	return 0.0 if d >= FlowField.INF else d / 1000.0

func _add(k: int, spr: String, p: Vector2, h: float, a: float, spd_px: float, range_px: float) -> void:
	kind.append(k)
	sprite.append(spr)
	pos.append(p)
	prev.append(p)
	height.append(0.0)
	prev_height.append(0.0)
	face.append(Vector2(0, 1))
	hp.append(h)
	max_hp.append(h)
	atk.append(a)
	speed.append(spd_px / PX)
	reach.append(maxf(range_px / PX, 1.0))
	cooldown.append(rng.next())
	down.append(0.0)
	target.append(-1)
	post.append(Vector2.ZERO)
	leader.append(-1)
	acting.append(0)
	count += 1

func _spawn_point() -> Vector2:
	return _gates[rng.range_i(0, _gates.size() - 1)] + Vector2(rng.range_f(-1.2, 1.2), rng.range_f(-1.2, 1.2))

func tick() -> void:
	step += 1
	prev = pos.duplicate()
	prev_height = height.duplicate()
	paths.update(1500)
	_fill_cells()
	for i in count:
		if down[i] > 0.0:
			down[i] -= DT
			if down[i] <= 0.0:
				_revive(i)
			continue
		cooldown[i] -= DT
		if (i + step) % 8 == 0 or (target[i] >= 0 and down[target[i]] > 0.0):
			target[i] = _nearest(i)
		if kind[i] >= RAIDER:
			_enemy(i)
		else:
			_defender(i)
		if pos[i] != prev[i]:
			height[i] = land.height_at(pos[i].x, pos[i].y)
	_fire_towers()
	for k in range(fallen.size() - 1, -1, -1):
		fallen[k][1] -= DT
		if fallen[k][1] <= 0.0:
			town.rebuild(fallen[k][0])
			fallen.remove_at(k)
	for k in range(shots.size() - 1, -1, -1):
		shots[k][2] -= DT
		if shots[k][2] <= 0.0:
			shots.remove_at(k)

func _fill_cells() -> void:
	var cells := _side * _side
	_foe_cells.resize(cells)
	_own_cells.resize(cells)
	for k in cells:
		_foe_cells[k] = PackedInt32Array()
		_own_cells[k] = PackedInt32Array()
	for i in count:
		if down[i] > 0.0:
			continue
		var k := clampi(int(pos[i].y) / CELL, 0, _side - 1) * _side + clampi(int(pos[i].x) / CELL, 0, _side - 1)
		if kind[i] >= RAIDER:
			_foe_cells[k].append(i)
		else:
			_own_cells[k].append(i)

func _nearest(i: int) -> int:
	return _nearest_to(pos[i], _own_cells if kind[i] >= RAIDER else _foe_cells, 2.5 if kind[i] >= RAIDER else maxf(4.0, reach[i]))

func _nearest_to(p: Vector2, cells: Array[PackedInt32Array], radius: float) -> int:
	var best := -1
	var bd := radius * radius
	var x0 := clampi(int(p.x - radius) / CELL, 0, _side - 1)
	var x1 := clampi(int(p.x + radius) / CELL, 0, _side - 1)
	for cy in range(clampi(int(p.y - radius) / CELL, 0, _side - 1), clampi(int(p.y + radius) / CELL, 0, _side - 1) + 1):
		for cx in range(x0, x1 + 1):
			for j in cells[cy * _side + cx]:
				var d := p.distance_squared_to(pos[j])
				if d < bd:
					bd = d
					best = j
	return best

func _enemy(i: int) -> void:
	var t := target[i]
	if t >= 0 and pos[i].distance_to(pos[t]) <= reach[i] + 0.4:
		_attack(i, t)
		return
	var tile := Vector2i(pos[i])
	if town.in_core(tile) or pos[i].distance_to(Vector2(town.n, town.n) * 0.5) < 1.8:
		_fall(i) # reached the Monolith: goes round again
		return
	var b := paths.target_from(tile)
	if b != null:
		var gap := b.centre() - pos[i]
		var close := float(maxi(b.rect.size.x, b.rect.size.y)) * 0.5 + 0.9
		if maxf(absf(gap.x), absf(gap.y)) > close:
			_walk(i, b.centre())
			return
		face[i] = gap.normalized()
		acting[i] = 2
		if kind[i] == BOSS and paths.rule == EnemyPaths.Rule.MAZE and not enraged:
			enraged = true
			atk[i] *= _enrage
		var min_sec := float(_min_breach.boss if kind[i] == BOSS else _min_breach.raider)
		if town.damage(b, minf(atk[i] * 0.16, b.max_durability / min_sec) * DT):
			breaches += 1
			fallen.append([b, 12.0])
		return
	var nxt := paths.step_from(tile)
	if nxt.x >= 0:
		# keep a personal lane inside the tile so a wave doesn't walk in single file
		var lane := Vector2(0.5 + 0.28 * sin(i * 2.4), 0.5 + 0.28 * cos(i * 1.7))
		_walk(i, Vector2(nxt) + lane)

func _defender(i: int) -> void:
	var home := post[i]
	if kind[i] == UNIT:
		home = pos[leader[i]] + post[i]
	var t := target[i]
	if t >= 0:
		var d := pos[i].distance_to(pos[t])
		if d <= reach[i]:
			_attack(i, t)
			return
		if pos[i].distance_to(home) < 5.0:
			_walk(i, pos[t])
			return
	if pos[i].distance_to(home) > 0.15:
		_walk(i, home)
	else:
		acting[i] = 0

func _walk(i: int, to: Vector2) -> void:
	var d := to - pos[i]
	var l := d.length()
	if l < 0.001:
		return
	face[i] = d / l
	pos[i] += face[i] * minf(l, speed[i] * DT)
	acting[i] = 1

func _attack(i: int, t: int) -> void:
	face[i] = (pos[t] - pos[i]).normalized()
	acting[i] = 2
	if cooldown[i] > 0.0:
		return
	cooldown[i] = 1.1
	if reach[i] > 2.0:
		shots.append([pos[i], pos[t], 0.15])
	_hurt(t, atk[i])

func _hurt(t: int, amount: float) -> void:
	hp[t] -= amount
	if hp[t] <= 0.0:
		_fall(t)

func _fall(i: int) -> void:
	if kind[i] == RAIDER:
		kills += 1
	down[i] = 1.0
	target[i] = -1

func _revive(i: int) -> void:
	down[i] = 0.0
	hp[i] = max_hp[i]
	if kind[i] >= RAIDER:
		pos[i] = _spawn_point()
	elif kind[i] == UNIT:
		pos[i] = pos[leader[i]] + post[i]
	else:
		pos[i] = post[i]
	prev[i] = pos[i]
	height[i] = land.height_at(pos[i].x, pos[i].y)
	prev_height[i] = height[i]

func _fire_towers() -> void:
	for k in _towers.size():
		if (k + step) % 24 != 0 or not _towers[k].alive:
			continue
		var from := _towers[k].centre()
		var t := _nearest_to(from, _foe_cells, 5.5)
		if t >= 0:
			shots.append([from, pos[t], 0.2])
			_hurt(t, 35.0)
