extends Node2D

var _map: SimpleMap = null
var _player: Player = null
var _joystick: SimpleJoystick = null
var _button_a: SimpleButton = null
var _hud: Label = null
var _hud_layer: CanvasLayer = null
var _ui_layer: CanvasLayer = null
var _daynight: DayNightController = null
var _weather: WeatherSystem = null

func _ready() -> void:
	if not GameState.in_game:
		GameState.new_game(0, {"skin": 0, "hair": 0, "outfit": 0, "hat": -1}, "Фермер")
	_build_world()
	_build_ui()
	_build_hud()
	_build_daynight()
	_build_weather()
	_add_demo_lantern()
	_wire()

func _build_world() -> void:
	_map = SimpleMap.new()
	_map.name = "Map"
	add_child(_map)
	_map.load_map("res://data/maps/farm.json")

	_player = Player.new()
	_player.name = "Player"
	add_child(_player)
	_player.position = Vector2(20 * 16 + 8, 20 * 16 + 8)
	_player.set_bounds(_map.world_rect())

	# Камера — дочерняя к игроку
	var cam := Camera2D.new()
	cam.name = "Camera"
	cam.zoom = Vector2(2, 2)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	_player.add_child(cam)
	var r: Rect2 = _map.world_rect()
	cam.limit_left = int(r.position.x)
	cam.limit_top = int(r.position.y)
	cam.limit_right = int(r.end.x)
	cam.limit_bottom = int(r.end.y)
	cam.reset_smoothing()

func _build_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 2
	add_child(_ui_layer)

	_joystick = SimpleJoystick.new()
	_joystick.name = "Joystick"
	_ui_layer.add_child(_joystick)

	_button_a = SimpleButton.new()
	_button_a.name = "ButtonA"
	_ui_layer.add_child(_button_a)

func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 3
	add_child(_hud_layer)
	_hud = Label.new()
	_hud.add_theme_font_size_override("font_size", 10)
	_hud.add_theme_color_override("font_color", Color(1.0, 0.957, 0.816))
	_hud.position = Vector2(4, 4)
	_hud_layer.add_child(_hud)
	_update_hud()
	var t := Timer.new()
	t.wait_time = 0.5
	t.timeout.connect(_update_hud)
	t.autostart = true
	add_child(t)

func _build_daynight() -> void:
	_daynight = DayNightController.new()
	_daynight.name = "DayNight"
	add_child(_daynight)

func _build_weather() -> void:
	_weather = WeatherSystem.new()
	_weather.name = "Weather"
	add_child(_weather)

func _add_demo_lantern() -> void:
	var lantern := Node2D.new()
	lantern.name = "Lantern"
	lantern.position = Vector2(15 * 16 + 8, 9 * 16 + 8)
	lantern.z_index = 3
	var s := Sprite2D.new()
	s.texture = _make_lantern_tex()
	s.offset = Vector2(0, -8)
	lantern.add_child(s)
	var light := PointLight2D.new()
	light.texture = _make_light_tex()
	light.texture_scale = 4.0
	light.color = Color(1.0, 0.95, 0.72)
	light.energy = 0.85
	light.blend_mode = Light2D.BLEND_MODE_ADD
	lantern.add_child(light)
	add_child(lantern)

func _make_lantern_tex() -> Texture2D:
	var img := Image.create(16, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Столб
	for y in range(8, 30):
		for x in range(7, 9):
			img.set_pixel(x, y, Color8(0x5c, 0x3a, 0x3a))
	# Фонарь
	for y in range(2, 8):
		for x in range(4, 12):
			img.set_pixel(x, y, Color8(0x3a, 0x24, 0x30))
	for y in range(3, 7):
		for x in range(5, 11):
			img.set_pixel(x, y, Color8(0xf6, 0xd8, 0x60))
	img.set_pixel(7, 4, Color8(0xff, 0xf4, 0xd0))
	img.set_pixel(8, 5, Color8(0xff, 0xf4, 0xd0))
	return ImageTexture.create_from_image(img)

func _make_light_tex() -> Texture2D:
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) * 0.5
	var r := size * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c) / r
			var level := int(clampf(1.0 - d, 0.0, 1.0) * 4.0) / 4.0
			img.set_pixel(x, y, Color(1.0, 0.95, 0.72, level))
	return ImageTexture.create_from_image(img)

func _update_hud() -> void:
	if _hud == null:
		return
	_hud.text = "%02d:%02d  Д%d  %d G  ⚡%d" % [
		TimeSystem.hour, TimeSystem.minute, TimeSystem.day,
		GameState.money, GameState.energy,
	]

func _wire() -> void:
	_joystick.move_vector_changed.connect(_on_move)
	_button_a.pressed.connect(_on_action_a)
	EventBus.tool_used.connect(_on_tool_used)

func _on_move(v: Vector2) -> void:
	if _player != null:
		_player.set_move_vector(v)

func _on_action_a() -> void:
	if _player == null:
		return
	var cell := Vector2i(floor(_player.position / 16.0))
	EventBus.emit_signal("tool_used", Inventory.selected_slot().get("id", &""), cell)
	EventBus.emit_signal("sfx_requested", &"tap", 1.0)

func _on_tool_used(_tool_id: StringName, _cell: Vector2i) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				TimeSystem.weather = TimeSystem.Weather.SUNNY
				EventBus.emit_signal("weather_changed", &"sunny")
			KEY_2:
				TimeSystem.weather = TimeSystem.Weather.RAIN
				EventBus.emit_signal("weather_changed", &"rain")
			KEY_3:
				TimeSystem.weather = TimeSystem.Weather.STORM
				EventBus.emit_signal("weather_changed", &"storm")
			KEY_4:
				TimeSystem.weather = TimeSystem.Weather.SNOW
				EventBus.emit_signal("weather_changed", &"snow")
			KEY_5:
				TimeSystem.weather = TimeSystem.Weather.WIND
				EventBus.emit_signal("weather_changed", &"wind")
			KEY_T:
				TimeSystem.sleep_and_advance()
