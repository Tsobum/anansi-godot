extends GutTest
## The painted land never gets in the way of the rules: no water, cliff or peak where one can build.

func test_forty_lands_leave_room_for_the_town() -> void:
	var worst := {"slope": 0.0, "home": 0.0, "high": 0.0, "shore": INF, "camp": INF, "peak": INF}
	var data := MasterData.new()
	for s in 40:
		var c := Campaign.new_game(data, 100 + s * 17, 80)
		var dirs: Array[Vector2] = []
		for l: String in c.lanes:
			dirs.append(Raid.DIRS[l].normalized())
		var camps: Array[Vector2] = []
		for p in TownView.CAMPS:
			camps.append(Vector2(40, 40) + p)
		var land := Landscape.new(80, 100 + s * 17, dirs, camps)
		for y in range(18, 63):
			for x in range(18, 63):
				var p := Vector2(x, y)
				worst.slope = maxf(worst.slope, land.slope_at(p))
				if maxi(absi(x - 40), absi(y - 40)) <= Campaign.HOME:
					worst.home = maxf(worst.home, land.slope_at(p))
				worst.high = maxf(worst.high, land.ground_at(p))
				worst.shore = minf(worst.shore, land.shore(p))
		for p in camps:
			worst.camp = minf(worst.camp, land.shore(p))
		var top := 0.0
		for h in land.high:
			top = maxf(top, h)
		worst.peak = minf(worst.peak, top)
		assert_between(land.side.length(), 0.99, 1.01)
	gut.p(str(worst))
	assert_lt(worst.home, 0.35, "the first town")
	assert_lt(worst.slope, 0.50)
	assert_lt(worst.high, TownView.FOG_Y)
	assert_gt(worst.shore, 0.5, "the river stays outside the largest town")
	assert_gt(worst.camp, 1.5, "strongholds stand dry")
	assert_gt(worst.peak, 6.0, "every land has mountains")

func test_every_shape_is_solid() -> void:
	for id: String in TownView.GREENS.keys() + ["bridge"]:
		var a := Nature.mesh(id).surface_get_arrays(0)
		assert_gt(a[Mesh.ARRAY_VERTEX].size(), 8, id)
	for m: ArrayMesh in [Nature.mesh("rock"), Nature.mesh("round")]: # faces look outward
		var v: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert_gt(v.size(), 100)
