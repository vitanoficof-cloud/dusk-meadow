extends Node2D

func _ready() -> void:
	var label := Label.new()
	label.text = "Dusk Meadow — test OK\nGodot + Android pipeline works"
	label.add_theme_font_size_override("font_size", 14)
	label.position = Vector2(40, 80)
	add_child(label)
