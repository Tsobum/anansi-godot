class_name Airships
extends Node3D
## The pirates' airships: one for every finished tier 3 air docks. In peace each circles above its docks; in a raid it flies to the
## raiders nearest to them and drops the bombs that sim/raid.gd throws. Only for the eye: nothing here changes what a bomb does.

const HEIGHT := 3.5 ## of the main deck above the highest land around it
const HOME := 2.7 ## how wide it circles, in tiles
const FIGHT := 2.0
const CRUISE := 0.8 ## tiles a second
const CHASE := 5.0
const FALL := 0.38 ## seconds a bomb falls
const BLAST := 0.30 ## and seconds its flash lasts

var campaign: Campaign
var view: TownView
var ships := {} ## idx of the docks -> {node, at, dir, speed, height, bank, number}
var bombs: Array[Dictionary] = [] ## from, to, t
var _balls := MultiMeshInstance3D.new()
var _flash := MultiMeshInstance3D.new()
var _time := 0.0

func setup(c: Campaign, v: TownView) -> void:
	campaign = c
	view = v
	var ball := SphereMesh.new()
	ball.radius = 0.16
	ball.height = 0.32
	ball.radial_segments = 8
	ball.rings = 4
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.12, 0.12, 0.14)
	ball.material = iron
	var burst := QuadMesh.new()
	burst.size = Vector2(2.4, 2.4)
	var glow := Gradient.new() # white heat, fire, then air
	glow.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	glow.colors = PackedColorArray([Color(1, 1, 0.9, 1), Color(1, 0.8, 0.45, 0.95), Color(0.9, 0.35, 0.12, 0.6), Color(0.5, 0.12, 0.05, 0)])
	var disc := GradientTexture2D.new()
	disc.gradient = glow
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5, 0.5)
	disc.fill_to = Vector2(1.0, 0.5)
	var fire := StandardMaterial3D.new()
	fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fire.vertex_color_use_as_albedo = true
	fire.albedo_texture = disc
	fire.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fire.billboard_keep_scale = true
	fire.no_depth_test = true # seen in front of the crowd it falls on
	fire.render_priority = 5
	burst.material = fire
	for pair: Array in [[_balls, ball], [_flash, burst]]:
		var node: MultiMeshInstance3D = pair[0]
		node.multimesh = MultiMesh.new()
		node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		node.multimesh.use_colors = true
		node.multimesh.mesh = pair[1]
		node.multimesh.instance_count = 24
		node.multimesh.visible_instance_count = 0
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-20, -20, -20), Vector3(160, 60, 160))
		add_child(node)

## Docks whose ship is in the air: the same that bomb in sim/raid.gd, and those being improved further, whose ship stays at home.
static func has_ship(b: Town.Building) -> bool:
	return b.id == "air_docks" and b.works() and b.tier() >= 3

## delta: game seconds, 0 while the game stands still.
func fly(delta: float) -> void:
	var seen := {}
	for b in campaign.town.living():
		if has_ship(b):
			seen[b.idx] = true
			if not ships.has(b.idx):
				_launch(b)
	for idx: int in ships.keys():
		if not seen.has(idx):
			(ships[idx].node as Node).queue_free()
			ships.erase(idx)
	var foes: Array[Vector2] = []
	if campaign.in_raid() and not ships.is_empty():
		for r: Raider in campaign.field.hostiles():
			var p := view.to_world(r.x, r.y)
			foes.append(Vector2(p.x, p.z))
	for idx: int in ships:
		if delta > 0.0:
			ships[idx].air = _air(ships[idx].at + ships[idx].dir * 0.8)
	var left := minf(delta, 1.0)
	while left > 0.0: # small steps, so that it circles at every game speed
		var dt := minf(left, 0.05)
		left -= dt
		_time += dt
		for idx: int in ships:
			_steer(ships[idx], campaign.town.buildings[idx], foes, dt)
	for idx: int in ships:
		_show_ship(ships[idx])
	_show_bombs(delta)

func _launch(b: Town.Building) -> void:
	var node := MeshInstance3D.new()
	node.mesh = BuildingArt.mesh("airship", 1)
	node.extra_cull_margin = 0.6 # its wings beat in the shader
	add_child(node)
	var number := ships.size()
	var a := 2.4 * number + 0.6
	var at := b.centre() + Vector2.from_angle(a) * HOME
	ships[b.idx] = {"node": node, "at": at, "dir": Vector2.from_angle(a + PI * 0.5), "speed": CRUISE, "height": _air(at) + HEIGHT, "air": 0.0, "bank": 0.0, "number": number % 4}

## Highest thing it has to clear around a place: land, and roofs of tall buildings.
func _air(p: Vector2) -> float:
	var h := view.ground(p)
	for b in campaign.town.living():
		var size := maxi(b.rect.size.x, b.rect.size.y) * 0.5
		if p.distance_to(b.centre()) < size + 1.3:
			h = maxf(h, view.base(b.rect) + _top(b) - HEIGHT + 0.75)
	for i in 4:
		h = maxf(h, view.ground(p + Vector2.from_angle(PI * 0.5 * i) * 2.0))
	return h

var _tops := {} ## mesh -> how tall it is

func _top(b: Town.Building) -> float:
	var m := view._model(b)
	if m == null:
		return 0.0
	if not _tops.has(m):
		_tops[m] = m.get_aabb().end.y
	return _tops[m]

## Where it wants to be: over the raiders nearest to its docks, or home.
func goal(b: Town.Building, foes: Array[Vector2]) -> Vector2:
	var home := b.centre()
	if foes.is_empty() or not b.fights():
		return home
	var first := foes[0]
	for p in foes:
		if p.distance_squared_to(home) < first.distance_squared_to(home):
			first = p
	var sum := Vector2.ZERO
	var n := 0
	for p in foes:
		if p.distance_to(first) < 5.0:
			sum += p
			n += 1
	return sum / n

func _steer(s: Dictionary, b: Town.Building, foes: Array[Vector2], dt: float) -> void:
	var fights := not foes.is_empty() and b.fights()
	var mid := goal(b, foes)
	var ring: float = (FIGHT if fights else HOME) + (1.9 * s.number if fights else 0.0) # several ships over the same raiders keep apart
	var out: Vector2 = s.at - mid
	var far := out.length()
	out = out / far if far > 0.01 else Vector2.RIGHT
	var want := (out.orthogonal() * -1.0 - out * clampf((far - ring) * 0.9, -1.2, 6.0)).normalized()
	var haste := clampf((far - ring) / 4.0, 0.0, 1.0)
	s.speed = move_toward(s.speed, lerpf(1.5 if fights else CRUISE, CHASE, haste), dt * 3.0)
	var turn: float = clampf((s.dir as Vector2).angle_to(want), -1.0, 1.0) * (1.0 + s.speed * 0.35)
	s.dir = (s.dir as Vector2).rotated(turn * dt)
	s.at += s.dir * s.speed * dt
	s.bank = lerpf(s.bank, clampf(turn * 0.28, -0.3, 0.3), 1.0 - exp(-2.0 * dt))
	s.height = lerpf(s.height, s.air + HEIGHT + 0.8 * s.number, 1.0 - exp(-1.2 * dt))

func _show_ship(s: Dictionary) -> void:
	var node: MeshInstance3D = s.node
	var near := BuildingArt.mesh("airship", 1)
	var cam := get_viewport().get_camera_3d() as CameraRig
	node.mesh = BuildingArt.version(near, cam.distance) if cam != null else near
	var yaw := -(s.dir as Vector2).angle() # its bow points along +X
	var sway := sin(_time * 1.1 + s.number * 2.0)
	node.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, s.bank + sway * 0.03) * Basis(Vector3.BACK, sway * 0.025), Vector3(s.at.x, s.height + sway * 0.08, s.at.y))


## A bomb from the ship of these docks; false if it has none in the air.
func bomb(idx: int, to: Vector3) -> bool:
	if not ships.has(idx):
		return false
	if bombs.size() < 24:
		var node: MeshInstance3D = ships[idx].node
		bombs.append({"from": node.position + Vector3(0, -0.4, 0), "to": to + Vector3(0, 0.1, 0), "t": 0.0})
	return true

func _show_bombs(delta: float) -> void:
	for b in bombs:
		b.t += delta
	bombs = bombs.filter(func(b: Dictionary) -> bool: return b.t < FALL + BLAST)
	var falling := 0
	var burning := 0
	for b in bombs:
		if b.t < FALL:
			var k: float = b.t / FALL
			var p: Vector3 = (b.from as Vector3).lerp(b.to, k)
			p.y = lerpf(b.from.y, b.to.y, k * k) # faster and faster
			_balls.multimesh.set_instance_transform(falling, Transform3D(Basis.IDENTITY, p))
			_balls.multimesh.set_instance_color(falling, Color.WHITE)
			falling += 1
		else:
			var k: float = (b.t - FALL) / BLAST
			_flash.multimesh.set_instance_transform(burning, Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.3, 1.5, sqrt(k))), b.to + Vector3(0, 0.4, 0)))
			_flash.multimesh.set_instance_color(burning, Color(1.0, 1.0 - 0.4 * k, 1.0 - 0.6 * k, 1.0 - k * k))
			burning += 1
	_balls.multimesh.visible_instance_count = falling
	_flash.multimesh.visible_instance_count = burning
