class_name InnParts
extends CottageParts
## Guest houses, taverns and inns: blue timber frames over stone, slate roofs with dormers, porches, a bar, a hearth.
## Pictures: tools/make_inn_layers.py. No signs or words: the banner is plain.

const PANE := Rect2(0, 0, 160, 128)
const PANE_BOX := Rect2(160, 0, 160, 128)
const BRACED := Rect2(320, 0, 96, 128)
const LOW_BRACED := Rect2(416, 0, 96, 128)
const BLUE_GABLE := Rect2(0, 128, 256, 144)
const DORMER_WINDOW := Rect2(256, 128, 64, 64)
const DORMER_GABLE := Rect2(320, 128, 64, 40)
const BLUE_SLATE := Rect2(384, 128, 128, 128)
const BAR_SHELVES := Rect2(0, 272, 160, 80)
const BIG_HEARTH := Rect2(160, 272, 128, 112)
const BLUE_CLOTH := Rect2(288, 256, 96, 64)
const BLUE_BANNER := Rect2(384, 256, 48, 96)
const BARRED_ARCH := Rect2(432, 256, 80, 96)
const LIT_ARCH := Rect2(0, 352, 64, 96)
const STONE_WINDOW := Rect2(64, 352, 64, 64)
const LINTEL_DOOR := Rect2(288, 320, 80, 112)
const LOG_PILE := Rect2(128, 384, 128, 64)
const CROSS_RAIL := Rect2(0, 448, 128, 48)
const BLUE_RAIL := Rect2(128, 448, 128, 48)
const PANS := Rect2(384, 352, 96, 96)
const KITCHEN_BED := Rect2(384, 448, 128, 64)
const JOISTS := Rect2(256, 432, 128, 24)
const BLUE_BEAM := Color("54768f")
const LIME_WALL := Color("e8dcc0")
const GREY_STONE := Color(1.04, 1.04, 1.02)
const SLATE_CAP := Color("5a7796")
const OAK_ := Color("8a6040")


func n_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "innsolid" if solid else "inn", col)


func on_n(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05) -> void:
	on_wall(cell, f, u - w / 2.0, u + w / 2.0, y0, y1, d, "inn")


## Timber storey. plan: for front, right, back, left a string of w (window), s (window with shutters and a box), p (panel with a
## bent brace, P the other way round) and q (panel with two small braces). An empty string leaves the wall out.
func framed(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, plan: Array, joists := true) -> Array[Dictionary]:
	var w := room(x0, x1, z0, z1)
	for i in 4:
		var parts: String = plan[i]
		if parts == "":
			continue
		if lod == 2:
			parts = "w" if "w" in parts or "s" in parts else "p"
		var total := 0.0
		for c in parts:
			total += 1.5 if c in "ws" else 1.0
		var u := 0.0
		for c in parts:
			var l: float = w[i].len * (1.5 if c in "ws" else 1.0) / total
			var a := u if c != "P" else u + l
			var e := u + l if c != "P" else u
			n_({"w": PANE, "s": PANE_BOX, "p": BRACED, "P": BRACED, "q": LOW_BRACED}[c], [P(w[i], a, y0, 0), P(w[i], e, y0, 0), P(w[i], e, y1, 0), P(w[i], a, y1, 0)], w[i].n, true)
			u += l
		if joists and lod == 0:
			var many := maxi(1, roundi(w[i].len / 5.0))
			for k in many:
				on_wall(JOISTS, w[i], w[i].len * k / many + 0.1, w[i].len * (k + 1) / many - 0.1, y0 - 0.42, y0 + 0.02, -0.02, "inn")
	if lod == 0:
		poly("", "plain", [Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0)], Vector3.DOWN, BLUE_BEAM.darkened(0.5))
	return w


func stone_room(x0: float, x1: float, z0: float, z1: float, h: float, col := GREY_STONE, sides: Array = [0, 1, 2, 3], y0 := DEEP) -> Array[Dictionary]:
	var w := room(x0, x1, z0, z1)
	for i: int in sides:
		wall("fieldstone" if lod < 2 else "plain", w[i], y0, h, col if lod < 2 else col * Color("a5a29a"))
	return w


func slate_roof(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool, ends: Array = [-1.0, 1.0], reps := 3, over := 0.6) -> void:
	ridged(x0, x1, z0, z1, eave, top, along_x, BLUE_SLATE, over, ends, BLUE_BEAM, reps, "innsolid", SLATE_CAP)


## Dormer around the origin: its face looks along +Z and stands at z = 0, its body runs back into the roof.
func dormer(w: float, y0: float, y1: float, top: float, back: float, red := false) -> void:
	var r := room(-w / 2, w / 2, -back, 0.0)
	n_(DORMER_WINDOW, [P(r[0], 0, y0, 0), P(r[0], w, y0, 0), P(r[0], w, y1, 0), P(r[0], 0, y1, 0)], r[0].n, true)
	gable(DORMER_GABLE, "innsolid", r[0], y1, top)
	for i: int in [1, 3]:
		poly("", "plain", [P(r[i], 0, y0, 0), P(r[i], r[i].len, y0, 0), P(r[i], r[i].len, y1, 0), P(r[i], 0, y1, 0)], r[i].n, LIME_WALL)
	if red:
		pitched(-w / 2, w / 2, -back - 0.6, 0.0, y1, top, false, "shingles", Color.WHITE, 0.25, [1.0], BLUE_BEAM)
	else:
		ridged(-w / 2, w / 2, -back - 0.6, 0.0, y1, top, false, BLUE_SLATE, 0.25, [1.0], BLUE_BEAM, 1, "innsolid", SLATE_CAP)


## Post on a stone foot, with braces towards the given directions.
func strut(x: float, z: float, y0: float, y1: float, dirs: Array, col := OAK_, r := 0.24) -> void:
	pole(Vector3(x, y0, z), Vector3(x, y1, z), r, r, 4, col)
	if lod > 0:
		return
	pole(Vector3(x, minf(y0, 0.0) - 0.4, z), Vector3(x, y0 + 0.6, z), r * 1.7, r * 1.35, 4, CHALK)
	for d: Vector3 in dirs:
		pole(Vector3(x, y1 - 1.2, z), Vector3(x, y1 - 0.05, z) + d * 1.1, 0.11, 0.11, 3, col)


## Table with a stool or two, around the origin.
func table_(stools: Array, l := 1.7) -> void:
	if lod == 2:
		return
	bench(Vector3.ZERO, l, 0.95, 0.95)
	if lod > 0:
		return
	for q: Vector2 in stools:
		pole(Vector3(q.x, 0, q.y), Vector3(q.x, 0.55, q.y), 0.14, 0.27, 5, OAK_, true)
	pole(Vector3(0.2, 0.95, 0), Vector3(0.2, 1.25, 0.0), 0.12, 0.08, 4, TERRA, true)
	pole(Vector3(-0.35, 0.95, 0.15), Vector3(-0.35, 1.12, 0.15), 0.08, 0.08, 4, Color("e2b45c"), true)


func logs(f: Dictionary, u: float, w: float, h: float, out := 0.7) -> void:
	if lod == 2:
		return
	on_n(LOG_PILE, f, u, w, 0.02, h, out)
	poly("", "wood", [P(f, u - w * 0.3, h * 0.97, out), P(f, u + w * 0.3, h * 0.97, out), P(f, u + w * 0.3, h * 0.97, 0), P(f, u - w * 0.3, h * 0.97, 0)], f.n + Vector3.UP * 3.0, Color.WHITE)
	for s: float in [-1.0, 1.0]:
		poly("", "wood", [P(f, u + w * 0.48 * s, 0, out), P(f, u + w * 0.3 * s, h * 0.97, out), P(f, u + w * 0.3 * s, h * 0.97, 0), P(f, u + w * 0.48 * s, 0, 0)], f.u * s + Vector3(0, 0.4, 0), Color(0.85, 0.8, 0.76))


## Hand cart, along x.
func small_cart(load_: Color) -> void:
	if lod > 0:
		return
	for f in room(-0.8, 0.8, -0.5, 0.5):
		wall("wood", f, 0.45, 1.0)
	poly("", "plain", [Vector3(-0.75, 0.88, 0.45), Vector3(0.75, 0.88, 0.45), Vector3(0.75, 0.88, -0.45), Vector3(-0.75, 0.88, -0.45)], Vector3.UP, load_)
	for s: float in [-1.0, 1.0]:
		crop(WHEEL, [Vector3(-0.1 - 0.55 * s, 0.0, 0.58 * s), Vector3(-0.1 + 0.55 * s, 0.0, 0.58 * s), Vector3(-0.1 + 0.55 * s, 1.1, 0.58 * s), Vector3(-0.1 - 0.55 * s, 1.1, 0.58 * s)], Vector3(0, 0, s), true)
		pole(Vector3(0.7, 0.55, 0.38 * s), Vector3(1.8, 0.2, 0.38 * s), 0.06, 0.05, 3, OAK_)


func sack_(at: Vector3, k := 1.0) -> void:
	if lod == 0:
		pole(at, at + Vector3(0, 0.5, 0) * k, 0.34 * k, 0.26 * k, 5, Color("c9b28a"))
		pole(at + Vector3(0, 0.5, 0) * k, at + Vector3(0, 0.75, 0) * k, 0.26 * k, 0.06 * k, 5, Color("d5c09a"))


func kitchen_garden(x0: float, x1: float, z0: float, z1: float) -> void:
	if lod == 2:
		return
	block("wood", x0, x1, 0.0, 0.3, z0, z1, LOG, LOG, "plain")
	n_(KITCHEN_BED, [Vector3(x0, 0.32, z1), Vector3(x1, 0.32, z1), Vector3(x1, 0.32, z0), Vector3(x0, 0.32, z0)], Vector3.UP, true)


func rail_(cell: Rect2, a: Vector3, b_: Vector3, h := 0.95) -> void:
	n_(part_of(cell, 0.0, clampf(a.distance_to(b_) / 3.2, 0.25, 1.0)), [a, b_, b_ + Vector3(0, h, 0), a + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true)


func cobbles(line: PackedVector2Array) -> void:
	yard(line, 0.05, "fieldstone" if lod < 2 else "plain", Color(1.12, 1.06, 0.96) if lod < 2 else Color("b5ab98"), Color("8f8672"))
