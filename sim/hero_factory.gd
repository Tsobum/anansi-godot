class_name HeroFactory
extends RefCounted
## New heroes: 3d6 per score with the class minimums, a job, a price, a name.

const NAMES := "res://data/names.json"
const COMMON_JOBS: Array[String] = ["Farmer", "Miner", "Smithy", "Tradesman", "Drillmaster", "Alchemist", "Priest", "Lookout", "Woodsman"]
const THIEF_JOBS: Array[String] = ["Fence", "Guildmaster", "Croupier"]

static var _names: Dictionary

static func roll(data: MasterData, rng: SimRng, class_: String, race := "human", free := false) -> Hero:
	if _names.is_empty():
		_names = JSON.parse_string(FileAccess.get_file_as_string(NAMES))
	var row := data.row("Classes", class_)
	var cap := int(data.tuning("HERO_STAT_CAP"))
	var scores := PackedInt32Array()
	for i in 6:
		scores.append(mini(cap, rng.range_i(1, 6) + rng.range_i(1, 6) + rng.range_i(1, 6)))
	for floor_: String in str(row.get("min_stat_floor", "")).split(",", false):
		var p := floor_.split(">=")
		var i := Hero.SCORES.find(p[0].strip_edges())
		scores[i] = maxi(scores[i], p[1].to_int())
	var job := ""
	if rng.next() < 0.55:
		job = COMMON_JOBS[rng.range_i(0, COMMON_JOBS.size() - 1)]
	if row.base_class == "thief":
		job = "Guildmaster" if free else THIEF_JOBS[rng.range_i(0, 2)]
	if row.base_class == "archer":
		job = "Lookout"
	if row.base_class != class_:
		job = row.signature_job
	var h := Hero.new(data, class_, scores, race)
	h.set_job(job)
	h.free = free
	var total := 0
	for s in scores:
		total += s
	h.hire_cost = Hero._round(45 + (total - 60) * 4 + (35 if job != "" else 0))
	h.name = "%s %s" % [_pick(rng, _names.first), _pick(rng, _names.epithet)]
	for unused in 3:
		rng.next() # the HTML game draws an id, a facing and an animation phase here; kept so seeded games stay comparable
	h.x = (rng.next() - 0.5) * 90.0
	h.y = (rng.next() - 0.5) * 90.0
	h.ability_cd = 1.0 + rng.next() * 2.0
	return h

static func _pick(rng: SimRng, list: Array) -> String:
	return list[rng.range_i(0, list.size() - 1)]
