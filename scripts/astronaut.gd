extends CharacterBody2D

# Скорость движения (пикселей в секунду)
@export var speed = 100

var target_position = Vector2.ZERO
var is_moving = false

func _ready():
	# Включаем обработку НЕПЕРЕХВАЧЕННОГО ввода
	set_process_unhandled_input(true)
	print("Космонавт инициализирован")

func _unhandled_input(event):
	# Проверяем, был ли нажат левый клик мыши (ui_accept по умолчанию)
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_pos = get_global_mouse_position() # Используем глобальную позицию мыши
		print("Клик мыши на позиции (глобальной): ", mouse_pos)

		# Конвертируем координаты мыши в координаты CanvasItem (где находится FloorTileMap)
		# Мы получаем трансформ сцены (Canvas) и преобразуем координаты
		var canvas_transform = get_canvas_transform()
		var local_mouse_pos = canvas_transform.affine_inverse() * mouse_pos
		print("Преобразованная позиция в локальных координатах Canvas: ", local_mouse_pos)

		# Проверяем, на какой тайл кликнули
		var tilemap = get_parent().get_node("FloorTileMap") # ссылка на TileMap
		if not tilemap:
			print("Ошибка: TileMap не найден!")
			return

		var cell_size = tilemap.tile_set.tile_size # <-- Теперь правильно
		var local_tile_pos = tilemap.to_local(local_mouse_pos) # <-- ИСПРАВЛЕНО: преобразуем в локальные координаты тайла
		var tile_pos = local_tile_pos / Vector2(cell_size) # <-- ИСПРАВЛЕНО: приводим к Vector2 перед делением
		tile_pos = tile_pos.floor() # <-- ИСПРАВЛЕНО: округляем до целого
		print("Координаты ячейки (tile_pos): ", tile_pos)

		# Проверяем, есть ли там тайл (не пусто) и не стена ли это
		var source_id = tilemap.get_cell_source_id(0, tile_pos) # <-- ИСПРАВЛЕНО: используем get_cell_source_id
		print("ID источника тайла в ячейке: ", source_id)

		# -1 означает пустую ячейку в TileMap
		if source_id != -1: # если не пустая ячейка
			# ПРЕДПОЛОЖЕНИЕ: тайл с ID источника 0 — это ПОЛ. Проверь в TileSet!
			if source_id == 0: # только если это пол
				var tile_center_local = Vector2(tilemap.map_to_local(tile_pos)) + Vector2(cell_size) / 2 # <-- ИСПРАВЛЕНО: приводим оба к Vector2
				target_position = tilemap.to_global(tile_center_local) # <-- ИСПРАВЛЕНО: преобразуем в мировые координаты
				is_moving = true
				print("Цель установлена на: ", target_position)
				# Сообщаем Godot, что ввод был обработан
				get_viewport().set_input_as_handled()
			else:
				print("Клик по стене (ID источника: ", source_id, ") — игнорируем")
		else:
			print("Клик по пустой ячейке (ID источника: ", source_id, ") — игнорируем")

func _physics_process(_delta):
	if is_moving:
		var direction = (target_position - position).normalized()
		var distance = (target_position - position).length()

		if distance > 5: # Допустим, останавливаемся, когда расстояние меньше 5 пикселей
			velocity = direction * speed
			move_and_slide()
		else:
			is_moving = false
			velocity = Vector2.ZERO
			print("Достигнута цель!")
