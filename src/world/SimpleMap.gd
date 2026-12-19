extends Node2D
class_name SimpleMap
## Карта из JSON, рисуется процедурно через ImageTexture (без PNG).
## Цвета — палитра Dusk Meadow (взята из ТЗ).

const TILE_SIZE := 16

# Палитра (только нужные цвета — для отрисовки)
const COL_GRASS := Color8(0x4a, 0x8a, 0x5c)
const COL_GRASS2 := Color8(0x7c, 0xb8, 0x70)
const COL_GRASS3 := Color8(0x2f, 0x5d, 0x50)
const COL_WATER := Color8(0x2f, 0x66, 0x90)
const COL_WATER2 := Color8(0x4a, 0x9c, 0xc0)
const COL_DIRT := Color8(0x8a, 0x5a, 0x44)
const COL_DIRT2 := Color8(0x5c, 0x3a, 0x3a)
const COL_TRUNK := Color8(0x5c, 0x3a, 0x3a)
const COL_LEAF := Color8(0x2f, 0x5d, 0x50)
const COL_LEAF2 := Color8(0x4a, 0x8a, 0x5c)
const COL_ROCK := Color8(0xa4, 0x9c, 0xb0)
const COL_ROCK2 := Color8(0x6c, 0x64, 0x78)

var _size: Vector2i = Vector2i(40, 24)
var _sprite: Sprite2D = null

func load_map(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_error("Карта не найдена: " + path)
		_make_empty()
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		push_error("Карта не JSON-объект: " + path)
		_make_empty()
		return
	var data: Dictionary = parsed
	_size = Vector2i(int(data.get("width", 40)), int(data.get("height", 24)))
	var fill_name := String(data.get("fill", "grass"))
	var tiles: Array = data.get("tiles", [])
	var objects: Array = data.get("objects", [])
	_render(fill_name, tiles, objects)

func _make_empty() -> void:
	_size = Vector2i(40, 24)
	_render("grass", [], [])

func _render(fill_name: String, tiles: Array, objects: Array) -> void:
	var w := _size.x * TILE_SIZE
	var h := _size.y * TILE_SIZE
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)

	# 1. База — заливаем весь фон цветом fill
	img.fill(_color_for(fill_name))

	# 2. Тайлы из списка — перекрывают фон
	for entry in tiles:
		var tx := int(entry[0])
		var ty := int(entry[1])
		var tname := String(entry[2])
		_fill_tile(img, tx, ty, tname)

	# 3. Объекты (деревья/камни) — рисуем поверх, выходят за пределы тайла
	for entry in objects:
		var ox := int(entry[0])
		var oy := int(entry[1])
		var oname := String(entry[2])
		_draw_object(img, ox, oy, oname)

	var tex := ImageTexture.create_from_image(img)
if _sprite == null:
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.position = Vector2.ZERO
	_sprite.z_index = 0
	_apply_wind_shader()
	add_child(_sprite)
_sprite.texture = tex

func _color_for(tname: String) -> Color:
	match tname:
		"grass": return COL_GRASS
		"water": return COL_WATER
		"dirt": return COL_DIRT
		_:
			return COL_GRASS

func _fill_tile(img: Image, tx: int, ty: int, tname: String) -> void:
	var base := _color_for(tname)
	var x0 := tx * TILE_SIZE
	var y0 := ty * TILE_SIZE
	for y in TILE_SIZE:
		for x in TILE_SIZE:
			var px := x0 + x
			var py := y0 + y
			if px >= img.get_width() or py >= img.get_height():
				continue
			# Простой дизеринг — узор из точек
			var c := base
			match tname:
				"grass":
					if (x + y) % 7 == 0:
						c = COL_GRASS2
					elif (x * 3 + y) % 11 == 0:
						c = COL_GRASS3
				"water":
					if (x + y) % 5 == 0:
						c = COL_WATER2
				"dirt":
					if (x + y) % 6 == 0:
						c = COL_DIRT2
			img.set_pixel(px, py, c)

func _draw_object(img: Image, ox: int, oy: int, oname: String) -> void:
	var cx := ox * TILE_SIZE + TILE_SIZE / 2
	var cy := oy * TILE_SIZE + TILE_SIZE / 2
	if oname == "tree":
		# Ствол 4×10 под "кроной"
		for dy in range(-6, 4):
			for dx in range(-2, 2):
				_px(img, cx + dx, cy + dy, COL_TRUNK)
		# Крона — круг 20×20 (простой)
		for dy in range(-18, -2):
			for dx in range(-10, 10):
				var d := dx * dx + dy * dy
				if d < 90:
					var c := COL_LEAF
					if d < 30:
						c = COL_LEAF2
					_px(img, cx + dx, cy + dy, c)
	elif oname == "rock":
		for dy in range(-5, 4):
			for dx in range(-6, 6):
				if dx * dx + dy * dy * 2 < 40:
					var c := COL_ROCK
					if dx + dy > 1:
						c = COL_ROCK2
					_px(img, cx + dx, cy + dy, c)

func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)

func world_rect() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(_size) * TILE_SIZE)
func _apply_wind_shader() -> void:
	var sp := "res://assets/shaders/grass_wind.gdshader"
	if not ResourceLoader.exists(sp):
		return
	var mat := ShaderMaterial.new()
	mat.shader = load(sp)
	_sprite.material = mat
