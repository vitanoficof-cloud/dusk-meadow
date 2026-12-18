extends Node
## Игровое время: 1 день ≈ 12 реальных минут. 4 сезона по 28 дней.

const SECONDS_PER_GAME_MINUTE := 0.6
const DAY_START_HOUR := 6
const DAY_END_HOUR := 2
const DAYS_PER_SEASON := 28

enum Season { SPRING, SUMMER, AUTUMN, WINTER }
enum Weather { SUNNY, RAIN, STORM, SNOW, WIND }

var year: int = 1
var season: int = Season.SPRING
var day: int = 1
var hour: int = 6
var minute: int = 0
var weather: int = Weather.SUNNY
var tomorrow_weather: int = Weather.SUNNY
var paused: bool = false
var _accum: float = 0.0

func reset() -> void:
	year = 1
	season = Season.SPRING
	day = 1
	hour = DAY_START_HOUR
	minute = 0
	weather = Weather.SUNNY
	tomorrow_weather = Weather.SUNNY
	_accum = 0.0

func _process(delta: float) -> void:
	if paused or not GameState.in_game:
		return
	_accum += delta
	while _accum >= SECONDS_PER_GAME_MINUTE:
		_accum -= SECONDS_PER_GAME_MINUTE
		_advance_minute()

func _advance_minute() -> void:
	minute += 1
	if minute >= 60:
		minute = 0
		hour += 1
	if hour >= DAY_END_HOUR and hour < DAY_START_HOUR:
		EventBus.emit_signal("time_tick", day, hour, minute)
		sleep_and_advance()
		return
	EventBus.emit_signal("time_tick", day, hour, minute)

func sleep_and_advance() -> void:
	day += 1
	if day > DAYS_PER_SEASON:
		day = 1
		season += 1
		if season > Season.WINTER:
			season = Season.SPRING
			year += 1
		EventBus.emit_signal("season_changed", season)
	weather = tomorrow_weather
	tomorrow_weather = Weather.SUNNY
	hour = DAY_START_HOUR
	minute = 0
	_accum = 0.0
	GameState.energy = GameState.energy_max
	EventBus.emit_signal("energy_changed", GameState.energy, GameState.energy_max)
	EventBus.emit_signal("weather_changed", weather_name(weather))
	EventBus.emit_signal("day_changed", day, season)

func weather_name(w: int) -> StringName:
	return [&"sunny", &"rain", &"storm", &"snow", &"wind"][w]

func season_name(s: int) -> StringName:
	return [&"spring", &"summer", &"autumn", &"winter"][s]

func is_night() -> bool:
	return hour >= 20 or hour < 6

func to_dict() -> Dictionary:
	return {
		"year": year, "season": season, "day": day,
		"hour": hour, "minute": minute,
		"weather": weather, "tomorrow_weather": tomorrow_weather,
	}

func from_dict(d: Dictionary) -> void:
	year = int(d.get("year", 1))
	season = int(d.get("season", 0))
	day = int(d.get("day", 1))
	hour = int(d.get("hour", 6))
	minute = int(d.get("minute", 0))
	weather = int(d.get("weather", 0))
	tomorrow_weather = int(d.get("tomorrow_weather", 0))
	_accum = 0.0
