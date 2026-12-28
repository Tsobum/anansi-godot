class_name Sfx
extends Node
## A few small sounds made on the spot (no files): a tick, a chime, an alarm. Never the only sign that something happened.

var on := true
var _players: Array[AudioStreamPlayer] = []
var _made := {}

func _ready() -> void:
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.volume_db = -10.0
		add_child(p)
		_players.append(p)

func play(what: String) -> void:
	if not on:
		return
	if not _made.has(what):
		match what:
			"tick":
				_made[what] = _tone([[1900.0, 0.0, 0.025]], 0.03)
			"chime":
				_made[what] = _tone([[660.0, 0.0, 0.30], [880.0, 0.10, 0.35], [1320.0, 0.20, 0.55]], 0.9)
			"alarm":
				_made[what] = _tone([[220.0, 0.0, 0.35], [165.0, 0.30, 0.55]], 0.9)
			_:
				return
	for p in _players:
		if not p.playing:
			p.stream = _made[what]
			p.play()
			return

static func _tone(notes: Array, seconds: float) -> AudioStreamWAV:
	const RATE := 22050
	var data := PackedByteArray()
	data.resize(int(seconds * RATE) * 2)
	for i in int(seconds * RATE):
		var t := float(i) / RATE
		var v := 0.0
		for n: Array in notes:
			var s: float = t - n[1]
			if s >= 0.0:
				v += sin(TAU * n[0] * s) * exp(-s * 5.0 / n[2]) * minf(1.0, s * 400.0)
		data.encode_s16(i * 2, int(clampf(v * 0.4, -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
