extends Control
class_name SimpleJoystick
## Простой плавающий джойстик в левой части экрана.
## Касание → центр под пальцем. Движение → вектор направления. Отпустил → стоп.

signal move_vector_changed(v: Vector2)

const BASE_RADIUS := 40.0
const KNOB_RADIUS := 14.0
const ZONE_LEFT_FRACTION := 0.42
const ZONE_TOP_FRACTION := 0.85
const DEADZONE := 0.12

var _touch_id: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob_pos: Vector2 = Vector2.ZERO
var _active: bool = false

func _ready() -> void:
	anchor_left = 0.0; anchor_right = 1.0
	anchor_top = 0.0; anchor_bottom = 1.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)

func _in_zone(pos: Vector2) -> bool:
	var v := get_viewport_rect().size
	return pos.x <= v.x * ZONE_LEFT_FRACTION and pos.y <= v.y * ZONE_TOP_FRACTION

func _handle_touch(ev: InputEventScreenTouch) -> void:
	if ev.pressed and not _active and _in_zone(ev.position):
		_touch_id = ev.index
		_origin = ev.position
		_knob_pos = ev.position
		_active = true
		queue_redraw()
	elif not ev.pressed and ev.index == _touch_id:
		_reset()

func _handle_drag(ev: InputEventScreenDrag) -> void:
	if ev.index != _touch_id or not _active:
		return
	var offset := ev.position - _origin
	var max_r := BASE_RADIUS - KNOB_RADIUS * 0.5
	if offset.length() > max_r:
		offset = offset.normalized() * max_r
	_knob_pos = _origin + offset
	var mv := offset / max_r
	if mv.length() < DEADZONE:
		mv = Vector2.ZERO
	move_vector_changed.emit(mv)
	queue_redraw()

func _reset() -> void:
	_active = false
	_touch_id = -1
	move_vector_changed.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	if not _active:
		return
	draw_circle(_origin, BASE_RADIUS, Color(0.176, 0.129, 0.259, 0.35))
	draw_arc(_origin, BASE_RADIUS - 1.0, 0.0, TAU, 32,
		Color(0.267, 0.208, 0.357, 0.85), 1.5, true)
	draw_circle(_knob_pos, KNOB_RADIUS, Color(0.878, 0.749, 0.502, 0.9))
	draw_arc(_knob_pos, KNOB_RADIUS - 1.0, 0.0, TAU, 20,
		Color(0.267, 0.208, 0.357, 0.9), 1.0, true)
