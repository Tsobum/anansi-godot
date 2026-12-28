class_name CameraRig
extends Camera3D
## Realm view down to following one hero. Mouse (wheel, drag, right-drag to turn), WASD/QE, and touch (drag, pinch).

const NEAR_D := 10.0 ## closer than this the pixel sprites turn blocky
const FAR_D := 125.0

var focus := Vector3(50, 0, 50)
var distance := 42.0
var yaw := PI * 0.25
var limit := 100.0
var nearest := NEAR_D
var farthest := FAR_D

var _want := 42.0
var _touches := {}

func _ready() -> void:
	fov = 40.0
	near = 0.3
	far = 400.0

func zoom_to(d: float, now := false) -> void:
	_want = clampf(d, nearest, farthest)
	if now:
		distance = _want

func _process(delta: float) -> void:
	var move := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	move += Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	if move != Vector2.ZERO:
		pan(move.limit_length() * distance * 0.9 * delta)
	yaw += (float(Input.is_key_pressed(KEY_Q)) - float(Input.is_key_pressed(KEY_E))) * delta * 1.5
	distance = lerpf(distance, _want, 1.0 - exp(-10.0 * delta))
	place()

func place() -> void:
	# low behind a hero, high over the realm
	var far_ness := smoothstep(NEAR_D, 70.0, distance)
	var pitch := deg_to_rad(lerpf(24.0, 58.0, far_ness))
	var back := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var look := focus + Vector3(0, 0.8 * (1.0 - far_ness), 0)
	look_at_from_position(look + back * distance, look)

func pan(d: Vector2) -> void:
	var v := d.rotated(-yaw)
	focus.x = clampf(focus.x + v.x, 0, limit)
	focus.z = clampf(focus.z + v.y, 0, limit)

func _unhandled_input(e: InputEvent) -> void:
	var px := distance * 0.75 / get_viewport().get_visible_rect().size.y
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_to(_want / 1.15)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_to(_want * 1.15)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			yaw -= e.relative.x * 0.006
		elif e.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE):
			pan(-e.relative * px)
	elif e is InputEventScreenTouch:
		if e.pressed:
			_touches[e.index] = e.position
		else:
			_touches.erase(e.index)
	elif e is InputEventScreenDrag:
		if _touches.size() >= 2:
			var other: Vector2 = Vector2.ZERO
			for k: int in _touches:
				if k != e.index:
					other = _touches[k]
			var was: Vector2 = _touches.get(e.index, e.position) - other
			var now: Vector2 = e.position - other
			zoom_to(_want * was.length() / maxf(now.length(), 1.0))
			yaw += was.angle_to(now)
		else:
			pan(-e.relative * px)
		_touches[e.index] = e.position
