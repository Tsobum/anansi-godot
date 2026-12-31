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
	var built := true
	var upgrading := false
	var work_left := 0.0 ## seconds until it is built or upgraded
	var gifts: Array[int] = [] ## tiers whose upgrade cost nothing: no refund for them either
	var free := false ## its first level cost nothing: no refund for it
	var tutorial := false ## the two starter buildings don't count for rank
	var revives := 0 ## Temple: revives ready
	var revive_wait := 0
	var turn := 0 ## quarter turns to the left, seen from above; only for the eye

	func works() -> bool:
		return alive and built

	## A building shoots only when it is finished and not being upgraded.
	func fights() -> bool:
		return alive and built and not upgrading

	## Raiders walk through groves and ruins.
	func blocks() -> bool:
		return id != "tree" and durability > 0.0

	func tier() -> int:
		return 3 if level >= 7 else 2 if level >= 4 else 1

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
	b.manager = null
	_mark(b, -1)
	return true

func remove(b: Building) -> void:
	if b.alive:
		b.alive = false
		b.manager = null
		_mark(b, -1)

func move(b: Building, to: Vector2i) -> bool:
	_mark(b, -1)
	var there := Rect2i(to, b.rect.size)
	var ok := can_place(there)
	if ok:
		b.rect = there
	_mark(b, b.idx)
	return ok

func living() -> Array[Building]:
	return buildings.filter(func(b: Building) -> bool: return b.alive)

## Tier 3 air docks ready for a raid, oldest first. The town's one airship sails from the first; the others make it stronger.
func airship_docks() -> Array[Building]:
	return buildings.filter(func(b: Building) -> bool: return b.id == "air_docks" and b.fights() and b.tier() >= 3)

## Call when a building was finished, upgraded or got another manager.
func changed() -> void:
	version += 1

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
		out[i] = 1 if at[i] >= 0 and buildings[at[i]].blocks() else 0
	return out

## Cost of breaking in through each tile: durability / BREACH_DUR_PER_TILE tiles.
func breach_costs(dur_per_tile: float) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	out.resize(n * n)
	for i in n * n:
		if at[i] >= 0 and buildings[at[i]].blocks():
			out[i] = buildings[at[i]].durability / dur_per_tile
	return out

func _mark(b: Building, value: int) -> void:
	for y in range(b.rect.position.y, b.rect.end.y):
		for x in range(b.rect.position.x, b.rect.end.x):
			at[y * n + x] = value
	version += 1
