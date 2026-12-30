extends SchoolParts
## University: the College with three wizards' towers around it, one black, one white and one red.

const BLACK := Color(0.33, 0.31, 0.32)
const PURE := Color(1.06, 1.05, 1.05)
const RED := Color(0.92, 0.36, 0.30)


func layout() -> void:
	free = true
	palace()
	wizards_tower(Vector2(-9.95, 4.6), 12.6, RED, -35.0, [])
	wizards_tower(Vector2(-7.9, -8.6), 13.6, PURE, 180.0, [180.0, 270.0, 0.0])
	wizards_tower(Vector2(4.6, -10.1), 11.4, BLACK, 180.0, [180.0, 0.0])
	if lod < 2:      # walls that join them to the palace
		_bridge(Vector2(-9.95, 4.6), polar(HALL_, 6.6, 146.0), RED)
		_bridge(Vector2(-7.9, -8.6), polar(HALL_, 6.6, 228.0), PURE)
		_bridge(Vector2(4.6, -10.1), polar(HALL_, 6.6, 302.0), BLACK)


func _bridge(a: Vector2, e: Vector3, col: Color) -> void:
	var b_ := Vector2(e.x, e.z)
	var f := frame(a, b_, a + (b_ - a).orthogonal())
	for s: float in [0.0, -0.7]:
		poly("", "plain", [P(f, 1.0, 4.2, s), P(f, f.len, 4.2, s), P(f, f.len, 5.6, s), P(f, 1.0, 5.6, s)], f.n * (1.0 if s == 0.0 else -1.0), stone_like(col).darkened(0.05))
	poly("", "plain", [P(f, 1.0, 5.6, 0), P(f, f.len, 5.6, 0), P(f, f.len, 5.6, -0.7), P(f, 1.0, 5.6, -0.7)], Vector3.UP, stone_like(col).lightened(0.12))
	poly("", "plain", [P(f, 1.0, 4.2, 0), P(f, f.len, 4.2, 0), P(f, f.len, 4.2, -0.7), P(f, 1.0, 4.2, -0.7)], Vector3.DOWN, stone_like(col).darkened(0.4))
