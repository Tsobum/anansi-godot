extends SceneTree
## Builds the game files of buildings/NAME.gd:  tools/build.sh NAME [tiles wide]
## Results: out/NAME_near.res, _mid.res, _far.res. All are safe from every side, fitted to the plot and without materials (the game adds them).

const PER_TILE := 8.0 ## kit units per tile
const VERSIONS := ["near", "mid", "far"]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var nm := a[0]
	var half := (float(a[1]) if a.size() > 1 else 1.0) * PER_TILE / 2.0
	var script: GDScript = load("res://buildings/%s.gd" % nm)
	var around: Array[Vector3] = []
	for yaw in range(0, 360, 20):
		for pitch in [18, 35, 58]:     # the game camera looks down at 24 to 58 degrees
			around.append(_dir(yaw, pitch))
	for lod in 3:
		var b: BuildingKit = script.new()
		b.generate(lod)
		if b.tris.is_empty():     # this layout makes only some of the versions
			continue
		for t in b.tris:
			for p: Vector3 in t.p:
				if maxf(absf(p.x), absf(p.z)) > half + 0.001:
					push_error("SCRIPT ERROR outside the plot: %s %s" % [VERSIONS[lod], p])
					quit(1)
					return
		var body := StaticBody3D.new()
		var shape := ConcavePolygonShape3D.new()
		var faces := PackedVector3Array()
		for t in b.tris:
			if not t.cut:
				faces.append_array(t.p)
		shape.backface_collision = true
		shape.set_faces(faces)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		body.add_child(cs)
		root.add_child(body)
		await physics_frame
		await physics_frame
		var space := root.world_3d.direct_space_state
		_shade(space, b.tris)
		var any := b.tris.filter(func(t): return t.s[0] > 19.0 or _seen(space, t, around))     # what turns shows every side
		if not b.free and b.tris.any(func(t): return t.s[0] > 0.0):
			any = await _seen_on_slope(b.tris, any, body, around)
		_save(any, "%s_%s" % [nm, VERSIONS[lod]], b.free)
		print("STAT %s built %d kept %d triangles" % [VERSIONS[lod], b.tris.size(), any.size()])
		b.root.free()
		body.queue_free()
		await physics_frame
	quit()

func _dir(yaw: float, pitch: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))

func _blocked(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.hit_back_faces = true
	q.hit_from_inside = false
	return not space.intersect_ray(q).is_empty()

func _seen(space: PhysicsDirectSpaceState3D, t: Dictionary, dirs: Array[Vector3]) -> bool:
	var a: Vector3 = t.p[0]
	var e := maxf(a.distance_to(t.p[1]), maxf(a.distance_to(t.p[2]), t.p[1].distance_to(t.p[2])))
	var n := clampi(ceili(e / 0.35), 3, 14)
	for d in dirs:
		if t.n.dot(d) < 0.02:
			continue
		for i in n:
			for j in n - i:
				var u := (i + 0.15) / n
				var v := (j + 0.15) / n
				var p: Vector3 = a + (t.p[1] - a) * u + (t.p[2] - a) * v + t.n * 0.004
				if not _blocked(space, p, p + d * 45.0):
					return true
	return false

## Darkens corners and recesses per vertex, so no screen-space effect is needed on phones.
func _shade(space: PhysicsDirectSpaceState3D, tris: Array[Dictionary]) -> void:
	var rays: Array[Vector3] = []
	for i in 32:
		var y := 1.0 - (i + 0.5) / 32.0
		rays.append(Vector3(cos(i * 2.39996) * sqrt(1 - y * y), y, sin(i * 2.39996) * sqrt(1 - y * y)))
	for t in tris:
		if t.has("ao"):     # taken over from a finished model
			continue
		t.ao = [0.96, 0.96, 0.96]
		if t.cut or t.layer == 16 or t.col == TowerParts.FIRE:
			continue
		if maxf(t.p[0].distance_to(t.p[1]), maxf(t.p[1].distance_to(t.p[2]), t.p[2].distance_to(t.p[0]))) > 2.6:
			continue      # per-vertex shading smears across big faces
		var c: Vector3 = (t.p[0] + t.p[1] + t.p[2]) / 3.0
		var q := Quaternion(Vector3.UP, t.n) if t.n.y > -0.99 else Quaternion(Vector3.RIGHT, PI)
		for k in 3:
			var p: Vector3 = t.p[k].lerp(c, 0.12) + t.n * 0.03
			var occ := 0.0
			var sum := 0.0
			for r in rays:
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + q * r * 2.2))
				sum += r.y
				if not hit.is_empty():
					occ += r.y * (1.0 - p.distance_to(hit.position) / 2.2)
			t.ao[k] = 1.0 - 0.6 * occ / sum

## Terraced models: what the flat model hides (the walls between the steps) shows on a slope.
func _seen_on_slope(tris: Array[Dictionary], flat: Array, body: StaticBody3D, around: Array[Vector3]) -> Array:
	var high := [7.5, 5.0, 2.5, 0.0]
	var lifted: Array[Dictionary] = []
	var faces := PackedVector3Array()
	for t in tris:
		var u := t.duplicate()
		u.p = range(3).map(func(k):
			var s: float = clampf((t.s[k] - 8.0 if t.s[k] > 8.0 else t.s[k]) - 1.0, 0.0, 3.0)
			return t.p[k] + Vector3.UP * lerpf(high[int(s)], high[mini(int(s) + 1, 3)], fposmod(s, 1.0)))
		lifted.append(u)
		if not t.cut:
			faces.append_array(u.p)
	((body.get_child(0) as CollisionShape3D).shape as ConcavePolygonShape3D).set_faces(faces)
	await physics_frame
	await physics_frame
	var space := root.world_3d.direct_space_state
	var out := []
	for i in tris.size():
		var c: Vector3 = lifted[i].p[1] - lifted[i].p[0]
		if tris[i] in flat or (c.cross(lifted[i].p[2] - lifted[i].p[0]).length() > 0.001 and _seen(space, lifted[i], around)):
			out.append(tris[i])
	return out

func _save(tris: Array, nm: String, free := false) -> void:
	var mesh := ArrayMesh.new()
	for s in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 0
		for t in tris:
			if t.cut != (s == 1):
				continue
			n += 1
			for k in 3:
				var c: Color = t.col
				c.a = t.ao[k]
				st.set_normal(t.n)
				st.set_color(c)
				st.set_uv(t.uv[k])
				st.set_uv2(Vector2(t.layer, t.s[k]))
				st.add_vertex(t.p[k] / PER_TILE)
		if n == 0:
			continue
		st.index()
		st.commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count() - 1, ["opaque", "cutout"][s])
	if free:
		mesh.set_meta("free", true)
		if tris.any(func(t): return t.s[0] > 19.0):
			mesh.set_meta("turns", true)
	elif tris.any(func(t): return t.s[0] > 0.0):
		mesh.set_meta("steps", true)
	ResourceSaver.save(mesh, "res://out/%s.res" % nm, ResourceSaver.FLAG_COMPRESS)
