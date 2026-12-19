extends CanvasModulate
class_name DayNightController
## Тонировка сцены по времени суток. 4 схемы + плавные переходы.

const DAWN_COLOR   := Color(1.00, 0.82, 0.72)
const DAY_COLOR    := Color(1.00, 0.96, 0.85)
const SUNSET_COLOR := Color(1.00, 0.68, 0.52)
const NIGHT_COLOR  := Color(0.50, 0.42, 0.65)

func _ready() -> void:
	color = DAY_COLOR
	EventBus.time_tick.connect(_on_time_tick)
	_apply_now()

func _apply_now() -> void:
	color = _compute_color()

func _on_time_tick(_day: int, _hour: int, _minute: int) -> void:
	color = _compute_color()

func _compute_color() -> Color:
	var h: float = float(TimeSystem.hour) + float(TimeSystem.minute) / 60.0
	if h >= 5.0 and h < 6.0:
		return NIGHT_COLOR.lerp(DAWN_COLOR, h - 5.0)
	elif h >= 6.0 and h < 7.0:
		return DAWN_COLOR
	elif h >= 7.0 and h < 8.0:
		return DAWN_COLOR.lerp(DAY_COLOR, h - 7.0)
	elif h >= 8.0 and h < 17.0:
		return DAY_COLOR
	elif h >= 17.0 and h < 18.0:
		return DAY_COLOR.lerp(SUNSET_COLOR, h - 17.0)
	elif h >= 18.0 and h < 19.0:
		return SUNSET_COLOR
	elif h >= 19.0 and h < 20.0:
		return SUNSET_COLOR.lerp(NIGHT_COLOR, h - 19.0)
	return NIGHT_COLOR
