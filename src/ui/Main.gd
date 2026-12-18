extends Node2D

func _ready() -> void:
	var y := 20.0
	_add_line("Dusk Meadow — этап 2: автозагрузки", y); y += 24
	_add_line("", y); y += 16

	# Проверяем что все 8 автозагрузок реально загружены
	var names := ["EventBus", "Loc", "GameState", "TimeSystem",
		"Inventory", "SaveSystem", "AudioBus", "Settings"]
	var ok_count := 0
	for n in names:
		var node := get_node_or_null("/root/" + n)
		var status := "OK" if node != null else "НЕТ"
		if node != null: ok_count += 1
		_add_line("%s: %s" % [n, status], y); y += 14

	y += 8
	_add_line("Загружено: %d / 8" % ok_count, y); y += 20

	# Показываем что автозагрузки работают
	var slot_count := Inventory.slots.size()
	_add_line("Инвентарь: %d слотов" % slot_count, y); y += 14
	_add_line("Деньги: %d G" % GameState.money, y); y += 14
	_add_line("Время: %02d:%02d (день %d)" % [TimeSystem.hour, TimeSystem.minute, TimeSystem.day], y); y += 14
	_add_line("Godot: %s" % Engine.get_version_info()["string"], y); y += 14

	# Тест: кладём 3 предмета и показываем
	Inventory.add_item(&"seed_turnip", 5)
	Inventory.add_item(&"tool_hoe_wood", 1)
	Inventory.add_item(&"mat_wood", 10)
	y += 8
	_add_line("Тест инвентаря:", y); y += 14
	for i in 3:
		var s: Dictionary = Inventory.slots[i]
		if s["id"] != &"":
			_add_line("  [%d] %s × %d" % [i, String(s["id"]), int(s["qty"])], y); y += 14

	# Тест сохранения
	if SaveSystem.save_game(0):
		y += 8
		_add_line("Сохранено в слот 0 ✓", y); y += 14

func _add_line(text: String, y: float) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(1.0, 0.957, 0.816))
	label.position = Vector2(12, y)
	add_child(label)
