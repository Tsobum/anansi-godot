class_name EnemyPaths
extends RefCounted
## How enemies approach. Two rule sets, one interface:
##  MAZE    (Skirmish): walk any open route, however long; only a boxed-in town is broken into, at the cheapest wall.
##  BEELINE (Permanent): straight at the Monolith, razing every building and field on the way.

enum Rule { MAZE, BEELINE }

const RAZE_REACH := 1 ## beeline: tiles beside the walker that also get razed (walls only when in the way)

var rule: Rule
var town: Town
var dur_per_tile: float
var follow_wear := false ## re-plan the breach with every point of wall damage (exact, but costly on big maps)
var route: FlowField
var breach: FlowField

var _version := -1
var _breach_mark := 0
var _pending: FlowField
var _pending_version := -1

func _init(t: Town, r: Rule, breach_dur_per_tile: float) -> void:
	town = t
	rule = r
	dur_per_tile = breach_dur_per_tile
	refresh()

## Whole rebuild now (start of a raid, tests).
func refresh() -> void:
	_pending = null
	breach = null
	_version = town.version
	if rule == Rule.MAZE:
		route = FlowField.new(town.n)
		route.build(town.solid_mask())

## Rebuild at once if the town changed (small maps and tests).
func refresh_if_changed() -> void:
	if _version != town.version:
		refresh()

## Rebuild spread over ticks: call once a tick with a tile budget.
func update(tile_budget: int) -> void:
	if rule != Rule.MAZE:
		return
	if _pending == null:
		if _version == town.version:
			return
		_pending = FlowField.new(town.n)
		_pending.begin(town.solid_mask())
		_pending_version = town.version
	if _pending.advance(tile_budget):
		route = _pending
		breach = null
		_version = _pending_version
		_pending = null

## Next tile to walk to; (-1, -1) = nothing open, see target_from().
func step_from(t: Vector2i) -> Vector2i:
	if rule == Rule.MAZE:
		return route.step_from(t.x, t.y)
	var c := float(town.n) * 0.5
	var from := Vector2(t) + Vector2(0.5, 0.5)
	var dir := (Vector2(c, c) - from).normalized()
	return Vector2i((from + dir * 1.2).floor())

## The building an enemy on tile t must (or, beelining, wants to) destroy before it moves on; null = walk.
func target_from(t: Vector2i) -> Town.Building:
	if rule == Rule.BEELINE:
		var ahead := town.building_at(step_from(t))
		if ahead != null:
			return ahead
		for dy in range(-RAZE_REACH, RAZE_REACH + 1):
			for dx in range(-RAZE_REACH, RAZE_REACH + 1):
				var b := town.building_at(t + Vector2i(dx, dy))
				if b != null and b.kind != Town.Kind.WALL:
					return b
		return null
	if route.reachable(t.x, t.y):
		return null
	var mark := town.wear if follow_wear else 0
	if breach == null or mark != _breach_mark:
		_breach_mark = mark
		breach = FlowField.new(town.n)
		breach.build(PackedByteArray(), town.breach_costs(dur_per_tile))
	var k := t
	for i in 4 * town.n:
		var nxt := breach.step_from(k.x, k.y)
		if nxt == k or nxt.x < 0:
			return null
		var b := town.building_at(nxt)
		if b != null:
			return b
		k = nxt
	return null
