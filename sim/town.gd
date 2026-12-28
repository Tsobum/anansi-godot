class_name Town
extends RefCounted
## Buildings on the tile grid: footprints, durability, walls. No nodes.

enum Kind { BUILDING, WALL, TOWER, FIELD }

class Building:
	var idx: int
	var id: String
	var kind: Kind
	var rect: Rect2i
	var level: int
	var durability: float
	var max_durability: float
	var alive := true
	var fire_cd := 0.0
	var bomb_cd := 0.0
	var manager: Hero ## a hero running it

	func centre() -> Vector2:
		return Vector2(rect.position) + Vector2(rect.size) * 0.5

var n: int
var buildings: Array[Building] = []
var at: PackedInt32Array ## building index per tile, -1 = free
var wear := 0 ## goes up whenever a building loses a whole point of durability
var version := 0 ## goes up whenever a building appears or falls

func _init(size: int) -> void:
	n = size
	at.resize(n * n)
	at.fill(-1)

func in_core(t: Vector2i) -> bool:
	var c := n / 2 - 1
	return t.x >= c and t.x <= c + 1 and t.y >= c and t.y <= c + 1

func can_place(rect: Rect2i) -> bool:
	if not Rect2i(0, 0, n, n).encloses(rect):
		return false
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if at[y * n + x] >= 0 or in_core(Vector2i(x, y)):
				return false
	return true

func place(id: String, kind: Kind, rect: Rect2i, durability: float, level := 1) -> Building:
	if not can_place(rect):
		return null
	var b := Building.new()
	b.idx = buildings.size()
	b.id = id
	b.kind = kind
	b.rect = rect
	b.level = level
	b.durability = durability
	b.max_durability = durability
	buildings.append(b)
	_mark(b, b.idx)
	return b

func damage(b: Building, amount: float) -> bool:
	var before := floori(b.durability + 0.5)
	b.durability -= amount
	wear += int(floori(b.durability + 0.5) != before)
	if b.durability > 0.0 or not b.alive:
		return false
	b.alive = false
	_mark(b, -1)
	return true

func rebuild(b: Building) -> void:
	if b.alive:
		return
	b.alive = true
	b.durability = b.max_durability
	_mark(b, b.idx)

func building_at(t: Vector2i) -> Building:
	if t.x < 0 or t.y < 0 or t.x >= n or t.y >= n:
		return null
	var i := at[t.y * n + t.x]
	return null if i < 0 else buildings[i]

func solid_mask() -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(n * n)
	for i in n * n:
		out[i] = 1 if at[i] >= 0 else 0
	return out

## Cost of breaking in through each tile: durability / BREACH_DUR_PER_TILE tiles.
func breach_costs(dur_per_tile: float) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	out.resize(n * n)
	for i in n * n:
		if at[i] >= 0:
			out[i] = buildings[at[i]].durability / dur_per_tile
	return out

func _mark(b: Building, value: int) -> void:
	for y in range(b.rect.position.y, b.rect.end.y):
		for x in range(b.rect.position.x, b.rect.end.x):
			at[y * n + x] = value
	version += 1
