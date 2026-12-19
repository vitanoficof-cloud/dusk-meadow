extends Control
class_name SimpleButton
## Круглая кнопка. Тап → emits signal.

signal pressed

var _label: String = "A"
var _color: Color = Color8(0xe8, 0x60, 0x5a)
var _pressed_color: Color = Color8(0xc0, 0x40, 0x38)
var _radius: float = 40.0
var _center: Vector2 = Vector2.ZERO
var _pressed: bool = false

func _ready() -> void:
	anchor_left = 1.0; anchor_right = 1.0
	anchor_top = 1.0; anchor_bottom = 1.0
	var vp := get_viewport_rect().size
	_center = Vector2(vp.x - 56.0, vp.y - 56.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var ev: InputEventScreenTouch = event
		var d: float = ev.position.distance_to(_center)
		if d <= _radius:
			if ev.pressed:
				_pressed = true
				queue_redraw()
			elif _pressed:
				_pressed = false
				queue_redraw()
				pressed.emit()

func _draw() -> void:
	var col := _pressed_color if _pressed else _color
	draw_circle(_center, _radius, col)
	draw_arc(_center, _radius - 1.0, 0.0, TAU, 24,
		Color(0.176, 0.129, 0.259), 2.0, true)
	var font := ThemeDB.fallback_font
	draw_string(font, _center + Vector2(-6, 6), _label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1))
