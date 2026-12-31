extends SceneTree
## Makes the parts of the characters and their movements:  godot --headless --path . -s tools/characters/bake.gd

const OUT := "res://assets/characters/"

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var body: RefCounted = load("res://tools/characters/body.gd").new()
	var arms: RefCounted = load("res://tools/characters/weapons.gd").new()
	for part: String in ["body", "head", "hair_swept"]:
		_save(part, body, func(l: int) -> ArrayMesh: return body.call(part, l))
	for id: String in arms.names():
		_save(id, arms, func(l: int) -> ArrayMesh: return arms.weapon(id, l))
	ResourceSaver.save(ImageTexture.create_from_image(load("res://tools/characters/moves.gd").bake()), OUT + "moves.res", ResourceSaver.FLAG_COMPRESS)
	quit()

func _save(id: String, maker: RefCounted, make: Callable) -> void:
	var n := []
	for level in 3:
		var m: ArrayMesh = make.call(level)
		n.append(maker.count)
		ResourceSaver.save(m, OUT + "%s_%s.res" % [id, ["near", "raid", "far"][level]], ResourceSaver.FLAG_COMPRESS)
	print("PART %-18s near %4d  raid %3d  far %3d" % [id, n[0], n[1], n[2]])
