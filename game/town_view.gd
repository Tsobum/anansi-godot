class_name TownView
extends WorldView
## The player's town in 3D: land, roads, buildings that rise and grow, wild trees, rocks, fog and enemy strongholds.
## 1 metre = 1 tile. Reads the campaign, never changes it.

const FOG_Y := 1.7 ## the highest hill stays just below it
const CAMPS: Array[Vector2] = [Vector2(-34, -31), Vector2(33, -33), Vector2(32, 34), Vector2(-33, 33)] ## from the centre

var campaign: Campaign
var bars := Bars.new()

var _batches: Array[Node] = []
var _drawn := ""
var ruins: Array[Rect2i] = [] ## where buildings fell in the last raid, until the next one or until something new stands there
var _linked := {} ## building idx -> its rect when the road was laid
var _fog := ShaderMaterial.new()
var _lanes := PackedInt32Array()
var _camps: Array[Node3D] = []
var _route: MultiMeshInstance3D
var _signs: Array[Label3D] = []
var _art := {} ## finished model -> its MultiMesh
var _ghost := MeshInstance3D.new()
var _ghost_tiles := MeshInstance3D.new()

func show_campaign(c: Campaign, seed_value: int) -> void:
	campaign = c
	_town = c.town
	_data = c.data
	_land = TerrainGen.new(_town.n, seed_value, 6.4, 0.50, FOG_Y - 0.05)
	_roads = AutoRoads.new(_town, _land.tile_heights())
	_road_image = Image.create_empty(_town.n, _town.n, false, Image.FORMAT_L8)
	_road_tex = ImageTexture.create_from_image(_road_image)
	_lay_lanes()
	_make_land(seed_value)
	_make_fog()
	add_child(bars)
	bars.setup(90)
	_ghost.material_override = _ghost_look()
	add_child(_ghost)
	_ghost_tiles.material_override = _ghost_look()
	add_child(_ghost_tiles)
	hide_ghost()
	set_clock(0.36)
	refresh()

func to_world(x: float, y: float) -> Vector3:
	var p := Vector2((x + campaign.field.half) / Raid.TILE, (y + campaign.field.half) / Raid.TILE)
	return Vector3(p.x, _land.height_at(p.x, p.y), p.y)

func ground(p: Vector2) -> float:
	return _land.height_at(p.x, p.y)

## Height a building stands at: its uphill side may be a little in the ground, never more.
func base(rect: Rect2i) -> float:
	var high := -INF
	for y in rect.size.y + 1:
		for x in rect.size.x + 1:
			high = maxf(high, ground(Vector2(rect.position) + Vector2(x, y)))
	return maxf(ground(Vector2(rect.position) + Vector2(rect.size) * 0.5), high - 0.12)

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
			now += "|%d %d %d %s" % [b.idx, b.level, int(b.built), b.rect.position]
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
	var groups := {} ## mesh -> [[transform, tint]]
	var put := func(mesh: Mesh, at: Vector2, tint: Color, turn := 0.0, size := 1.0) -> void:
		if not groups.has(mesh):
			groups[mesh] = []
		groups[mesh].append([Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), Vector3(at.x, ground(at), at.y)), tint])
	for b in _town.buildings:
		if not b.alive:
			continue
		var tint := BuildingModels.roof(b.id, _data.row("Buildings", b.id).category)
		var mesh := BuildingModels.mesh("site", 1, b.rect.size) if not b.built else BuildingModels.mesh(b.id, b.tier(), b.rect.size)
		if b.id == "tree":
			put.call(mesh, b.centre(), tint, float(b.idx) * 1.3)
			continue
		if not groups.has(mesh):
			groups[mesh] = []
		var c := b.centre()
		if BuildingArt.is_terraced(mesh):
			var lie := BuildingArt.lay(c, ground)
			groups[mesh].append([Transform3D(Basis(Vector3.UP, lie[0]), Vector3(c.x, ground(c), c.y)), lie[1]])
			continue
		var at := Vector3(c.x, base(b.rect), c.y)
		groups[mesh].append([Transform3D(Basis(), at), tint])
		if at.y + mesh.get_aabb().position.y > _lowest(b.rect) - 0.03 and at.y - _lowest(b.rect) > 0.04:
			var plinth := BuildingArt.plinth(b.rect.size)
			if not groups.has(plinth):
				groups[plinth] = []
			groups[plinth].append([Transform3D(Basis(), at + Vector3(0, -0.01, 0)), tint])
	for r in ruins:
		if _town.can_place(r):
			put.call(BuildingModels.mesh("rubble", 1, r.size), Vector2(r.position) + Vector2(r.size) * 0.5, Color(0.55, 0.30, 0.22))
	for r in campaign.rocks:
		if _town.at[r.y * _town.n + r.x] < 0:
			put.call(BuildingModels.mesh("rock", 1, Vector2i.ONE), Vector2(r) + Vector2(0.5, 0.5), Color.WHITE, r.x * 0.7)
	for i in campaign.field.trees.size():
		var p := campaign.field.trees[i]
		put.call(_tree_mesh(), Vector2((p.x + campaign.field.half) / Raid.TILE, (p.y + campaign.field.half) / Raid.TILE), Color(0.18, 0.38, 0.18).lerp(Color(0.32, 0.46, 0.17), fmod(i * 0.37, 1.0)), i * 1.9, 1.05 + 0.3 * fmod(i * 0.61, 1.0))
	_wild_edge(put)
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
		if BuildingArt.is_terraced(mesh):
			(_batches[-1] as GeometryInstance3D).extra_cull_margin = 2.0 # the steps rise above the model's own box
	var stone := _batch(_stone_mesh(), 1)
	var mid := Vector2.ONE * _town.n * 0.5
	stone.set_instance_transform(0, Transform3D(Basis(), Vector3(mid.x, ground(mid), mid.y)))
	_batches.append(get_child(get_child_count() - 1))

static var _tree: ArrayMesh
static var _stone: ArrayMesh

static func _tree_mesh() -> ArrayMesh:
	if _tree == null:
		_tree = LowPoly.tree()
	return _tree

static func _stone_mesh() -> ArrayMesh:
	if _stone == null:
		_stone = LowPoly.monolith()
	return _stone

## Forest on unknown land, half swallowed by the mist. It gives way when the known land grows.
func _wild_edge(put: Callable) -> void:
	var rng := SimRng.new(campaign.town.n * 7 + 5)
	for i in int(_town.n * _town.n * 0.13):
		var p := Vector2(rng.range_f(0.5, _town.n - 0.5), rng.range_f(0.5, _town.n - 0.5))
		var tone := rng.next()
		if campaign.known(Rect2i(Vector2i(p) - Vector2i.ONE, Vector2i(3, 3))) or _lanes[int(p.y) * _town.n + int(p.x)] == 1:
			continue
		if range(4).any(func(k: int) -> bool: return camp_at(k).distance_to(p) < 4.2):
			continue
		put.call(_tree_mesh(), p, Color(0.14, 0.30, 0.17).lerp(Color(0.24, 0.38, 0.16), tone), tone * 9.0, 1.1 + 0.6 * tone)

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

## The building whose body a ray meets first: roofs hide the ground behind them, so asking the ground picks the wrong tile.
func building_on_ray(from: Vector3, dir: Vector3) -> Town.Building:
	var best: Town.Building = null
	var near := INF
	for b in _town.buildings:
		if not b.alive:
			continue
		var box := (BuildingModels.mesh("site", 1, b.rect.size) if not b.built else BuildingModels.mesh(b.id, b.tier(), b.rect.size)).get_aabb()
		var c := b.centre()
		var low := Vector3(b.rect.position.x, base(b.rect), b.rect.position.y)
		var body := AABB(low, Vector3(b.rect.size.x, box.end.y * 0.85, b.rect.size.y))
		var hit: Variant = body.intersects_ray(from, dir)
		if hit != null and from.distance_to(hit) < near:
			near = from.distance_to(hit)
			best = b
	return best

# ---------- fog ----------

func _make_fog() -> void:
	_fog.shader = preload("res://game/shaders/fog.gdshader")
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
	_fog.set_shader_parameter("holes", holes)

func set_clock(t: float) -> void:
	super(t)
	sun.light_energy *= 0.80 # calmer than the speed test's light: white walls keep their shape
	env.ambient_light_energy *= 0.92
	_fog.set_shader_parameter("tint", env.background_color.lerp(Color(0.8, 0.84, 0.88), 0.25))

# ---------- building mode ----------

func _ghost_look() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func show_ghost(id: String, at: Vector2i, size: Vector2i, fits: bool) -> void:
	var c := Vector2(at) + Vector2(size) * 0.5
	_ghost.mesh = BuildingModels.mesh(id, 1, size)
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
	var dots: Array[Array] = []
	var mid := _town.n * 0.5
	for name_: String in campaign.lanes:
		if campaign.scouted and name_ != campaign.next_lane:
			continue
		var at := Vector2i((Vector2(mid, mid) + Raid.DIRS[name_].normalized() * (campaign.known_tiles() - 0.6)).floor())
		var open := paths.route.reachable(at.x, at.y)
		if not open and paths.target_from(at) == null:
			continue
		for i in 260:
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
