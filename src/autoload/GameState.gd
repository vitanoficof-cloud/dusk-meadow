extends Node
## Состояние текущей игры: слот, игрок, флаги мира.

var slot: int = -1
var in_game: bool = false
var player_name: String = "Фермер"
var player_look: Dictionary = {"skin": 0, "hair": 0, "outfit": 0, "hat": -1}
var money: int = 500
var energy: int = 100
var energy_max: int = 100
var health: int = 100
var health_max: int = 100
var current_map: StringName = &"farm"
var player_pos: Vector2i = Vector2i(20, 20)
var unlocked_maps: Array[StringName] = [&"farm"]
var world_flags: Dictionary = {}
var map_crops: Dictionary = {}
var map_resources: Dictionary = {}
var map_soil: Dictionary = {}
var machines: Dictionary = {}
var tool_upgrades: Dictionary = {}
var animals: Array = []
var animal_products: Array = []
var current_floor: int = 0
var skills: Dictionary = {
	"farming": 0, "foraging": 0, "fishing": 0, "mining": 0, "combat": 0,
}
var skill_xp: Dictionary = {
	"farming": 0, "foraging": 0, "fishing": 0, "mining": 0, "combat": 0,
}

func new_game(slot_idx: int, look: Dictionary, pname: String) -> void:
	slot = slot_idx
	player_look = look.duplicate(true)
	player_name = pname
	money = 500
	energy = 100
	energy_max = 100
	health = 100
	health_max = 100
	current_map = &"farm"
	player_pos = Vector2i(20, 20)
	unlocked_maps = [&"farm"]
	world_flags.clear()
	map_crops = {}
	map_resources = {}
	map_soil = {}
	machines = {}
	tool_upgrades = {}
	animals = []
	animal_products = []
	current_floor = 0
	for k in skills.keys():
		skills[k] = 0
		skill_xp[k] = 0
	in_game = true
	EventBus.emit_signal("game_started", slot)

func to_dict() -> Dictionary:
	return {
		"slot": slot, "player_name": player_name, "player_look": player_look,
		"money": money, "energy": energy, "energy_max": energy_max,
		"health": health, "health_max": health_max,
		"current_map": current_map, "player_pos": [player_pos.x, player_pos.y],
		"unlocked_maps": unlocked_maps, "world_flags": world_flags,
		"skills": skills, "skill_xp": skill_xp,
		"current_floor": current_floor,
	}

func from_dict(d: Dictionary) -> void:
	slot = int(d.get("slot", -1))
	player_name = String(d.get("player_name", "Фермер"))
	player_look = d.get("player_look", player_look)
	money = int(d.get("money", 500))
	energy = int(d.get("energy", 100))
	energy_max = int(d.get("energy_max", 100))
	health = int(d.get("health", 100))
	health_max = int(d.get("health_max", 100))
	current_map = StringName(d.get("current_map", "farm"))
	var pp: Array = d.get("player_pos", [20, 20])
	player_pos = Vector2i(int(pp[0]), int(pp[1]))
	unlocked_maps.clear()
	for m in d.get("unlocked_maps", ["farm"]):
		unlocked_maps.append(StringName(m))
	world_flags = d.get("world_flags", {})
	skills = d.get("skills", skills)
	skill_xp = d.get("skill_xp", skill_xp)
	current_floor = int(d.get("current_floor", 0))
	in_game = true
