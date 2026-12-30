extends PanelContainer

signal completed(won: bool)

const FOOD := ["Гороховый суп", "Селёдка", "Тушёная капуста", "Солёные огурцы", "Фасоль", "Чернослив", "Варёные яйца", "Молоко", "Кефир", "Квас"]
static var last_solution := []
var values := [2,3,4,5,6,7,8,9,10,11]
var total := 0
var turn := 1
var status := Label.new()
var gauge := ProgressBar.new()
var grid := GridContainer.new()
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
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("fff0e4")
	paper.set_corner_radius_all(24)
	paper.set_content_margin_all(18)
	add_theme_stylebox_override("panel", paper)
	var column := VBoxContainer.new()
	add_child(column)
	column.add_child(status)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 28)
	status.add_theme_color_override("font_color", Color("66213c"))
	column.add_child(gauge)
	gauge.max_value = 24
	gauge.show_percentage = false
	gauge.custom_minimum_size.y = 22
	var table := HBoxContainer.new()
	table.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(table)
	for i in [4, 5]:
		var pic := TextureRect.new()
		pic.texture = preload("vih.gd").picture(i)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.size_flags_horizontal = SIZE_EXPAND_FILL
		table.add_child(pic)
	column.add_child(grid)
	grid.columns = 2
	for i in FOOD.size():
		var button := Button.new()
		button.custom_minimum_size.y = 52
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 24)
		button.pressed.connect(_eat.bind(i))
		grid.add_child(button)
	column.add_child(next)
	next.custom_minimum_size.y = 56
	next.add_theme_font_size_override("font_size", 26)
	next.pressed.connect(_advance)
	add_child(audio)
	_reset()

func _reset() -> void:
	total = 0
	gauge.value = 0
	next.hide()
	grid.show()
	status.text = "Выбери блюда ровно на 24 атмосферы   •   Попытка %d/3" % turn
	for i in FOOD.size():
		grid.get_child(i).text = FOOD[i]
		grid.get_child(i).disabled = false

func _eat(i: int) -> void:
	if total >= 24 or grid.get_child(i).disabled:
		return
	grid.get_child(i).disabled = true
	grid.get_child(i).text += "   +%d" % values[i]
	total += values[i]
	gauge.value = total
	status.text = "Атмосферы   %d / 24     •     Попытка %d/3" % [total, turn]
	_rumble()
	if total >= 24:
		grid.hide()
		next.show()
		if total == 24:
			next.text = "Ударная волна распахнула окна!   →"
		elif turn == 3:
			next.text = "В глазах потемнело…   →"
		else:
			next.text = "Перебор! Попробовать ещё раз"
		var shake := create_tween()
		for offset in [8, -8, 5, -5, 0]:
			shake.tween_property(self, "position:x", position.x + offset, 0.05)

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
