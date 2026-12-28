class_name FlowField
extends RefCounted
## Distance to the Monolith for every tile. Same rule as the HTML build (getFlowField / breachPick):
## 8 neighbours, steps cost 1 / 1.414, no cutting past a building corner.
## Two uses: the open-route field (buildings block) and the breach field (a building costs extra to enter).
##
## Bucket queue instead of a heap: every step costs at least 1, so tiles in one bucket of width 1
## can't improve each other. That makes the build linear in the number of tiles.
## begin() + advance(n) spreads a rebuild over several frames; walkers keep using the previous field.

const DIAG := 1.414
const FAR := 1e9 ## no route

var n: int
var stride: int ## n + 2: a border of blocked tiles removes every bounds check
var dist: PackedFloat64Array
var done := false

var _block: PackedByteArray
var _cost: PackedFloat64Array
var _buckets: Array[PackedInt32Array]
var _b := 0
var _i := 0

func _init(size: int) -> void:
	n = size
	stride = size + 2

func pad(x: int, y: int) -> int:
	return (y + 1) * stride + x + 1

func tile_of(k: int) -> Vector2i:
	return Vector2i(k % stride - 1, k / stride - 1)

## solid: one byte per tile (n*n), 1 = building. enter_cost: empty, or the extra cost of entering each tile (breach field).
func begin(solid: PackedByteArray, enter_cost := PackedFloat64Array()) -> void:
	var size := stride * stride
	_block = PackedByteArray()
	_block.resize(size)
	_block.fill(1)
	dist = PackedFloat64Array()
	dist.resize(size)
	dist.fill(FAR)
	_cost = PackedFloat64Array()
	if not enter_cost.is_empty():
		_cost.resize(size)
	for y in n:
		var row := (y + 1) * stride + 1
		for x in n:
			if enter_cost.is_empty():
				_block[row + x] = solid[y * n + x]
			else:
				_block[row + x] = 0
				_cost[row + x] = enter_cost[y * n + x]
	_buckets = [PackedInt32Array()]
	var c := n / 2 - 1 # the Monolith's 2x2 centre tiles are the goal
	for g: int in [pad(c, c), pad(c + 1, c), pad(c, c + 1), pad(c + 1, c + 1)]:
		_block[g] = 0
		if not _cost.is_empty():
			_cost[g] = 0.0
		dist[g] = 0.0
		_buckets[0].append(g)
	_b = 0
	_i = 0
	done = false

## Settles up to max_tiles tiles; returns true when the field is complete.
func advance(max_tiles: int) -> bool:
	var s := stride
	var offs: Array[int] = [1, -1, s, -s, s + 1, -s + 1, s - 1, -s - 1]
	var breach := not _cost.is_empty()
	var left := max_tiles
	while _b < _buckets.size():
		var bucket := _buckets[_b]
		while _i < bucket.size():
			if left <= 0:
				return false
			var k := bucket[_i]
			_i += 1
			var d := dist[k]
			if int(d) != _b:
				continue # an older, longer entry
			left -= 1
			var base := d + (_cost[k] if breach else 0.0)
			for o in 8:
				var nk := k + offs[o]
				if _block[nk]:
					continue
				var nd := base + 1.0
				if o >= 4:
					nd = base + DIAG
					if not breach:
						# diagonal: both straight neighbours must be open
						var dy := s if o == 4 or o == 6 else -s
						if _block[k + dy] or _block[nk - dy]:
							continue
				if nd < dist[nk]:
					dist[nk] = nd
					var q := int(nd)
					while _buckets.size() <= q:
						_buckets.append(PackedInt32Array())
					_buckets[q].append(nk)
		_b += 1
		_i = 0
	_buckets = []
	done = true
	return true

func build(solid: PackedByteArray, enter_cost := PackedFloat64Array()) -> void:
	begin(solid, enter_cost)
	advance(0x7FFFFFFF)

func distance(x: int, y: int) -> float:
	return dist[pad(x, y)]

func reachable(x: int, y: int) -> bool:
	return dist[pad(x, y)] < FAR

## Next tile toward the Monolith; the tile itself at the goal; (-1, -1) when there is no route.
## Ties go to the first neighbour in reading order, as in the HTML game.
func step_from(x: int, y: int) -> Vector2i:
	var k := pad(x, y)
	if dist[k] >= FAR:
		return Vector2i(-1, -1)
	if dist[k] == 0.0:
		return Vector2i(x, y)
	var breach := not _cost.is_empty()
	var best := -1
	var bd := FAR if breach else dist[k]
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var nk := k + dy * stride + dx
			if nk == k or _block[nk]:
				continue
			var v := dist[nk]
			if breach:
				v += _cost[nk] + (DIAG if dx != 0 and dy != 0 else 1.0)
			elif dx != 0 and dy != 0 and (_block[k + dx] or _block[k + dy * stride]):
				continue
			if v < bd:
				bd = v
				best = nk
	return Vector2i(-1, -1) if best < 0 or dist[best] >= dist[k] else tile_of(best)
