extends GutTest
## The 3D character parts: three versions each, few triangles, and corners that follow bones which exist.

const DIR := "res://assets/characters/"
const Moves := preload("res://tools/characters/moves.gd")
const BODY := ["body", "head", "hair_swept"]
const GEAR := ["sword", "curved_sword", "dagger", "two_handed_sword", "polearm", "axe", "hammer", "mace", "staff", "bow", "pistol", "round_shield", "tall_shield"]

func _triangles(id: String, level: String) -> int:
	var m: ArrayMesh = load("%s%s_%s.res" % [DIR, id, level])
	assert_not_null(m, id + " " + level)
	var a := m.surface_get_arrays(0)
	for u: Vector2 in a[Mesh.ARRAY_TEX_UV2]:
		if int(u.x) / 16 >= Moves.BONES or u.y < 0.0 or u.y > 1.0:
			fail_test("%s %s follows a bone that is not there" % [id, level])
			break
	return a[Mesh.ARRAY_INDEX].size() / 3

func test_a_hero_stays_within_its_triangles() -> void:
	for level: Array in [["near", 2500], ["raid", 480], ["far", 135]]:
		var hero := 0
		for part: String in BODY:
			hero += _triangles(part, level[0])
		var most := 0
		for part: String in GEAR:
			most = maxi(most, _triangles(part, level[0]))
		assert_lt(hero + most, level[1], level[0])

func test_every_move_has_its_lines_in_the_picture() -> void:
	var img: Image = (load(DIR + "moves.res") as Texture2D).get_image()
	assert_eq(img.get_size(), Vector2i(Moves.BONES * 3, Moves.LINES))
	var next := 0
	for m: String in Moves.MOVES:
		assert_eq(Moves.MOVES[m][0], next, m)
		next += Moves.MOVES[m][1]
	assert_eq(next, Moves.LINES)
