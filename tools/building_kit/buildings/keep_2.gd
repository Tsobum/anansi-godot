extends KeepParts
## Fortress: a paved yard inside a curtain wall with three small towers, two ranges along the back and a tall square tower where they meet.

const O := 11.3          # outside of the walls
const H := 5.4           # walk of the curtain wall


func layout() -> void:
	begin_keeps()
	pave(-O + 1, O - 1, -O + 1, O - 1, 0.06)
	_tower()
	_ranges()
	_curtain()
	if lod < 2:
		_yard()


func _tower() -> void:
	var f := square_tower(-O, -5.2, -O, -5.2, 0, 19.0, [], 2.0)
	crown(-O, -5.2, -O, -5.2, 19.0, 1.0, [4, 4, 4, 4])
	pennant(Vector3(-8.2, 19.1, -8.2), 8.0, 6.0)
	for i in 4:
		on_c(PAIR, f[i], 3.05, 14.2, 2.6)
		if i > 1:
			stepped_pier(f[i], 0.8 if i == 3 else f[i].len - 0.8, 8.0, 1.3, 0.65)
			on_c(LANCET, f[i], 3.05, 9.4, 1.3)
			on_c(LANCET, f[i], 3.05, 3.4, 1.3)
			course(f[i], 7.6)
		else:
			on_c(LANCET, f[i], 3.6, 10.6, 1.2)
	ivy(f[2], 1.6, 0.0, 10.0, 1.1, 7)
	ivy(f[3], 4.6, 0.0, 8.0, 1.0, 7)


func _ranges() -> void:
	# Along the back: hall and end block
	var t := 9.6
	var a := room(-5.2, 3.0, -O, -5.8)
	var b_ := room(3.0, 8.4, -O, -5.0)
	mason(a[0], 0, t, Color.WHITE)
	mason(a[2], 0, t, Color.WHITE)
	crown(-5.2, 3.0, -O, -5.8, t, 0.9, [5, 0, 5, 0], [0, 2])
	for i: int in [0, 1, 2]:
		mason(b_[i], 0, 12.0, Color.WHITE)
		quoin(b_[i], 0, 11.0)
	mason(b_[3], t, 12.0, Color.WHITE)
	mason(b_[3], 0, t, Color.WHITE, 5.5)      # it stands a little further out than the hall
	crown(3.0, 8.4, -O, -5.0, 12.0, 0.9, [4, 4, 4, 4])
	# Along the left side
	var c := room(-O, -5.8, -5.2, 3.0)
	var d := room(-O, -5.0, 3.0, 8.4)
	mason(c[1], 0, t, Color.WHITE)
	mason(c[3], 0, t, Color.WHITE)
	crown(-O, -5.8, -5.2, 3.0, t, 0.9, [0, 5, 0, 5], [1, 3])
	for i: int in [0, 1, 3]:
		mason(d[i], 0, 12.0, Color.WHITE)
		quoin(d[i], 0, 11.0)
	mason(d[2], t, 12.0, Color.WHITE)
	mason(d[2], 0, t, Color.WHITE, 0.0, 0.8)
	crown(-O, -5.0, 3.0, 8.4, 12.0, 0.9, [4, 4, 4, 4])
	if lod == 2:
		return
	# Yard side
	on_c(PLANK_DOOR, a[0], 2.2, 0.0, 2.8)
	on_c(PAIR, a[0], 5.6, 1.4, 2.4)
	for u: float in [2.2, 5.8]:
		on_c(PAIR, a[0], u, 5.3, 2.4)
	on_c(GOTHIC, b_[0], 2.7, 4.6, 3.5)
	on_c(PLANK_DOOR, b_[0], 2.7, 0.0, 2.8)
	on_c(PLANK_DOOR, c[1], 6.0, 0.0, 2.8)
	on_c(PAIR, c[1], 2.4, 1.4, 2.4)
	for u: float in [2.4, 6.0]:
		on_c(PAIR, c[1], u, 5.3, 2.4)
	on_c(GOTHIC, d[1], 2.7, 4.6, 3.5)
	banner(CHEVRON_CLOTH, b_[1], 3.1, 10.6, 1.5)
	banner(SUN_CLOTH, d[0], 3.1, 10.6, 1.5)
	# Outside: plain high walls
	for u: float in [1.6, 4.1, 6.6]:
		on_c(LANCET, a[2], u, 5.4, 1.25)
		on_c(LANCET, c[3], u, 5.4, 1.25)
	on_c(LANCET, a[2], 2.8, 1.6, 1.25)
	on_c(LANCET, c[3], 5.4, 1.6, 1.25)
	on_c(PAIR, b_[2], 2.7, 7.4, 2.4)
	on_c(PAIR, d[3], 2.7, 7.4, 2.4)
	on_c(LANCET, b_[2], 2.7, 2.8, 1.25)
	on_c(LANCET, d[3], 2.7, 2.8, 1.25)
	on_c(LANCET, b_[1], 3.1, 2.0, 1.25)
	stepped_pier(b_[2], 0.7, 6.4, 1.2, 0.65)
	stepped_pier(b_[2], 4.7, 6.4, 1.2, 0.65)
	stepped_pier(d[3], 0.7, 6.4, 1.2, 0.65)
	stepped_pier(d[3], 4.7, 6.4, 1.2, 0.65)
	stepped_pier(a[2], 5.3, 5.2, 1.2, 0.65)
	stepped_pier(c[3], 2.9, 5.2, 1.2, 0.65)
	ivy(a[2], 7.2, 0.0, 7.4, 0.9, 7)
	ivy(c[3], 1.0, 0.0, 7.0, 0.9, 7)


func _corner(x0: float, x1: float, z0: float, z1: float, show: Array) -> void:
	var f := square_tower(x0, x1, z0, z1, 0, 7.2)
	crown(x0, x1, z0, z1, 7.2, 0.8, [3, 3, 3, 3], [0, 1, 2, 3], 0.35)
	if lod < 2:
		for i: int in show:
			on_c(LANCET, f[i], (x1 - x0) / 2, 2.4, 1.15)
			stepped_pier(f[i], 0.6, 3.6, 1.0, 0.65)
			stepped_pier(f[i], f[i].len - 0.6, 3.6, 1.0, 0.65)


func _curtain() -> void:
	_corner(7.2, O, 7.2, O, [0, 1])
	_corner(-O, -7.4, 7.4, O, [0, 3])
	_corner(7.4, O, -O, -7.4, [1, 2])
	var a := curtain(Vector2(-7.4, O - 0.3), Vector2(7.2, O - 0.3), H, 9)
	var b_ := curtain(Vector2(O - 0.3, 7.2), Vector2(O - 0.3, -7.4), H, 9)
	if lod == 2:
		return
	# A gate in the front wall, and a door in the right one
	on_c(PORTCULLIS, a, 7.3, 0.0, 4.0, 0.08)
	on_c(PORTCULLIS, {"o": P(a, a.len, 0, -1.3), "u": -a.u, "n": -a.n, "len": a.len}, 7.3, 0.0, 4.0, 0.08)
	on_c(PLANK_DOOR, b_, 7.3, 0.0, 2.6, 0.08)
	for u: float in [2.0, 12.6]:
		on_c(LANCET, a, u, 1.6, 1.1)
		on_c(LANCET, b_, u, 1.6, 1.1)
	for u: float in [4.2, 10.4]:
		stepped_pier(a, u, 4.0, 1.1, 0.8)
		stepped_pier(b_, u, 4.0, 1.1, 0.8)
	ivy(a, 13.4, 0.0, 4.6, 0.8, 7)
	ivy(b_, 1.0, 0.0, 4.4, 0.8, 7)


func _yard() -> void:
	well(1.4, 2.2)
	at_place(5.6, 5.2, 200, func() -> void: small_cart(STRAW))
	wall_steps(frame(Vector2(9.7, 7.0), Vector2(9.7, -7.0), Vector2(20, 0)), 9.0, 3.6, H, 1.5, 1.6)
	if lod == 0:
		crate(-3.6, -4.4, 0.05, 0.7)
		crate(-3.8, 8.4, 0.05, 0.7)
		stone_bench(3.4, 6.6, -4.2, -3.4)
	barrel(Vector3(-4.0, 0.05, 1.4), 0.62, 1.7)
	barrel(Vector3(-4.1, 0.05, 0.0), 0.5, 1.5)
	barrel(Vector3(-2.2, 0.05, -4.9), 0.55, 1.6)
