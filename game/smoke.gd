class_name Smoke
extends MultiMeshInstance3D
## Smoke from chimneys and forges, steam over warm pools: all of it in one draw call. Looks only.
## A finished model gets it by its name here: [x, y, z, kind], in kit units (8 = 1 tile) as in tools/building_kit. Kinds: 0 smoke, 1 steam,
## 2 light that rises from a well, 3 fireflies.
## On a terraced farm the place rises with the back step, where the houses stand.

const PLACES := {
	"public_bath_1": [[1.5, 6.7, -6.95, 0], [-3.6, 0.3, 4.6, 1], [-0.6, 0.3, 5.2, 1], [2.2, 0.3, 4.4, 1], [-1.8, 0.3, 2.9, 1], [0.8, 0.3, 3.4, 1]],
	"public_bath_2": [[0.4, 9.1, -7.0, 0], [0.0, 0.9, 0.0, 1], [2.6, 0.9, 1.2, 1], [-1.6, 0.9, 1.4, 1], [1.2, 0.9, -2.0, 1]],
	"public_bath_3": [[2.95, 11.1, -6.6, 0], [1.6, 2.0, 4.6, 1], [4.4, 2.0, 1.2, 1], [-0.4, 2.0, 2.6, 1], [1.0, 4.6, -1.6, 1], [-4.0, 4.6, -2.4, 1]],
	"continental_1": [[5.6, 12.0, 0.3, 0], [0.3, 12.0, 5.6, 0]],
	"continental_3": [[-0.55, 12.9, 4.4, 0]],
	"barracks_1": [[2.2, 12.1, -4.0, 0]],
	"barracks_2": [[2.0, 14.9, -4.3, 0]],
	"barracks_3": [[-5.5, 13.7, 1.0, 0]],
	"armory_1": [[-2.6, 11.7, -4.6, 0]],
	"armory_2": [[-5.6, 15.3, 0.2, 0]],
	"armory_3": [[2.1, 14.4, -0.2, 0]],
	"foresters_camp_1": [[1.34, 1.2, 1.34, 0]],
	"foresters_camp_2": [[-0.2, 4.35, -1.49, 0]],
	"foresters_camp_3": [[1.29, 1.2, 1.29, 0], [-2.03, 2.8, 1.93, 0]],
	"jeweler_2": [[-0.6, 8.5, -1.78, 0]],
	"jeweler_3": [[0.64, 9.9, -1.98, 0]],
	"thief_house_1": [[0.15, 8.0, -1.68, 0]],
	"thief_house_2": [[-1.68, 8.9, -1.93, 0]],
	"thief_house_3": [[-3.07, 7.5, -1.29, 0]],
	"thieves_guild_2": [[2.1, 19.1, -2.1, 0]],
	"thieves_guild_3": [[1.4, 19.5, -1.3, 0]],
	"gambling_hall_1": [[2.3, 13.1, -3.6, 0]],
	"gambling_hall_2": [[4.9, 15.7, -3.0, 0]],
	"gambling_hall_3": [[-1.6, 19.3, -2.2, 0]],
	"forge_1": [[-3.9, 8.1, -3.6, 0]],
	"forge_2": [[4.2, 12.6, -5.2, 0]],
	"forge_3": [[4.4, 10.2, -3.3, 0]],
	"keep_1": [[4.6, 31.2, 3.6, 0], [-3.8, 31.8, -3.6, 0]],
	"scribery_2": [[1.45, 5.8, -2.85, 0]],
	"scribery_3": [[2.35, 4.75, -3.55, 0]],
	"magic_mill_2": [[-2.6, 15.8, -4.2, 0]],
	"magic_mill_3": [[3.1, 14.6, -2.9, 0]],
	"tower_2": [[-2.0, 14.5, -0.1, 0]],
	"farm_2": [[-1.9, 8.1, -6.3, 0]],
	"farm_3": [[-4.3, 9.3, -6.6, 0], [3.7, 9.1, -6.7, 0]],
	"builders_hall_1": [[0.75, 9.3, 0.0, 0]],
	"builders_hall_2": [[-0.75, 9.7, 0.25, 0]],
	"builders_hall_3": [[1.35, 12.0, -1.35, 0]],
	"fighter_house_1": [[-2.6, 2.2, 3.5, 0]],
	"fighter_house_2": [[-1.95, 8.9, -0.1, 0], [-2.4, 2.4, 3.6, 0]],
	"fighter_house_3": [[-2.35, 4.2, 1.5, 0]],
	"inn_1": [[-5.45, 15.1, 0.0, 0]],
	"inn_2": [[0.0, 16.1, -4.4, 0]],
	"inn_3": [[0.6, 17.0, -3.0, 0], [1.2, 17.0, -3.0, 0]],
	"mage_house_1": [[-1.0, 9.05, 0.95, 0]],
	"mage_house_2": [[2.5, 9.6, -0.4, 0]],
	"mage_house_3": [[1.27, 10.65, -1.45, 0]],
	"temple_1": [[-5.2, 1.9, 5.1, 0]],
	"temple_3": [[5.9, 7.1, -4.9, 0], [5.9, 7.1, -4.1, 0]],
	"enchanted_woods_1": [[0.6, 1.6, 0.6, 3], [2.4, 2.0, 2.0, 3], [-2.6, 2.4, -1.6, 3]],
	"enchanted_woods_2": [[0.0, 5.0, 0.0, 2], [2.8, 2.8, 2.8, 3], [-3.2, 3.2, 1.8, 3], [1.4, 3.4, -3.4, 3]],
	"enchanted_woods_3": [[0.0, 2.2, 0.0, 2], [2.6, 3.0, 3.2, 3], [-3.4, 3.4, 2.6, 3], [3.6, 3.6, -2.4, 3], [-2.8, 3.8, -3.0, 3]],
	"secret_garden_1": [[0.0, 10.3, 1.9, 0]],
	"secret_garden_2": [[0.75, 13.1, 2.0, 0]],
	"secret_garden_3": [[2.7, 15.7, -3.0, 0]],
}
const PUFFS: Array[int] = [8, 3, 5, 6] ## for one chimney, one spot of a pool, light that rises from a well, fireflies
const FAR := 60.0 ## camera distance from which it is too small to see

var _list: Array[Array] = []

func _init() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = QuadMesh.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/smoke.gdshader")
	mat.set_shader_parameter("wash", load("res://assets/paint/wash.png"))
	mat.render_priority = 3
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(200, 60, 200))

func clear() -> void:
	_list.clear()

## A building that has just been placed; lift = how much higher its back step stands.
func add(id: String, tier: int, where: Transform3D, lift := 0.0) -> void:
	for p: Array in PLACES.get("%s_%d" % [id, BuildingArt.drawn_tier(id, tier)], []):
		_list.append([where * (Vector3(p[0], p[1], p[2]) / 8.0) + Vector3(0, lift, 0), int(p[3])])

func done() -> void:
	var n := 0
	for s in _list:
		n += PUFFS[s[1]]
	multimesh.instance_count = n
	var k := 0
	for i in _list.size():
		var many := PUFFS[_list[i][1]]
		for j in many:
			multimesh.set_instance_transform(k, Transform3D(Basis(), _list[i][0]))
			multimesh.set_instance_custom_data(k, Color(fposmod(float(j) / many + i * 0.37, 1.0), float(_list[i][1]), fposmod(k * 0.618, 1.0), 0.0))
			k += 1

## Fades out while the camera moves away.
func look_from(distance: float) -> void:
	var much := 1.0 - smoothstep(FAR * 0.6, FAR, distance)
	visible = much > 0.01 and multimesh.instance_count > 0
	(material_override as ShaderMaterial).set_shader_parameter("strength", much)
