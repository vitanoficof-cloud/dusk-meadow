extends CanvasLayer
class_name WeatherSystem
## Дождь/снег как частицы. Слой 1 (между миром и UI).
## Также запускает гром при грозе.

var _rain: CPUParticles2D = null
var _snow: CPUParticles2D = null
var _thunder_timer: float = 0.0
var _thunder_active: bool = false

func _ready() -> void:
	layer = 1
	var vp: Vector2 = Vector2(get_viewport().size)
	_rain = _create_rain(vp)
	_snow = _create_snow(vp)
	add_child(_rain)
	add_child(_snow)
	EventBus.weather_changed.connect(_on_weather_changed)
	_on_weather_changed(TimeSystem.weather_name(TimeSystem.weather))

func _process(delta: float) -> void:
	if not _thunder_active:
		return
	_thunder_timer -= delta
	if _thunder_timer <= 0.0:
		_thunder_timer = randf_range(15.0, 40.0)
		EventBus.emit_signal("sfx_requested", &"thunder", randf_range(0.9, 1.1))

func _create_rain(vp: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Rain"
	p.emitting = false
	p.amount = 160
	p.lifetime = 0.85
	p.preprocess = 0.85
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x * 0.5 + 30.0, 2.0)
	p.direction = Vector2(0.15, 1.0)
	p.spread = 4.0
	p.gravity = Vector2(0.0, 520.0)
	p.initial_velocity_min = 240.0
	p.initial_velocity_max = 320.0
	p.scale_amount_min = 0.85
	p.scale_amount_max = 1.25
	p.texture = _make_line_tex()
	p.position = Vector2(vp.x * 0.5, -8.0)
	return p

func _create_snow(vp: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Snow"
	p.emitting = false
	p.amount = 90
	p.lifetime = 4.5
	p.preprocess = 4.5
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x * 0.5 + 30.0, 2.0)
	p.direction = Vector2(0.1, 1.0)
	p.spread = 25.0
	p.gravity = Vector2(0.0, 14.0)
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 28.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	p.texture = _make_dot_tex()
	p.position = Vector2(vp.x * 0.5, -8.0)
	return p

func _make_line_tex() -> Texture2D:
	var img := Image.create(2, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 6:
		for x in 2:
			img.set_pixel(x, y, Color(0.784, 0.875, 0.875, 0.85))
	return ImageTexture.create_from_image(img)

func _make_dot_tex() -> Texture2D:
	var img := Image.create(3, 3, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.set_pixel(1, 1, Color(1.0, 0.957, 0.816, 0.95))
	img.set_pixel(0, 1, Color(1.0, 0.957, 0.816, 0.7))
	img.set_pixel(1, 0, Color(1.0, 0.957, 0.816, 0.7))
	img.set_pixel(1, 2, Color(1.0, 0.957, 0.816, 0.7))
	img.set_pixel(2, 1, Color(1.0, 0.957, 0.816, 0.7))
	return ImageTexture.create_from_image(img)

func _on_weather_changed(name: StringName) -> void:
	if _rain == null:
		return
	_rain.emitting = (name == &"rain" or name == &"storm")
	_snow.emitting = (name == &"snow")
	_thunder_active = (name == &"storm")
	_thunder_timer = randf_range(15.0, 40.0)
