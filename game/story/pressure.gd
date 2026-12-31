extends "serving_table.gd"

signal completed(won: bool)

const FOOD := ["Гороховый суп", "Селёдка", "Тушёная капуста", "Солёные огурцы", "Фасоль", "Чернослив", "Варёные яйца", "Молоко", "Макароны", "Квас"]
static var last_solution := []
var values := [2,3,4,5,6,7,8,9,10,11]
var total := 0
var turn := 1
var known := {}
var next := Button.new()
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	values.shuffle()
	# 5 + 8 + 11 always wins. Move the 11 if that trio worked last time.
	if not last_solution.is_empty() and values[last_solution[0]] + values[last_solution[1]] + values[last_solution[2]] == 24:
		var j := values.find(11)
		var k := values.find(2)
		values[j] = 2
		values[k] = 11
	last_solution = [values.find(5), values.find(8), values.find(11)]
	_setup_table()
	hud.goal = "Набери ровно 24 атмосферы"
	# Atlas regions and serving positions follow FOOD order.
	var sheet := preload("supper.png").get_image()
	if sheet.is_compressed():
		sheet.decompress()
	_dish(sheet, Rect2i(394,365,364,300), Vector2(791,478), 316, FOOD[dishes.size()])
	_dish(sheet, Rect2i(345,720,426,275), Vector2(814,725), 435, FOOD[dishes.size()])
	_dish(sheet, Rect2i(780,0,365,340), Vector2(895,277), 252, FOOD[dishes.size()])
	_dish(sheet, Rect2i(28,363,345,300), Vector2(357,491), 289, FOOD[dishes.size()])
	_dish(sheet, Rect2i(1166,378,342,280), Vector2(1255,495), 301, FOOD[dishes.size()])
	_dish(sheet, Rect2i(417,65,320,262), Vector2(652,286), 221, FOOD[dishes.size()])
	_dish(sheet, Rect2i(780,396,360,248), Vector2(399,736), 335, FOOD[dishes.size()])
	_dish(sheet, Rect2i(81,22,212,313), Vector2(378,270), 147, FOOD[dishes.size()])
	var pasta := preload("macaroni.png").get_image()
	if pasta.is_compressed():
		pasta.decompress()
	pasta.resize(384, 256, Image.INTERPOLATE_LANCZOS)
	_dish(pasta, Rect2i(Vector2i.ZERO, pasta.get_size()), Vector2(1138,323), 231, FOOD[dishes.size()])
	_dish(sheet, Rect2i(1205,12,290,330), Vector2(1301,719), 244, FOOD[dishes.size()])
	next.add_theme_font_size_override("font_size", 24)
	next.add_theme_stylebox_override("normal", _style("78283e", "ffdfa0", 25))
	next.add_theme_stylebox_override("hover", _style("a43a51", "ffeac0", 25))
	next.pressed.connect(_advance)
	_place(next, Rect2(488,833,624,58))
	add_child(audio)
	_reset()
	_enter()

func _available() -> bool:
	return total < 24

func _reset() -> void:
	total = 0
	next.hide()
	hud.update_info(total, 24, "%d / 24     •     Попытка %d/3" % [total, turn])
	for i in dishes.size():
		dishes[i].disabled = false
		dishes[i].modulate = Color.WHITE
		dishes[i].mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_animate(i, 1.0, false)
		badges[i].visible = known.has(i)
		badges[i].add_theme_stylebox_override("normal", _style("804054", "ffe1ac", 20))

func _eat(i: int) -> void:
	if total >= 24 or dishes[i].disabled:
		return
	known[i] = true
	dishes[i].disabled = true
	dishes[i].mouse_default_cursor_shape = Control.CURSOR_ARROW
	var motion := _animate(i, 1.13, true)
	motion.tween_property(dishes[i], "scale", Vector2.ONE * 0.83, 0.22)
	motion.parallel().tween_property(dishes[i], "modulate", Color(1,1,1,0.42), 0.22)
	motion.tween_callback(dishes[i].material.set_shader_parameter.bind("lit", false))
	badges[i].text = "+%d" % values[i]
	badges[i].add_theme_stylebox_override("normal", _style("42705b", "fff0bc", 20))
	badges[i].show()
	total += values[i]
	hud.update_info(total, 24, "%d / 24     •     Попытка %d/3" % [total, turn])
	_rumble()
	if total >= 24:
		for dish in dishes:
			dish.mouse_default_cursor_shape = Control.CURSOR_ARROW
		next.show()
		if total == 24:
			next.text = "Ударная волна распахнула окна!   →"
		elif turn == 3:
			next.text = "В глазах потемнело…   →"
		else:
			next.text = "Перебор! Попробовать ещё раз"
		var shake := create_tween()
		for offset in [8, -8, 5, -5, 0]:
			shake.tween_property(table, "position:x", table.position.x + offset, 0.05)

func _advance() -> void:
	if total == 24 or turn == 3:
		completed.emit(total == 24)
	else:
		turn += 1
		_reset()

func _rumble() -> void:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_8_BITS
	sound.mix_rate = 16000
	var samples := PackedByteArray()
	samples.resize(14500 if total >= 24 else 4000)
	var phase := 0.0
	for i in samples.size():
		var t := float(i) / samples.size()
		phase += (0.055 - 0.034 * t) * (1.0 + 0.35 * sin(t * 48))
		var buzz := tanh(3 * sin(phase)) + randf_range(-0.2, 0.2)
		samples[i] = int(buzz * sin(PI * t) * (60 if total >= 24 else 20)) & 255
	sound.data = samples
	audio.stream = sound
	audio.play()
