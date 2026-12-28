class_name CameraRig
extends Camera3D
## Realm view down to following one hero. Mouse (wheel, drag, right-drag to turn), WASD/QE, and touch (drag, pinch, twist).

const NEAR_D := 10.0 ## closer than this the pixel sprites turn blocky
const FAR_D := 125.0
const TWIST := 0.14 ## radians two fingers must turn before the view turns with them, so a pinch only zooms

var focus := Vector3(50, 0, 50)
var distance := 42.0
var yaw := PI * 0.25
var limit := 100.0
var nearest := NEAR_D
var farthest := FAR_D
var gesture := false ## two fingers were down since the last first touch: letting go is not a tap

var _want := 42.0
var _touches := {}
var _turned := 0.0
var _goal := Vector3.INF
var _goal_yaw := INF

func _ready() -> void:
	fov = 40.0
	near = 0.3
	far = 400.0

func zoom_to(d: float, now := false) -> void:
	_want = clampf(d, nearest, farthest)
	if now:
		distance = _want

## Glides there instead of jumping. Any hand on the camera ends it.
func go_to(p: Vector3) -> void:
	_goal = p

func face(to_yaw: float) -> void:
	_goal_yaw = yaw + wrapf(to_yaw - yaw, -PI, PI)

func _process(delta: float) -> void:
	var move := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	move += Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	if move != Vector2.ZERO:
		pan(move.limit_length() * distance * 0.9 * delta)
	var turn := float(Input.is_key_pressed(KEY_Q)) - float(Input.is_key_pressed(KEY_E))
	if turn != 0.0:
		_goal_yaw = INF
		yaw += turn * delta * 1.5
	var ease_ := 1.0 - exp(-8.0 * delta)
	if _goal != Vector3.INF:
		focus = focus.lerp(_goal, ease_)
		if focus.distance_to(_goal) < 0.03:
			_goal = Vector3.INF
	if _goal_yaw != INF:
		yaw = lerpf(yaw, _goal_yaw, ease_)
		if absf(yaw - _goal_yaw) < 0.003:
			_goal_yaw = INF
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
	_goal = Vector3.INF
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
			_goal_yaw = INF
			yaw -= e.relative.x * 0.006
		elif e.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE):
			pan(-e.relative * px)
	elif e is InputEventScreenTouch:
		_touch(e)
	elif e is InputEventScreenDrag:
		_drag(e, px)

func _touch(e: InputEventScreenTouch) -> void:
	if not e.pressed:
		_touches.erase(e.index)
		return
	if e.index == 0 or _touches.is_empty(): # a fresh touch; forget fingers whose lift the browser never told us about
		_touches.clear()
		gesture = false
	_touches[e.index] = e.position
	if _touches.size() >= 2:
		gesture = true
		_turned = 0.0

## One finger moves the map, two zoom, turn and move it. After a pinch the last finger does nothing until it is lifted too:
## it never leaves at the same moment as the other, and used to drag the map away.
func _drag(e: InputEventScreenDrag, px: float) -> void:
	if not _touches.has(e.index):
		return
	if _touches.size() == 1:
		if not gesture:
			pan(-e.relative * px)
		_touches[e.index] = e.position
		return
	var other := Vector2.ZERO
	for k: int in _touches:
		if k != e.index:
			other = _touches[k]
	var old: Vector2 = _touches[e.index]
	_touches[e.index] = e.position
	var was := old - other
	var now := e.position - other
	if was.length() < 8.0 or now.length() < 8.0:
		return
	zoom_to(distance * was.length() / now.length(), true) # with the fingers, so nothing glides on after they leave
	pan(-(e.position - old) * 0.5 * px)
	var by := was.angle_to(now)
	var before := absf(_turned) > TWIST
	_turned += by
	if before:
		_goal_yaw = INF
		yaw += by
