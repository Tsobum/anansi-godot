class_name BuildingKit
extends RefCounted
## Parts kit for buildings. Extend it, write layout() once, and every version comes from that one file:
##   lod -1  detailed model (real tiles, stones, balusters), used as the visual target
##   lod  0  close game model: detail comes from the shared surface sheet
##   lod  1  mid zoom game model
##   lod  2  far zoom: a very simple 3D shape
## Axes: +X / +Z is the corner nearest the isometric camera, Y is up, origin at the plot centre on the ground.

const STONE := Color("d9cbab")
const STONE_D := Color("b9a888")
const CREAM := Color("eee0bd")
const MAROON := Color("8e4257")
const BLUE := Color("587ea6")
const WOOD := Color("7a4f33")
const WOOD_D := Color("553522")
const DARK := Color("3a2d28")
const CLAY := Color("c0683a")
const BRONZE := Color("a8935c")
const TILES: Array[Color] = [Color("c9663c"), Color("bd5a35"), Color("d67c48"), Color("c87243"), Color("b05030"), Color("d98d55")]
const LEAVES: Array[Color] = [Color("5d8a3a"), Color("6f9d45"), Color("4a7434"), Color("83ad50")]
const PINK := Color("ea7f8e")
const LAYER := {"plain": 0, "brick": 1, "stone": 2, "plaster": 3, "wood": 4, "paving": 5, "mosaic": 6, "roundel": 7,
	"tiles": 8, "strip": 9, "balusters": 10, "leaf": 11, "decals": 12, "decals2": 13, "ivy": 14, "awnings": 15, "water": 16, "eave": 17, "quoins": 18, "canvas": 0, "jet": 0,
	"extras": 19, "solid": 19, "soil": 20, "furrow": 21, "crops": 22, "cropsolid": 22, "teal": 23, "bath": 24, "bathsolid": 24,
	"hall": 25, "hallsolid": 25, "shingles": 26, "fieldstone": 27, "villa": 28, "villasolid": 28, "scales": 29, "arena": 30, "arenasolid": 30, "market": 31, "marketsolid": 31, "woods": 32, "woodssolid": 32, "chapel": 33, "chapelsolid": 33, "riad": 34, "riadsolid": 34, "cottage": 35, "cottagesolid": 35, "inn": 36, "innsolid": 36, "dock": 37, "docksolid": 37, "granary": 38, "granarysolid": 38, "barracks": 39, "barrackssolid": 39, "mill": 40, "millsolid": 40, "school": 41, "schoolsolid": 41, "scribe": 42, "scribesolid": 42, "keep": 43, "keepsolid": 43, "mine": 44, "minesolid": 44, "guild": 45, "guildsolid": 45, "casino": 46, "casinosolid": 46, "relic": 47, "relicsolid": 47, "shrine": 48, "shrinesolid": 48, "star": 49, "starsolid": 49, "nexus": 50, "nexussolid": 50, "contract": 51, "contractsolid": 51, "ship": 52, "shipsolid": 52}     # one picture layer: "extras" with see-through parts, "solid" for walls
const CUTOUT := [10, 12, 13, 14, 15, 17, 18, 19, 22, 24, 25, 28, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52]
const DOOR := Rect2(0, 0, 0.5, 0.5)
const WINDOW := Rect2(0.5, 0, 0.5, 0.5)
const LION := Rect2(0, 0.5, 0.5, 0.5)
const LOUVRE := Rect2(0.5, 0.5, 0.5, 0.5)
const PANEL := Rect2(0, 0, 0.5, 0.5)
const SCREEN := Rect2(0.5, 0, 0.5, 0.5)
const RIPPLE := Rect2(0, 0.5, 0.5, 0.5)
const LATTICE := Rect2(0.5, 0.5, 0.5, 0.5)
const STRIPES := [     # awning cloths, in the order they appear in the surface sheet
	[[0.12, BLUE], [0.2, CREAM], [0.24, MAROON], [0.38, CREAM], [0.62, MAROON], [0.76, CREAM], [0.8, MAROON], [0.88, CREAM], [1.0, BLUE]],
	[[0.1, BLUE], [0.17, CREAM], [0.21, MAROON], [0.79, CREAM], [0.83, MAROON], [0.9, CREAM], [1.0, BLUE]],
	[[0.12, BLUE], [0.2, CREAM], [0.24, MAROON], [0.32, CREAM], [0.44, BLUE], [0.52, CREAM], [0.56, MAROON], [0.66, CREAM], [0.8, BLUE], [0.86, CREAM], [0.9, MAROON], [1.0, CREAM]]]

var lod := -1
var step := 0.0          # terraced models: the step that parts stand on, 1 (back, highest) to 4; 0 = the building has no steps
var free := false          # no ground and no base of its own; `step` 1 to 4 = back left, back right, front right, front left: parts on the land there
var turning := 0.0       # 20 and up: a part that turns; its middle is in game/shaders/turning.gdshaderinc
var foot_step := -1.0    # if set, corners below foot_y stand on this step instead: a wall between two steps
var foot_y := 0.0
var leaf := 0.0          # leaves of a tree that follow the seasons: 1 leafy, 2 pine, 3 maple, 4 blossom (game/shaders/weather.gdshaderinc)
var root := Node3D.new()             # detailed model ends up here
var tris: Array[Dictionary] = []     # game models end up here, for tools/bake_building.gd
var mats := {}
var surf := {}
var rng := RandomNumberGenerator.new()
var W := {"o": Vector3.ZERO, "u": Vector3.RIGHT, "n": Vector3.BACK}     # world frame: u = x, depth = z


func generate(level: int) -> void:
	lod = level
	rng.seed = 116
	if lod < 0:
		_materials()
	layout()
	if lod < 0:
		commit()


## Override in each building.
func layout() -> void:
	pass


## Decals and added surfaces exist only in the shared sheet, so the detailed model borrows it for them.
func _sheet_material(m: String) -> Material:
	return load("res://out/building_%s.tres" % ("cutout" if LAYER[m] in CUTOUT else "opaque"))


func commit() -> void:
	for part: String in surf:
		var mesh := ArrayMesh.new()
		for m: String in surf[part]:
			surf[part][m].index()
			surf[part][m].commit(mesh)
			mesh.surface_set_material(mesh.get_surface_count() - 1, mats[m] if mats.has(m) else _sheet_material(m))
			mesh.surface_set_name(mesh.get_surface_count() - 1, m)
		var mi := MeshInstance3D.new()
		mi.name = part
		mi.mesh = mesh
		root.add_child(mi)
		mi.owner = root


func _materials() -> void:
	for m in ["plain", "canvas", "leaf", "brick", "stone", "plaster", "wood", "paving", "mosaic", "roundel", "water", "jet"]:
		var s := StandardMaterial3D.new()
		s.resource_name = m
		s.vertex_color_use_as_albedo = true
		s.vertex_color_is_srgb = true
		s.roughness = 0.95
		s.metallic_specular = 0.15
		if FileAccess.file_exists("res://textures/%s.png" % m):
			s.albedo_texture = load("res://textures/%s.png" % m)
			s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if m in ["canvas", "leaf", "jet"]:
			s.cull_mode = BaseMaterial3D.CULL_DISABLED
		if m in ["water", "jet"]:
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			s.roughness = 0.25
		if m == "jet":
			s.render_priority = 1   # draw after the water surface
		mats[m] = s


func jit(c: Color, a := 0.06) -> Color:
	var f := 1.0 + rng.randf_range(-a, a)
	return Color(minf(c.r * f, 1), minf(c.g * f, 1), minf(c.b * f, 1), c.a)


## Convex planar polygon; `out` is any vector on the side the face should look at.
func poly(part: String, mat: String, p: Array, out: Vector3, col := Color.WHITE, uvs: Array = []) -> void:
	if lod >= 0:
		_lite_poly(mat, p, out, col, uvs)
		return
	var n := Vector3.ZERO
	for i in p.size():
		n += (p[i] - p[0]).cross(p[(i + 1) % p.size()] - p[0])
	if n.length_squared() < 1e-10:
		return
	n = n.normalized()
	var flip := n.dot(out) < 0.0
	if flip:
		n = -n
	if not surf.has(part):
		surf[part] = {}
	if not surf[part].has(mat):
		surf[part][mat] = SurfaceTool.new()
		surf[part][mat].begin(Mesh.PRIMITIVE_TRIANGLES)
	var st: SurfaceTool = surf[part][mat]
	var t := Vector3.RIGHT if absf(n.y) > 0.8 else Vector3.UP.cross(n).normalized()
	var b := n.cross(t)
	if absf(n.y) > 0.8:
		b = Vector3.FORWARD
	for i in range(1, p.size() - 1):
		if (p[i] - p[0]).cross(p[i + 1] - p[0]).length_squared() < 1e-10:
			continue
		for k: int in ([0, i, i + 1] if flip else [0, i + 1, i]):   # Godot front faces are clockwise
			st.set_normal(n)
			st.set_color(col)
			st.set_uv2(Vector2(LAYER[mat], 0))
			st.set_uv(uvs[k] if uvs.size() > 0 else Vector2(p[k].dot(t), -p[k].dot(b)) * 0.5)
			st.add_vertex(p[k])


func _step_of(p: Vector3) -> float:
	if turning > 0.0:
		return turning
	if leaf > 0.0:
		return -leaf
	if foot_step < 0.0:
		return step
	return (foot_step if p.y < foot_y else step) + 8.0


func _lite_poly(mat: String, p: Array, out: Vector3, col := Color.WHITE, uvs: Array = []) -> void:
	var n := Vector3.ZERO
	for i in p.size():
		n += (p[i] - p[0]).cross(p[(i + 1) % p.size()] - p[0])
	if n.length_squared() < 1e-9:
		return
	n = n.normalized()
	var flip := n.dot(out) < 0.0
	if flip:
		n = -n
	var t := Vector3.RIGHT if absf(n.y) > 0.8 else Vector3.UP.cross(n).normalized()
	var b := Vector3.FORWARD if absf(n.y) > 0.8 else n.cross(t)
	for i in range(1, p.size() - 1):
		if (p[i] - p[0]).cross(p[i + 1] - p[0]).length_squared() < 1e-9:
			continue
		var k := [0, i, i + 1] if flip else [0, i + 1, i]
		tris.append({"p": k.map(func(j): return p[j]), "n": n, "col": col, "layer": LAYER[mat], "cut": LAYER[mat] in CUTOUT and not mat.ends_with("solid"),
			"s": k.map(func(j): return _step_of(p[j])),
			"uv": k.map(func(j): return uvs[j] if uvs.size() > 0 else Vector2(p[j].dot(t), -p[j].dot(b)) * 0.5)})


## Textured rectangle: bottom-left, bottom-right, top-right, top-left.
func quad(mat: String, r: Rect2, p: Array, out: Vector3, col := Color.WHITE) -> void:
	if mat.begins_with("decals"):
		r = r.grow(-0.006)     # keep neighbours in the sheet from bleeding in
	poly("", mat, p, out, col, [Vector2(r.position.x, r.end.y), r.end, Vector2(r.end.x, r.position.y), r.position])


func decal(mat: String, r: Rect2, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d: float, col := Color.WHITE) -> void:
	quad(mat, r, [P(f, u0, y0, d), P(f, u1, y0, d), P(f, u1, y1, d), P(f, u0, y1, d)], f.n, col)


## Eight corners: four of one end, then the matching four of the other.
func hexa(part: String, mat: String, p: Array, col: Color, skip: Array = []) -> void:
	var c := Vector3.ZERO
	for v: Vector3 in p:
		c += v / 8.0
	var f := [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]
	for i in 6:
		if i in skip:
			continue
		var q: Array = f[i].map(func(k): return p[k])
		poly(part, mat, q, (q[0] + q[1] + q[2] + q[3]) / 4.0 - c, col)


func frame(a: Vector2, b: Vector2, inside: Vector2) -> Dictionary:
	var u := (b - a).normalized()
	var n := Vector2(-u.y, u.x)
	if n.dot(inside - a) > 0:
		n = -n
	return {"o": Vector3(a.x, 0, a.y), "u": Vector3(u.x, 0, u.y), "n": Vector3(n.x, 0, n.y), "len": a.distance_to(b)}


func P(f: Dictionary, u: float, y: float, d: float) -> Vector3:
	return f.o + f.u * u + Vector3.UP * y + f.n * d


## Box in a wall frame: along wall u0-u1, height y0-y1, depth d0-d1. In frame W that is x, y, z.
func box(part: String, mat: String, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d0: float, d1: float, col: Color, taper := 0.0) -> void:
	if lod > 0:     # skip sticks and small slabs that vanish at mid zoom
		var dims := [u1 - u0, y1 - y0, d1 - d0]
		dims.sort()
		if dims[1] < 0.2 or (dims[0] < 0.22 and dims[2] < 2.3):
			return
	hexa(part, mat, [P(f, u0, y0, d0), P(f, u1, y0, d0), P(f, u1, y0, d1), P(f, u0, y0, d1),
		P(f, u0 + taper, y1, d0 + taper), P(f, u1 - taper, y1, d0 + taper), P(f, u1 - taper, y1, d1 - taper), P(f, u0 + taper, y1, d1 - taper)], col)


func beam(part: String, mat: String, a: Vector3, b: Vector3, w: float, h: float, col: Color) -> void:
	if lod > 0 and w <= 0.15:
		return
	var d := (b - a).normalized()
	var s := d.cross(Vector3.UP).normalized() if absf(d.y) < 0.99 else Vector3.RIGHT
	var t := s.cross(d) * h * 0.5
	s *= w * 0.5
	hexa(part, mat, [a - s - t, a + s - t, a + s + t, a - s + t, b - s - t, b + s - t, b + s + t, b - s + t], col)


func _thin(prof: Array, eps: float) -> Array:
	if prof.size() < 3:
		return prof
	var a: Vector2 = prof[0]
	var b: Vector2 = prof[-1]
	var far := 0
	var best := eps
	for i in range(1, prof.size() - 1):
		var d: float = prof[i].distance_to(Geometry2D.get_closest_point_to_segment(prof[i], a, b))
		if d > best:
			best = d
			far = i
	if far == 0:
		return [a, b]
	return _thin(prof.slice(0, far + 1), eps).slice(0, -1) + _thin(prof.slice(far), eps)


## Turned shape: profile of (radius, height).
func lathe(part: String, mat: String, at: Vector3, prof: Array, sides: int, col: Color, xf := Basis(), shade := 0.0) -> void:
	if lod >= 0:
		prof = _thin(prof, [0.045, 0.13, 0.2][lod])
		sides = mini(sides, [7, 4, 3][lod])
		mat = "plain" if mat == "leaf" else mat
	var ring := func(v: Vector2, i: int) -> Vector3:
		var a := TAU * (i + 0.5) / sides
		return at + xf * Vector3(cos(a) * v.x, v.y, sin(a) * v.x)
	for j in prof.size() - 1:
		var cy := at + xf * Vector3(0, (prof[j].y + prof[j + 1].y) / 2, 0)
		for i in sides:
			var q := [ring.call(prof[j], i), ring.call(prof[j], i + 1), ring.call(prof[j + 1], i + 1), ring.call(prof[j + 1], i)]
			var out: Vector3 = (q[0] + q[1] + q[2] + q[3]) / 4.0 - cy
			if is_equal_approx(prof[j].y, prof[j + 1].y):
				out = xf * Vector3(0, 1 if prof[j].x > prof[j + 1].x else -1, 0)
			poly(part, mat, q, out, jit(col, shade) if shade > 0 else col)
	if prof[-1].x > 0.01:
		poly(part, mat, range(sides).map(func(i): return ring.call(prof[-1], i)), xf * Vector3.UP, col)


func prism(part: String, top: String, side: String, pts: PackedVector2Array, y0: float, y1: float, ct: Color, cs: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(pts)
	for i in range(0, idx.size(), 3):
		var t := [pts[idx[i]], pts[idx[i + 1]], pts[idx[i + 2]]]
		poly(part, top, t.map(func(v): return Vector3(v.x, y1, v.y)), Vector3.UP, ct)
	if side == "":
		return
	var cw := Geometry2D.is_polygon_clockwise(pts)
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var n := Vector3(b.y - a.y, 0, a.x - b.x) * (-1.0 if cw else 1.0)
		poly(part, side, [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)], n, cs)


func arc(c: float, w: float, s: float, n := 8) -> Array:
	if lod >= 0:
		n = [6, 4, 2][lod]
	return range(n + 1).map(func(i): return Vector2(c - cos(PI * i / n) * w, s + sin(PI * i / n) * w))


## Wall with real arched openings. Each opening: [centre u, half width, bottom y, spring y].
func arch_wall(part: String, mat: String, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d0: float, d1: float, ops: Array, col := Color.WHITE) -> void:
	var rect := func(a: float, b: float, c: float, d: float):
		if b - a > 0.001 and d - c > 0.001:
			poly(part, mat, [P(f, a, c, d1), P(f, b, c, d1), P(f, b, d, d1), P(f, a, d, d1)], f.n, col)
			poly(part, mat, [P(f, a, c, d0), P(f, b, c, d0), P(f, b, d, d0), P(f, a, d, d0)], -f.n, col)
	var cur := u0
	for o: Array in ops:
		var l: float = o[0] - o[1]
		var r: float = o[0] + o[1]
		rect.call(cur, l, y0, y1)
		rect.call(l, r, y0, o[2])
		cur = r
		if o[2] > y0:
			poly(part, mat, [P(f, l, o[2], d0), P(f, r, o[2], d0), P(f, r, o[2], d1), P(f, l, o[2], d1)], Vector3.UP, col)
		if o[3] > o[2]:
			poly(part, mat, [P(f, l, o[2], d0), P(f, l, o[3], d0), P(f, l, o[3], d1), P(f, l, o[2], d1)], f.u, col)
			poly(part, mat, [P(f, r, o[2], d0), P(f, r, o[3], d0), P(f, r, o[3], d1), P(f, r, o[2], d1)], -f.u, col)
		var a := arc(o[0], o[1], o[3])
		for i in a.size() - 1:
			var p: Vector2 = a[i]
			var q: Vector2 = a[i + 1]
			for s in [[d1, 1.0], [d0, -1.0]]:
				poly(part, mat, [P(f, p.x, p.y, s[0]), P(f, q.x, q.y, s[0]), P(f, q.x, y1, s[0]), P(f, p.x, y1, s[0])], f.n * s[1], col)
			var m := (p + q) / 2
			poly(part, mat, [P(f, p.x, p.y, d0), P(f, q.x, q.y, d0), P(f, q.x, q.y, d1), P(f, p.x, p.y, d1)], P(f, o[0], o[3], 0) - P(f, m.x, m.y, 0), col)
	rect.call(cur, u1, y0, y1)
	poly(part, mat, [P(f, u0, y1, d0), P(f, u1, y1, d0), P(f, u1, y1, d1), P(f, u0, y1, d1)], Vector3.UP, col)
	poly(part, mat, [P(f, u0, y0, d0), P(f, u0, y1, d0), P(f, u0, y1, d1), P(f, u0, y0, d1)], -f.u, col)
	poly(part, mat, [P(f, u1, y0, d0), P(f, u1, y1, d0), P(f, u1, y1, d1), P(f, u1, y0, d1)], f.u, col)


## Ring of arch stones.
func voussoirs(part: String, f: Dictionary, c: float, w: float, s: float, d0: float, d1: float, t := 0.22, n := 9) -> void:
	if lod >= 0:
		_lite_voussoirs(part, f, c, w, s, d0, d1, t, n)
		return
	var a := arc(c, w - 0.03, s, n)
	var b := arc(c, w + t, s, n)
	for i in n:
		var q := [a[i], a[i + 1], b[i + 1], b[i]]
		hexa(part, "plain", q.map(func(v): return P(f, v.x, v.y, d0)) + q.map(func(v): return P(f, v.x, v.y, d1)), jit(STONE, 0.07))


func _lite_voussoirs(_part: String, f: Dictionary, c: float, w: float, s: float, _d0: float, d1: float, t := 0.22, _n := 9) -> void:
	var a := arc(c, w - 0.02, s)
	var b := arc(c, w + t, s)
	var m := a.size() - 1
	for i in m:
		quad("strip", Rect2(float(i) / m, 0.0, 1.0 / m, 0.2), [P(f, a[i].x, a[i].y, d1), P(f, a[i + 1].x, a[i + 1].y, d1), P(f, b[i + 1].x, b[i + 1].y, d1), P(f, b[i].x, b[i].y, d1)], f.n)


## Flat arched panel (dark window, door leaf...) with a stone surround.
func arch_panel(part: String, f: Dictionary, c: float, w: float, b: float, s: float, d: float, col: Color, t := 0.16, mat := "plain") -> void:
	if lod >= 0:
		_lite_arch_panel(part, f, c, w, b, s, d, col, t, mat)
		return
	var a := arc(c, w, s)
	poly(part, mat, [P(f, c - w, b, d)] + a.map(func(v): return P(f, v.x, v.y, d)) + [P(f, c + w, b, d)], f.n, col)
	if t > 0:
		voussoirs(part, f, c, w, s, d - 0.02, d + 0.09, t, 7)
		for sg in [-1.0, 1.0]:
			var e: float = c + sg * (w + t / 2 - 0.01)
			box(part, "plain", f, e - t / 2, e + t / 2, b, s, d - 0.02, d + 0.09, jit(STONE))
		box(part, "plain", f, c - w - t * 1.4, c + w + t * 1.4, b - 0.14, b, d - 0.02, d + 0.16, STONE)


func _lite_arch_panel(_part: String, f: Dictionary, c: float, w: float, b: float, s: float, d: float, _col: Color, t := 0.16, _mat := "plain") -> void:
	decal("decals", WINDOW, f, c - w - t * 1.4, c + w + t * 1.4, b - 0.14, s + w + t, d + 0.05)


func door(part: String, f: Dictionary, c: float, w: float, b: float, h: float, d: float) -> void:
	if lod >= 0:
		_lite_door(part, f, c, w, b, h, d)
		return
	var n := 4
	for i in n:
		box(part, "plain", f, c - w + 2 * w * i / n + 0.012, c - w + 2 * w * (i + 1) / n - 0.012, b, b + h, d, d + 0.07, jit(WOOD, 0.1))
	for y in [0.22, 0.75]:
		box(part, "plain", f, c - w, c + w * 0.8, b + h * y, b + h * y + 0.08, d + 0.06, d + 0.1, DARK)
	lathe(part, "plain", P(f, c + w * 0.6, b + h * 0.48, d + 0.07), [Vector2(0.08, 0), Vector2(0.08, 0.05)], 6, DARK, Basis(f.u, f.n, f.u.cross(f.n)))
	for sg in [-1.0, 1.0]:
		var e: float = c + sg * (w + 0.1)
		box(part, "plain", f, e - 0.1, e + 0.1, b, b + h, d - 0.02, d + 0.15, jit(STONE))
	box(part, "plain", f, c - w - 0.28, c + w + 0.28, b + h, b + h + 0.22, d - 0.02, d + 0.18, STONE)


func _lite_door(_part: String, f: Dictionary, c: float, w: float, b: float, h: float, d: float) -> void:
	decal("decals", DOOR, f, c - w - 0.28, c + w + 0.28, b, b + h + 0.22, d + 0.05)


func quoins(p: String, f: Dictionary, u: float, y0: float, y1: float) -> void:
	if lod >= 0:
		_lite_quoins(p, f, u, y0, y1)
		return
	var n := roundi((y1 - y0) / 0.32)
	var s := 1.0 if u < 0.1 else -1.0
	for i in n:
		var w := 0.42 if i % 2 else 0.28
		var a := minf(u - s * 0.04, u + s * w)
		var b := maxf(u - s * 0.04, u + s * w)
		var h := (y1 - y0) / n
		box(p, "plain", f, a, b, y0 + h * i + 0.01, y0 + h * (i + 1) - 0.01, -(0.7 - w), 0.05, jit(STONE.lightened(0.05)))


func _lite_quoins(_p: String, f: Dictionary, u: float, y0: float, y1: float) -> void:
	var s := 1.0 if u < 0.1 else -1.0
	var v := (y1 - y0) / 2.56
	var e := u - s * 0.04
	quad("quoins", Rect2(0, 0, 1, v), [P(f, e, y0, 0.05), P(f, e + s * 0.46, y0, 0.05), P(f, e + s * 0.46, y1, 0.05), P(f, e, y1, 0.05)], f.n)
	e += s * 0.015
	quad("quoins", Rect2(0, 0.125, 1, v), [P(f, e, y0, 0.05), P(f, e, y0, -0.41), P(f, e, y1, -0.41), P(f, e, y1, 0.05)], -f.u * s)


## Clay-tiled roof plane from a top edge to a bottom edge (trapezoids and triangles both work).
func roof(part: String, ta: Vector3, tb: Vector3, ba: Vector3, bb: Vector3, under := true) -> void:
	if lod >= 0:
		_lite_roof(part, ta, tb, ba, bb, under)
		return
	var u := (bb - ba).normalized()
	var n := u.cross(ta - ba).normalized()
	if n.length_squared() < 0.1:
		n = u.cross(tb - ba).normalized()
	if n.y < 0:
		n = -n
	var dn := n.cross(u)
	if dn.y > 0:
		dn = -dn
	var L := (ba - ta).dot(dn)
	if under:
		hexa(part, "plain", [ta - n * 0.14, tb - n * 0.14, bb - n * 0.14, ba - n * 0.14, ta, tb, bb, ba], WOOD_D)
	var rows := maxi(1, roundi(L / 0.52))
	var ul := (ta - ba).dot(u)
	var ur := (tb - ba).dot(u)
	var w := (bb - ba).dot(u)
	var pitch := 0.38
	var sec := [Vector2(0, 0.015), Vector2(0.2, 0.1), Vector2(0.55, 0.1), Vector2(0.75, 0.015), Vector2(1, 0.015)]
	var org := ba - dn * L
	for r in rows:
		var v0 := L * r / rows
		var v1 := L * (r + 1) / rows + 0.05
		var l0 := lerpf(ul, 0, v0 / L)
		var r0 := lerpf(ur, w, v0 / L)
		var l1 := lerpf(ul, 0, minf(v1 / L, 1))
		var r1 := lerpf(ur, w, minf(v1 / L, 1))
		for k in range(floori(minf(l0, l1) / pitch), ceili(maxf(r0, r1) / pitch)):
			var up := []
			var lo := []
			for s: Vector2 in sec:
				var x := (k + s.x) * pitch
				up.append(org + u * clampf(x, l0, r0) + dn * v0 + n * s.y)
				lo.append(org + u * clampf(x, l1, r1) + dn * v1 + n * (s.y + 0.055))
			if up[0].distance_to(up[4]) + lo[0].distance_to(lo[4]) < 0.02:
				continue
			var col := jit(TILES[rng.randi() % TILES.size()], 0.05)
			for i in 4:
				poly(part, "plain", [up[i], up[i + 1], lo[i + 1], lo[i]], n, col if i < 3 else col.darkened(0.25))
			poly(part, "plain", [lo[0], lo[1], lo[2], lo[3]], dn, col.darkened(0.35))


func _lite_roof(_part: String, ta: Vector3, tb: Vector3, ba: Vector3, bb: Vector3, _under := true) -> void:
	var u := (bb - ba).normalized()
	var n := u.cross(ta - ba).normalized()
	if n.y < 0:
		n = -n
	var dn := n.cross(u)
	if dn.y > 0:
		dn = -dn
	var L := (ba - ta).dot(dn)
	var rows := maxf(1, roundf(L / 0.52))
	var uv := func(p: Vector3) -> Vector2: return Vector2((p - ba).dot(u) / 3.04, (p - ta).dot(dn) / L * rows / 6.0)
	var o := n * 0.07
	poly("", "tiles", [ba + o, bb + o, tb + o, ta + o], n, Color.WHITE, [uv.call(ba), uv.call(bb), uv.call(tb), uv.call(ta)])
	var w := ba.distance_to(bb) / 3.04
	quad("eave", Rect2(0, 0, w, 1), [ba - n * 0.16, bb - n * 0.16, bb + n * 0.12, ba + n * 0.12], dn)


func ridge_caps(part: String, a: Vector3, b: Vector3, r := 0.17) -> void:
	if lod >= 0:
		_lite_ridge_caps(part, a, b, r)
		return
	var n := maxi(1, roundi(a.distance_to(b) / 0.55))
	var d := (b - a).normalized()
	var s := d.cross(Vector3.UP).normalized()
	var t := s.cross(d)
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n) + d * 0.03
		var col := jit(TILES[rng.randi() % 4], 0.05)
		var pr := func(o: Vector3, k: float) -> Array:
			return [o - s * r * k - t * 0.06, o - s * r * 0.6 * k + t * 0.13 * k, o + s * r * 0.6 * k + t * 0.13 * k, o + s * r * k - t * 0.06]
		hexa(part, "plain", pr.call(p, 0.9) + pr.call(q, 1.1), col)


func _lite_ridge_caps(_part: String, a: Vector3, b: Vector3, r := 0.17) -> void:
	var d := (b - a).normalized()
	var s := d.cross(Vector3.UP).normalized()
	var t := s.cross(d)
	var v := a.distance_to(b) / 3.12
	for k in [-1.0, 1.0]:
		var e: Vector3 = s * r * 1.15 * k - t * 0.05
		var c := t * r * 0.75
		poly("", "tiles", [a + e, b + e, b + c, a + c], s * k + t, Color(0.93, 0.93, 0.93), [Vector2(0.0, 0), Vector2(0.0, v), Vector2(0.045, v), Vector2(0.045, 0)])


## Cloth on four poles: corners back-left, back-right, front-right, front-left; stripes run back to front.
func awning(part: String, c: Array, base: Array, style: int, sag := 0.3) -> void:
	if lod >= 0:
		_lite_awning(part, c, base, style, sag)
		return
	var stripes: Array = STRIPES[style]
	for i in 4:
		var g := Vector3(c[i].x, base[i], c[i].z)
		lathe(part, "plain", g, [Vector2(0.085, 0), Vector2(0.075, c[i].y - base[i] + 0.22)], 6, WOOD)
		lathe(part, "plain", c[i] - Vector3(0, 0.06, 0), [Vector2(0.115, 0), Vector2(0.115, 0.1)], 6, WOOD.lightened(0.3))
	var at := func(u: float, v: float) -> Vector3:
		var p: Vector3 = c[0].lerp(c[1], u).lerp(c[3].lerp(c[2], u), v)
		return p - Vector3.UP * (sag * 4 * u * (1 - u) + 0.16 * 4 * v * (1 - v))
	var cuts := [0.0]
	for s in stripes:
		var from: float = cuts[-1]
		var n := maxi(1, ceili((s[0] - from) / 0.14))
		for k in n:
			var u0 := lerpf(from, s[0], float(k) / n)
			var u1 := lerpf(from, s[0], float(k + 1) / n)
			for j in 5:
				poly(part, "canvas", [at.call(u0, j / 5.0), at.call(u1, j / 5.0), at.call(u1, (j + 1) / 5.0)], Vector3.UP, s[1])
				poly(part, "canvas", [at.call(u0, j / 5.0), at.call(u1, (j + 1) / 5.0), at.call(u0, (j + 1) / 5.0)], Vector3.UP, s[1])
		cuts.append(s[0])
	# Scalloped valance along the front
	var col_at := func(u: float) -> Color:
		for s in stripes:
			if u <= s[0]:
				return s[1]
		return BLUE
	for k in 9:
		var a := k / 9.0
		var b := (k + 1) / 9.0
		var pa: Vector3 = at.call(a, 1.0)
		var pb: Vector3 = at.call(b, 1.0)
		var dn := Vector3.DOWN
		poly(part, "canvas", [pa, pb, pb + dn * 0.24, pb.lerp(pa, 0.25) + dn * 0.36, pb.lerp(pa, 0.75) + dn * 0.36, pa + dn * 0.24], Vector3(0.5, 0.2, 1), col_at.call((a + b) / 2))


func _lite_awning(part: String, c: Array, base: Array, style: int, sag := 0.3) -> void:
	for i in 4:
		lathe(part, "plain", Vector3(c[i].x, base[i], c[i].z), [Vector2(0.09, 0), Vector2(0.08, c[i].y - base[i] + 0.22)], 4, WOOD)
	var row: float = 170.0 * style / 512.0
	var at := func(u: float, v: float) -> Vector3:
		var p: Vector3 = c[0].lerp(c[1], u).lerp(c[3].lerp(c[2], u), v)
		return p - Vector3.UP * (sag * 4 * u * (1 - u) + 0.16 * 4 * v * (1 - v))
	var nu: int = [4, 2, 1][lod]
	var nv: int = [2, 1, 1][lod]
	for i in nu:
		var u0 := float(i) / nu
		var u1 := float(i + 1) / nu
		for j in nv:
			var v0 := float(j) / nv
			var v1 := float(j + 1) / nv
			var h := 126.0 / 512.0
			var q := [at.call(u0, v1), at.call(u1, v1), at.call(u1, v0), at.call(u0, v0)]
			var uv := [Vector2(u0, row + h * v1), Vector2(u1, row + h * v1), Vector2(u1, row + h * v0 + 0.004), Vector2(u0, row + h * v0 + 0.004)]
			for k in [[0, 1, 2], [0, 2, 3]]:
				for side in [Vector3.UP, Vector3.DOWN]:
					poly(part, "awnings", k.map(func(x): return q[x]), side, Color.WHITE if side.y > 0 else Color(0.7, 0.7, 0.7), k.map(func(x): return uv[x]))
		var a: Vector3 = at.call(u0, 1.0)
		var b: Vector3 = at.call(u1, 1.0)
		for side in [1.0, -1.0]:
			quad("awnings", Rect2(u0, row + 126.0 / 512, u1 - u0, 43.0 / 512), [a + Vector3.DOWN * 0.38, b + Vector3.DOWN * 0.38, b, a], Vector3(0.5, 0.2, 1) * side)


## A run of balusters; from lod 0 on it is one cut-out picture.
func balusters(f: Dictionary, u0: float, u1: float, y0: float, y1: float, d: float, col: Color) -> void:
	var n := roundi((u1 - u0) / 0.48)
	if lod >= 0:
		for side in [1.0, -1.0]:
			quad("balusters", Rect2(0, 0, n / 4.0, 1), [P(f, u0, y0, d), P(f, u1, y0, d), P(f, u1, y1, d), P(f, u0, y1, d)], f.n * side, col)
		return
	var k := (y1 - y0) / 0.85
	for i in n:
		lathe("Balusters", "plain", P(f, u0 + (u1 - u0) * (i + 0.5) / n, y0, d), [Vector2(0.13, 0), Vector2(0.13, 0.08), Vector2(0.06, 0.14), Vector2(0.14, 0.32), Vector2(0.055, 0.66), Vector2(0.12, 0.78), Vector2(0.12, 0.85)].map(func(v): return Vector2(v.x, v.y * k)), 6, jit(col, 0.04))


func post(x: float, z: float) -> void:
	if lod >= 0:
		_lite_post(x, z)
		return
	var p := "Balustrade"
	box(p, "plain", W, x - 0.5, x + 0.5, 0, 0.9, z - 0.5, z + 0.5, jit(STONE_D.lerp(STONE, 0.6), 0.03))
	box(p, "plain", W, x - 0.5, x + 0.5, 0.9, 1.5, z - 0.5, z + 0.5, jit(STONE, 0.03))
	box(p, "plain", W, x - 0.55, x + 0.55, 1.5, 1.66, z - 0.55, z + 0.55, STONE.lightened(0.15))
	box(p, "plain", W, x - 0.4, x + 0.4, 1.66, 2.72, z - 0.4, z + 0.4, STONE)
	for f in [[Vector2(x - 0.4, z + 0.4), Vector2(x + 0.4, z + 0.4)], [Vector2(x + 0.4, z - 0.4), Vector2(x + 0.4, z + 0.4)]]:
		var fr := frame(f[0], f[1], Vector2(x, z))
		box(p, "plain", fr, 0.16, 0.64, 1.8, 2.58, 0, 0.04, STONE.lightened(0.1))
	box(p, "plain", W, x - 0.52, x + 0.52, 2.72, 2.88, z - 0.52, z + 0.52, STONE.lightened(0.18))
	box(p, "plain", W, x - 0.52, x + 0.52, 2.88, 2.98, z - 0.52, z + 0.52, STONE.lightened(0.1), 0.12)


func _lite_post(x: float, z: float) -> void:
	if lod > 0:
		box("", "plain", W, x - 0.5, x + 0.5, 0, 1.55, z - 0.5, z + 0.5, STONE.darkened(0.04))
		box("", "plain", W, x - 0.45, x + 0.45, 1.55, 2.95, z - 0.45, z + 0.45, STONE.lightened(0.12))
		return
	box("", "plain", W, x - 0.5, x + 0.5, 0, 1.5, z - 0.5, z + 0.5, STONE.darkened(0.04))
	if lod == 0:
		box("", "plain", W, x - 0.55, x + 0.55, 1.5, 1.66, z - 0.55, z + 0.55, STONE.lightened(0.15))
	for q in [[Vector2(-0.4, 0.4), Vector2(0.4, 0.4)], [Vector2(0.4, 0.4), Vector2(0.4, -0.4)], [Vector2(0.4, -0.4), Vector2(-0.4, -0.4)], [Vector2(-0.4, -0.4), Vector2(-0.4, 0.4)]]:
		var f := frame(Vector2(x, z) + q[0], Vector2(x, z) + q[1], Vector2(x, z))
		decal("decals2", PANEL, f, 0, 0.8, 1.5, 2.72, 0)
	box("", "plain", W, x - 0.52, x + 0.52, 2.72, 2.98, z - 0.52, z + 0.52, STONE.lightened(0.18), 0.06)


func rail(a: Vector2, b: Vector2) -> void:
	if lod >= 0:
		_lite_rail(a, b)
		return
	var p := "Balustrade"
	var f := frame(a, b, Vector2.ZERO)
	var L: float = f.len
	box(p, "stone", f, 0, L, 0, 1.4, -0.3, 0.25, Color.WHITE)
	box(p, "plain", f, 0, L, 1.4, 1.55, -0.33, 0.33, STONE.lightened(0.12))
	box(p, "plain", f, 0, L, 2.4, 2.62, -0.22, 0.22, STONE.lightened(0.14))
	balusters(f, 0.45, L - 0.45, 1.55, 2.4, 0.0, STONE.lightened(0.06))


func _lite_rail(a: Vector2, b: Vector2) -> void:
	var f := frame(a, b, Vector2.ZERO)
	var L: float = f.len
	box("", "stone", f, 0, L, 0, [1.4, 1.55][lod], -0.3, 0.25, Color.WHITE)
	if lod == 0:
		box("", "plain", f, 0, L, 1.4, 1.55, -0.33, 0.33, STONE.lightened(0.12))
	box("", "plain", f, 0, L, 2.4, 2.62, -0.22, 0.22, STONE.lightened(0.14))
	balusters(f, 0.45, L - 0.45, 1.55, 2.4, 0.0, STONE.lightened(0.2))


func column(p: String, c: Vector2, y0: float, y1: float, r: float) -> void:
	var o := v3(c, 0)
	box(p, "plain", W, o.x - r * 1.45, o.x + r * 1.45, y0, y0 + 0.16, o.z - r * 1.45, o.z + r * 1.45, STONE)
	lathe(p, "plain", o, [Vector2(r * 1.25, y0 + 0.16), Vector2(r * 1.25, y0 + 0.26), Vector2(r, y0 + 0.34), Vector2(r * 0.86, y1 - 0.3), Vector2(r * 1.2, y1 - 0.2)], 10, STONE.lightened(0.08), Basis(), 0.03)
	box(p, "plain", W, o.x - r * 1.35, o.x + r * 1.35, y1 - 0.2, y1 + 0.02, o.z - r * 1.35, o.z + r * 1.35, STONE.lightened(0.1))


func jar(o: Vector3, h: float, handles := true) -> void:
	if lod >= 0:
		_lite_jar(o, h, handles)
		return
	var c := jit(CLAY, 0.08)
	lathe("Props", "plain", o, [Vector2(0.16, 0), Vector2(0.34, 0.38), Vector2(0.35, 0.58), Vector2(0.16, 0.86), Vector2(0.13, 0.94), Vector2(0.21, 1.0), Vector2(0.13, 1.0)].map(func(v): return v * h), 9, c, Basis(), 0.04)
	poly("Props", "plain", range(9).map(func(i): return o + Vector3(cos(TAU * i / 9) * 0.14 * h, h * 1.005, sin(TAU * i / 9) * 0.14 * h)), Vector3.UP, DARK)
	if handles:
		for s in [-1.0, 1.0]:
			var a: Vector3 = o + Vector3(s * 0.14, 0.92, 0) * h
			var b: Vector3 = o + Vector3(s * 0.31, 0.86, 0) * h
			var d: Vector3 = o + Vector3(s * 0.3, 0.68, 0) * h
			beam("Props", "plain", a, b, 0.06, 0.06, c.darkened(0.1))
			beam("Props", "plain", b, d, 0.06, 0.06, c.darkened(0.1))


func _lite_jar(o: Vector3, h: float, _handles := true) -> void:
	lathe("", "plain", o, [Vector2(0.16, 0), Vector2(0.35, 0.48), Vector2(0.14, 0.9), Vector2(0.2, 1.0)].map(func(v): return v * h), 6, jit(CLAY, 0.08))
	if lod == 0:
		poly("", "plain", range(5).map(func(i): return o + Vector3(cos(TAU * i / 5) * 0.14, 1.01, sin(TAU * i / 5) * 0.14) * h), Vector3.UP, DARK)


func urn(o: Vector3) -> void:
	lathe("Props", "plain", o, [Vector2(0.24, 0), Vector2(0.24, 0.08), Vector2(0.1, 0.16), Vector2(0.14, 0.26), Vector2(0.36, 0.42), Vector2(0.38, 0.62), Vector2(0.45, 0.68), Vector2(0.45, 0.74)], 8, STONE.lightened(0.14), Basis(), 0.03)
	bush(o + Vector3(0, 0.92, 0), 0.5, 8)


func _blob(o: Vector3, r: float, col: Color) -> void:
	var t := 1.618
	var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	for i in 12:
		v[i] = o + v[i].normalized() * r * rng.randf_range(0.8, 1.2)
	for f in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
		var q := [v[f[0]], v[f[1]], v[f[2]]]
		poly("Greenery", "leaf", q, (q[0] + q[1] + q[2]) / 3 - o, jit(col, 0.09))


func _leaf(o: Vector3, n: Vector3, s: float, col: Color) -> void:
	var t := n.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
	var b := n.cross(t)
	poly("Greenery", "leaf", [o - t * s, o + b * s * 0.55 + n * s * 0.3, o + t * s], n, col)
	poly("Greenery", "leaf", [o - t * s, o - b * s * 0.55 + n * s * 0.3, o + t * s], n, col.darkened(0.12))


func _flower(o: Vector3) -> void:
	lathe("Greenery", "leaf", o - Vector3(0, 0.06, 0), [Vector2(0, 0), Vector2(0.085, 0.06), Vector2(0, 0.12)], 5, jit(PINK, 0.08))


func bush(o: Vector3, r: float, flowers: int) -> void:
	if lod >= 0:
		_lite_bush(o, r, flowers)
		return
	for i in 5:
		var a := TAU * i / 5
		_blob(o + Vector3(cos(a) * r * 0.55, rng.randf_range(-0.1, 0.12) * r, sin(a) * r * 0.55), r * 0.5, LEAVES[i % 4])
	_blob(o + Vector3(0, r * 0.35, 0), r * 0.58, LEAVES[1])
	for i in 26:
		var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 1), rng.randf_range(-1, 1)).normalized()
		_leaf(o + d * r * 0.98, d, 0.13, LEAVES[rng.randi() % 4])
	for i in flowers:
		var a := TAU * i / flowers
		var h := 0.35 + 0.5 * (i % 2)
		_flower(o + Vector3(cos(a) * (1.15 - h * 0.6), h, sin(a) * (1.15 - h * 0.6)) * r * 1.02)


func _lite_bush(o: Vector3, r: float, _flowers: int) -> void:
	if lod == 0:
		_blob(o, r * 1.08, Color.WHITE)
		return
	var v := [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)]
	for i in 4:
		for y in [-0.8, 1.0]:
			var q := [o + v[i] * r * 1.2, o + v[(i + 1) % 4] * r * 1.2, o + Vector3(0, y * r, 0)]
			poly("", "leaf", q, (q[0] + q[1] + q[2]) / 3 - o)


## Ivy climbing a wall frame as a wandering ribbon of leaves.
func ivy(f: Dictionary, u: float, y0: float, y1: float, wide: float, dens: int, umin := -99.0, umax := 99.0) -> void:
	if lod >= 0:
		_lite_ivy(f, u, y0, y1, wide, dens, umin, umax)
		return
	var y := y0
	while y < y1:
		var k := 1.0 - 0.65 * (y - y0) / (y1 - y0)
		for i in dens:
			var p := P(f, clampf(u + rng.randf_range(-wide, wide) * k, umin, umax), y + rng.randf_range(-0.12, 0.12), rng.randf_range(0.05, 0.16))
			var n: Vector3 = (f.n + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(0, 0.7), rng.randf_range(-0.5, 0.5))).normalized()
			_leaf(p, n, rng.randf_range(0.11, 0.18), LEAVES[rng.randi() % 4])
		if rng.randf() < 0.3:
			_flower(P(f, clampf(u + rng.randf_range(-wide, wide) * k, umin, umax), y, 0.2))
		u += rng.randf_range(-0.16, 0.16)
		y += 0.16


func _lite_ivy(f: Dictionary, u: float, y0: float, y1: float, wide: float, _dens: int, umin := -99.0, umax := 99.0) -> void:
	var c := clampf(u, umin + wide * 0.7, maxf(umin + wide * 0.7, umax - wide * 0.7))
	var h := y1 - y0 + 0.2
	var v := minf(h / 4.7, 1.0)
	var x := 0.5 * (rng.randi() % 2)
	decal("ivy", Rect2(x, 1.0 - v, 0.5, v), f, c - wide * 1.35, c + wide * 1.35, y0 - 0.05, y0 - 0.05 + h, 0.1)


func offset_line(line: PackedVector2Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in line.size():
		var n := Vector2.ZERO
		var d0 := (line[i] - line[i - 1]).normalized() if i > 0 else (line[1] - line[0]).normalized()
		var d1 := (line[i + 1] - line[i]).normalized() if i < line.size() - 1 else d0
		var n0 := Vector2(-d0.y, d0.x)
		var n1 := Vector2(-d1.y, d1.x)
		n = (n0 + n1).normalized()
		out.append(line[i] + n * k / n.dot(n1))
	return out


func v3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## Takes over the triangles of a finished model (tiles -> kit units), to reshape it. keep(centre, low, high, layer, normal) says which.
func take_over(path: String, per_tile: float, keep: Callable) -> void:
	var m: ArrayMesh = load(path)
	for i in m.get_surface_count():
		var a := m.surface_get_arrays(i)
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for t in range(0, idx.size(), 3):
			var k := [idx[t], idx[t + 1], idx[t + 2]]
			var p := k.map(func(j: int) -> Vector3: return a[Mesh.ARRAY_VERTEX][j] * per_tile)
			var layer := roundi((a[Mesh.ARRAY_TEX_UV2][k[0]] as Vector2).x)
			var lo: Vector3 = p[0].min(p[1]).min(p[2])
			var hi: Vector3 = p[0].max(p[1]).max(p[2])
			var n: Vector3 = a[Mesh.ARRAY_NORMAL][k[0]]
			if not keep.call((p[0] + p[1] + p[2]) / 3.0, lo, hi, layer, n):
				continue
			var c: Color = a[Mesh.ARRAY_COLOR][k[0]]
			tris.append({"p": p, "n": n, "col": Color(c, 1.0), "layer": layer, "cut": m.surface_get_name(i) == "cutout", "s": [0.0, 0.0, 0.0],
				"uv": k.map(func(j: int) -> Vector2: return a[Mesh.ARRAY_TEX_UV][j]), "ao": k.map(func(j: int) -> float: return a[Mesh.ARRAY_COLOR][j].a)})


## Cuts all level faces between two heights to an outline (x, z).
func cut_floors(outline: PackedVector2Array, y0: float, y1: float) -> void:
	var out: Array[Dictionary] = []
	for t in tris:
		if t.n.y < 0.9 or t.p[0].y < y0 or t.p[0].y > y1:
			out.append(t)
			continue
		var a := Vector2(t.p[0].x, t.p[0].z)
		var b := Vector2(t.p[1].x, t.p[1].z)
		var c := Vector2(t.p[2].x, t.p[2].z)
		var area := (b - a).cross(c - a)
		for piece in Geometry2D.intersect_polygons(PackedVector2Array([a, b, c]), outline):
			var tri := Geometry2D.triangulate_polygon(piece)
			for i in range(0, tri.size(), 3):
				var q := [piece[tri[i]], piece[tri[i + 1]], piece[tri[i + 2]]]
				if absf((q[1] - q[0]).cross(q[2] - q[0])) < 0.002:
					continue
				if (q[1] - q[0]).cross(q[2] - q[0]) * area < 0.0:
					q.reverse()
				var u := t.duplicate()
				u.p = q.map(func(v: Vector2) -> Vector3: return Vector3(v.x, t.p[0].y, v.y))
				u.uv = q.map(func(v: Vector2) -> Vector2:
					var w1 := (v - a).cross(c - a) / area
					var w2 := (b - a).cross(v - a) / area
					return t.uv[0] * (1.0 - w1 - w2) + t.uv[1] * w1 + t.uv[2] * w2)
				u.ao = [0.96, 0.96, 0.96]
				out.append(u)
	tris = out
