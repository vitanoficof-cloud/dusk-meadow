extends Node2D

var _map: SimpleMap = null
var _player: Player = null
var _joystick: SimpleJoystick = null
var _button_a: SimpleButton = null
var _hud: Label = null
var _hud_layer: CanvasLayer = null
var _ui_layer: CanvasLayer = null

func _ready() -> void:
	if not GameState.in_game:
		GameState.new_game(0, {"skin": 0, "hair": 0, "outfit": 0, "hat": -1}, "Фермер")
	_build_world()
	_build_ui()
	_build_hud()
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

	# Камера — сразу дочерняя к игроку
    var cam := Camera2D.new()
    cam.name = "Camera"
    cam.zoom = Vector2(2, 2)
    cam.position_smoothing_enabled = true
    cam.position_smoothing_speed = 8.0
    _player.add_child(cam)
	# Камера — дочерняя к игроку, чтобы следовать за ним
	_player.add_child(cam)
	var r := _map.world_rect()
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
	# Обновляем HUD раз в 0.5 сек (не каждый кадр — экономнее)
	var t := Timer.new()
	t.wait_time = 0.5
	t.timeout.connect(_update_hud)
	t.autostart = true
	add_child(t)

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
	# Пока просто «эмитим событие действия» — эффекта нет, но сигнал идёт
	var cell := Vector2i(floor(_player.position / 16.0))
	EventBus.emit_signal("tool_used", Inventory.selected_slot().get("id", &""), cell)
	EventBus.emit_signal("sfx_requested", &"tap", 1.0)

func _on_tool_used(_tool_id: StringName, _cell: Vector2i) -> void:
	# В этом этапе эффекта нет — просто placeholder
	pass
