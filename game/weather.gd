class_name Weather
extends Node3D
## Season, time of day and weather of the town. Looks only: no rule asks for any of it. The same town has the same weather.
## The colours are worked out in shaders/weather.gdshaderinc; this sets what they need and moves rain, snow and mist.

const DAY_TICKS := 10.0 ## a season (20 ticks) has two days
const NIGHT_SHARE := 0.30 ## of the day
const SPELL := 4.0 ## ticks that one kind of weather lasts
const TURN := 0.30 ## share of a season in which the trees change
const KINDS: Array[String] = ["clear", "rain", "fog", "snow"]
## Chance of rain (snow in winter) and of fog in spring, summer, autumn, winter.
const CHANCE := [[0.34, 0.14], [0.14, 0.05], [0.30, 0.28], [0.48, 0.14]]
const DROPS := 1100

static var on := true ## day, night and weather; the player can turn them off (the seasons stay)

var kind := "clear"
var rain := 0.0 ## how strong each is now, 0 to 1
var mist := 0.0
var snowfall := 0.0
var soaked := 0.0
var snow := 0.0 ## on the ground
var clock := 0.36 ## for WorldView.set_clock
# The test town may hold them still; -1 or "" = let them run
var fixed_season := -1
var fixed_clock := -1.0
var fixed_kind := ""

var _falls: Array[MeshInstance3D] = []
var _seed := 0

func setup(seed_value: int) -> void:
	_seed = seed_value
	for i in 2:
		var node := MeshInstance3D.new()
		node.mesh = _strips()
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://game/shaders/fall.gdshader")
		mat.set_shader_parameter("snow", float(i))
		mat.render_priority = 4
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000))
		node.visible = false
		add_child(node)
		_falls.append(node)

static func _strips() -> ArrayMesh:
	var rng := SimRng.new(3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in DROPS:
		var at := Color(rng.next(), rng.next(), rng.next())
		var r := (i + 0.5) / DROPS
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_color(at)
			st.set_uv(c)
			st.set_uv2(Vector2(r, 0))
			st.add_vertex(Vector3.ZERO)
	return st.commit()

## What the weather is meant to be at a time (in ticks) of a town.
static func kind_of(seed_value: int, ticks: float, season: int) -> String:
	var spell := int(ticks / SPELL)
	if spell < 2: # a new town starts under a clear sky
		return "clear"
	var dice := SimRng.new(seed_value * 131 + spell * 977 + 5)
	dice.next()
	var d := dice.next()
	var c: Array = CHANCE[season]
	if d < c[0]:
		return "snow" if season == 3 else "rain"
	return "fog" if d < c[0] + c[1] else "clear"

## Time of day (0 midnight, 0.5 noon) at a time in ticks. A new town starts in the morning, and nights are shorter than days.
static func clock_of(ticks: float) -> float:
	var x := fposmod(ticks / DAY_TICKS + 0.10, 1.0)
	var day := 1.0 - NIGHT_SHARE
	return fposmod(lerpf(0.22, 0.78, x / day) if x < day else lerpf(0.78, 1.22, (x - day) / NIGHT_SHARE), 1.0)

## Season before, season now, and how far the change between them is.
static func turn_of(ticks: float, season_ticks: float) -> Vector3:
	var whole := int(ticks / season_ticks)
	var now := whole % 4
	return Vector3(now if whole == 0 else (now + 3) % 4, now, 1.0 if whole == 0 else clampf(fposmod(ticks, season_ticks) / season_ticks / TURN, 0.0, 1.0))

func run(ticks: float, season_ticks: float, delta: float) -> void:
	var turn := turn_of(ticks, season_ticks)
	if fixed_season >= 0:
		turn = Vector3(fixed_season, fixed_season, 1.0)
	var season := int(turn.y)
	kind = "clear" if not on else fixed_kind if fixed_kind != "" else kind_of(_seed, ticks, season)
	if season == 3 and kind == "rain":
		kind = "snow"
	elif season != 3 and kind == "snow":
		kind = "rain"
	clock = fixed_clock if fixed_clock >= 0.0 else clock_of(ticks) if on else 0.30 + 0.34 * fposmod(ticks / season_ticks, 1.0)
	var step := delta / 5.0
	rain = move_toward(rain, 1.0 if kind == "rain" else 0.0, step)
	snowfall = move_toward(snowfall, 1.0 if kind == "snow" else 0.0, step)
	mist = move_toward(mist, 1.0 if kind == "fog" else 0.30 if kind in ["rain", "snow"] else 0.0, step)
	soaked = move_toward(soaked, 1.0 if kind == "rain" else 0.0, delta / (8.0 if kind == "rain" else 25.0))
	snow = (1.0 if turn.y == 3.0 else 0.0) * turn.z + (1.0 if turn.x == 3.0 and turn.y != 3.0 else 0.0) * (1.0 - turn.z)
	if turn.x == 3.0 and turn.y == 3.0:
		snow = 1.0
	RenderingServer.global_shader_parameter_set("world_season", turn)
	RenderingServer.global_shader_parameter_set("world_snow", snow)
	RenderingServer.global_shader_parameter_set("world_soaked", soaked)

## At once, without waiting for clouds to gather.
func settle() -> void:
	rain = float(kind == "rain")
	soaked = rain
	snowfall = float(kind == "snow")
	mist = 1.0 if kind == "fog" else 0.30 if kind in ["rain", "snow"] else 0.0

## Colours the light and sky that WorldView.set_clock has just set, and tells how dark it is.
func light(sun: DirectionalLight3D, env: Environment) -> void:
	var up := -cos(clock * TAU)
	var night := 1.0 - smoothstep(-0.15, 0.35, up)
	RenderingServer.global_shader_parameter_set("world_night", night)
	# Nights are blue, not black: everything that matters stays readable
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.46, 0.55, 0.86).lerp(Color(0.50, 0.55, 0.68), snow), night)
	env.ambient_light_energy *= lerpf(1.0, lerpf(1.12, 0.92, snow), night)
	sun.light_color = sun.light_color.lerp(Color(0.62, 0.68, 0.86), night * snow * 0.8)
	sun.light_energy *= lerpf(1.0, 0.80, smoothstep(0.35, 1.0, up)) # the high sun must not bleach the paper
	# Sunrise and sunset: low gold light, warm sky
	var glow := smoothstep(0.50, 0.12, absf(up - 0.18))
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.62, 0.36), glow * 0.60)
	sun.light_energy += 0.34 * glow
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.86, 0.66, 0.70), glow * 0.55)
	env.background_color = env.background_color.lerp(Color(0.95, 0.66, 0.50), glow * 0.45)
	env.ambient_light_energy *= 1.0 + 0.12 * glow
	var grey := maxf(maxf(rain, snowfall) * 0.75, mist * 0.6)
	sun.light_energy *= 1.0 - 0.62 * grey
	sun.shadow_opacity = 1.0 - 0.55 * grey
	env.ambient_light_energy *= 1.0 + 0.20 * grey * (1.0 - night)
	var cloud := Color(0.68, 0.72, 0.76).lerp(Color(0.10, 0.12, 0.20), night)
	env.background_color = env.background_color.lerp(cloud, grey * 0.85)

## Where the haze begins and ends for a camera at this distance.
func haze(distance: float) -> Vector2:
	var from := lerpf(distance * 1.15 + 14.0, distance * 0.52, mist)
	return Vector2(from, from + lerpf(95.0, 14.0 + distance * 0.62, mist))

func follow(cam: Camera3D, focus: Vector3) -> void:
	for i in 2:
		var much := [rain, snowfall][i] as float
		_falls[i].visible = much > 0.01
		if not _falls[i].visible:
			continue
		var mat := _falls[i].material_override as ShaderMaterial
		var d := cam.global_position.distance_to(focus)
		mat.set_shader_parameter("middle", cam.global_position.lerp(focus, 0.55))
		mat.set_shader_parameter("box", clampf(d * 1.25, 12.0, 120.0))
		mat.set_shader_parameter("amount", much)
