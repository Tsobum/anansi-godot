class_name Music
extends Node
## Two tracks: one for peace, with a rest between plays, and one for raids. They cross over softly.
## In a browser the page itself plays them (build/web/music/*.mp3): that keeps the game's download small and never stutters.

const FILES := {"peace": "brand_new_day", "raid": "battle_theme"}
const REST := 40.0 ## seconds of quiet before the peace track starts again
const FADE := 1.2

var volume := 0.7:
	set(v):
		volume = clampf(v, 0.0, 1.0)
		_apply()
var playing := "" ## "", "peace" or "raid"

var _loud := {"peace": 0.0, "raid": 0.0}
var _players := {}
var _rest := 0.0
var _web := OS.has_feature("web")
var _said := {}

const PAGE := """
window.anansiMusic = window.anansiMusic || (function () {
	var all = {}, now = '';
	function get(k) {
		if (!all[k]) { var a = new Audio('music/' + k + '.mp3'); a.preload = 'auto'; a.loop = k === 'battle_theme'; all[k] = a; }
		return all[k];
	}
	function go() { if (now && !document.hidden) { var p = get(now).play(); if (p && p.catch) p.catch(function () {}); } }
	['pointerdown', 'touchend', 'keydown'].forEach(function (e) { document.addEventListener(e, function () { if (now && get(now).paused && !get(now).ended) go(); }, true); });
	document.addEventListener('visibilitychange', function () { if (document.hidden) { for (var k in all) all[k].pause(); } else if (now && !get(now).ended) go(); });
	return {
		start: function (k) { now = k; get(k).currentTime = 0; go(); },
		stop: function (k) { if (all[k]) all[k].pause(); if (now === k) now = ''; },
		loud: function (k, v) { if (all[k]) all[k].volume = v; },
		ended: function (k) { return !!(all[k] && all[k].ended); }
	};
})();
"""

func _ready() -> void:
	if _web:
		JavaScriptBridge.eval(PAGE, true)
		return
	for key: String in FILES:
		var p := AudioStreamPlayer.new()
		var path := "res://assets/music/%s.mp3" % FILES[key]
		if ResourceLoader.exists(path):
			var s: AudioStreamMP3 = load(path)
			s.loop = key == "raid"
			p.stream = s
		add_child(p)
		_players[key] = p

func want(key: String) -> void:
	if key == playing:
		return
	playing = key
	_rest = 0.0
	if key != "" and volume > 0.0:
		_start(key)

func _process(delta: float) -> void:
	for key: String in FILES:
		var to := 1.0 if key == playing else 0.0
		if _loud[key] != to:
			_loud[key] = move_toward(_loud[key], to, delta / FADE)
			_apply()
			if _loud[key] == 0.0:
				_stop(key)
	if playing == "peace" and volume > 0.0:
		_rest += delta
		if _rest > 2.0 and _over("peace"): # looked at now and then only
			if _rest > REST:
				_rest = 0.0
				_start("peace")
		elif _rest > 2.0:
			_rest = 0.0

func _apply() -> void:
	for key: String in FILES:
		var v: float = _loud[key] * volume
		if _web:
			var step := snappedf(v, 0.05)
			if _said.get(key, -1.0) != step:
				_said[key] = step
				JavaScriptBridge.eval("anansiMusic.loud('%s', %.2f)" % [FILES[key], step], true)
		elif _players.has(key):
			_players[key].volume_db = linear_to_db(maxf(v, 0.0001))
	if volume <= 0.0:
		for key: String in FILES:
			_stop(key)
	elif playing != "" and _silent(playing) and is_inside_tree():
		_start(playing)

func _start(key: String) -> void:
	_said.erase(key)
	if _web:
		JavaScriptBridge.eval("anansiMusic.start('%s'); anansiMusic.loud('%s', %.2f)" % [FILES[key], FILES[key], _loud[key] * volume], true)
		_on[key] = true
	elif _players.has(key) and _players[key].stream != null:
		_players[key].play()
		_on[key] = true

var _on := {}

func _stop(key: String) -> void:
	if not _on.get(key, false):
		return
	_on[key] = false
	if _web:
		JavaScriptBridge.eval("anansiMusic.stop('%s')" % FILES[key], true)
	else:
		_players[key].stop()

func _silent(key: String) -> bool:
	return not _on.get(key, false)

func _over(key: String) -> bool:
	if _web:
		return bool(JavaScriptBridge.eval("anansiMusic.ended('%s')" % FILES[key], true))
	return _players.has(key) and not _players[key].playing
