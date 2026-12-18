extends Node
## Инвентарь: массив слотов. Первые 8 — хотбар.

const BASE_SLOTS := 36
const HOTBAR_SIZE := 8
const MAX_STACK := 999

var slots: Array = []
var selected: int = 0
var _items_db: Dictionary = {}

func _ready() -> void:
	_load_db()
	reset()

func _load_db() -> void:
	var path := "res://data/items.json"
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		_items_db = parsed

func reset() -> void:
	slots.clear()
	for i in BASE_SLOTS:
		slots.append({"id": &"", "qty": 0})
	selected = 0
	EventBus.emit_signal("inventory_changed")

func item_def(item_id: StringName) -> Dictionary:
	return _items_db.get(String(item_id), {})

func max_stack(item_id: StringName) -> int:
	var d := item_def(item_id)
	return int(d.get("max_stack", MAX_STACK))

func add_item(item_id: StringName, qty: int) -> int:
	if qty <= 0 or item_id == &"":
		return 0
	var remaining := qty
	var cap := max_stack(item_id)
	for i in slots.size():
		if remaining <= 0:
			break
		if slots[i]["id"] == item_id and int(slots[i]["qty"]) < cap:
			var room := cap - int(slots[i]["qty"])
			var take := min(room, remaining)
			slots[i]["qty"] = int(slots[i]["qty"]) + take
			remaining -= take
	for i in slots.size():
		if remaining <= 0:
			break
		if slots[i]["id"] == &"":
			var take := min(cap, remaining)
			slots[i]["id"] = item_id
			slots[i]["qty"] = take
			remaining -= take
	var added := qty - remaining
	if added > 0:
		EventBus.emit_signal("item_added", item_id, added)
		EventBus.emit_signal("inventory_changed")
	return added

func remove_item(item_id: StringName, qty: int) -> int:
	if qty <= 0 or item_id == &"":
		return 0
	var remaining := qty
	for i in slots.size():
		if remaining <= 0:
			break
		if slots[i]["id"] == item_id:
			var take := min(int(slots[i]["qty"]), remaining)
			slots[i]["qty"] = int(slots[i]["qty"]) - take
			remaining -= take
			if int(slots[i]["qty"]) <= 0:
				slots[i]["id"] = &""
				slots[i]["qty"] = 0
	var removed := qty - remaining
	if removed > 0:
		EventBus.emit_signal("item_removed", item_id, removed)
		EventBus.emit_signal("inventory_changed")
	return removed

func count_item(item_id: StringName) -> int:
	var n := 0
	for s in slots:
		if s["id"] == item_id:
			n += int(s["qty"])
	return n

func selected_slot() -> Dictionary:
	return slots[selected]

func to_dict() -> Dictionary:
	var out := []
	for s in slots:
		out.append([String(s["id"]), int(s["qty"])])
	return {"slots": out, "selected": selected}

func from_dict(d: Dictionary) -> void:
	slots.clear()
	for entry in d.get("slots", []):
		slots.append({"id": StringName(entry[0]), "qty": int(entry[1])})
	while slots.size() < BASE_SLOTS:
		slots.append({"id": &"", "qty": 0})
	selected = int(d.get("selected", 0))
	EventBus.emit_signal("inventory_changed")
