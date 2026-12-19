extends Node2D
class_name Player
## Простой игрок: процедурный спрайт 16×32, движение по move_vector.
## Коллизий пока нет — просто клампится по границам карты.

const TILE_SIZE := 16
const SPEED_WALK := 65.0
const SPEED_RUN := 105.0

# Палитра для спрайта
const COL_SKIN := Color8(0xe0, 0xb0, 0x80)
const COL_SKIN2 := Color8(0xb8, 0x82, 0x5a)
const COL_SHIRT := Color8(0xe8, 0x60, 0x5a)
const COL_SHIRT2 := Color8(0xf0, 0x9a, 0x6a)
const COL_HAIR := Color8(0x5c, 0x3a, 0x3a)
const COL_PANTS := Color8(0x3a, 0x24, 0x30)
const COL_OUTLINE := Color8(0x1b, 0x14, 0x26)

var move_vector: Vector2 = Vector2.ZERO
var _bounds: Rect2 = Rect2(0, 0, 640, 384)
var _sprite: Sprite2D = null

func _ready() -> void:
	add_to_group("player")
	_build_sprite()

func _build_sprite() -> void:
	var img := Image.create(16, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Контур (слегка тёмный)
	for y in 32:
		for x in 16:
			# По краям — контур
			if (x == 3 or x == 12) and y >= 4 and y < 28:
				img.set_pixel(x, y, COL_OUTLINE)
			if (y == 4 or y == 27) and x >= 3 and x < 13:
				img.set_pixel(x, y, COL_OUTLINE)
	# Голова (кожа) — верхняя часть 4..13
	for y in range(5, 13):
		for x in range(4, 12):
			img.set_pixel(x, y, COL_SKIN)
	# Тень на голове (справа-снизу)
	for y in range(11, 13):
		for x in range(9, 12):
			img.set_pixel(x, y, COL_SKIN2)
	# Волосы (верх головы)
	for x in range(4, 12):
		img.set_pixel(x, 4, COL_HAIR)
		img.set_pixel(x, 5, COL_HAIR)
	# Глаза
	img.set_pixel(6, 9, COL_OUTLINE)
	img.set_pixel(9, 9, COL_OUTLINE)
	# Тело (рубашка) 13..22
	for y in range(13, 22):
		for x in range(4, 12):
			img.set_pixel(x, y, COL_SHIRT)
	# Свет на рубашке слева
	for y in range(14, 20):
		img.set_pixel(5, y, COL_SHIRT2)
	# Руки (по бокам) — кожа
	for y in range(14, 19):
		img.set_pixel(3, y, COL_SKIN)
		img.set_pixel(12, y, COL_SKIN)
	# Штаны 22..27
	for y in range(22, 27):
		for x in range(4, 12):
			img.set_pixel(x, y, COL_PANTS)
	# Ноги (разделены)
	for y in range(27, 31):
		img.set_pixel(6, y, COL_PANTS)
		img.set_pixel(7, y, COL_PANTS)
		img.set_pixel(8, y, COL_PANTS)
		img.set_pixel(9, y, COL_PANTS)
	# Ботинки
	for x in range(6, 10):
		img.set_pixel(x, 31, COL_OUTLINE)

	_sprite = Sprite2D.new()
	_sprite.texture = ImageTexture.create_from_image(img)
	_sprite.centered = true  # центр в (0,0)
	# Смещаем чтобы центр был примерно на "ногах"
	_sprite.position = Vector2(0, -16)
	add_child(_sprite)

func set_bounds(rect: Rect2) -> void:
	_bounds = rect

func set_move_vector(v: Vector2) -> void:
	if v.length() < 0.01:
		move_vector = Vector2.ZERO
	else:
		move_vector = v.normalized() * clampf(v.length(), 0.0, 1.0)

func _process(delta: float) -> void:
	if move_vector.length() < 0.01:
		return
	var mag := move_vector.length()
	var spd := lerpf(SPEED_WALK, SPEED_RUN, mag)
	position += move_vector * spd * delta
	# Клампим по границам карты (позиция — центр ног)
	position.x = clampf(position.x, _bounds.position.x + 8.0, _bounds.end.x - 8.0)
	position.y = clampf(position.y, _bounds.position.y + 20.0, _bounds.end.y - 4.0)
