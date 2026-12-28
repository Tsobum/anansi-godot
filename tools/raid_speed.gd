extends SceneTree
## CPU cost of the real raid rules: godot --headless -s tools/raid_speed.gd

func _init() -> void:
	var data := MasterData.new()
	for size: Array in [[2, 1, 0], [18, 9, 2], [40, 12, 2]]:
		var rng := SimRng.new(5)
		var heroes: Array[Hero] = []
		for i in int(size[0]):
			var h := HeroFactory.roll(data, rng, ["fighter", "cleric", "mage", "archer", "thief"][i % 5])
			h.units = 6
			heroes.append(h)
		var raid := Raid.new(data, Town.new(32), heroes, rng, size[2])
		raid.start(size[1], "North")
		if size[0] == 40: # a crowd as large as the G1 test
			var first := raid.raiders.duplicate()
			while raid.raiders.size() < 150:
				raid.start(size[1], ["North", "East", "South", "West"][raid.raiders.size() % 4])
				first.append_array(raid.raiders)
				raid.raiders.assign(first)
		raid.arm()
		var n := raid.raiders.size()
		var times: Array[float] = []
		while raid.result == Raid.Result.RUNNING and times.size() < 300:
			var t := Time.get_ticks_usec()
			raid.step(0.05)
			times.append((Time.get_ticks_usec() - t) / 1000.0)
		times.sort()
		print("%d heroes, %d raiders: median %.2f ms per step, worst %.2f ms, %d steps" % [size[0], n, times[times.size() / 2], times[-1], times.size()])
	quit()
