class_name BuildingModels
extends RefCounted
## One simple 3D model per building, made from boxes, roofs and cones. It grows with its tier (1, 2, 3): same building,
## more of it. Finished models (BuildingArt) replace
## them one by one; everything else only asks for mesh(id, tier, footprint).

const WOOD := Color(0.42, 0.29, 0.18)
const PLASTER := Color(0.80, 0.72, 0.57)
const STONE := Color(0.60, 0.59, 0.58)
const DARK := Color(0.27, 0.25, 0.30)
const GOLD := Color(0.86, 0.66, 0.26)
const PANE := Color(0.25, 0.28, 0.33)
const WHITE := Color.WHITE

## Roof colours: the category's, unless the building has its own.
const ROOF := {
	"Economy": Color(0.80, 0.56, 0.22), "Housing": Color(0.66, 0.26, 0.18), "Military": Color(0.36, 0.42, 0.55),
	"Arcane": Color(0.42, 0.30, 0.66), "Support": Color(0.24, 0.52, 0.47),
	"mage_house": Color(0.42, 0.34, 0.70), "cleric_house": Color(0.72, 0.68, 0.58), "thief_house": Color(0.30, 0.28, 0.36),
	"thieves_guild": Color(0.30, 0.22, 0.38), "gambling_hall": Color(0.70, 0.18, 0.26), "continental": Color(0.16, 0.16, 0.22),
	"temple": Color(0.78, 0.60, 0.26), "reliquary": Color(0.80, 0.70, 0.42), "farm": Color(0.62, 0.28, 0.16), "tree": Color(0.26, 0.46, 0.20),
	"secret_garden": Color(0.34, 0.60, 0.28), "enchanted_woods": Color(0.22, 0.52, 0.46), "elemental_nexus": Color(0.80, 0.26, 0.20), "prism_array": Color(0.32, 0.52, 0.80)}

static var _made := {}

static func mesh(id: String, tier: int, size: Vector2i) -> ArrayMesh:
	var art := BuildingArt.mesh(id, tier)
	if art != null:
		return art
	var key := "%s%d_%dx%d" % [id, tier, size.x, size.y]
	if not _made.has(key):
		var m := BuildingModels.new()
		m.w = size.x * 0.5
		m.d = size.y * 0.5
		m.t = tier
		m.call(id if m.has_method(id) else "cottage_only")
		_made[key] = m.lp.mesh()
	return _made[key]

static func roof(id: String, category: String) -> Color:
	return ROOF.get(id, ROOF.get(category, Color.WHITE))

var lp := LowPoly.new()
var w := 0.5 ## half the footprint
var d := 0.5
var t := 1

# ---------- parts ----------

func plinth(h := 0.08, col := Color(0.45, 0.44, 0.43), inset := 0.06) -> void:
	lp.box(Vector3(-w + inset, -0.6, -d + inset), Vector3(w - inset, h, d - inset), col)

func block(x: float, z: float, hw: float, hd: float, y0: float, y1: float, col: Color, mode := LowPoly.PLAIN) -> void:
	lp.box(Vector3(x - hw, y0, z - hd), Vector3(x + hw, y1, z + hd), col, mode)

func panes(x: float, z: float, hw: float, hd: float, y: float, n: int) -> void:
	for i in n:
		var o := (i + 0.5) / n * 2.0 - 1.0
		block(x + o * hw * 0.86, z + hd, 0.055, 0.02, y, y + 0.17, PANE, LowPoly.GLOW)
		block(x + hw, z + o * hd * 0.86, 0.02, 0.055, y, y + 0.17, PANE, LowPoly.GLOW)

## A house: walls with corner beams, lit windows on the two sides that face the camera, a gabled roof, a door.
func cottage(x: float, z: float, hw: float, hd: float, h: float, rise: float, wall := PLASTER, y := 0.08, door := true) -> void:
	block(x, z, hw, hd, y, y + h, wall)
	for i: float in [-1.0, 1.0]:
		for j: float in [-1.0, 1.0]:
			block(x + i * hw, z + j * hd, 0.03, 0.03, y, y + h, WOOD)
	panes(x, z, hw, hd, y + h * 0.5, maxi(2, int(hw * 5.0)))
	if door:
		block(x, z + hd, 0.08, 0.03, y, y + minf(0.34, h * 0.8), WOOD.darkened(0.2))
	lp.gable(Vector3(x - hw - 0.08, y + h - 0.02, z - hd - 0.08), Vector3(x + hw + 0.08, y + h + rise, z + hd + 0.08), WHITE)

func cottage_only() -> void:
	plinth()
	cottage(0, 0, w * 0.76, d * 0.76, 0.42 + 0.16 * t, 0.36 + 0.06 * t)

func chimney(x: float, z: float, y0: float, y1: float, size := 0.06, lit := false) -> void:
	block(x, z, size, size, y0, y1, STONE.darkened(0.25))
	if lit:
		block(x, z, size * 0.6, size * 0.6, y1, y1 + 0.02, Color(1.0, 0.5, 0.2), LowPoly.GLOW)

func pole(x: float, z: float, h: float, flag := true) -> void:
	block(x, z, 0.018, 0.018, 0.0, h, WOOD)
	if flag:
		block(x + 0.12, z, 0.11, 0.012, h - 0.22, h - 0.03, WHITE, LowPoly.TINT)

func round_tower(x: float, z: float, r: float, h: float, col: Color, rise := 0.4, y := 0.0) -> void:
	drum(x, z, r, y - 0.3, y + h, col)
	lp.pyramid(Vector3(x, y + h, z), r * 1.25, rise, WHITE, LowPoly.TINT, 8)

func drum(x: float, z: float, r: float, y0: float, y1: float, col: Color, mode := LowPoly.PLAIN, sides := 8) -> void:
	var c := Color(col, mode)
	for i in sides:
		var a := Vector3(x + cos(TAU * i / sides) * r, 0, z + sin(TAU * i / sides) * r)
		var b := Vector3(x + cos(TAU * (i + 1) / sides) * r, 0, z + sin(TAU * (i + 1) / sides) * r)
		lp.quad(Vector3(a.x, y1, a.z), Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z), Vector3(b.x, y1, b.z), c)
		lp.tri(Vector3(x, y1, z), Vector3(a.x, y1, a.z), Vector3(b.x, y1, b.z), c)

func gem(x: float, y: float, z: float, r: float, col: Color, mode := LowPoly.GLOW) -> void:
	lp.pyramid(Vector3(x, y, z), r, r * 1.7, col, mode, 5)
	for i in 5: # the lower half
		var p := Vector3(x + cos(TAU * (i + 0.5) / 5) * r, y, z + sin(TAU * (i + 0.5) / 5) * r)
		var q := Vector3(x + cos(TAU * (i + 1.5) / 5) * r, y, z + sin(TAU * (i + 1.5) / 5) * r)
		lp.tri(Vector3(x, y - r, z), p, q, Color(col.darkened(0.15), mode))

func columns(x0: float, x1: float, z: float, h: float, n: int, col := Color(0.82, 0.80, 0.74)) -> void:
	for i in n:
		drum(lerpf(x0, x1, float(i) / (n - 1)), z, 0.05, 0.1, h, col, LowPoly.PLAIN, 6)

func bush(x: float, z: float, r: float, col := WHITE) -> void:
	lp.pyramid(Vector3(x, 0.0, z), r, r * 2.4, col, LowPoly.TINT if col == WHITE else LowPoly.PLAIN, 6)

func battlements(x: float, z: float, hw: float, hd: float, y: float, col: Color, n := 3) -> void:
	for i in n:
		var o := (float(i) / (n - 1)) * 2.0 - 1.0
		for s: float in [-1.0, 1.0]:
			block(x + o * (hw - 0.05), z + s * (hd - 0.05), 0.06, 0.05, y, y + 0.13, col)
			block(x + s * (hw - 0.05), z + o * (hd - 0.05), 0.05, 0.06, y, y + 0.13, col)

# ---------- economy ----------

func farm() -> void:
	lp.box(Vector3(-w + 0.04, -0.5, -d + 0.04), Vector3(w - 0.04, 0.04, d - 0.04), Color(0.38, 0.26, 0.16))
	var rows := int(w * 5)
	for i in rows:
		var x := lerpf(-w + 0.12, w - 0.16, float(i) / (rows - 1))
		block(x, d * 0.32, 0.055, d * 0.58, 0.04, 0.13 + 0.05 * t, Color(0.78, 0.66, 0.24) if i % 2 else Color(0.48, 0.62, 0.24))
	cottage(-w * 0.35, -d * 0.60, w * 0.42, d * 0.24, 0.26 + 0.10 * t, 0.26, WOOD.lightened(0.25), 0.04)
	if t >= 2:
		round_tower(w * 0.45, -d * 0.60, 0.20, 0.55 + 0.2 * t, PLASTER.darkened(0.1), 0.24)
	if t >= 3:
		round_tower(w * 0.80, -d * 0.62, 0.16, 0.85, PLASTER.darkened(0.1), 0.2)

func granary() -> void:
	plinth(0.06, WOOD)
	var at := [Vector2(-0.45, 0.35), Vector2(0.45, -0.1), Vector2(-0.25, -0.5)]
	for i in t:
		round_tower(at[i].x * w, at[i].y * d, 0.30 + 0.03 * t, 0.55 + 0.18 * t, PLASTER.darkened(0.06), 0.42)
	cottage(w * 0.40, d * 0.55, 0.26, 0.2, 0.28, 0.2, WOOD.lightened(0.2))

func mine() -> void:
	lp.pyramid(Vector3(-0.04, -0.2, -0.08), 0.62, 0.85 + 0.12 * t, STONE.darkened(0.15), LowPoly.PLAIN, 7)
	block(0.0, 0.30, 0.17, 0.10, 0.0, 0.36, Color(0.10, 0.09, 0.09))
	for x: float in [-0.18, 0.18]:
		block(x, 0.40, 0.03, 0.03, 0.0, 0.40, WOOD)
	block(0, 0.40, 0.24, 0.035, 0.38, 0.45, WOOD)
	block(0.30, 0.38, 0.09, 0.07, 0.04, 0.16, DARK)
	block(0.30, 0.38, 0.07, 0.05, 0.16, 0.20, [Color(0.60, 0.42, 0.34), GOLD, Color(0.35, 0.80, 0.90)][t - 1])
	if t >= 2:
		gem(-0.32, 0.18, 0.22, 0.09, GOLD if t == 2 else Color(0.40, 0.85, 0.95))
	if t >= 3:
		gem(0.26, 0.45, -0.10, 0.10, Color(0.75, 0.45, 0.95))

func marketplace() -> void:
	plinth(0.05, Color(0.55, 0.47, 0.36))
	var spots := [Vector2(-0.48, 0.42), Vector2(0.46, 0.46), Vector2(0.44, -0.42), Vector2(-0.48, -0.44)]
	for i in 1 + t:
		var p := Vector2(spots[i].x * w, spots[i].y * d)
		for sx: float in [-0.22, 0.22]:
			for sz: float in [-0.17, 0.17]:
				block(p.x + sx, p.y + sz, 0.018, 0.018, 0.05, 0.42, WOOD)
		block(p.x, p.y + 0.06, 0.2, 0.1, 0.05, 0.2, WOOD.lightened(0.15))
		for k in 3:
			block(p.x - 0.13 + k * 0.13, p.y + 0.06, 0.05, 0.05, 0.2, 0.27, [Color(0.80, 0.24, 0.18), Color(0.86, 0.66, 0.22), Color(0.36, 0.60, 0.26)][(k + i) % 3])
		lp.gable(Vector3(p.x - 0.28, 0.40, p.y - 0.24), Vector3(p.x + 0.28, 0.60, p.y + 0.24), WHITE if i % 2 == 0 else Color(1.2, 1.15, 1.1))
	if t >= 3:
		drum(0, 0, 0.2, 0.0, 0.18, STONE)
		gem(0, 0.42, 0, 0.1, GOLD)

func tree() -> void:
	for i: int in [1, 3, 5][t - 1]:
		var a := i * 2.4
		var r := 0.0 if t == 1 else 0.30
		var s := 1.0 - 0.10 * (i % 3)
		block(cos(a) * r, sin(a) * r, 0.05, 0.05, -0.2, 0.3, WOOD)
		lp.pyramid(Vector3(cos(a) * r, 0.22, sin(a) * r), 0.34 * s, 0.7 * s, WHITE, LowPoly.TINT, 6)
		lp.pyramid(Vector3(cos(a) * r, 0.6 * s, sin(a) * r), 0.26 * s, 0.6 * s, Color(1.15, 1.15, 1.1), LowPoly.TINT, 6)

func foresters_camp() -> void:
	cottage(-0.06, -0.10, 0.30, 0.24, 0.26 + 0.07 * t, 0.26, WOOD.lightened(0.12), 0.0)
	for i in 1 + t:
		block(0.30, 0.34 - i * 0.02, 0.14, 0.045, 0.01 + i * 0.085, 0.09 + i * 0.085, WOOD.lightened(0.3 if i % 2 else 0.2))
	bush(-0.38, 0.34, 0.12, Color(0.24, 0.42, 0.20))
	if t >= 2:
		bush(0.40, -0.38, 0.15, Color(0.26, 0.46, 0.20))

func gambling_hall() -> void:
	plinth()
	cottage(0, 0, w * 0.74, d * 0.70, 0.44 + 0.14 * t, 0.42)
	drum(0, d * 0.72, 0.2, 0.08, 0.5, GOLD)
	block(0, d * 0.72 + 0.2, 0.09, 0.02, 0.08, 0.38, Color(0.12, 0.05, 0.06))
	for i in t:
		gem(-w * 0.45 + i * w * 0.45, 1.05 + 0.14 * t, 0, 0.10, GOLD)

# ---------- housing ----------

func inn() -> void:
	plinth()
	var h := 0.55 + 0.22 * t
	cottage(-w * 0.10, -d * 0.12, w * 0.62, d * 0.58, h, 0.48)
	if t >= 2:
		cottage(w * 0.55, d * 0.42, w * 0.32, d * 0.36, h * 0.6, 0.32, PLASTER.darkened(0.06))
	chimney(-w * 0.52, -d * 0.30, h, h + 0.55, 0.08)
	if t >= 3:
		chimney(w * 0.26, -d * 0.35, h, h + 0.5, 0.08)
	block(-w * 0.55, d * 0.72, 0.02, 0.02, 0.0, 0.62, WOOD) # the sign
	block(-w * 0.55 + 0.10, d * 0.72, 0.09, 0.02, 0.40, 0.58, GOLD)

func fighter_house() -> void:
	cottage_only()
	block(-0.30, 0.44, 0.07, 0.02, 0.22, 0.38, Color(0.70, 0.22, 0.18)) # a shield by the door
	if t >= 2:
		chimney(0.22, -0.18, 0.7, 1.05 + 0.1 * t)
	if t >= 3:
		pole(0.42, 0.42, 1.3)

func mage_house() -> void:
	plinth()
	cottage(-0.08, 0.02, 0.28, 0.32, 0.34 + 0.10 * t, 0.30, Color(0.70, 0.68, 0.78))
	round_tower(0.26, -0.24, 0.15, 0.62 + 0.22 * t, Color(0.66, 0.64, 0.76), 0.5)

func cleric_house() -> void:
	plinth(0.08, Color(0.62, 0.60, 0.55))
	cottage(0, 0, 0.34, 0.34, 0.34 + 0.12 * t, 0.40, Color(0.90, 0.88, 0.82))
	var y := 0.80 + 0.12 * t
	block(0, 0.36, 0.022, 0.022, y, y + 0.30, GOLD)
	block(0, 0.36, 0.09, 0.022, y + 0.16, y + 0.20, GOLD)

func thief_house() -> void:
	plinth(0.05, DARK)
	cottage(-0.04, 0.0, 0.30, 0.34, 0.36 + 0.10 * t, 0.42, Color(0.50, 0.45, 0.42))
	cottage(0.24, 0.20, 0.16, 0.16, 0.24, 0.22, WOOD, 0.05, false)
	if t >= 3:
		chimney(-0.2, -0.2, 0.7, 1.35)

func keep() -> void:
	plinth(0.12, STONE.darkened(0.2))
	var h := 0.9 + 0.25 * t
	block(0, 0, w * 0.72, d * 0.72, 0.1, h * 0.62, STONE)
	battlements(0, 0, w * 0.72, d * 0.72, h * 0.62, STONE.darkened(0.08), 6)
	block(0, d * 0.72, 0.22, 0.05, 0.1, 0.62, WOOD.darkened(0.25))
	for i: float in [-1.0, 1.0]:
		for j: float in [-1.0, 1.0]:
			round_tower(i * w * 0.74, j * d * 0.74, 0.26, h, STONE.lightened(0.04), 0.5)
	block(0, 0, w * 0.36, d * 0.36, 0.1, h * 1.15, STONE.lightened(0.06))
	panes(0, 0, w * 0.36, d * 0.36, h * 0.85, 3)
	if t >= 2:
		battlements(0, 0, w * 0.36, d * 0.36, h * 1.15, STONE.darkened(0.08), 4)
	if t >= 3:
		round_tower(0, 0, 0.3, 0.6, STONE.lightened(0.1), 0.6, h * 1.15)
		block(0.12, 0, 0.12, 0.012, h * 1.15 + 1.2, h * 1.15 + 1.4, GOLD)

# ---------- military ----------

func barracks() -> void:
	plinth(0.05, Color(0.50, 0.42, 0.32))
	cottage(-w * 0.10, -d * 0.36, w * 0.74, d * 0.34, 0.40 + 0.12 * t, 0.34, STONE.lightened(0.1) if t >= 2 else WOOD.lightened(0.2))
	for i in 7: # the yard's palisade
		block(lerpf(-w + 0.1, w - 0.1, i / 6.0), d - 0.1, 0.04, 0.04, 0.0, 0.32, WOOD)
	pole(w * 0.78, d * 0.10, 0.9 + 0.2 * t)
	for i in t: # practice targets
		drum(-w * 0.5 + i * w * 0.45, d * 0.45, 0.10, 0.1, 0.4, Color(0.80, 0.66, 0.36))

func forge() -> void:
	plinth(0.08, DARK)
	cottage(-w * 0.12, -d * 0.10, w * 0.58, d * 0.60, 0.42 + 0.12 * t, 0.38, STONE.darkened(0.08))
	chimney(w * 0.58, -d * 0.45, 0.0, 1.05 + 0.25 * t, 0.17, true)
	if t >= 3:
		chimney(w * 0.62, d * 0.05, 0.0, 1.1, 0.13, true)
	block(w * 0.45, d * 0.62, 0.09, 0.06, 0.08, 0.2, WOOD) # the anvil
	block(w * 0.45, d * 0.62, 0.15, 0.06, 0.2, 0.28, Color(0.32, 0.34, 0.38))
	block(-w * 0.12, d * 0.51, 0.14, 0.02, 0.10, 0.34, Color(1.0, 0.48, 0.16), LowPoly.GLOW)

func armory() -> void:
	plinth(0.10, STONE.darkened(0.15))
	var h := 0.50 + 0.14 * t
	block(0, 0, w * 0.72, d * 0.66, 0.1, h, STONE)
	panes(0, 0, w * 0.72, d * 0.66, h - 0.24, 3)
	lp.gable(Vector3(-w * 0.80, h - 0.02, -d * 0.74), Vector3(w * 0.80, h + 0.40, d * 0.74), WHITE)
	for i in t: # shields on the front
		var x := (i - (t - 1) * 0.5) * 0.36
		block(x, d * 0.68, 0.11, 0.02, 0.18, 0.40, [Color(0.72, 0.22, 0.18), Color(0.24, 0.40, 0.66), GOLD][i])
	block(-w * 0.45, d * 0.67, 0.09, 0.02, 0.1, 0.38, WOOD.darkened(0.2))

func tower() -> void:
	var h := 1.05 + 0.40 * t
	var r := 0.30 + 0.02 * t
	block(0, 0, r, r, -0.6, h, STONE)
	block(0, 0, r + 0.08, r + 0.08, h, h + 0.12, STONE.darkened(0.12))
	battlements(0, 0, r + 0.08, r + 0.08, h + 0.12, STONE.darkened(0.12))
	block(0, r, 0.05, 0.02, h * 0.55, h * 0.55 + 0.26, PANE, LowPoly.GLOW)
	block(r, 0, 0.02, 0.05, h * 0.55, h * 0.55 + 0.26, PANE, LowPoly.GLOW)
	pole(-r, -r, h + 0.62)
	if t > 1:
		gem(0, h + 0.36, 0, 0.11 + 0.02 * t, Color(0.45, 0.80, 1.0) if t == 2 else Color(0.80, 0.92, 1.0))

func arena() -> void:
	var n := 14
	var stand := STONE.lightened(0.12)
	drum(0, 0, w * 0.62, -0.4, 0.05, Color(0.80, 0.68, 0.46), LowPoly.PLAIN, n)
	for ring in t:
		for i in n:
			var a := TAU * (i + 0.5) / n
			var r := w * (0.70 + 0.10 * ring)
			block(cos(a) * r, sin(a) * r, 0.24, 0.24, -0.4, 0.30 + 0.28 * ring, stand.darkened(0.06 * (i % 2)))
	for i in n:
		if i % 2 == 0:
			var a := TAU * (i + 0.5) / n
			var r := w * (0.70 + 0.10 * (t - 1))
			lp.pyramid(Vector3(cos(a) * r, 0.30 + 0.28 * (t - 1), sin(a) * r), 0.16, 0.30, WHITE)
	block(0, w * 0.70, 0.24, 0.3, -0.1, 0.42, Color(0.10, 0.08, 0.08))

func thieves_guild() -> void:
	plinth(0.05, DARK)
	cottage(-w * 0.18, 0, w * 0.52, d * 0.66, 0.48 + 0.12 * t, 0.50, Color(0.44, 0.40, 0.42))
	round_tower(w * 0.52, -d * 0.40, 0.22, 0.85 + 0.25 * t, Color(0.40, 0.37, 0.42), 0.6)
	if t >= 2:
		cottage(w * 0.48, d * 0.45, 0.26, 0.24, 0.34, 0.28, WOOD.darkened(0.1))
	block(-w * 0.18, d * 0.69, 0.06, 0.02, 0.55, 0.67, Color(0.70, 0.35, 0.95), LowPoly.GLOW)

func air_docks() -> void:
	for x: float in [-0.34, 0.34]:
		for z: float in [-0.34, 0.34]:
			block(x, z, 0.04, 0.04, -0.4, 0.55, WOOD)
	block(0, 0, w - 0.05, d - 0.05, 0.55, 0.63, WOOD.lightened(0.15))
	var y := 1.05 + 0.08 * t
	for i in 7: # the balloon
		var a := (i / 6.0 - 0.5) * PI
		drum(0, sin(a) * 0.36, 0.05 + cos(a) * (0.15 + 0.03 * t), y + 0.10, y + 0.12 + cos(a) * 0.18, WHITE, LowPoly.TINT, 6)
	block(0, 0, 0.07, 0.24, y - 0.16, y - 0.04, WOOD)
	pole(-0.36, 0.36, 1.2)

# ---------- arcane ----------

func magic_mill() -> void:
	plinth()
	var h := 0.85 + 0.2 * t
	round_tower(-w * 0.12, -d * 0.12, 0.36, h, PLASTER, 0.42)
	for i in 4: # the sails
		var a := TAU * i / 4.0 + 0.5
		var c := Vector3(-w * 0.12, h - 0.06, d * 0.30)
		var out := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-sin(a), cos(a), 0) * 0.07
		lp.quad(c + out * 0.62 + side, c + out * 0.62 - side, c + out * 0.08 - side, c + out * 0.08 + side, Color(0.92, 0.88, 0.76, 0))
		lp.quad(c + out * 0.62 - side, c + out * 0.62 + side, c + out * 0.08 + side, c + out * 0.08 - side, Color(0.92, 0.88, 0.76, 0))
	for i in t:
		drum(w * 0.55, d * 0.6 - i * 0.34, 0.11, 0.05, 0.28, [Color(0.85, 0.30, 0.36), Color(0.30, 0.70, 0.62), Color(0.60, 0.40, 0.85)][i], LowPoly.GLOW)

func university() -> void:
	plinth(0.12, STONE.lightened(0.05))
	var h := 0.80 + 0.15 * t
	block(0, -d * 0.10, w * 0.76, d * 0.56, 0.1, h, STONE.lightened(0.16))
	panes(0, -d * 0.10, w * 0.76, d * 0.56, h - 0.36, 6)
	columns(-w * 0.62, w * 0.62, d * 0.64, h, 6)
	block(0, d * 0.55, w * 0.74, d * 0.17, h, h + 0.08, STONE.lightened(0.2))
	lp.gable(Vector3(-w * 0.82, h, -d * 0.72), Vector3(w * 0.82, h + 0.34, d * 0.74), WHITE)
	if t >= 2:
		drum(0, -d * 0.05, 0.42, h, h + 0.55, STONE.lightened(0.2))
		lp.pyramid(Vector3(0, h + 0.55, -d * 0.05), 0.50, 0.55, WHITE, LowPoly.TINT, 8)
	if t >= 3:
		for x: float in [-1.0, 1.0]:
			round_tower(x * w * 0.72, -d * 0.62, 0.22, h + 0.7, STONE.lightened(0.12), 0.55)
		gem(0, h + 1.3, -d * 0.05, 0.12, Color(0.70, 0.60, 1.0))

func jeweler() -> void:
	plinth()
	cottage(0, 0, 0.34, 0.32, 0.36 + 0.10 * t, 0.30, Color(0.76, 0.70, 0.80))
	gem(0, 0.95 + 0.12 * t, 0, 0.09 + 0.03 * t, [Color(0.90, 0.35, 0.45), Color(0.35, 0.85, 0.60), Color(0.55, 0.75, 1.0)][t - 1])

func prism_array() -> void:
	plinth(0.10, Color(0.42, 0.44, 0.54))
	drum(0, 0, w * 0.55, 0.0, 0.42 + 0.12 * t, Color(0.62, 0.64, 0.74))
	lp.pyramid(Vector3(0, 0.42 + 0.12 * t, 0), w * 0.6, 0.34, WHITE, LowPoly.TINT, 8)
	for i in 1 + t * 2:
		var a := TAU * i / (1 + t * 2)
		gem(cos(a) * w * 0.78, 0.42 + 0.12 * (i % 2), sin(a) * d * 0.78, 0.09, Color(0.60, 0.90, 1.0))
	gem(0, 1.12 + 0.2 * t, 0, 0.14 + 0.03 * t, Color(0.80, 0.95, 1.0))

func elemental_nexus() -> void:
	plinth(0.08, DARK)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		lp.pyramid(Vector3(cos(a) * w * 0.66, 0.0, sin(a) * d * 0.66), 0.17, 0.65 + 0.2 * t, DARK.lightened(0.1), LowPoly.PLAIN)
	gem(0, 0.62 + 0.10 * t, 0, 0.20 + 0.05 * t, Color(1.0, 0.36, 0.20))
	for i in t:
		var a := TAU * i / 3.0 + 0.4
		gem(cos(a) * 0.42, 0.95 + 0.15 * i, sin(a) * 0.42, 0.08, Color(1.0, 0.66, 0.26))

# ---------- support ----------

func builders_hall() -> void:
	plinth(0.05, WOOD)
	cottage(-0.08, -0.06, 0.28, 0.28, 0.34 + 0.12 * t, 0.26, WOOD.lightened(0.28))
	var h := 0.9 + 0.22 * t # the crane
	block(0.36, 0.30, 0.03, 0.03, 0.0, h, WOOD)
	block(0.16, 0.30, 0.24, 0.025, h - 0.05, h, WOOD)
	block(-0.04, 0.30, 0.008, 0.008, h - 0.34, h, DARK)
	block(-0.04, 0.30, 0.06, 0.06, h - 0.44, h - 0.33, STONE)

## What is left of a building: burnt ground, broken walls, beams.
func rubble() -> void:
	lp.box(Vector3(-w + 0.04, -0.4, -d + 0.04), Vector3(w - 0.04, 0.03, d - 0.04), Color(0.23, 0.20, 0.18))
	var dice := RandomNumberGenerator.new()
	dice.seed = 77
	for i in int(9 * w * d * 4.0):
		var x := dice.randf_range(-w + 0.2, w - 0.2)
		var z := dice.randf_range(-d + 0.2, d - 0.2)
		var a := dice.randf_range(0.06, 0.15)
		block(x, z, a, a * dice.randf_range(0.5, 1.2), 0.0, dice.randf_range(0.08, 0.30), Color(0.52, 0.49, 0.45) if i % 3 != 0 else WOOD)

func public_bath() -> void:
	plinth(0.12, Color(0.74, 0.72, 0.66))
	block(0, d * 0.10, w * 0.60, d * 0.50, 0.12, 0.16, Color(0.30, 0.68, 0.78), LowPoly.GLOW)
	var h := 0.50 + 0.10 * t
	columns(-w * 0.76, w * 0.76, d * 0.76, h, 3 + t)
	columns(-w * 0.76, w * 0.76, -d * 0.76, h, 3 + t)
	block(0, d * 0.76, w * 0.84, 0.07, h, h + 0.08, Color(0.84, 0.82, 0.76))
	lp.gable(Vector3(-w * 0.9, h, -d * 0.92), Vector3(w * 0.9, h + 0.32, -d * 0.46), WHITE)
	if t >= 3:
		drum(0, d * 0.10, 0.13, 0.12, 0.52, Color(0.84, 0.82, 0.76))
		gem(0, 0.66, d * 0.10, 0.09, Color(0.60, 0.92, 1.0))

func scribery() -> void:
	plinth()
	cottage(0, 0, 0.30, 0.30, 0.55 + 0.18 * t, 0.36, PLASTER.lightened(0.06))
	block(0.0, 0.40, 0.13, 0.03, 0.50, 0.60, Color(0.95, 0.92, 0.82)) # an open book
	block(0.0, 0.42, 0.015, 0.03, 0.49, 0.61, Color(0.62, 0.20, 0.18))
	if t >= 3:
		round_tower(-0.28, -0.28, 0.13, 1.35, PLASTER, 0.36)

func temple() -> void:
	plinth(0.14, Color(0.76, 0.74, 0.68))
	var h := 0.62 + 0.14 * t
	var pale := Color(0.92, 0.90, 0.84)
	block(0, -d * 0.12, w * 0.60, d * 0.60, 0.14, h, pale)
	panes(0, -d * 0.12, w * 0.60, d * 0.60, h - 0.34, 3)
	columns(-w * 0.55, w * 0.55, d * 0.66, h, 4, pale)
	lp.gable(Vector3(-w * 0.72, h, -d * 0.80), Vector3(w * 0.72, h + 0.42, d * 0.78), WHITE)
	if t >= 2:
		block(0, -d * 0.40, 0.17, 0.17, h, h + 0.75, pale)
		lp.pyramid(Vector3(0, h + 0.75, -d * 0.40), 0.26, 0.55, WHITE)
	gem(0, h + (1.5 if t >= 2 else 0.62), -d * 0.40 if t >= 2 else d * 0.5, 0.08 + 0.02 * t, Color(1.0, 0.86, 0.42))

func continental() -> void:
	plinth(0.10, DARK)
	var h := 0.75 + 0.30 * t
	block(0, 0, w * 0.66, d * 0.62, 0.1, h, Color(0.30, 0.29, 0.34))
	for k in 1 + t:
		panes(0, 0, w * 0.66, d * 0.62, 0.24 + k * 0.30, 4)
	block(0, 0, w * 0.72, d * 0.68, h, h + 0.07, GOLD)
	lp.pyramid(Vector3(0, h + 0.07, 0), w * 0.86, 0.36, WHITE)
	block(0, d * 0.66, 0.24, 0.12, 0.42, 0.47, GOLD)

func secret_garden() -> void:
	plinth(0.05, Color(0.34, 0.44, 0.22))
	for i in 9:
		var o := lerpf(-w + 0.12, w - 0.12, i / 8.0)
		block(o, -d + 0.10, 0.11, 0.07, 0.0, 0.30 + 0.05 * t, WHITE, LowPoly.TINT)
		block(-w + 0.10, o, 0.07, 0.11, 0.0, 0.30 + 0.05 * t, WHITE, LowPoly.TINT)
	var petals := [Color(0.92, 0.42, 0.52), Color(0.96, 0.80, 0.34), Color(0.70, 0.50, 0.92), Color(0.96, 0.94, 0.90)]
	for i in 5 + 4 * t:
		var a := i * 2.4
		var r := 0.14 + 0.045 * i
		drum(cos(a) * r, sin(a) * r + 0.06, 0.055, 0.05, 0.17, petals[i % 4], LowPoly.PLAIN, 5)
	for x: float in [-0.2, 0.2]: # the arch
		block(x, d - 0.14, 0.03, 0.03, 0.0, 0.62, WOOD)
	block(0, d - 0.14, 0.27, 0.05, 0.6, 0.68, WHITE, LowPoly.TINT)
	if t >= 2:
		bush(-0.5, -0.45, 0.26)
	if t >= 3:
		bush(0.45, -0.5, 0.3)
		gem(0.0, 0.5, 0.06, 0.08, Color(0.70, 1.0, 0.60))

func reliquary() -> void:
	plinth(0.14, Color(0.78, 0.76, 0.72))
	var h := 0.60 + 0.16 * t
	block(0, 0, w * 0.46, d * 0.66, 0.14, h, Color(0.94, 0.93, 0.90))
	panes(0, 0, w * 0.46, d * 0.66, h - 0.36, 3)
	lp.gable(Vector3(-w * 0.54, h, -d * 0.74), Vector3(w * 0.54, h + 0.5, d * 0.74), WHITE)
	for x: float in [-1.0, 1.0]:
		round_tower(x * w * 0.62, d * 0.50, 0.16, 0.65 + 0.22 * t, Color(0.90, 0.89, 0.86), 0.42)
	block(0, d * 0.68, 0.025, 0.02, 0.42, 0.78, GOLD, LowPoly.GLOW) # the Holy Avenger
	block(0, d * 0.68, 0.09, 0.02, 0.66, 0.70, GOLD, LowPoly.GLOW)

func enchanted_woods() -> void:
	plinth(0.05, Color(0.24, 0.36, 0.24))
	for i in 4 + 2 * t:
		var a := TAU * i / (4 + 2 * t)
		var x := cos(a) * w * 0.74
		var z := sin(a) * d * 0.74
		block(x, z, 0.05, 0.05, 0.0, 0.3, WOOD)
		lp.pyramid(Vector3(x, 0.22, z), 0.28, 0.75 + 0.1 * t, WHITE, LowPoly.TINT, 6)
	for i in 5:
		var a := TAU * i / 5.0
		block(cos(a) * 0.36, sin(a) * 0.36, 0.05, 0.05, 0.0, 0.26 + 0.05 * t, STONE)
	gem(0, 0.36 + 0.06 * t, 0, 0.10 + 0.03 * t, Color(0.45, 1.0, 0.78))

# ---------- not buildings of the town ----------

## A building site: planks and scaffolding.
func site() -> void:
	plinth(0.05, Color(0.50, 0.40, 0.28))
	for i: float in [-1.0, 1.0]:
		for j: float in [-1.0, 1.0]:
			block(i * (w - 0.14), j * (d - 0.14), 0.03, 0.03, 0.0, 0.75, WOOD)
	for y: float in [0.35, 0.70]:
		block(0, d - 0.14, w - 0.14, 0.03, y, y + 0.05, WOOD.lightened(0.2))
		block(w - 0.14, 0, 0.03, d - 0.14, y, y + 0.05, WOOD.lightened(0.2))
	block(-w * 0.2, -d * 0.1, w * 0.45, d * 0.45, 0.05, 0.36, PLASTER)

func rock() -> void:
	lp.pyramid(Vector3(-0.05, -0.15, 0.0), 0.44, 0.62, STONE, LowPoly.PLAIN, 6)
	lp.pyramid(Vector3(0.22, -0.1, 0.18), 0.26, 0.38, STONE.darkened(0.12), LowPoly.PLAIN, 5)
	gem(-0.08, 0.28, 0.24, 0.06, GOLD, LowPoly.PLAIN)

## An enemy stronghold: palisade, towers, a hall. tier 1-4 = which one.
func stronghold() -> void:
	var bad := Color(0.36, 0.28, 0.24)
	drum(0, 0, w, -0.4, 0.04, Color(0.36, 0.30, 0.22), LowPoly.PLAIN, 12)
	for i in 28:
		var a := TAU * i / 28.0
		if i % 28 in [6, 7, 8]:
			continue
		block(cos(a) * w * 0.92, sin(a) * w * 0.92, 0.10, 0.10, 0.0, 0.62 + 0.08 * (i % 2), bad.lightened(0.08 * (i % 3)))
	block(0, -0.2, w * 0.42, w * 0.34, 0.0, 0.7 + 0.14 * t, bad if t < 3 else DARK.lightened(0.08))
	lp.gable(Vector3(-w * 0.50, 0.68 + 0.14 * t, -0.2 - w * 0.42), Vector3(w * 0.50, 1.3 + 0.18 * t, -0.2 + w * 0.42), WHITE)
	for i in t:
		var a := TAU * (i + 0.5) / 4.0
		round_tower(cos(a) * w * 0.74, sin(a) * w * 0.74, 0.28, 1.1 + 0.15 * t, bad.darkened(0.1), 0.55)
	for x: float in [-0.6, 0.6]:
		pole(x, w * 0.86, 1.5)

func ruin() -> void:
	drum(0, 0, w, -0.4, 0.03, Color(0.24, 0.21, 0.18), LowPoly.PLAIN, 12)
	for i in 14:
		var a := i * 2.4
		var r := 0.2 + 0.09 * i
		block(cos(a) * r, sin(a) * r, 0.12, 0.09, 0.0, 0.10 + 0.05 * (i % 4), Color(0.30, 0.26, 0.23).lightened(0.05 * (i % 3)))
