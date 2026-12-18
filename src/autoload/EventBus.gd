extends Node
## Центральная шина сигналов. Системы не вызывают друг друга напрямую.

signal game_started(slot: int)
signal game_saved(slot: int)
signal time_tick(day: int, hour: int, minute: int)
signal day_changed(day: int, season: int)
signal season_changed(season: int)
signal weather_changed(weather: StringName)
signal inventory_changed
signal item_added(item_id: StringName, qty: int)
signal item_removed(item_id: StringName, qty: int)
signal money_changed(amount: int)
signal energy_changed(current: int, maximum: int)
signal health_changed(current: int, maximum: int)
signal tool_used(tool_id: StringName, cell: Vector2i)
signal crop_grown(crop_id: StringName, cell: Vector2i)
signal skill_leveled(skill: StringName, level: int)
signal enemy_damaged(enemy: Node, dmg: int)
signal player_damaged(dmg: int)
signal player_fainted
signal ui_menu_opened(name: StringName)
signal ui_menu_closed(name: StringName)
signal sfx_requested(sound_id: StringName, pitch: float)
signal music_requested(track_id: StringName)
signal ambient_requested(track_id: StringName)
signal left_hand_changed(enabled: bool)
