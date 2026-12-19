extends Node

var slots: Array = []
var selected: int = 0

func _ready() -> void:
	slots.clear()
	for i in 36:
		slots.append({"id": &"", "qty": 0})

func add_item(item_id: StringName, qty: int) -> int:
	for i in slots.size():
		if slots[i]["id"] == item_id:
			slots[i]["qty"] = int(slots[i]["qty"]) + qty
			EventBus.emit_signal("inventory_changed")
			return qty
	for i in slots.size():
		if slots[i]["id"] == &"":
			slots[i]["id"] = item_id
			slots[i]["qty"] = qty
			EventBus.emit_signal("inventory_changed")
			return qty
	return 0

func count_item(item_id: StringName) -> int:
	for s in slots:
		if s["id"] == item_id:
			return int(s["qty"])
	return 0
