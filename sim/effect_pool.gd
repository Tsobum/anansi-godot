class_name EffectPool
extends RefCounted
## A list of effects. Every fighter owns one, and can also listen to shared ones:
## an aura for 40 heroes is stored once, not 40 times.

var effects: Array[Effect] = []
var version := 0 ## goes up on every change; whoever uses the pool compares it

var _next_end := Effect.FOREVER

## Same source and stat: refreshed, not stacked.
func add(e: Effect) -> void:
	for i in effects.size():
		var o := effects[i]
		if o.source == e.source and o.stat == e.stat and o.op == e.op and o.flag == e.flag:
			var same := o.value == e.value
			effects[i] = e
			_find_next_end()
			if not same:
				version += 1
			return
	effects.append(e)
	_next_end = minf(_next_end, e.until)
	version += 1

func add_all(list: Array[Effect]) -> void:
	for e in list:
		add(e)

func remove_source(source: String) -> void:
	_drop(func(e: Effect) -> bool: return e.source == source)

## Cheap to call every step: does nothing until something really ends.
func tick(now: float) -> void:
	if now >= _next_end:
		_drop(func(e: Effect) -> bool: return e.until <= now)

func _drop(gone: Callable) -> void:
	var before := effects.size()
	effects = effects.filter(func(e: Effect) -> bool: return not gone.call(e))
	if effects.size() != before:
		version += 1
	_find_next_end()

func _find_next_end() -> void:
	_next_end = Effect.FOREVER
	for e in effects:
		_next_end = minf(_next_end, e.until)
