class_name Sfx
extends Node
## Small sounds made on the spot (no files). Never the only sign that something happened.

const RATE := 22050
const VOICES := 10

## [seconds until it may sound again, loudness, seconds long, parts]; a part: [kind, from Hz, to Hz, start, fade, strength]
const BOOK := {
	"tick": [0.0, 0.5, 0.03, [["sine", 1900, 1900, 0.0, 0.025, 1.0]]],
	"click": [0.04, 0.35, 0.05, [["sine", 760, 520, 0.0, 0.04, 1.0]]],
	"chime": [0.3, 0.9, 0.9, [["sine", 660, 660, 0.0, 0.30, 1.0], ["sine", 880, 880, 0.10, 0.35, 1.0], ["sine", 1320, 1320, 0.20, 0.55, 1.0]]],
	"alarm": [1.0, 1.0, 1.5, [["horn", 196, 196, 0.0, 0.7, 1.0], ["horn", 147, 147, 0.55, 0.9, 1.0]]],
	"build": [0.2, 0.7, 0.45, [["thud", 180, 90, 0.0, 0.07, 1.0], ["thud", 210, 100, 0.16, 0.07, 0.9], ["thud", 190, 90, 0.32, 0.08, 1.0]]],
	"ready": [0.3, 0.6, 0.5, [["sine", 523, 523, 0.0, 0.2, 1.0], ["sine", 784, 784, 0.09, 0.35, 0.9]]],
	"coin": [0.1, 0.5, 0.3, [["sine", 1560, 1560, 0.0, 0.08, 0.8], ["sine", 2090, 2090, 0.06, 0.2, 0.8]]],
	"hit": [0.16, 0.42, 0.16, [["sine", 2300, 1900, 0.0, 0.07, 0.5], ["sine", 3170, 2900, 0.0, 0.05, 0.4], ["noise", 3000, 1200, 0.0, 0.05, 0.6]]],
	"arrow": [0.10, 0.40, 0.18, [["noise", 1400, 3200, 0.0, 0.10, 1.0]]],
	"bolt": [0.12, 0.45, 0.28, [["horn", 900, 220, 0.0, 0.18, 0.5], ["noise", 4000, 900, 0.0, 0.10, 0.6]]],
	"tower": [0.12, 0.50, 0.22, [["thud", 260, 80, 0.0, 0.10, 1.0], ["noise", 1800, 500, 0.0, 0.05, 0.5]]],
	"boom": [0.20, 0.90, 0.7, [["thud", 120, 38, 0.0, 0.40, 1.0], ["noise", 900, 120, 0.0, 0.30, 0.9]]],
	"kill": [0.12, 0.45, 0.16, [["thud", 150, 60, 0.0, 0.09, 1.0]]],
	"heal": [0.5, 0.35, 0.6, [["sine", 740, 740, 0.0, 0.3, 0.7], ["sine", 1110, 1110, 0.12, 0.4, 0.6]]],
	"level": [0.4, 0.55, 0.6, [["sine", 523, 523, 0.0, 0.12, 0.8], ["sine", 659, 659, 0.09, 0.12, 0.8], ["sine", 1046, 1046, 0.18, 0.35, 0.9]]],
	"fall": [0.4, 0.65, 0.6, [["horn", 392, 196, 0.0, 0.45, 0.8]]],
	"breach": [0.6, 0.85, 0.6, [["noise", 2600, 300, 0.0, 0.18, 1.0], ["thud", 110, 45, 0.02, 0.35, 1.0], ["noise", 1500, 300, 0.2, 0.15, 0.6]]],
	"roar": [2.0, 1.0, 1.7, [["horn", 92, 58, 0.0, 1.3, 1.0], ["horn", 97, 60, 0.0, 1.2, 0.9], ["noise", 500, 160, 0.0, 1.0, 0.8]]],
	"cast": [0.5, 0.65, 0.7, [["horn", 150, 320, 0.0, 0.5, 0.6], ["noise", 400, 1900, 0.0, 0.45, 0.7]]],
	"shield": [0.6, 0.55, 0.8, [["sine", 392, 392, 0.0, 0.6, 0.7], ["sine", 587, 587, 0.0, 0.6, 0.6], ["sine", 988, 988, 0.1, 0.6, 0.4]]],
	"lost": [2.0, 1.0, 2.2, [["horn", 220, 220, 0.0, 0.7, 0.9], ["horn", 175, 175, 0.55, 0.7, 0.9], ["horn", 131, 110, 1.1, 1.0, 1.0]]]}

var volume := 0.8
var _players: Array[AudioStreamPlayer] = []
var _made := {}
var _next := {} ## sound -> when it may play again
var _now := 0.0

func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func _process(delta: float) -> void:
	_now += delta
	if _made.size() < BOOK.size(): # one a frame, so nothing hitches when it is first heard
		for what: String in BOOK:
			if not _made.has(what):
				_made[what] = make(what)
				break

## share: 1 = right here, 0 = too far away to hear
func play(what: String, share := 1.0) -> void:
	if volume <= 0.0 or share <= 0.03 or _now < _next.get(what, 0.0):
		return
	var b: Array = BOOK[what]
	for p in _players:
		if p.playing:
			continue
		if not _made.has(what):
			_made[what] = make(what)
		_next[what] = _now + b[0]
		p.stream = _made[what]
		p.volume_db = linear_to_db(b[1] * share * volume * 0.45)
		p.pitch_scale = 1.0 if b[0] == 0.0 or b[0] >= 0.3 else randf_range(0.90, 1.10)
		p.play()
		return

static func make(what: String) -> AudioStreamWAV:
	var b: Array = BOOK[what]
	var n := int(b[2] * RATE)
	var mix := PackedFloat32Array()
	mix.resize(n)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(what)
	for part: Array in b[3]:
		var from := int(part[3] * RATE)
		var phase := 0.0
		var low := 0.0
		var length: float = part[4]
		for i in range(from, n):
			var t := float(i - from) / RATE
			var fade := exp(-t * 4.0 / length) * minf(1.0, t * 300.0)
			var hz: float = lerpf(part[1], part[2], minf(1.0, t / length))
			phase = fmod(phase + hz / RATE, 1.0)
			var v := 0.0
			match part[0]:
				"sine":
					v = sin(TAU * phase)
				"horn":
					v = 0.55 * sin(TAU * phase) + 0.30 * sin(TAU * 2.0 * phase) + 0.20 * sin(TAU * 3.0 * phase)
				"thud":
					v = sin(TAU * phase) * 1.2
				"noise":
					low += (dice.randf_range(-1.0, 1.0) - low) * minf(1.0, TAU * hz / RATE)
					v = low * 1.6
			mix[i] += v * fade * part[5]
	var top := 0.01
	for v in mix:
		top = maxf(top, absf(v))
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(mix[i] / top * minf(1.0, (n - i) / 200.0) * 30000.0)) # no click at the end
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
