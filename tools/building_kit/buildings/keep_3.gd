extends KeepParts
## Stronghold: a great keep with gothic windows that climbs in steps behind the curtain wall, a gatehouse with a terrace, banners everywhere.

const O := 11.3
const H := 5.4
const K := 17.0          # top of the great keep


func layout() -> void:
	begin_keeps()
	pave(-O + 1, O - 1, -2.0, O - 1, 0.06)
	_keep()
	_gatehouse()
	_curtain()
	if lod < 2:
		_yard()


func _keep() -> void:
	var f := square_tower(-8.6, 3.6, -9.6, 2.4, 0, K, [], 4.0)
	crown(-8.6, 3.6, -9.6, 2.4, K, 1.0, [6, 6, 6, 6])
	# Central tower in two steps
	var g := square_tower(-6.0, 0.6, -8.6, -2.4, K, 23.0)
	crown(-6.0, 0.6, -8.6, -2.4, 23.0, 0.9, [4, 4, 4, 4])
	var h := square_tower(-4.9, -0.7, -7.8, -3.8, 23.0, 28.0)
	crown(-4.9, -0.7, -7.8, -3.8, 28.0, 0.9, [3, 3, 3, 3], [0, 1, 2, 3], 0.4)
	pennant(Vector3(-2.8, 28.1, -5.8), 6.5, 6.0)
	# Tall corner tower, front left
	var t := square_tower(-10.0, -6.0, -0.6, 3.6, 0, 21.6, [], 5.0)
	crown(-10.0, -6.0, -0.6, 3.6, 21.6, 0.9, [3, 3, 3, 3], [0, 1, 2, 3], 0.4)
	pennant(Vector3(-8.0, 21.7, 1.5), 6.0, 5.0)
	# Round turret at the right, square one at the back corner
	var c := Vector2(4.4, -7.2)
	round_tower(c, 2.5, 0.0, 20.4, sides(10, 6, 4))
	round_crown(c, 2.5, 20.4, sides(10, 6, 4))
	var q := square_tower(-10.0, -6.6, -10.6, -7.2, 0, 19.6, [0, 1], 5.0)
	if lod < 2:
		mason(q[0], K, 19.6, Color.WHITE)
		mason(q[1], K, 19.6, Color.WHITE)
	crown(-10.0, -6.6, -10.6, -7.2, 19.6, 0.9, [3, 3, 3, 3], [0, 1, 2, 3], 0.35)
	if lod == 2:
		return
	for i in 4:
		on_c(PAIR, g[i], g[i].len / 2, K + 2.3, 2.6)
		on_c(LANCET, h[i], h[i].len / 2, 24.2, 1.1)
		on_c(PAIR, t[i], 2.05, 17.6, 2.1)
	for y: float in [8.6]:
		for i in 4:
			course(f[i], y)
	# Front: gothic windows, banners, the door at the head of the stone stair
	on_c(GOTHIC, f[0], 5.6, 9.8, 4.0)
	on_c(GOTHIC, f[0], 9.8, 9.8, 4.0)
	on_c(PLANK_DOOR, f[0], 4.6, 4.0, 2.9)
	on_c(PAIR, f[0], 8.6, 4.6, 2.3)
	on_c(PAIR, f[0], 8.6, 1.2, 2.0)
	banner(CHEVRON_CLOTH, f[0], 7.7, 15.9, 1.55)
	banner(SUN_CLOTH, f[0], 11.6, 15.9, 1.5)
	banner(SUN_CLOTH, t[0], 1.0, 15.2, 1.4)
	banner(MOON_CLOTH, t[0], 3.0, 15.2, 1.4)
	for y: float in [4.4, 8.6]:
		on_c(LANCET, t[0], 2.05, y, 1.2)
		on_c(LANCET, t[3], 2.05, y, 1.2)
	banner(QUARTER_CLOTH, t[3], 2.05, 15.2, 1.5)
	# Right side, over the gatehouse's terrace
	on_c(GOTHIC, f[1], 3.0, 9.8, 4.0)
	on_c(GOTHIC, f[1], 7.0, 9.8, 3.6)
	banner(QUARTER_CLOTH, f[1], 0.8, 15.9, 1.4)
	banner(CHEVRON_CLOTH, f[1], 5.05, 15.9, 1.5)
	for k: Array in [[18.0, 6.0], [342.0, 12.0], [54.0, 15.8], [306.0, 9.0]]:
		on_cone(LANCET, c, Vector2(2.5, 2.5), sides(10, 6), k[0] if lod == 0 else 0.0, 1.1, k[1], k[1] + 2.6, "keep")
	# Back and left: high, with fewer openings
	on_c(GOTHIC, f[2], 3.6, 9.8, 3.6)
	on_c(GOTHIC, f[2], 7.2, 9.8, 3.6)
	banner(MOON_CLOTH, f[2], 5.4, 15.9, 1.5)
	for u: float in [3.6, 7.2]:
		on_c(LANCET, f[2], u, 4.6, 1.25)
	on_c(LANCET, q[2], 1.7, 13.4, 1.2)
	on_c(LANCET, q[2], 1.7, 6.4, 1.2)
	on_c(LANCET, q[3], 1.7, 13.4, 1.2)
	on_c(LANCET, q[3], 1.7, 6.4, 1.2)
	on_c(GOTHIC, f[3], 5.6, 9.8, 3.8)
	for u: float in [4.6, 6.8]:
		on_c(LANCET, f[3], u, 5.4, 1.2)
	stepped_pier(f[2], 5.4, 9.6, 1.3, 1.1)
	stepped_pier(f[3], 3.2, 9.6, 1.3, 1.1)
	stepped_pier(f[3], 8.2, 9.6, 1.3, 1.1)
	ivy(q[2], 0.8, 0.0, 10.5, 0.9, 7)
	ivy(f[2], 9.0, 0.0, 9.5, 1.0, 7)
	ivy(t[3], 3.2, 0.0, 9.0, 0.9, 7)
	spout(Vector3(3.6, K - 0.5, 2.4), Vector3(0.7, 0, 0.7))
	spout(Vector3(0.6, 22.5, -2.4), Vector3(0.7, 0, 0.7))
	spout(Vector3(-6.0, 22.5, -2.4), Vector3(-0.7, 0, 0.7))
	spout(Vector3(0.6, 22.5, -8.6), Vector3(0.7, 0, -0.7))


## Gatehouse in the right wall: an arch between two small turrets, steps, and a terrace that leads to the keep.
func _gatehouse() -> void:
	var y := 7.6
	var x := 10.2
	var f := room(3.6, x, -4.4, 3.6)
	for i: int in [0, 1, 2]:
		mason(f[i], 0, y, Color.WHITE)
	mason(f[3], 0, y + 0.9, Color.WHITE, 6.8)      # the corner that stands out before the keep
	crown(3.6, x, -4.4, 3.6, y, 0.9, [4, 4, 3, 0], [0, 1, 2], 0.4)
	for z: float in [-4.2, 3.4]:
		var t := square_tower(9.0, 11.2, z - 1.1, z + 1.1, 0, 9.4)
		crown(9.0, 11.2, z - 1.1, z + 1.1, 9.4, 0.8, [2, 2, 2, 2], [0, 1, 2, 3], 0.3)
		pennant(Vector3(10.1, 9.5, z), 4.6, 1.4 if z < 0 else 1.5)
		banner(MOON_CLOTH if z > 0 else SUN_CLOTH, t[1], 1.1, 7.8, 1.3)
	if lod == 2:
		return
	on_c(PORTCULLIS, f[1], 4.0, 0.7, 5.4, 0.1)
	var c := frame(Vector2(3.6, 2.4), Vector2(3.6, -9.6), Vector2(0, 0))
	on_c(PLANK_DOOR, c, 3.2, y + 0.1, 2.0, 0.1)
	on_c(PLANK_DOOR, f[0], 3.0, 0.0, 2.7)
	# Steps before the gate
	for i in 3 if lod == 0 else 1:
		var o := 0.5 * i if lod == 0 else 0.5
		block("plain", x, x + 0.65 + o, ROOT, 0.75 - 0.25 * i, -3.0, 2.2, LIME_T.darkened(0.03 + 0.04 * i), LIME_T.lightened(0.15))
	if lod == 0:
		crate(5.0, -3.3, y + 0.1, 0.6)
		barrel(Vector3(8.0, y + 0.1, -3.4), 0.5, 1.4)


func _corner(x0: float, x1: float, z0: float, z1: float, show: Array, cells: Array) -> void:
	var f := square_tower(x0, x1, z0, z1, 0, 7.4)
	crown(x0, x1, z0, z1, 7.4, 0.8, [3, 3, 3, 3], [0, 1, 2, 3], 0.35)
	if lod < 2:
		for k in 2:
			var i: int = show[k]
			banner(cells[k], f[i], (x1 - x0) / 2, 6.3, 1.4)
			stepped_pier(f[i], 0.6, 3.6, 1.0, 0.65)
			stepped_pier(f[i], f[i].len - 0.6, 3.6, 1.0, 0.65)


func _curtain() -> void:
	_corner(7.2, O, 7.2, O, [0, 1], [CHEVRON_CLOTH, SUN_CLOTH])
	_corner(-O, -7.4, 7.4, O, [0, 3], [QUARTER_CLOTH, CHEVRON_CLOTH])
	_corner(7.4, O, -O, -7.4, [1, 2], [QUARTER_CLOTH, SUN_CLOTH])
	var d := O - 0.3
	var a := curtain(Vector2(-7.4, d), Vector2(7.2, d), H, 9)
	curtain(Vector2(d, 7.2), Vector2(d, 4.5), H, 2)
	curtain(Vector2(d, -5.3), Vector2(d, -7.4), H, 2)
	var b_ := curtain(Vector2(7.4, -d), Vector2(-6.6, -d), H, 9, 0.9)
	var c := curtain(Vector2(-d, -7.2), Vector2(-d, 7.4), H, 9, 0.9)
	if lod == 2:
		return
	banner(SUN_CLOTH, a, 3.4, 5.1, 1.35, 0.4)
	banner(CHEVRON_CLOTH, a, 7.3, 5.1, 1.35, 0.4)
	banner(STRIPE_CLOTH, a, 11.2, 5.1, 1.35, 0.4)
	for u: float in [1.4, 5.3, 9.3, 13.2]:
		on_c(LANCET, a, u, 1.4, 1.05)
	on_c(PLANK_DOOR, b_, 4.4, 0.0, 2.5, 0.08)
	for u: float in [1.6, 8.4, 11.8]:
		on_c(LANCET, b_, u, 1.6, 1.1)
	for u: float in [2.0, 7.3, 12.6]:
		on_c(LANCET, c, u, 1.6, 1.1)
	stepped_pier(b_, 7.0, 4.2, 1.1, 0.7)
	stepped_pier(c, 4.6, 4.2, 1.1, 0.7)
	stepped_pier(c, 10.0, 4.2, 1.1, 0.7)
	ivy(b_, 10.0, 0.0, 4.6, 0.8, 7)
	ivy(c, 1.0, 0.0, 4.6, 0.8, 7)
	ivy(a, 13.6, 0.0, 4.0, 0.6, 7)


func _yard() -> void:
	# Stone stair along the keep's front up to its door
	var f := frame(Vector2(-6.0, 2.4), Vector2(3.6, 2.4), Vector2(0, 0))
	wall_steps(f, 3.6, 8.6, 4.0, 1.9, 3.4)
	well(-1.6, 7.0)
	barrel(Vector3(5.8, 0.05, 8.6), 0.6, 1.7)
	barrel(Vector3(4.6, 0.05, 8.9), 0.5, 1.5)
	if lod == 0:
		crate(-5.8, 8.6, 0.05, 0.7)
