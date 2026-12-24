class_name AutoRoads
extends RefCounted
## Roads that lay themselves: each building is linked to the nearest road (or the Monolith) by the cheapest path.
## Existing road is cheap, so links merge into streets; slopes are expensive, so roads bend round hills.
## A building placed on a road makes the links through it find a new way.

const GRASS := 10
const ROAD := 3
const TURN_PER_METRE := 40.0 ## slope cost per unit of height difference

var town: Town
var heights: PackedFloat32Array ## one per tile
var uses: PackedInt32Array ## links per tile, 0 = no road
var links := {} ## building idx -> PackedInt32Array of tiles

func _init(t: Town, tile_heights: PackedFloat32Array) -> void:
	town = t
	heights = tile_heights
	uses.resize(t.n * t.n)

func is_road(t: Vector2i) -> bool:
	return uses[t.y * town.n + t.x] > 0

func add(b: Town.Building) -> void:
	var broken: Array[int] = []
	for idx: int in links:
		for k: int in links[idx]:
			if town.at[k] == b.idx:
				broken.append(idx)
				break
	for idx in broken:
		_unlink(idx)
	_link(b)
	for idx in broken:
		_link(town.buildings[idx])

func remove(b: Town.Building) -> void:
	_unlink(b.idx)

func _unlink(idx: int) -> void:
	for k: int in links.get(idx, PackedInt32Array()):
		uses[k] -= 1
	links.erase(idx)

func _link(b: Town.Building) -> void:
	var path := _cheapest(b)
	if path.is_empty():
		return
	for k in path:
		uses[k] += 1
	links[b.idx] = path

## Dijkstra from the building's edge to the Monolith's edge, 4 neighbours, bucket queue.
func _cheapest(b: Town.Building) -> PackedInt32Array:
	var n := town.n
	var dist := PackedInt32Array()
	dist.resize(n * n)
	dist.fill(FlowField.INF)
	var from := PackedInt32Array()
	from.resize(n * n)
	from.fill(-1)
	var buckets: Array[PackedInt32Array] = [PackedInt32Array()]
	var ring := b.rect.grow(1)
	for y in range(ring.position.y, ring.end.y):
		for x in range(ring.position.x, ring.end.x):
			var edge_x := x == ring.position.x or x == ring.end.x - 1
			var edge_y := y == ring.position.y or y == ring.end.y - 1
			if edge_x == edge_y or x < 0 or y < 0 or x >= n or y >= n:
				continue # inside, a corner, or off the map
			var k := y * n + x
			if town.at[k] < 0 and not town.in_core(Vector2i(x, y)):
				dist[k] = 0
				buckets[0].append(k)
	var q := 0
	while q < buckets.size():
		var i := 0
		while i < buckets[q].size():
			var k := buckets[q][i]
			i += 1
			if dist[k] != q:
				continue
			var x := k % n
			var y := k / n
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
				var t := Vector2i(x, y) + d
				if t.x < 0 or t.y < 0 or t.x >= n or t.y >= n:
					continue
				if town.in_core(t):
					return _walk_back(from, k)
				var nk := t.y * n + t.x
				if town.at[nk] >= 0:
					continue
				var step := ROAD if uses[nk] > 0 else GRASS
				step += int(absf(heights[nk] - heights[k]) * TURN_PER_METRE)
				var nd := q + step
				if nd < dist[nk]:
					dist[nk] = nd
					from[nk] = k
					while buckets.size() <= nd:
						buckets.append(PackedInt32Array())
					buckets[nd].append(nk)
		q += 1
	return PackedInt32Array()

func _walk_back(from: PackedInt32Array, k: int) -> PackedInt32Array:
	var path := PackedInt32Array()
	while k >= 0:
		path.append(k)
		k = from[k]
	return path
