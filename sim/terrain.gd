class_name TerrainGen
extends RefCounted
## Height map for a new game: same seed, same land. Flat in the middle so a town always fits.

var n: int
var corner: PackedFloat32Array ## (n+1)^2 corner heights

func _init(size: int, seed_value: int, hill := 4.5, flat := 0.30, cap := INF) -> void:
	n = size
	corner.resize((n + 1) * (n + 1))
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_octaves = 4
	noise.frequency = 0.022
	var c := n * 0.5
	for y in n + 1:
		for x in n + 1:
			var far := smoothstep(flat, 0.95, Vector2(x - c, y - c).length() / c)
			var h := (noise.get_noise_2d(x, y) * 0.5 + 0.35) * hill * far
			if h > cap * 0.5: # hilltops level off below the cap; the slopes near the town stay as they are
				h = cap * 0.5 * (2.0 - exp(1.0 - h / (cap * 0.5)))
			corner[y * (n + 1) + x] = h

func height_at(x: float, y: float) -> float:
	var cx := clampf(x, 0.0, n - 0.001)
	var cy := clampf(y, 0.0, n - 0.001)
	var i := int(cx)
	var j := int(cy)
	var u := cx - i
	var v := cy - j
	var k := j * (n + 1) + i
	return lerpf(lerpf(corner[k], corner[k + 1], u), lerpf(corner[k + n + 1], corner[k + n + 2], u), v)

func tile_heights() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(n * n)
	for y in n:
		for x in n:
			out[y * n + x] = height_at(x + 0.5, y + 0.5)
	return out
