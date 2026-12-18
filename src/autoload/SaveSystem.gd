extends Node
## Сохранение в JSON. 3 слота.

const SAVE_VERSION := 1
const SLOTS := 3

func _slot_path(slot: int) -> String:
	return "user://save_%d.json" % slot

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))

func save_game(slot: int) -> bool:
	var payload := {
		"version": SAVE_VERSION,
		"saved_at": Time.get_unix_time_from_system(),
		"game_state": GameState.to_dict(),
		"time": TimeSystem.to_dict(),
		"inventory": Inventory.to_dict(),
		"map_crops": GameState.map_crops,
		"map_resources": GameState.map_resources,
		"map_soil": GameState.map_soil,
		"machines": GameState.machines,
		"tool_upgrades": GameState.tool_upgrades,
		"animals": GameState.animals,
		"animal_products": GameState.animal_products,
		"current_floor": GameState.current_floor,
	}
	var f := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if f == null:
		push_error("Не могу записать save_%d.json" % slot)
		return false
	f.store_string(JSON.stringify(payload, "  "))
	EventBus.emit_signal("game_saved", slot)
	return true

func load_game(slot: int) -> bool:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed
	GameState.from_dict(d.get("game_state", {}))
	TimeSystem.from_dict(d.get("time", {}))
	Inventory.from_dict(d.get("inventory", {}))
	GameState.map_crops = d.get("map_crops", {})
	GameState.map_resources = d.get("map_resources", {})
	GameState.map_soil = d.get("map_soil", {})
	GameState.machines = d.get("machines", {})
	GameState.tool_upgrades = d.get("tool_upgrades", {})
	GameState.animals = d.get("animals", [])
	GameState.animal_products = d.get("animal_products", [])
	GameState.current_floor = int(d.get("current_floor", 0))
	EventBus.emit_signal("game_started", slot)
	return true

func delete_slot(slot: int) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_slot_path(slot)))
