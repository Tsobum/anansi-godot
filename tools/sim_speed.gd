extends SceneTree
## CPU cost of the simulation without drawing: godot --headless -s tools/sim_speed.gd

func _init() -> void:
	var data := MasterData.new()
	for rule: EnemyPaths.Rule in [EnemyPaths.Rule.MAZE, EnemyPaths.Rule.BEELINE]:
		for full in [false, true]:
			var town := StressTown.build(data, 100, rule, 3)
			var sizes := PackedInt32Array()
			for h in 40:
				sizes.append(30 if full else (24 if h % 4 == 0 else 6))
			var b := StressBattle.new(data, town, TerrainGen.new(100, 3), rule, 40, sizes, 150, 9)
			var times: Array[float] = []
			for i in 400:
				var t0 := Time.get_ticks_usec()
				b.tick()
				times.append((Time.get_ticks_usec() - t0) / 1000.0)
			times.sort()
			print("%s, %d fighters, %d buildings: tick median %.2f ms, 99%% %.2f ms, kills %d, razed %d" % [EnemyPaths.Rule.keys()[rule], b.count, town.buildings.size(), times[200], times[396], b.kills, b.breaches])
			var t1 := Time.get_ticks_usec()
			for i in 10:
				var f := FlowField.new(100)
				f.build(town.solid_mask())
			print("  flow field 100x100: %.1f ms" % ((Time.get_ticks_usec() - t1) / 10000.0))
			t1 = Time.get_ticks_usec()
			var roads := AutoRoads.new(town, b.land.tile_heights())
			var linked := 0
			for x in town.buildings:
				if x.kind in [Town.Kind.BUILDING, Town.Kind.FIELD]:
					roads.add(x)
					linked += 1
			print("  roads: %d of %d buildings linked, %.1f ms each" % [roads.links.size(), linked, (Time.get_ticks_usec() - t1) / 1000.0 / linked])
	quit()
