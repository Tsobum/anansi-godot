class_name TownView
extends WorldView
## The player's town in 3D: land, roads, buildings that rise and grow, wild trees, rocks, fog and enemy strongholds.
## 1 metre = 1 tile. Reads the campaign, never changes it.

const FOG_Y := 1.7 ## town land stays below it; mountains stand out of it
const CAMPS: Array[Vector2] = [Vector2(-34, -31), Vector2(33, -33), Vector2(32, 34), Vector2(-33, 33)] ## from the centre

var campaign: Campaign
var bars := Bars.new()

var _batches: Array[Node] = []
var _drawn := ""
var dots: Array[Array] = [] ## the shown route: [place, open road]
var ruins: Array[Rect2i] = [] ## where buildings fell in the last raid, until the next one or until something new stands there
var _linked := {} ## building idx -> its rect when the road was laid
var _fog := ShaderMaterial.new()
var _lanes := PackedInt32Array()
var _camps: Array[Node3D] = []
var _route: MultiMeshInstance3D
var _signs: Array[Label3D] = []
var _art := {} ## finished model -> its MultiMesh
var _forest: Array[Array] = [] ## [tree, MultiMesh] of the wild woods
var land: Landscape
var weather := Weather.new()
var smoke := Smoke.new()
var _heights: ImageTexture
var _water := ShaderMaterial.new()
var _sky := ShaderMaterial.new()
var _ghost := MeshInstance3D.new()
var _ghost_tiles := MeshInstance3D.new()

func show_campaign(c: Campaign, seed_value: int) -> void:
	campaign = c
	_town = c.town
	_data = c.data
	var dirs: Array[Vector2] = []
	for name_: String in c.lanes:
		dirs.append(Raid.DIRS[name_].normalized())
	var camps: Array[Vector2] = []
	for i in 4:
		camps.append(camp_at(i))
	land = Landscape.new(_town.n, seed_value, dirs, camps)
	_land = land
	_heights = ImageTexture.create_from_image(land.image)
	_make_sky()
	_make_water()
	_roads = AutoRoads.new(_town, _land.tile_heights())
	_road_image = Image.create_empty(_town.n, _town.n, false, Image.FORMAT_L8)
	_road_tex = ImageTexture.create_from_image(_road_image)
	_lay_lanes()
	_make_land(seed_value)
	_make_fog()
	_make_wild(seed_value)
	_make_bridges(dirs)
	add_child(bars)
	bars.setup(90)
	_ghost.material_override = _ghost_look()
	add_child(_ghost)
	_ghost_tiles.material_override = _ghost_look()
	add_child(_ghost_tiles)
	hide_ghost()
	add_child(weather)
	add_child(smoke)
	weather.setup(seed_value)
	set_clock(0.36)
	refresh()

func to_world(x: float, y: float) -> Vector3:
	var p := Vector2((x + campaign.field.half) / Raid.TILE, (y + campaign.field.half) / Raid.TILE)
	return Vector3(p.x, _land.height_at(p.x, p.y), p.y)

func ground(p: Vector2) -> float:
	return _land.height_at(p.x, p.y)

## Height a building stands at: its highest corner, so that yards, sand and thin floors never lie under the grass.
## The stone base fills the gap on the downhill side.
func base(rect: Rect2i) -> float:
	var high := -INF
	for y in rect.size.y + 1:
		for x in rect.size.x + 1:
			high = maxf(high, ground(Vector2(rect.position) + Vector2(x, y)))
	return high

func _lowest(rect: Rect2i) -> float:
	var low := INF
	for y in rect.size.y + 1:
		for x in rect.size.x + 1:
			low = minf(low, ground(Vector2(rect.position) + Vector2(x, y)))
	return low

func camp_at(i: int) -> Vector2:
	return Vector2.ONE * _town.n * 0.5 + CAMPS[i]

# ---------- keeping up with the campaign ----------

func refresh() -> void:
	var now := "%d|%d|%d|%d|%s" % [campaign.cycle, campaign.rank, campaign.field.trees.size(), campaign.rocks.size(), campaign.razed]
	for b in _town.buildings:
		if b.alive:
			now += "|%d %d %d %s %d" % [b.idx, b.level, int(b.built), b.rect.position, b.turn]
	if now == _drawn:
		return
	_drawn = now
	_update_roads()
	_place_everything()
	_update_fog()
	_update_signs()

func _process(_delta: float) -> void:
	if campaign == null:
		return
	_choose_detail()
	bars.begin()
	for b in _town.buildings:
		if not b.alive:
			continue
		var c := b.centre()
		var high := 1.2 + 0.4 * b.rect.size.x + 0.25 * b.tier()
		var art := BuildingArt.mesh(b.id, b.tier()) if b.built else null
		if art != null:
			high = maxf(high, art.get_aabb().end.y + 0.15)
		if not b.built or b.upgrading:
			var total := maxf(0.1, Ledger.at_level(_data.row("Buildings", b.id), "build_sec", b.level if not b.built else b.level + 3))
			bars.add(Vector3(c.x, base(b.rect) + high, c.y), 1.0 - clampf(b.work_left / total, 0.0, 1.0), Color(1.0, 0.80, 0.30), 1.1)
		elif b.durability < b.max_durability * 0.98:
			bars.add(Vector3(c.x, base(b.rect) + high, c.y), b.durability / b.max_durability, Color(0.95, 0.45, 0.20), 1.1)
	bars.done()

## Finished models have a near and lighter versions; the camera's distance decides.
func _choose_detail() -> void:
	var cam := get_viewport().get_camera_3d() as CameraRig
	if cam == null:
		return
	var haze := weather.haze(cam.distance) # it starts behind the town, however far away the camera is; mist brings it closer
	env.fog_depth_begin = haze.x
	env.fog_depth_end = haze.y
	weather.follow(cam, cam.focus)
	smoke.look_from(cam.distance)
	for f in _forest:
		var tree := BuildingArt.version(f[0], cam.distance * 0.75)
		if (f[1] as MultiMesh).mesh != tree:
			(f[1] as MultiMesh).mesh = tree
	for near: ArrayMesh in _art:
		var want := BuildingArt.version(near, cam.distance)
		var mm: MultiMesh = _art[near]
		if mm.mesh != want:
			mm.mesh = want

func _lay_lanes() -> void:
	_lanes.resize(_town.n * _town.n)
	var mid := Vector2.ONE * _town.n * 0.5
	for name_: String in campaign.lanes:
		var dir: Vector2 = Raid.DIRS[name_].normalized()
		for i in _town.n * 4:
			var p := mid + dir * i * 0.25 + dir.orthogonal() * sin(i * 0.09) * 0.55
			if p.x >= 0 and p.y >= 0 and p.x < _town.n and p.y < _town.n:
				_lanes[int(p.y) * _town.n + int(p.x)] = 1

func _update_roads() -> void:
	for b in _town.buildings:
		var wants := b.alive and b.id != "tree" and b.kind != Town.Kind.WALL
		if _linked.has(b.idx) and (not wants or _linked[b.idx] != b.rect):
			_roads.remove(b)
			_linked.erase(b.idx)
		if wants and not _linked.has(b.idx):
			_roads.add(b)
			_linked[b.idx] = b.rect
	_paint_roads()
	for k in _lanes.size():
		if _lanes[k] == 1:
			_road_image.set_pixel(k % _town.n, k / _town.n, Color.WHITE)
	_road_tex.update(_road_image)

func _place_everything() -> void:
	for node in _batches:
		node.queue_free()
	_batches.clear()
	_art.clear()
	smoke.clear()
	var groups := {} ## mesh -> [[transform, tint]]
	var put := func(mesh: Mesh, at: Vector2, tint: Color, turn := 0.0, size := 1.0) -> void:
		if not groups.has(mesh):
			groups[mesh] = []
		groups[mesh].append([Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), Vector3(at.x, ground(at), at.y)), tint])
	for b in _town.buildings:
		if not b.alive:
			continue
		var tint := BuildingModels.roof(b.id, _data.row("Buildings", b.id).category)
		var mesh := _model(b)
		if b.id == "tree":
			put.call(mesh, b.centre(), tint, float(b.idx) * 1.3 + _facing(b))
			continue
		if not groups.has(mesh):
			groups[mesh] = []
		var c := b.centre()
		if BuildingArt.is_terraced(mesh):
			var lie := BuildingArt.lay(c, ground, _facing(b))
			groups[mesh].append([_stands(b, mesh), lie[1]])
			smoke.add(b.id, b.tier(), groups[mesh][-1][0], (lie[1] as Color).r)
			continue
		var at := Vector3(c.x, base(b.rect), c.y)
		if BuildingArt.stands_free(mesh):
			groups[mesh].append([_stands(b, mesh), BuildingArt.spots(c, at.y, ground, _facing(b))])
			continue
		groups[mesh].append([_stands(b, mesh), tint])
		if b.built:
			smoke.add(b.id, b.tier(), groups[mesh][-1][0])
		if at.y + mesh.get_aabb().position.y > _lowest(b.rect) - 0.03 and at.y - _lowest(b.rect) > 0.04:
			var plinth := BuildingArt.plinth(b.rect.size, mesh as ArrayMesh)
			if not groups.has(plinth):
				groups[plinth] = []
			groups[plinth].append([_stands(b, mesh).translated(Vector3(0, -0.01, 0)), tint])
	for r in ruins:
		if _town.can_place(r):
			put.call(BuildingModels.mesh("rubble", 1, r.size), Vector2(r.position) + Vector2(r.size) * 0.5, Color(0.55, 0.30, 0.22))
	for r in campaign.rocks:
		if _town.at[r.y * _town.n + r.x] < 0:
			put.call(BuildingModels.mesh("rock", 1, Vector2i.ONE), Vector2(r) + Vector2(0.5, 0.5), Color.WHITE, r.x * 0.7)
	for i in campaign.field.trees.size():
		var p := campaign.field.trees[i]
		put.call(BuildingArt.tree(BuildingArt.kind_at(p / Raid.TILE)), Vector2((p.x + campaign.field.half) / Raid.TILE, (p.y + campaign.field.half) / Raid.TILE), Color.WHITE, p.x, 1.0 + 0.2 * fmod(absf(p.y) * 0.61, 1.0))
	smoke.done()
	_plants(put)
	var camps := campaign.quests.strongholds()
	for i in mini(camps.size(), CAMPS.size()):
		if int(camps[i].min_rank) > campaign.rank and not camps[i].id in campaign.razed:
			continue
		var gone: bool = camps[i].id in campaign.razed
		if not (gone and campaign.known(Rect2i(Vector2i(camp_at(i)) - Vector2i(2, 2), Vector2i(4, 4)))): # the town may grow over old ruins
			put.call(BuildingModels.mesh("ruin" if gone else "stronghold", i + 1, Vector2i(5, 5)), camp_at(i), Color(0.52, 0.14, 0.12))
	for mesh: Mesh in groups:
		var list: Array = groups[mesh]
		var mm := _batch(mesh, list.size())
		if BuildingArt.is_art(mesh):
			_art[mesh] = mm
		for i in list.size():
			mm.set_instance_transform(i, list[i][0])
			mm.set_instance_custom_data(i, list[i][1])
		_batches.append(get_child(get_child_count() - 1))
		if mesh.has_meta("turns"):
			(_batches[-1] as GeometryInstance3D).extra_cull_margin = 0.6 # sails reach out of the box in which they stand still
		if BuildingArt.is_terraced(mesh):
			(_batches[-1] as GeometryInstance3D).extra_cull_margin = 2.0 # the steps rise above the model's own box
	var stone := _batch(_stone_mesh(), 1)
	var mid := Vector2.ONE * _town.n * 0.5
	stone.set_instance_transform(0, Transform3D(Basis(), Vector3(mid.x, ground(mid), mid.y)))
	_batches.append(get_child(get_child_count() - 1))

static var _stone: ArrayMesh

static func _stone_mesh() -> ArrayMesh:
	if _stone == null:
		_stone = LowPoly.monolith()
	return _stone

## The ground of the whole land: one square a tile on the map, coarser beyond it. Gentle ground is smooth, cliffs keep their facets.
func _make_land(_seed: int) -> void:
	_ground.shader = preload("res://game/shaders/ground.gdshader")
	_ground.set_shader_parameter("roads", _road_tex)
	_ground.set_shader_parameter("tiles", float(_town.n))
	_ground.set_shader_parameter("water", Landscape.WATER)
	Paint.add(_ground)
	var m := Landscape.MARGIN
	for cy in range(-m, _town.n + m, 21):
		for cx in range(-m, _town.n + m, 21):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for y in range(cy, mini(cy + 21, _town.n + m)):
				for x in range(cx, mini(cx + 21, _town.n + m)):
					var a := _spot(x, y)
					var b := _spot(x + 1, y)
					var c := _spot(x + 1, y + 1)
					var d := _spot(x, y + 1)
					for t: Array in ([[a, b, c], [a, c, d]] if (x + y) % 2 == 0 else [[a, b, d], [b, c, d]]):
						var face: Vector3 = (t[2] - t[0]).cross(t[1] - t[0]).normalized()
						var sharp := smoothstep(0.80, 0.62, face.y)
						for p: Vector3 in t:
							var soft := Vector3(land.height_at(p.x - 1, p.z) - land.height_at(p.x + 1, p.z), 2.0, land.height_at(p.x, p.z - 1) - land.height_at(p.x, p.z + 1)).normalized()
							st.set_normal(soft.lerp(face, sharp).normalized())
							st.set_color(_soil(p, soft.lerp(face, sharp).y))
							st.add_vertex(p)
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = _ground
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)

func _spot(x: int, y: int) -> Vector3:
	return Vector3(x, land.high[clampi(y + Landscape.MARGIN, 0, land.wide - 1) * land.wide + clampi(x + Landscape.MARGIN, 0, land.wide - 1)], y)

## Grass, meadow, bare rock on the steep, snow on the tops.
func _soil(p: Vector3, flat_: float) -> Color:
	var tone := land._hill.get_noise_2d(p.x * 1.7 + 300.0, p.z * 1.7)
	var g := Color(0.46, 0.57, 0.37).lerp(Color(0.60, 0.62, 0.42), clampf(tone * 0.9 + 0.5, 0.0, 1.0))
	g = g.lerp(Color(0.43, 0.54, 0.38), smoothstep(1.5, 4.0, p.y))
	g = g.lerp(Color(0.72, 0.67, 0.64).lerp(Color(0.60, 0.61, 0.72), clampf(tone + 0.5, 0.0, 1.0)), maxf(smoothstep(0.84, 0.66, flat_), smoothstep(3.6, 5.4, p.y + tone * 1.5)))
	return g.lerp(Color(0.94, 0.95, 0.97), smoothstep(6.0, 7.6, p.y + tone * 2.0) * smoothstep(0.30, 0.55, flat_))

func _make_sky() -> void:
	_sky.shader = preload("res://game/shaders/sky.gdshader")
	_sky.set_shader_parameter("wash", load("res://assets/paint/wash.png"))
	env.sky = Sky.new()
	env.sky.sky_material = _sky
	env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.background_mode = Environment.BG_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true # far things turn pale and blue, as in a painted landscape
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 34.0
	env.fog_depth_end = 125.0
	env.fog_depth_curve = 1.0
	env.fog_density = 0.75
	env.fog_sky_affect = 0.0

func _make_water() -> void:
	_water.shader = preload("res://game/shaders/water.gdshader")
	_water.set_shader_parameter("land", _heights)
	_water.set_shader_parameter("side", float(land.wide))
	_water.set_shader_parameter("margin", float(Landscape.MARGIN))
	_water.set_shader_parameter("wash", load("res://assets/paint/wash.png"))
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * (_town.n + 2 * Landscape.MARGIN)
	var node := MeshInstance3D.new()
	node.mesh = plane
	node.material_override = _water
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = Vector3(_town.n * 0.5, Landscape.WATER, _town.n * 0.5)
	add_child(node)

const GREENS := {"bush": [Color(0.40, 0.55, 0.26), Color(0.58, 0.64, 0.30)],
	"grass": [Color(0.46, 0.60, 0.26), Color(0.68, 0.70, 0.34)], "reed": [Color(0.52, 0.58, 0.30), Color(0.70, 0.66, 0.38)], "flower": [Color(0.86, 0.48, 0.50), Color(0.94, 0.88, 0.62)],
	"mushroom": [Color(0.78, 0.26, 0.20), Color(0.70, 0.42, 0.28)], "log": [Color.WHITE, Color.WHITE], "stones": [Color(0.72, 0.70, 0.66), Color(0.80, 0.78, 0.74)],
	"rock": [Color(0.62, 0.60, 0.60), Color(0.74, 0.72, 0.68)], "crag": [Color(0.58, 0.57, 0.62), Color(0.70, 0.68, 0.66)]}

## Forests, rocks and reeds of the land nobody can build on. Made once.
func _make_wild(seed_value: int) -> void:
	var rng := SimRng.new(seed_value * 31 + 5)
	var lots := {}
	var mid := Vector2.ONE * _town.n * 0.5
	var put := func(id: String, p: Vector2, size: float, sink := 0.0) -> void:
		if not lots.has(id):
			lots[id] = []
		lots[id].append([Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(size, size * rng.range_f(0.88, 1.15), size)), Vector3(p.x, ground(p) - sink, p.y)), (GREENS[id][0] as Color).lerp(GREENS[id][1], rng.next())])
	var woods := {} ## [kind, part of the land] -> transforms: parts out of sight cost nothing
	var plant := func(kind: String, p: Vector2, size: float) -> void:
		var k := [kind, floori(p.x / 35.0), floori(p.y / 35.0)]
		if not woods.has(k):
			woods[k] = []
		woods[k].append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(size, size * rng.range_f(0.90, 1.12), size)), Vector3(p.x, ground(p) - 0.05, p.y)))
	for i in 8200:
		var p := Vector2(rng.range_f(-30.0, _town.n + 30.0), rng.range_f(-30.0, _town.n + 30.0))
		var dice := rng.next()
		var kind := rng.next()
		var d := p - mid
		var box := maxf(absf(d.x), absf(d.y))
		if box < Landscape.TOWN + 0.8 or land._road(p) < 1.7 or range(4).any(func(k: int) -> bool: return camp_at(k).distance_to(p) < 4.4):
			continue
		var wet := land.shore(p)
		var y := ground(p)
		var steep := land.slope_at(p)
		var forest := land._ridge.get_noise_2d(p.x * 1.9 + 90.0, p.y * 1.9) * 1.3 + 0.50 # woods and clearings
		if wet < 0.55:
			continue
		if wet > 1.0 and wet < 4.5 and y < 3.2 and steep < 0.6 and dice > 0.80: # by the water
			plant.call("willow" if kind < 0.5 else "palm" if kind < 0.8 else "birch", p, rng.range_f(0.95, 1.4))
		elif wet < 1.7:
			if dice < 0.5:
				put.call("reed", p, rng.range_f(0.8, 1.3))
			elif dice < 0.72:
				put.call("rock", p, rng.range_f(0.35, 0.9), 0.05)
		elif steep > 0.75 or y > 6.0:
			if dice < 0.16 and steep < 1.1:
				put.call("crag", p, rng.range_f(0.7, 1.7), 0.25)
		elif y > 3.2:
			if dice < forest * 0.55:
				plant.call("pine", p, rng.range_f(0.9, 1.4))
		elif dice < forest * 0.62:
			var leafy := land._roll.get_noise_2d(p.x * 0.8 - 200.0, p.y * 0.8) > 0.0
			if leafy: # leafy woods with birches, a maple or a blossom tree in between; pine woods elsewhere
				plant.call("leafy" if kind < 0.34 else "leafy2" if kind < 0.62 else "leafy3" if kind < 0.76 else "birch" if kind < 0.88 else "maple" if kind < 0.95 else "blossom", p, rng.range_f(0.95, 1.5))
			else:
				plant.call("pine" if kind < 0.80 else "birch" if kind < 0.90 else "leafy2", p, rng.range_f(0.95, 1.5))
		elif dice > 0.93:
			put.call("rock" if kind < 0.6 else "log" if kind < 0.8 else "bush", p, rng.range_f(0.6, 1.2), 0.04)
	for id: String in lots:
		_spread(id, lots[id])
	for k: Array in woods:
		var tree := BuildingArt.far_tree(k[0])
		var mm := _batch(tree, woods[k].size())
		for i in woods[k].size():
			mm.set_instance_transform(i, woods[k][i])
			mm.set_instance_custom_data(i, Color.WHITE)
		_forest.append([tree, mm])

func _spread(id: String, list: Array) -> void:
	var mm := _batch(Nature.mesh(id), list.size())
	for i in list.size():
		mm.set_instance_transform(i, list[i][0])
		mm.set_instance_custom_data(i, list[i][1])
	if id in ["grass", "flower", "stones", "reed", "mushroom"]:
		(get_child(get_child_count() - 1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Where a road meets the river.
func _make_bridges(dirs: Array[Vector2]) -> void:
	var mid := Vector2.ONE * _town.n * 0.5
	for dir in dirs:
		var first := -1.0
		var last := -1.0
		for i in 500:
			var at := 18.0 + i * 0.1
			if land.shore(mid + dir * at) < 0.9:
				first = at if first < 0.0 else first
				last = at
		if first < 0.0:
			continue
		var mm := _batch(Nature.mesh("bridge"), 1)
		var p := mid + dir * (first + last) * 0.5
		var high := maxf(maxf(ground(mid + dir * (first - 0.4)), ground(mid + dir * (last + 0.4))), 0.10)
		mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, -dir.angle()).scaled_local(Vector3(last - first + 1.2, 1, 1)), Vector3(p.x, high + 0.04, p.y)))
		mm.set_instance_custom_data(0, Color.WHITE)

## Small plants and stones of the building land. They never stand in the way: whatever is built takes their place.
func _plants(_put: Callable) -> void:
	var rng := SimRng.new(_town.n * 7 + 11)
	var lots := {}
	var mid := _town.n * 0.5
	for i in 1500:
		var p := Vector2(rng.range_f(mid - 23.0, mid + 23.0), rng.range_f(mid - 23.0, mid + 23.0))
		var dice := rng.next()
		var turn := rng.next() * TAU
		var size := rng.range_f(0.8, 1.35)
		var tone := rng.next()
		var t := Vector2i(p.floor())
		var k := t.y * _town.n + t.x
		if _town.at[k] >= 0 or _town.in_core(t) or p.distance_to(Vector2.ONE * mid) < 2.0 or t in campaign.rocks:
			continue
		var road := _lanes[k] == 1 or _roads.uses[k] > 0
		var meadow := land._hill.get_noise_2d(p.x * 3.0, p.y * 3.0)
		var id := ""
		if road:
			id = "stones" if dice < 0.16 else ""
		elif meadow > 0.05:
			id = "grass" if dice < 0.62 else "flower" if dice < 0.80 else ""
		else:
			id = "grass" if dice < 0.26 else "bush" if dice < 0.29 else "stones" if dice < 0.32 else "mushroom" if dice < 0.35 else "log" if dice < 0.36 else ""
		if id == "":
			continue
		if not lots.has(id):
			lots[id] = []
		lots[id].append([Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size * (0.7 if id == "bush" else 1.0)), Vector3(p.x, ground(p) - 0.01, p.y)), (GREENS[id][0] as Color).lerp(GREENS[id][1], tone)])
	for id: String in lots:
		_spread(id, lots[id])
		_batches.append(get_child(get_child_count() - 1))

## A sign with its name where each road leaves the fog.
func _update_signs() -> void:
	for l in _signs:
		l.queue_free()
	_signs.clear()
	for name_: String in campaign.lanes:
		var p := Vector2.ONE * _town.n * 0.5 + Raid.DIRS[name_].normalized() * (campaign.known_tiles() - 1.5)
		var l := Label3D.new()
		l.text = name_ + " road"
		l.font = preload("res://assets/fonts/sc700.woff2")
		l.font_size = 40
		l.outline_size = 12
		l.pixel_size = 0.0004
		l.fixed_size = true
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.position = Vector3(p.x, ground(p) + 1.4, p.y)
		add_child(l)
		_signs.append(l)
	mark_danger("")

func mark_danger(lane: String) -> void:
	for i in _signs.size():
		var bad: bool = campaign.lanes[i] == lane
		_signs[i].modulate = Color("ff7a62") if bad else Color("f0d898")
		_signs[i].text = campaign.lanes[i] + (" road: raid!" if bad else " road")

## The building a ray meets first, asked of the model itself: a box round it would also catch the air beside a spire,
## and with it the building behind. Roofs hide the ground, so asking the ground alone picks the wrong tile.
func building_on_ray(from: Vector3, dir: Vector3) -> Town.Building:
	var best: Town.Building = null
	var near := INF
	for b in _town.buildings:
		if not b.alive:
			continue
		var mesh := _model(b)
		var lies := _stands(b, mesh).affine_inverse()
		var a := lies * from
		var d := (lies.basis * dir).normalized()
		if mesh.get_aabb().grow(0.01).intersects_ray(a, d) == null:
			continue
		var hit := mesh.generate_triangle_mesh().intersect_ray(a, d) # the mesh keeps it for the next tap
		if not hit.is_empty() and a.distance_to(hit.position) < near: # models are never scaled, so lengths stay true
			near = a.distance_to(hit.position)
			best = b
	return best

func _model(b: Town.Building) -> ArrayMesh:
	return BuildingModels.mesh(b.id, b.tier(), b.rect.size) if b.built else BuildingModels.mesh("site", 1, b.rect.size)

static func _facing(b: Town.Building) -> float:
	return b.turn * PI * 0.5

## Where and how its model is drawn.
func _stands(b: Town.Building, mesh: Mesh) -> Transform3D:
	var c := b.centre()
	if b.id == "tree":
		return Transform3D(Basis(Vector3.UP, float(b.idx) * 1.3 + _facing(b)), Vector3(c.x, ground(c), c.y))
	if BuildingArt.is_terraced(mesh):
		return Transform3D(Basis(Vector3.UP, BuildingArt.lay(c, ground, _facing(b))[0]), Vector3(c.x, ground(c), c.y))
	return Transform3D(Basis(Vector3.UP, _facing(b)), Vector3(c.x, base(b.rect), c.y))

# ---------- fog ----------

func _make_fog() -> void:
	_fog.shader = preload("res://game/shaders/fog.gdshader")
	_fog.set_shader_parameter("land", _heights)
	_fog.set_shader_parameter("side", float(land.wide))
	_fog.set_shader_parameter("margin", float(Landscape.MARGIN))
	_fog.set_shader_parameter("level", FOG_Y)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * (_town.n + 160)
	var node := MeshInstance3D.new()
	node.mesh = plane
	node.material_override = _fog
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = Vector3(_town.n * 0.5, FOG_Y, _town.n * 0.5)
	add_child(node)

func _update_fog() -> void:
	_fog.set_shader_parameter("centre", Vector2.ONE * _town.n * 0.5)
	_fog.set_shader_parameter("reach", float(campaign.known_tiles()))
	var holes: Array[Vector4] = []
	var camps := campaign.quests.strongholds()
	for i in 4:
		var seen: bool = i < camps.size() and (int(camps[i].min_rank) <= campaign.rank or camps[i].id in campaign.razed)
		var p := camp_at(i)
		holes.append(Vector4(p.x, p.y, 4.6 if seen else 0.0, 0.0))
	for along: float in [-16.0, -5.5, 5.5, 16.0]: # the river and its lake can always be seen from the town
		var p := land.river_point(along, -1.5)
		holes.append(Vector4(p.x, p.y, 11.5, 0.0))
	_fog.set_shader_parameter("holes", holes)

func set_clock(t: float) -> void:
	super(t)
	weather.clock = clock
	sun.light_energy *= 0.80 # calmer than the speed test's light: white walls keep their shape
	env.ambient_light_energy *= 0.92
	if Paint.on: # soft light, so that the paper tones don't burn out
		sun.light_energy *= 0.62
		sun.light_color = sun.light_color.lerp(Color(1.0, 0.97, 0.92), 0.4)
		env.ambient_light_energy *= 1.04
	weather.light(sun, env)
	var dark := 1.0 - smoothstep(-0.15, 0.35, -cos(clock * TAU))
	_fog.set_shader_parameter("tint", env.background_color.lerp(Color(0.86, 0.88, 0.90), lerpf(0.45, 0.10, dark)))
	env.fog_light_color = env.background_color.lerp(Color(0.84, 0.88, 0.90), lerpf(0.5, 0.06, dark))
	_sky.set_shader_parameter("high", env.background_color)
	_sky.set_shader_parameter("low", env.background_color.lerp(Color(0.93, 0.92, 0.87), lerpf(0.75, 0.08, dark)))
	_water.set_shader_parameter("sky", env.background_color.lerp(Color(0.9, 0.92, 0.92), lerpf(0.4, 0.08, dark)))

# ---------- building mode ----------

func _ghost_look() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func show_ghost(id: String, at: Vector2i, size: Vector2i, fits: bool, turn := 0, tier := 1) -> void:
	var c := Vector2(at) + Vector2(size) * 0.5
	_ghost.mesh = BuildingModels.mesh(id, tier, size)
	_ghost.rotation.y = turn * PI * 0.5
	if BuildingArt.is_terraced(_ghost.mesh):
		_ghost.rotation.y = BuildingArt.lay(c, ground, _ghost.rotation.y)[0]
	_ghost.position = Vector3(c.x, base(Rect2i(at, size)), c.y)
	(_ghost.material_override as StandardMaterial3D).albedo_color = Color(0.55, 1.0, 0.60, 0.55) if fits else Color(1.0, 0.35, 0.28, 0.55)
	if not _ghost_tiles.mesh is PlaneMesh:
		_ghost_tiles.mesh = PlaneMesh.new()
	(_ghost_tiles.mesh as PlaneMesh).size = Vector2(size)
	_ghost_tiles.position = Vector3(c.x, base(Rect2i(at, size)) + 0.06, c.y)
	(_ghost_tiles.material_override as StandardMaterial3D).albedo_color = Color(0.4, 1.0, 0.5, 0.35) if fits else Color(1.0, 0.3, 0.2, 0.40)
	_ground.set_shader_parameter("grid", 1.0)
	_ghost.visible = true
	_ghost_tiles.visible = true

func hide_ghost() -> void:
	_ground.set_shader_parameter("grid", 0.0)
	_ghost.visible = false
	_ghost_tiles.visible = false

## Dots along the way raiders will walk from each road, red where the town is boxed in and they would break through.
func show_routes(on: bool) -> void:
	if _route != null:
		_route.queue_free()
		_route = null
	if not on:
		return
	var paths := campaign.field.paths
	paths.refresh_if_changed()
	dots.clear()
	var mid := _town.n * 0.5
	for name_: String in campaign.lanes:
		if campaign.scouted and name_ != campaign.next_lane:
			continue
		var at := Vector2i((Vector2(mid, mid) + Raid.DIRS[name_].normalized() * (campaign.known_tiles() - 0.6)).floor())
		var open := paths.route.reachable(at.x, at.y)
		if not open and paths.target_from(at) == null:
			continue
		for i in _town.n * _town.n: # to the end, however long the maze
			var nxt := paths.route.step_from(at.x, at.y) if open else paths.breach.step_from(at.x, at.y)
			if nxt == at or nxt.x < 0 or _town.in_core(nxt):
				break
			dots.append([Vector2(at) + Vector2(0.5, 0.5), open])
			dots.append([(Vector2(at) + Vector2(nxt)) * 0.5 + Vector2(0.5, 0.5), open])
			at = nxt
	if dots.is_empty():
		return
	var disc := CylinderMesh.new()
	disc.top_radius = 0.11
	disc.bottom_radius = 0.11
	disc.height = 0.02
	disc.radial_segments = 6
	disc.rings = 0
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.vertex_color_use_as_albedo = true
	disc.material = look
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = disc
	mm.instance_count = dots.size()
	for i in dots.size():
		var p: Vector2 = dots[i][0]
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(p.x, ground(p) + 0.08, p.y)))
		mm.set_instance_color(i, Color(1.0, 0.85, 0.45) if dots[i][1] else Color(1.0, 0.25, 0.15))
	_route = MultiMeshInstance3D.new()
	_route.multimesh = mm
	_route.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_route)
