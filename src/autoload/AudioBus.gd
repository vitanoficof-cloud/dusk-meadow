extends Node
## Аудио-шины. Пока только создаёт шины. Звуки — в следующих этапах.

const BUS_NAMES: Array[StringName] = [&"Music", &"SFX", &"Ambient", &"UI"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()

func _ensure_buses() -> void:
	for b in BUS_NAMES:
		if AudioServer.get_bus_index(b) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, String(b))
			AudioServer.set_bus_send(idx, "Master")

func set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var db := linear_to_db(clampf(linear, 0.0001, 1.0))
	AudioServer.set_bus_volume_db(idx, db)

func play_sfx(sound_id: StringName, pitch: float = 1.0) -> void:
	# Заглушка до этапа со звуком
	pass
