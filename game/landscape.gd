class_name Landscape
extends TerrainGen
## The land of one game: soft slopes where the town grows, a river with a lake beside it, hills, and mountains all around
## that reach beyond the map. Looks only: no rule asks for height or water, and neither ever lies where one can build.

const MARGIN := 44 ## the land goes on this far past the map
const TOWN := 22.0 ## the largest known area, half its side: nothing steep or wet in here
const WATER := -0.30
const BED := -1.05
const SIDES: Array[Vector2] = [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]

var wide: int ## corners along one side, margin included
var high: PackedFloat32Array ## heights of the whole land, corner by corner
var side := Vector2(1, 0) ## the river runs on this side of the town, and the highest mountains stand behind it
var image: Image ## the heights as a picture, for the shaders

var _roll := FastNoiseLite.new()
var _hill := FastNoiseLite.new()
var _ridge := FastNoiseLite.new()
var _lanes: Array[Vector2] = []
var _camps: Array[Vector2] = []
var _c: float
var _phase := 0.0

func _init(size: int, seed_value: int, lanes: Array[Vector2], camps: Array[Vector2]) -> void:
	super(size, seed_value, 0.0)
	_c = size * 0.5
	_lanes = lanes
	_camps = camps
	_phase = fposmod(seed_value * 1.37, TAU)
	for it: Array in [[_roll, 0.034, 1], [_hill, 0.030, 4], [_ridge, 0.024, 4]]:
		it[0].seed = seed_value + it[2]
		it[0].noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		it[0].frequency = it[1]
		it[0].fractal_octaves = it[2]
	# the side the fewest roads lead to
	var least := INF
	for i in 4:
		var s := SIDES[(i + seed_value) % 4]
		var used := 0.0
		for l in _lanes:
			used += maxf(0.0, l.dot(s))
		if used < least - 0.01:
			least = used
			side = s
	wide = n + 2 * MARGIN + 1
	high.resize(wide * wide)
	image = Image.create_empty(wide, wide, false, Image.FORMAT_RH)
	for y in wide:
		for x in wide:
			var h := _shape(Vector2(x - MARGIN, y - MARGIN))
			high[y * wide + x] = h
			image.set_pixel(x, y, Color(h, 0, 0))
	for y in n + 1:
		for x in n + 1:
			corner[y * (n + 1) + x] = high[(y + MARGIN) * wide + x + MARGIN]

func height_at(x: float, y: float) -> float:
	var cx := clampf(x + MARGIN, 0.0, wide - 1.001)
	var cy := clampf(y + MARGIN, 0.0, wide - 1.001)
	var i := int(cx)
	var j := int(cy)
	var k := j * wide + i
	return lerpf(lerpf(high[k], high[k + 1], cx - i), lerpf(high[k + wide], high[k + wide + 1], cx - i), cy - j)

func ground_at(p: Vector2) -> float:
	return height_at(p.x, p.y)

func slope_at(p: Vector2) -> float:
	return Vector2(height_at(p.x + 0.5, p.y) - height_at(p.x - 0.5, p.y), height_at(p.x, p.y + 0.5) - height_at(p.x, p.y - 0.5)).length()

## [along the river, away from the town] measured from the middle of the map.
func _by_river(p: Vector2) -> Vector2:
	var d := p - Vector2(_c, _c)
	return Vector2(d.dot(side.orthogonal()), d.dot(side))

## How far out the river runs at this point of its way.
func river_at(along: float) -> float:
	var bend := 1.5 * sin(along * 0.10 + _phase) + 0.9 * sin(along * 0.23 + _phase * 2.0)
	var out := 27.6 + bend - 2.4 * smoothstep(24.0, 33.0, absf(along)) # closer in where the strongholds stand
	return out + 0.35 * maxf(0.0, absf(along) - 42.0)

func river_point(along: float, more := 0.0) -> Vector2:
	return Vector2(_c, _c) + side.orthogonal() * along + side * (river_at(along) + more)

## From the water's edge; below 0 is in it.
func shore(p: Vector2) -> float:
	var q := _by_river(p)
	var stream := absf(q.y - river_at(q.x)) - (1.35 + 0.4 * sin(q.x * 0.31 + _phase))
	var lake_at := Vector2(4.0 * sin(_phase), river_at(4.0 * sin(_phase)) + 4.6)
	var d := (q - lake_at) / Vector2(7.2, 4.4)
	var lake := (d.length() - 1.0) * 4.4 + 0.5 * sin(d.angle() * 5.0 + _phase)
	return minf(stream, lake)

func _road(p: Vector2) -> float:
	var d := p - Vector2(_c, _c)
	var best := INF
	for l in _lanes:
		var along := d.dot(l)
		if along > 0.0:
			best = minf(best, absf(d.cross(l)))
	return best

func _shape(p: Vector2) -> float:
	var d := p - Vector2(_c, _c)
	var box := maxf(absf(d.x), absf(d.y))
	var far := d.length()
	var h := 0.62 + 0.95 * _roll.get_noise_2d(p.x, p.y)
	h = clampf(h, 0.06, 1.45) * smoothstep(2.5, 11.0, far) + 0.12 * (1.0 - smoothstep(2.5, 11.0, far)) # level around the Monolith
	var wild := smoothstep(TOWN, TOWN + 11.0, box)
	h += maxf(0.0, _hill.get_noise_2d(p.x, p.y) + 0.30) * 2.4 * wild
	# mountains: sharp crests, highest behind the river, lower where the roads come from
	var crest := 1.0 - absf(_ridge.get_noise_2d(p.x, p.y)) * 1.9
	var face := 0.5 + 0.5 * d.normalized().dot(side) if far > 0.1 else 0.0
	var peak := (0.35 * smoothstep(29.0, 42.0, far) + 0.65 * smoothstep(42.0, 74.0, far)) * (0.55 + 0.45 * face)
	h += maxf(0.0, crest) * maxf(0.0, crest) * 13.0 * peak
	h = lerpf(minf(h, 0.35 + 0.02 * far), h, smoothstep(2.0, 11.0, _road(p))) # passes for the roads
	for c in _camps:
		h = lerpf(0.55, h, smoothstep(4.4, 8.5, c.distance_to(p)))
	var s := shore(p)
	h = lerpf(minf(h, 0.5), h, smoothstep(0.8, 8.0, s)) # a wide valley
	return lerpf(BED, h, smoothstep(-1.0, 1.9, s))
