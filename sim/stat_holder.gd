class_name StatHolder
extends RefCounted
## Anything with stats that effects can change. Stats are worked out once and remembered;
## only a real change (gear, level, a buff starting or ending) makes them count again, at most once per step.

var own := EffectPool.new()
var recounts := 0 ## how often the stats were worked out (tests and the speed budget)

var _shared: Array[EffectPool] = []
var _seen: PackedInt32Array = [-1]
var _dirty := true
var _add := PackedFloat64Array()
var _percent := PackedFloat64Array()
var _flags := {}

func join(pool: EffectPool) -> void:
	if not pool in _shared:
		_shared.append(pool)
		_seen.append(-1)
		_dirty = true

func leave(pool: EffectPool) -> void:
	var i := _shared.find(pool)
	if i >= 0:
		_shared.remove_at(i)
		_seen.remove_at(i + 1)
		_dirty = true

func touch() -> void:
	_dirty = true

## Call before reading any stat.
func refresh() -> void:
	if own.version != _seen[0]:
		_dirty = true
	for i in _shared.size():
		if _shared[i].version != _seen[i + 1]:
			_dirty = true
	if not _dirty:
		return
	_dirty = false
	recounts += 1
	_seen[0] = own.version
	for i in _shared.size():
		_seen[i + 1] = _shared[i].version
	_add = PackedFloat64Array()
	_add.resize(Effect.STATS)
	_percent = PackedFloat64Array()
	_percent.resize(Effect.STATS * Effect.KINDS)
	_flags = {}
	_collect(own)
	for p in _shared:
		_collect(p)
	_recount()

func has_flag(flag: String) -> bool:
	refresh()
	return _flags.has(flag)

func _collect(p: EffectPool) -> void:
	for e in p.effects:
		if e.stat == Effect.Stat.FLAG:
			_flags[e.flag] = true
		elif e.op == Effect.Op.ADD:
			_add[e.stat] += e.value
		else:
			_percent[e.stat * Effect.KINDS + e.kind] += e.value

func _times(stat: Effect.Stat) -> float:
	var m := 1.0
	for k in Effect.KINDS:
		m *= 1.0 + _percent[stat * Effect.KINDS + k]
	return m

## (base + adds) x percents
func _final(stat: Effect.Stat, base: float) -> float:
	return (base + _add[stat]) * _times(stat)

func _recount() -> void:
	pass # each kind of fighter works out its own stats
