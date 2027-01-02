class_name Crowd
extends Node3D
## Draws heroes with their squads, raiders and bosses, plus shots and rising words. One draw call per character sheet.

const ATLAS := "res://assets/pix/"
const HEADINGS: Array[String] = ["S", "SE", "E", "NE", "N"]
const TALL := {"r_ogre": 1.75, "r_troll": 1.7, "r_half_giant": 2.0, "r_stone_giant": 2.4, "r_fire_giant": 2.4, "r_wood_golem": 1.7, "r_goblin": 0.8,
	"r_dire_wolf": 1.2, "pet_dire_wolf": 1.3, "pet_scorpion": 1.3, "r_giant_ant": 1.0, "r_giant_toad": 1.2, "r_carrion_crawler": 1.2, "r_giant_scorpion": 1.25, "druid_bear": 1.6}
const KINDS := {"raider": "r_goblin", "ogre": "r_ogre", "hero_twin": "fighter"}
const BOSSES := {"minotaur_champ": "minotaur", "lich": "dark_lich"} ## whose picture has another name
const HARD_HIT := 0.06 ## a blow that takes this share of all health makes one flinch,
const DEFENDER := 2.0 ## a Paladin in the form that the Reliquary gives is twice as tall (#129)
const CALM := 2.5 ## but not again for so many seconds, so that fights stay readable
const MANY_FALLEN := 60
const LIES := 1.4 ## seconds on the ground before who has fallen sinks away
const SINKS := 0.8
const SQUAD_SIZE := 0.58 ## who follows a hero is smaller and always the lightest model (#454)

class Sheet:
	var multi: MultiMesh
	var buffer := PackedFloat32Array()
	var frames: Array[PackedVector2Array] = [] ## [anim * 5 + heading]
	var used := 0

class Body:
	var at: Vector2
	var hp := -1.0 ## when last drawn
	var hurt := 0.0 ## seconds left of a flinch
	var calm := 0.0
	var grown := 1.0 ## how much taller than usual
	var calls := 0.0 ## seconds left of the gesture with which a boss uses its power
	var down := false
	var face := Vector2(0, 1)
	var front := Vector2(0, 1) ## where the squad stands before; turns slowly, so units march instead of whirling
	var speed := 0.0
	var age := 0.0 ## a newcomer grows into view
	var squad := PackedVector2Array()
	var look := "" ## 3D look; "" while there is only a picture
	var act := Bodies.Act.new()
	var squad_acts: Array[Bodies.Act] = []

static var _meta: Dictionary
static var _textures := {}

var campaign: Campaign
var view: TownView
var yaw := PI * 0.25
var picked: Hero ## a ring marks this hero
var bars := Bars.new()
var bodies := Bodies.new()

var _sheets := {}
var _bodies := {}
var _fallen: Array[Dictionary] = [] ## who has just died: they topple, lie there and sink away
var _shadow: MultiMesh
var _shots := MultiMesh.new()
var _live_shots: Array[Dictionary] = []
var _words: Array[Label3D] = []
var _counts: Array[Label3D] = []
var _next_word := 0
var _time := 0.0
var _came := 0 ## raiders so far, so that neighbours dress differently
var _ring := MeshInstance3D.new()

func setup(c: Campaign, v: TownView) -> void:
	campaign = c
	view = v
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(ATLAS + "meta.json"))
	_make_shadows()
	_make_shots()
	add_child(bars)
	add_child(bodies)
	bars.setup(160)
	for i in 36:
		_words.append(_label(26, Color.WHITE))
	for i in 40:
		_counts.append(_label(20, Color(1.0, 0.86, 0.45)))
	var torus := TorusMesh.new()
	torus.inner_radius = 0.42
	torus.outer_radius = 0.50
	torus.rings = 20
	torus.ring_segments = 4
	var gold := StandardMaterial3D.new()
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color = Color(1.0, 0.85, 0.45)
	torus.material = gold
	_ring.mesh = torus
	_ring.visible = false
	add_child(_ring)

static func portrait(sprite: String) -> AtlasTexture:
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(ATLAS + "meta.json"))
	var m: Dictionary = _meta[sprite]
	var f: Array = m.a.get("idle", m.a.walk).S[0]
	var out := AtlasTexture.new()
	out.atlas = sheet_texture(sprite)
	var side: float = minf(m.cw, (float(m.foot) - float(m.top)) * 0.62) # head and shoulders
	out.region = Rect2(float(f[0]) + (float(m.cw) - side) * 0.5, float(f[1]) + float(m.top) - 1.0, side, side)
	return out

## The sheets are shipped as small WebP files and unpacked when first needed; imported ones would triple the download.
static func sheet_texture(sprite: String) -> Texture2D:
	if not _textures.has(sprite):
		var img := Image.new()
		img.load_webp_from_buffer(FileAccess.get_file_as_bytes(ATLAS + sprite + ".webp"))
		img.generate_mipmaps()
		_textures[sprite] = ImageTexture.create_from_image(img)
	return _textures[sprite]

func where(who: Object) -> Vector2:
	return _bodies[who].at if _bodies.has(who) else Vector2.ZERO

## The hero nearest to a point on the ground, if any is close enough to be meant.
func hero_near(p: Vector2, reach := 0.8) -> Hero:
	var best: Hero = null
	for h in campaign.heroes:
		if h.status == Hero.Status.QUESTING or not _bodies.has(h):
			continue
		var gap := (_bodies[h].at as Vector2).distance_to(p)
		if gap < reach:
			reach = gap
			best = h
	return best

# ---------- every frame ----------

func draw(delta: float) -> void:
	_time += delta
	for s: Sheet in _sheets.values():
		s.used = 0
	var shadows := 0
	var counts := 0
	bars.begin()
	bodies.begin()
	var raid := campaign.in_raid()
	var seen := {}
	for i in campaign.heroes.size():
		var h := campaign.heroes[i]
		if h.status == Hero.Status.QUESTING:
			continue
		var b := _body(h, h.x, h.y)
		seen[h] = true
		var down := h.status == Hero.Status.SLEEPING
		if down and not b.down and b.age > 0.0 and raid:
			_fall(b, _tall(h.class_id) * b.grown, false, i)
		b.down = down
		_follow(b, h.x, h.y, delta, 9.0)
		if h.attacking and h.target != null and raid:
			var foe := h.target as Raider
			b.face = Vector2(foe.x - h.x, foe.y - h.y)
		var sprite := "druid_bear" if h.bear else h.class_id
		var anim := 2 if h.attacking and raid and not down else 1 if b.speed > 0.2 else 0
		var tint := -1.0 if down else 3.0 if h.is_avatar() else 0.0
		if b.look == "" and b.age <= delta:
			b.look = Bodies.look_of(h.class_id, h.name, h.id)
		var solid := b.look != "" and not h.bear
		b.grown = move_toward(b.grown, DEFENDER if h.is_avatar() else 1.0, delta * 2.0)
		var size := b.grown * smoothstep(0.0, 0.45, b.age)
		if solid:
			b.act.arms = Bodies.arms_of(h.class_id, h.gear)
			_stand(b.look, b.act, b.at, b.face, 0 if down else 3 if _flinches(b, h.hp, h.max_hp, delta) else anim, tint, size * _tall(sprite), b.speed, delta, i, down)
		else:
			_put(sprite, b, anim, tint, size, i * 0.37)
		shadows = _shade(shadows, b.at, b.grown)
		var above := (b.grown - 1.0) * _tall(sprite)
		if h == picked:
			_ring.position = Vector3(b.at.x, view.ground(b.at) + 0.05, b.at.y)
		if raid and not down:
			var others := h.units - 1
			b.front = b.front.slerp(b.face.normalized(), 1.0 - exp(-2.5 * delta)).normalized() if absf(b.front.angle_to(b.face)) < 3.0 else b.front.rotated(0.05)
			for u in Squads.drawn(others):
				var a := u * 2.4 + i
				var spot := b.at - b.front * 0.55 * b.grown + Vector2(cos(a), sin(a)) * (0.26 + 0.105 * sqrt(u))
				if u >= b.squad.size():
					b.squad.append(spot)
					b.squad_acts.append(Bodies.Act.new())
				var gap := spot - b.squad[u]
				var step := (gap * (1.0 - exp(-4.0 * delta))).limit_length(2.6 * delta)
				b.squad[u] += step
				var moving := step.length() > 0.35 * delta
				var small := SQUAD_SIZE * smoothstep(0.0, 0.45, b.age)
				if solid:
					b.squad_acts[u].arms = b.act.arms
					_stand(b.look, b.squad_acts[u], b.squad[u], gap if moving else b.face, 1 if moving else anim if anim != 1 else 0, 0.0, small * _tall(sprite), step.length() / maxf(delta, 0.001), delta, i + u * 5 + 1, false, true)
				else:
					_put_at(sprite, b.squad[u], gap if moving else b.face, 1 if moving else anim, 0.0, small, i * 0.37 + u * 0.21)
				shadows = _shade(shadows, b.squad[u], 0.7)
			if Squads.needs_banner(others) and counts < _counts.size():
				_counts[counts].text = "+%d" % others
				_counts[counts].position = Vector3(b.at.x, view.ground(b.at) + 1.75 + above, b.at.y)
				_counts[counts].visible = true
				counts += 1
			bars.add(Vector3(b.at.x, view.ground(b.at) + 1.42 + above, b.at.y), h.hp / maxf(1.0, h.max_hp), Color(0.36, 0.86, 0.40), 0.8)
	_ring.visible = picked != null and seen.has(picked)
	for i in campaign.field.raiders.size():
		var r := campaign.field.raiders[i]
		var b := _body(r, r.x, r.y)
		seen[r] = true
		_follow(b, r.x, r.y, delta, 14.0)
		var sprite := sprite_of(r)
		var ours := r.charmed > 0.0 or r.clone or r.familiar
		if r.attacking and r.breaching != null:
			b.face = r.breaching.centre() - b.at
		var tall := _tall(sprite)
		if b.look == "" and b.age <= delta:
			_came += 1
			b.look = Bodies.look_of(r.kind if r.kind == "boss_ursula" else sprite, "", _came)
			if Bodies.is_beast(b.look):
				b.act.arms = Bodies.paws(b.look)
		b.calls -= delta
		var tint := 1.0 if r.enraged else 2.0 if ours and not b.look.contains("~") else 0.0 ## the red scorpion stays red
		if b.look != "":
			_stand(b.look, b.act, b.at, b.face, 3 if _flinches(b, r.hp, r.max_hp, delta) else 4 if b.calls > 0.0 else 2 if r.attacking else 1 if b.speed > 0.1 else 0, tint, tall, b.speed, delta, r.get_instance_id() % 97, false)
		else:
			_put(sprite, b, 2 if r.attacking else 1, tint, 1.0, i * 0.41)
		shadows = _shade(shadows, b.at, 2.4 if sprite.begins_with("boss_") else 1.0)
		bars.add(Vector3(b.at.x, view.ground(b.at) + tall + 0.22, b.at.y), r.hp / maxf(1.0, r.max_hp), Color(0.40, 0.66, 1.0) if ours else Color(0.92, 0.26, 0.20), 2.2 if sprite.begins_with("boss_") else 0.7)
	for who: Object in _bodies.keys():
		if not seen.has(who):
			var b: Body = _bodies[who]
			if who is Raider and who.hp <= 0.0:
				_fall(b, _tall(sprite_of(who)), Bodies.is_raider(b.look), who.get_instance_id() % 97)
			_bodies.erase(who)
	shadows = _draw_fallen(delta, shadows)
	for i in range(counts, _counts.size()):
		_counts[i].visible = false
	bars.done()
	bodies.done()
	_shadow.visible_instance_count = shadows
	for s: Sheet in _sheets.values():
		s.multi.visible_instance_count = s.used
		if s.used > 0:
			s.multi.buffer = s.buffer
	_draw_shots(delta)
	for w in _words:
		if w.visible:
			w.position.y += delta * 0.9
			w.modulate.a -= delta * 0.8
			w.outline_modulate.a = w.modulate.a
			w.visible = w.modulate.a > 0.0

static func sprite_of(r: Raider) -> String:
	if r.boss:
		var name_: String = BOSSES.get(r.boss_id, r.boss_id)
		return "boss_" + (name_ if _meta.has("boss_" + name_) else "frost_giant")
	if r.tag == "copy":
		return "boss_kosmik" ## as large as Kosmik himself, so that nobody sees who is real (#458)
	if r.familiar and _meta.has("pet_" + r.kind.trim_prefix("giant_")):
		return "pet_" + r.kind.trim_prefix("giant_")
	if KINDS.has(r.kind):
		return KINDS[r.kind]
	return "r_" + r.kind if _meta.has("r_" + r.kind) else r.kind if _meta.has(r.kind) else "r_goblin"

static func _tall(sprite: String) -> float:
	return TALL.get(sprite, 3.0 if sprite.begins_with("boss_") else 1.2 if sprite.begins_with("r_") else 1.15)

func _body(who: Object, x: float, y: float) -> Body:
	if not _bodies.has(who):
		var b := Body.new()
		var p := view.to_world(x, y)
		b.at = Vector2(p.x, p.z)
		_bodies[who] = b
	return _bodies[who]

## Smoothly after the rules, which move 20 times a second. Who is sent somewhere else (fallen, revived, thrown) fades in
## there instead of racing across the map.
func _follow(b: Body, x: float, y: float, delta: float, quick: float) -> void:
	var p := view.to_world(x, y)
	var to := Vector2(p.x, p.z)
	var gap := to - b.at
	b.age += delta
	if gap.length() > 2.5:
		b.at = to
		b.age = 0.0
		b.speed = 0.0
		b.squad.clear()
		b.squad_acts.clear()
		return
	var step := gap * (1.0 - exp(-quick * delta))
	b.at += step
	b.speed = lerpf(b.speed, step.length() / maxf(delta, 0.001), 0.2)
	if gap.length() > 0.02:
		b.face = gap

## Whether this one reels from a hard blow now. Only to look at: the rules go on.
func _flinches(b: Body, hp: float, max_hp: float, delta: float) -> bool:
	b.calm -= delta
	b.hurt -= delta
	if b.hp - hp > max_hp * HARD_HIT and hp > 0.0 and b.calm <= 0.0 and b.calls <= 0.0:
		b.calm = CALM
		b.hurt = 0.55
	b.hp = hp
	return b.hurt > 0.0

## Where a raider's words stand: over the health bar.
func above(r: Raider) -> Vector3:
	var at := where(r)
	return Vector3(at.x, view.ground(at) + _tall(sprite_of(r)) + 0.5, at.y)

## A boss uses its power: it roars or raises its arms.
func call_out(who: Object) -> void:
	if _bodies.has(who) and _bodies[who].look != "":
		var b: Body = _bodies[who]
		b.calls = Bodies.length("call" if b.act.arms[0] == "" else b.act.arms[0] + "_call") / 1.2 ## at the pace of a fight

## Leaves a figure behind that falls, with the squad round it; the rules have already taken them away.
func _fall(b: Body, tall: float, raider: bool, n: int) -> void:
	if b.look == "":
		return
	_fallen.append({"look": b.look, "act": b.act, "at": b.at, "face": b.face, "tall": tall, "raider": raider, "n": n, "plain": false, "t": 0.0})
	for u in b.squad_acts.size():
		_fallen.append({"look": b.look, "act": b.squad_acts[u], "at": b.squad[u], "face": b.face, "tall": tall * SQUAD_SIZE, "raider": raider, "n": n + u, "plain": true, "t": 0.0})
	b.act = Bodies.Act.new()
	b.squad.clear()
	b.squad_acts.clear()
	if _fallen.size() > MANY_FALLEN:
		_fallen = _fallen.slice(-MANY_FALLEN)

## How many have just died and still lie there, and (for pictures) where the one most in the open does.
func fallen() -> int:
	return _fallen.size()

func grave() -> Vector2:
	var best := Vector2.ZERO
	for f in _fallen:
		if f.t > 0.7 and _room(f.at) >= open_grave():
			best = f.at
	return best

## How far the living are from the one who lies most in the open.
func open_grave() -> float:
	var most := 0.0
	for f in _fallen:
		if f.t > 0.7 and not f.plain:
			most = maxf(most, _room(f.at))
	return most

func _room(at: Vector2) -> float:
	var least := INF
	for b: Body in _bodies.values():
		least = minf(least, b.at.distance_to(at))
	return least

func _draw_fallen(delta: float, shadows: int) -> int:
	for f in _fallen:
		f.t += delta
		bodies.step(f.act, f.raider, "slump" if f.look == "medusa" else "fall", 1.0, f.face, delta, f.n)
		var gone := maxf(0.0, (f.t - Bodies.length(f.act.clip) - LIES) / SINKS)
		f.gone = gone
		bodies.put(f.look, f.act, Vector3(f.at.x, view.ground(f.at) - gone * 0.5 * f.tall, f.at.y), f.tall, 0.0, false, f.plain)
		if gone <= 0.0:
			shadows = _shade(shadows, f.at, 0.7 if f.plain else 2.4 if f.tall > 2.5 else 1.0)
	_fallen = _fallen.filter(func(f: Dictionary) -> bool: return f.gone < 1.0)
	return shadows

## A 3D figure. anim: 0 stands, 1 walks, 2 fights, 3 is hurt, 4 uses its power. Its steps follow its speed as far as legs can go.
func _stand(look: String, act: Bodies.Act, at: Vector2, face: Vector2, anim: int, tint: float, tall: float, speed: float, delta: float, n: int, lying: bool, plain := false) -> void:
	var pace := 1.0 if anim == 0 else clampf(speed / (0.28 * maxf(tall, 0.1)), 0.7, 2.6) if anim == 1 else 1.2
	bodies.step(act, Bodies.is_raider(look), ["idle", "walk", "strike", "hurt", "call"][anim], pace, face, delta, n)
	bodies.put(look, act, Vector3(at.x, view.ground(at), at.y), tall, tint, lying, plain)

# ---------- sheets ----------

func _put(sprite: String, b: Body, anim: int, tint: float, size: float, phase: float) -> void:
	_put_at(sprite, b.at, b.face, anim, tint, size, phase)

func _put_at(sprite: String, at: Vector2, face: Vector2, anim: int, tint: float, size: float, phase: float) -> void:
	var s: Sheet = _sheets.get(sprite)
	if s == null:
		s = _make_sheet(sprite)
	if s.used >= s.multi.instance_count:
		s.multi.instance_count = s.multi.instance_count * 2
		s.buffer.resize(s.multi.instance_count * 16)
	var o := s.used * 16
	s.used += 1
	# heading seen from the camera: 0 = toward us (S), 4 = away (N), clockwise
	var octant := wrapi(roundi((PI * 0.5 - face.angle() - yaw) / (PI * 0.25)), 0, 8)
	var mirrored := octant > 4
	var uv := s.frames[anim * 5 + (8 - octant if mirrored else octant)]
	var cell := uv[int(_time * (6.0 if anim == 0 else 10.0) + phase * 7.0) % uv.size()]
	var buf := s.buffer
	buf[o] = size
	buf[o + 5] = size
	buf[o + 10] = size
	buf[o + 3] = at.x
	buf[o + 7] = view.ground(at)
	buf[o + 11] = at.y
	buf[o + 12] = cell.x
	buf[o + 13] = cell.y
	buf[o + 14] = 1.0 if mirrored else 0.0
	buf[o + 15] = tint

func _make_sheet(key: String) -> Sheet:
	var m: Dictionary = _meta[key]
	var tex := sheet_texture(key)
	var px := tex.get_size()
	var s := Sheet.new()
	for anim in Figures.ANIMS:
		var set_: Dictionary = m.a.get(anim, m.a.walk)
		for h in HEADINGS:
			var uv := PackedVector2Array()
			for f: Array in set_[h]:
				uv.append(Vector2(f[0], f[1]) / px)
			s.frames.append(uv)
	var scale_px := _tall(key) / (float(m.foot) - float(m.top))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/figure.gdshader")
	mat.set_shader_parameter("atlas", tex)
	mat.set_shader_parameter("atlas_px", px)
	mat.set_shader_parameter("cell_uv", Vector2(m.cw, m.ch) / px)
	mat.set_shader_parameter("size", Vector2(m.cw, m.ch) * scale_px)
	mat.set_shader_parameter("foot", float(m.foot) / float(m.ch))
	var quad := QuadMesh.new()
	quad.material = mat
	s.multi = _multi(quad, 16, true)
	s.buffer.resize(16 * 16)
	_sheets[key] = s
	return s

func _multi(mesh: Mesh, n: int, custom: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = n
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-10, -5, -10), Vector3(120, 30, 120))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm

func _make_shadows() -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 0.28
	disc.bottom_radius = 0.28
	disc.height = 0.01
	disc.radial_segments = 8
	disc.rings = 0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0, 0, 0, 0.32)
	disc.material = mat
	_shadow = _multi(disc, 800, false)

func _shade(n: int, at: Vector2, size: float) -> int:
	if n >= _shadow.instance_count:
		return n
	_shadow.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(size, 1, size)), Vector3(at.x, view.ground(at) + 0.03, at.y)))
	return n + 1

# ---------- shots and words ----------

func _make_shots() -> void:
	var m := BoxMesh.new()
	m.size = Vector3(0.07, 0.07, 1.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	m.material = mat
	_shots.transform_format = MultiMesh.TRANSFORM_3D
	_shots.use_colors = true
	_shots.mesh = m
	_shots.instance_count = 80
	_shots.visible_instance_count = 0
	_shots.custom_aabb = AABB(Vector3(-10, -5, -10), Vector3(120, 30, 120))
	var node := MultiMeshInstance3D.new()
	node.multimesh = _shots
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func shoot(from: Vector3, to: Vector3, col: Color, thick := 1.0) -> void:
	if _live_shots.size() < 80:
		_live_shots.append({"from": from, "to": to, "col": col, "t": 0.0, "thick": thick})

func _draw_shots(delta: float) -> void:
	for s in _live_shots:
		s.t += delta * 5.0
	_live_shots = _live_shots.filter(func(s: Dictionary) -> bool: return s.t < 1.0)
	_shots.visible_instance_count = _live_shots.size()
	for i in _live_shots.size():
		var s := _live_shots[i]
		var way: Vector3 = s.to - s.from
		if way.length() < 0.05:
			way = Vector3.DOWN * 0.1
		var up := Vector3.UP if absf(way.normalized().y) < 0.98 else Vector3.RIGHT
		_shots.set_instance_transform(i, Transform3D(Basis.looking_at(way, up).scaled_local(Vector3(s.thick, s.thick, way.length() * 0.35)), (s.from as Vector3).lerp(s.to, 0.15 + 0.75 * s.t)))
		_shots.set_instance_color(i, s.col)

func _label(size: int, col: Color) -> Label3D:
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.fixed_size = true
	l.pixel_size = 0.0011
	l.font = preload("res://assets/fonts/sans700.woff2")
	l.font_size = size
	l.outline_size = 9
	l.modulate = col
	l.no_depth_test = true
	l.visible = false
	l.render_priority = 6
	l.outline_render_priority = 5
	add_child(l)
	return l

func say(text: String, at: Vector3, col: Color, size := 26) -> void:
	var l := _words[_next_word]
	_next_word = (_next_word + 1) % _words.size()
	l.text = text
	l.font_size = size
	l.modulate = col
	l.outline_modulate = Color(0, 0, 0, 1)
	l.position = at + Vector3(0, 1.6, 0)
	l.visible = true
