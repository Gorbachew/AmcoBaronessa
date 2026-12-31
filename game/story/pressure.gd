extends Control

signal completed(won: bool)

const FOOD := ["Гороховый суп", "Селёдка", "Тушёная капуста", "Солёные огурцы", "Фасоль", "Чернослив", "Варёные яйца", "Молоко", "Макароны", "Квас"]
static var last_solution := []
var values := [2,3,4,5,6,7,8,9,10,11]
var total := 0
var turn := 1
var hud := preload("trial_hud.gd").new()
var table := Control.new()
var dishes: Array[TextureButton] = []
var badges: Array[Label] = []
var known := {}
var motions := {}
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
	table.size = Vector2(1600, 900)
	var slide := Control.new()
	slide.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(slide)
	slide.add_child(table)
	resized.connect(_layout)
	_layout()
	var marble := TextureRect.new()
	marble.texture = preload("supper-table.png")
	marble.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marble.mouse_filter = MOUSE_FILTER_IGNORE
	_place(marble, Rect2(-72, 174, 1744, 872))
	hud.goal = "Набери ровно 24 атмосферы"
	add_child(hud)
	# Atlas regions and serving positions follow FOOD order.
	var sheet := preload("supper.png").get_image()
	if sheet.is_compressed():
		sheet.decompress()
	_dish(sheet, Rect2i(394,365,364,300), Vector2(791,478), 316)
	_dish(sheet, Rect2i(345,720,426,275), Vector2(814,725), 435)
	_dish(sheet, Rect2i(780,0,365,340), Vector2(895,277), 252)
	_dish(sheet, Rect2i(28,363,345,300), Vector2(357,491), 289)
	_dish(sheet, Rect2i(1166,378,342,280), Vector2(1255,495), 301)
	_dish(sheet, Rect2i(417,65,320,262), Vector2(652,286), 221)
	_dish(sheet, Rect2i(780,396,360,248), Vector2(399,736), 335)
	_dish(sheet, Rect2i(81,22,212,313), Vector2(378,270), 147)
	var pasta := preload("macaroni.png").get_image()
	if pasta.is_compressed():
		pasta.decompress()
	pasta.resize(384, 256, Image.INTERPOLATE_LANCZOS)
	_dish(pasta, Rect2i(Vector2i.ZERO, pasta.get_size()), Vector2(1138,323), 231)
	_dish(sheet, Rect2i(1205,12,290,330), Vector2(1301,719), 244)
	next.add_theme_font_size_override("font_size", 24)
	next.add_theme_stylebox_override("normal", _style("78283e", "ffdfa0", 25))
	next.add_theme_stylebox_override("hover", _style("a43a51", "ffeac0", 25))
	next.pressed.connect(_advance)
	_place(next, Rect2(488,833,624,58))
	add_child(audio)
	_reset()
	table.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var entrance := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrance.tween_property(slide, "position:y", 0.0, 0.65).from(950.0)
	entrance.tween_callback(func(): table.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED)

func _layout() -> void:
	table.scale = Vector2.ONE * minf(size.x / table.size.x, size.y / table.size.y)
	table.position = (size - table.size * table.scale) * Vector2(0.5, 1.0)

func _style(bg: String, edge: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(bg)
	style.border_color = Color(edge)
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	return style

func _place(node: Control, rect: Rect2) -> void:
	table.add_child(node)
	node.position = rect.position
	node.size = rect.size

func _dish(sheet: Image, region: Rect2i, center: Vector2, width: float) -> void:
	var i := dishes.size()
	var crop := sheet.get_region(region)
	var dish := TextureButton.new()
	dish.texture_normal = ImageTexture.create_from_image(crop)
	dish.texture_click_mask = BitMap.new()
	dish.texture_click_mask.create_from_image_alpha(crop, 0.3)
	dish.ignore_texture_size = true
	dish.stretch_mode = TextureButton.STRETCH_SCALE
	dish.focus_mode = Control.FOCUS_NONE
	dish.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	dish.tooltip_text = FOOD[i]
	var mat := ShaderMaterial.new()
	mat.shader = preload("serving.gdshader")
	dish.material = mat
	var extent := Vector2(region.size) * width / region.size.x
	_place(dish, Rect2(center - extent / 2, extent))
	dish.pivot_offset = extent / 2
	dish.mouse_entered.connect(_hover.bind(i, true))
	dish.mouse_exited.connect(_hover.bind(i, false))
	dish.pressed.connect(_eat.bind(i))
	dishes.append(dish)
	var badge := Label.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 24)
	badge.z_index = 3
	_place(badge, Rect2(center + Vector2(-34, extent.y * 0.28 - 14), Vector2(68,42)))
	badges.append(badge)

func _animate(i: int, factor: float, lit: bool) -> Tween:
	if motions.has(i):
		motions[i].kill()
	var dish := dishes[i]
	dish.material.set_shader_parameter("lit", lit)
	dish.z_index = 2 if lit else 0
	var motion := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motions[i] = motion
	motion.tween_property(dish, "scale", Vector2.ONE * factor, 0.13)
	return motion

func _hover(i: int, active: bool) -> void:
	if not dishes[i].disabled and total < 24:
		_animate(i, 1.08 if active else 1.0, active)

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
