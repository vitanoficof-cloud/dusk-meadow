extends Node
## Настройки пользователя. Сохраняются в user://settings.json.

const PATH := "user://settings.json"

var data: Dictionary = {
	"lang": "ru",
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"ambient_volume": 0.8,
	"ui_volume": 0.9,
	"ui_scale": 1,
	"left_handed": false,
	"smart_tool": true,
	"vibration": true,
	"camera_shake": true,
	"high_contrast": false,
	"effects_quality": 1,
	"joystick_opacity": 0.8,
	"joystick_size": 1.0,
}

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	if not FileAccess.file_exists(PATH):
		save_settings()
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for k in (parsed as Dictionary).keys():
			if data.has(k):
				data[k] = parsed[k]
	_apply_audio()
	_apply_locale()

func save_settings() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "  "))

func get_value(key: String, fallback: Variant = null) -> Variant:
	return data.get(key, fallback)

func set_value(key: String, value: Variant) -> void:
	data[key] = value
	save_settings()
	if key.ends_with("_volume"):
		_apply_audio()
	elif key == "lang":
		_apply_locale()

func get_lang() -> String:
	return String(data.get("lang", "ru"))

func _apply_audio() -> void:
	if not has_node("/root/AudioBus"):
		return
	var ab: Node = get_node("/root/AudioBus")
	ab.call("set_bus_volume", "Master",  data["master_volume"])
	ab.call("set_bus_volume", "Music",   data["music_volume"])
	ab.call("set_bus_volume", "SFX",     data["sfx_volume"])
	ab.call("set_bus_volume", "Ambient", data["ambient_volume"])
	ab.call("set_bus_volume", "UI",      data["ui_volume"])

func _apply_locale() -> void:
	TranslationServer.set_locale(get_lang())
