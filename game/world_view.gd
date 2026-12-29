class_name WorldView
extends Node3D
## Land, roads, buildings, trees and light.

const CHUNK := 10
const ROOFS: Dictionary[String, Color] = {
	"Economy": Color(0.80, 0.56, 0.22), "Housing": Color(0.66, 0.26, 0.18), "Military": Color(0.36, 0.40, 0.50),
	"Arcane": Color(0.42, 0.30, 0.64), "Support": Color(0.24, 0.50, 0.46)}

var sun := DirectionalLight3D.new()
var env := Environment.new()
var clock := 0.30 ## 0 = midnight, 0.5 = noon

var _town: Town
var _land: TerrainGen
var _data: MasterData
var _roads: AutoRoads
var _road_image: Image
var _road_tex: ImageTexture
var _mat := ShaderMaterial.new()
var _ground := ShaderMaterial.new()
var _slot: Array[Array] = [] ## per building: [MultiMesh, instance, transform]
var _seen := -1
var _alive: PackedByteArray

func _init() -> void:
	_mat.shader = preload("res://game/shaders/building.gdshader")
	Paint.add(_mat)
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment = env
	add_child(we)
	sun.shadow_enabled = true
	sun.shadow_normal_bias = 3.0 # no stripes on small ledges such as battlements
	sun.shadow_bias = 0.15
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)

func show_town(data: MasterData, town: Town, land: TerrainGen, seed_value: int) -> void:
	for c in get_children():
		if c is GeometryInstance3D:
			c.queue_free()
	_data = data
	_town = town
	_land = land
	_roads = AutoRoads.new(town, land.tile_heights())
	for b in town.buildings:
		if b.kind == Town.Kind.BUILDING or b.kind == Town.Kind.FIELD:
			_roads.add(b)
	_road_image = Image.create_empty(town.n, town.n, false, Image.FORMAT_L8)
	_road_tex = ImageTexture.create_from_image(_road_image)
	_paint_roads()
	_make_land(seed_value)
	_make_buildings()
	_make_trees(seed_value)
	_seen = town.version
	set_clock(clock)

## Buildings fall and come back during a raid; roads follow.
func sync() -> void:
	if _seen == _town.version:
		return
	_seen = _town.version
	var changed := false
	for b in _town.buildings:
		if int(b.alive) == _alive[b.idx]:
			continue
		_alive[b.idx] = int(b.alive)
		var s := _slot[b.idx]
		var t: Transform3D = s[2]
		(s[0] as MultiMesh).set_instance_transform(s[1], t if b.alive else t.translated(Vector3(0, -1000, 0)))
		if b.kind == Town.Kind.BUILDING or b.kind == Town.Kind.FIELD:
			changed = true
			if b.alive:
				_roads.add(b)
			else:
				_roads.remove(b)
	if changed:
		_paint_roads()

func _paint_roads() -> void:
	for y in _town.n:
		for x in _town.n:
			_road_image.set_pixel(x, y, Color.WHITE if _roads.uses[y * _town.n + x] > 0 else Color.BLACK)
	_road_tex.update(_road_image)

func _make_land(seed_value: int) -> void:
	var mat := _ground
	mat.shader = preload("res://game/shaders/ground.gdshader")
	Paint.add(mat)
	mat.set_shader_parameter("roads", _road_tex)
	mat.set_shader_parameter("tiles", float(_town.n))
	var tone := FastNoiseLite.new()
	tone.seed = seed_value + 1
	tone.frequency = 0.05
	var w := _town.n + 1
	for cy in _town.n / CHUNK:
		for cx in _town.n / CHUNK:
			var lp := LowPoly.new()
			for y in range(cy * CHUNK, (cy + 1) * CHUNK):
				for x in range(cx * CHUNK, (cx + 1) * CHUNK):
					var h := _land.corner
					var a := Vector3(x, h[y * w + x], y)
					var b := Vector3(x + 1, h[y * w + x + 1], y)
					var c := Vector3(x + 1, h[(y + 1) * w + x + 1], y + 1)
					var d := Vector3(x, h[(y + 1) * w + x], y + 1)
					var steep := maxf(maxf(a.y, b.y), maxf(c.y, d.y)) - minf(minf(a.y, b.y), minf(c.y, d.y))
					var g := Color(0.37, 0.46, 0.27).lerp(Color(0.47, 0.51, 0.31), tone.get_noise_2d(x, y) + 0.5)
					g = g.lerp(Color(0.46, 0.44, 0.40), smoothstep(0.32, 0.6, steep))
					lp.tri(a, b, c, g).tri(a, c, d, g.darkened(0.03))
			var mi := MeshInstance3D.new()
			mi.mesh = lp.mesh()
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)

func _make_buildings() -> void:
	_slot.clear()
	_slot.resize(_town.buildings.size())
	_alive.resize(_town.buildings.size())
	_alive.fill(1)
	var groups := {"wall": [], "tower": [], "field": [], "house": [], "hall": []}
	for b in _town.buildings:
		var g := "wall" if b.kind == Town.Kind.WALL else "tower" if b.kind == Town.Kind.TOWER else "field" if b.kind == Town.Kind.FIELD else "hall" if b.rect.size.x > 2 or b.level >= 7 else "house"
		groups[g].append(b)
	var meshes := {"wall": LowPoly.wall(), "tower": LowPoly.tower(), "field": LowPoly.field(), "house": LowPoly.house(), "hall": LowPoly.hall()}
	for g: String in groups:
		var list: Array = groups[g]
		if list.is_empty():
			continue
		var mm := _batch(meshes[g], list.size())
		for i in list.size():
			var b: Town.Building = list[i]
			var c := b.centre()
			var tint := Color.WHITE
			var size := Vector3(b.rect.size.x, 1, b.rect.size.y)
			if g == "field":
				tint = Color(0.80, 0.66, 0.24).lerp(Color(0.42, 0.62, 0.22), fmod(b.idx * 0.37, 1.0))
			elif g == "tower":
				size.y = 0.8 + 0.04 * b.level
				tint = ROOFS["Military"]
			elif g != "wall":
				# looks change at levels 1 / 4 / 7, height grows a little every level
				size.y = (0.9 + 0.25 * b.rect.size.x) * (1.0 + 0.04 * b.level)
				tint = ROOFS.get(_data.row("Buildings", b.id).category, Color.WHITE)
			var t := Transform3D(Basis.from_scale(size), Vector3(c.x, _land.height_at(c.x, c.y), c.y))
			mm.set_instance_transform(i, t)
			mm.set_instance_custom_data(i, tint)
			_slot[b.idx] = [mm, i, t]
	var stone := MeshInstance3D.new()
	stone.mesh = LowPoly.monolith()
	stone.material_override = _mat
	stone.position = Vector3(_town.n * 0.5, _land.height_at(_town.n * 0.5, _town.n * 0.5), _town.n * 0.5)
	add_child(stone)

func _make_trees(seed_value: int) -> void:
	var rng := SimRng.new(seed_value + 2)
	var at: Array[Vector2i] = []
	for i in 3000:
		var p := Vector2i(rng.range_i(0, _town.n - 1), rng.range_i(0, _town.n - 1))
		if at.size() < 700 and _town.at[p.y * _town.n + p.x] < 0 and not _roads.is_road(p) and _land.height_at(p.x, p.y) > 0.25:
			at.append(p)
	var mm := _batch(LowPoly.tree(), at.size())
	for i in at.size():
		var x := at[i].x + rng.range_f(0.2, 0.8)
		var z := at[i].y + rng.range_f(0.2, 0.8)
		var s := rng.range_f(0.8, 1.5)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(s, s, s)), Vector3(x, _land.height_at(x, z), z)))
		mm.set_instance_custom_data(i, Color(0.16, 0.34, 0.17).lerp(Color(0.28, 0.42, 0.16), rng.next()))

func _batch(mesh: Mesh, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true # the Compatibility renderer multiplies COLOR by a black default otherwise
	mm.mesh = mesh
	mm.instance_count = n
	for i in n:
		mm.set_instance_color(i, Color.WHITE)
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = null if BuildingArt.is_art(mesh) else _mat
	add_child(node)
	return mm

## The one place for how bright the whole picture is: land, water, sky, buildings and people alike. Never tuned per building.
const LIGHT := 0.90 ## what the player's 100% means
func set_brightness(share: float) -> void:
	env.adjustment_enabled = true
	env.adjustment_brightness = LIGHT * share
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.0

func set_clock(t: float) -> void:
	clock = fposmod(t, 1.0)
	var up := -cos(clock * TAU) ## -1 midnight .. 1 noon
	var day := smoothstep(-0.15, 0.35, up)
	var dusk := smoothstep(0.55, 0.0, absf(up - 0.1))
	# the moon takes over where the sun leaves off; the light never drops below 25 degrees, so shadows stay readable
	sun.rotation = Vector3(-deg_to_rad(25.0 + 35.0 * absf(up)), deg_to_rad(-40.0 + 80.0 * sin(clock * TAU)), 0)
	sun.light_color = Color(0.50, 0.62, 1.0).lerp(Color(1.0, 0.96, 0.88), day).lerp(Color(1.0, 0.62, 0.36), dusk * 0.7)
	sun.light_energy = lerpf(0.55, 1.45, day)
	env.ambient_light_color = Color(0.30, 0.36, 0.62).lerp(Color(0.72, 0.78, 0.90), day)
	env.ambient_light_energy = lerpf(0.65, 0.75, day)
	env.background_color = Color(0.04, 0.05, 0.11).lerp(Color(0.50, 0.64, 0.76), day).lerp(Color(0.72, 0.44, 0.34), dusk * 0.5)
	_mat.set_shader_parameter("night", 1.0 - day)

func roads() -> AutoRoads:
	return _roads
