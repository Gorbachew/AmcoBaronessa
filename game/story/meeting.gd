extends Control

signal returned
signal replay_requested
signal learned(fact: String)
signal finished
signal earned(id: String)

var animated := true
var reveal: Tween
var typing: Tween
var movement: Tween
var partner_target := Rect2()
var attempt: RefCounted
var body := VBoxContainer.new()
var panel := PanelContainer.new()


var shade := TextureRect.new()
var card := PanelContainer.new()
var list := VBoxContainer.new()
var area: Rect2
var mode := ""
var trial: Control
var choice_history: Array[Dictionary] = []
var undo_choice: Button
var paper := StyleBoxFlat.new()
var serif := SystemFont.new()


func _ready() -> void:
	$Igor.hide()
	serif.font_names = PackedStringArray(["Georgia", "Times New Roman"])
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color("26091800"), Color("331023be")])
	fade.fill_to = Vector2.DOWN
	shade.texture = fade
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	paper.bg_color = Color("fff0df")
	paper.set_corner_radius_all(34)
	paper.set_content_margin_all(32)
	paper.content_margin_bottom = 42
	paper.set_border_width_all(4)
	paper.border_color = Color("e6bc90")
	paper.shadow_color = Color("51152d44")
	paper.shadow_size = 24
	add_child(panel)
	panel.add_child(body)
	body.add_theme_constant_override("separation", 13)
	add_child(card)
	card.add_theme_stylebox_override("panel", paper)
	card.add_child(list)
	list.add_theme_constant_override("separation", 18)
	card.rotation = 0.045
	if OS.is_debug_build() or OS.has_feature("editor"):
		undo_choice = Button.new()
		undo_choice.text = "← К выбору"
		undo_choice.add_theme_font_size_override("font_size", 26)
		undo_choice.custom_minimum_size = Vector2(226, 64)
		undo_choice.size = undo_choice.custom_minimum_size
		undo_choice.hide()
		undo_choice.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		undo_choice.focus_mode = FOCUS_NONE
		undo_choice.pressed.connect(_undo_choice)
		add_child(undo_choice)
	panel.minimum_size_changed.connect(_resize, CONNECT_DEFERRED)
	card.minimum_size_changed.connect(_resize, CONNECT_DEFERRED)


func arrange(bounds: Rect2) -> void:
	area = bounds
	_resize()


func _resize() -> void:
	if is_instance_valid(undo_choice):
		undo_choice.position = Vector2(area.get_center().x - undo_choice.size.x / 2, area.position.y)
		undo_choice.visible = mode in ["talk", "dessert"] and not choice_history.is_empty()
	var talk := mode in ["talk", "dessert"]
	var middle := mode == "talk"
	var h := area.size.y
	var center := area.get_center()
	var x := center.x if middle else area.position.x + area.size.x * 0.265
	var dimensions := Vector2(h * 1.15, h * (1.86 if talk else 1.48))
	var target := Rect2(Vector2(x - dimensions.x / 2, area.position.y), dimensions)
	var panel_width := 550.0 if mode == "bag" else 630.0
	panel.size = Vector2(area.size.x * 0.86 if talk else panel_width, 0)
	panel.position = Vector2(center.x - panel.size.x / 2, area.end.y - panel.size.y - 36) if talk else Vector2(area.position.x + area.size.x * 0.735, center.y) - panel.size / 2
	shade.visible = talk
	shade.position.y = panel.position.y - 155
	shade.size = Vector2(size.x, size.y - shade.position.y)
	card.size = Vector2(area.size.x * 0.46, 0)
	card.position = Vector2(center.x, area.position.y + h * 0.19)
	if mode == "pressure" and is_instance_valid(trial):
		trial.size = Vector2(minf(area.size.x * 0.9, 1020), area.size.y * 0.92)
		trial.position = center - trial.size / 2
	if mode == "bag" and is_instance_valid(trial):
		target.size = Vector2(h, h * 1.2)
		target.position.x = area.position.x + area.size.x * 0.38 - h / 2
		panel.position = Vector2(area.end.x - panel.size.x, area.position.y)
		trial.position = area.position
		trial.size = area.size
	if target != partner_target:
		if movement:
			movement.kill()
		if animated and visible and partner_target.has_area():
			movement = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			movement.tween_property(%Partner, "position", target.position, 0.32)
			movement.tween_property(%Partner, "size", target.size, 0.32)
		else:
			%Partner.position = target.position
			%Partner.size = target.size
		partner_target = target


func start(data: Dictionary, outfit: Array) -> void:
	choice_history.clear()
	attempt = preload("attempt.gd").new(data, outfit)
	$Background.texture = data.background
	%Partner.texture = data.portrait
	partner_target = Rect2()
	show()
	_appear(self)
	var perfect: bool = attempt.outfit_fraction == 1.0
	if attempt.missing_bag:
		learned.emit("no_bag")
	if not data.has("welcome" if perfect else "hint"):
		_question()
		return
	_page(data.name, data.welcome if perfect else data.hint)
	_button("Дальше", _question)
	if perfect and data.has("welcome_fact"):
		learned.emit(data.welcome_fact)
	elif not perfect:
		learned.emit("style")


func _question() -> void:
	if attempt.index == attempt.story.questions.size():
		choice_history.clear()
		if is_instance_valid(undo_choice):
			undo_choice.hide()
		finished.emit()
		return
	var question: Dictionary = attempt.story.questions[attempt.index]
	var dessert := question.has("menu")
	var illustrated := question.has("picture")
	_page(question.get("speaker", attempt.story.name), question.text, "dessert" if dessert or illustrated else "talk")
	if illustrated:
		var photo := TextureRect.new()
		photo.texture = question.picture
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		photo.custom_minimum_size.y = minf(240, area.size.y * 0.22)
		list.add_child(photo)
	if dessert:
		var heading := _label("Десерты", 48, list)
		heading.add_theme_color_override("font_color", Color("662e4a"))
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list.add_child(HSeparator.new())
		var row := HBoxContainer.new()
		list.add_child(row)
		row.add_theme_constant_override("separation", 14)
		for i in question.menu.size():
			var column := VBoxContainer.new()
			column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(column)
			var dish := TextureButton.new()
			dish.texture_normal = question.menu[i]
			dish.ignore_texture_size = true
			dish.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			dish.custom_minimum_size.y = 210
			dish.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dish.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			dish.pressed.connect(_answer.bind(i))
			column.add_child(dish)
			var caption := _label(question.answers[i][0], 24, column)
			caption.add_theme_font_override("font", serif)
		return
	if question.has("challenge"):
		_button("Начать", _play.bind(question.challenge, attempt.index))
		return
	for i in question.answers.size():
		var caption: String = question.answers[i][0]
		if question.has("dishes") and attempt.menu_choice >= 0:
			caption = caption.replace("{dish}", question.dishes[attempt.menu_choice])
		_button(caption, _answer.bind(i))


func _play(kind: String, step: int) -> void:
	_remember_choice()
	if kind in ["pressure", "oxygen"]:
		_page("", "", "pressure")
		panel.hide()
		%Partner.hide()
		trial = preload("oxygen.gd").new() if kind == "oxygen" else preload("pressure.gd").new()
		add_child(trial)
		trial.completed.connect(_react.bind(step), CONNECT_ONE_SHOT)
		_resize()
		return
	var microphone := kind == "mic"
	_page("Вытяни микрофон" if microphone else "Стащи сумочку", attempt.story.questions[step].instructions, "bag")
	%Partner.hide()
	trial = preload("bag.gd").new()
	trial.microphone = microphone
	add_child(trial)
	_resize()
	trial.completed.connect(_react.bind(step), CONNECT_ONE_SHOT)


func _react(won: bool, step: int) -> void:
	var reaction: Dictionary = attempt.resolve(step, won)
	if reaction.is_empty():
		return
	_page(attempt.story.questions[step].get("reaction_speaker", attempt.story.name), reaction.text)
	if won and attempt.story.get("event_gift", ""):
		earned.emit(attempt.story.event_gift)
	_button("Дальше", _question)


func _remember_choice() -> void:
	if is_instance_valid(undo_choice):
		choice_history.append({
			"index": attempt.index, "correct": attempt.correct,
			"menu_choice": attempt.menu_choice, "outcomes": attempt.outcomes.duplicate()
		})


func _undo_choice() -> void:
	if choice_history.is_empty():
		return
	var previous: Dictionary = choice_history.pop_back()
	attempt.index = previous.index
	attempt.correct = previous.correct
	attempt.menu_choice = previous.menu_choice
	attempt.outcomes = previous.outcomes
	_question()


func _answer(choice: int) -> void:
	_remember_choice()
	var reply: Array = attempt.answer(choice)
	if reply[2] == "":
		learned.emit(reply[3])
		if is_instance_valid(undo_choice) and attempt.index == attempt.story.questions.size():
			_page(attempt.story.name, "")
			_button("Дальше", _question)
			return
		_question()
		return
	_page(attempt.story.name, reply[2])
	var question: Dictionary = attempt.story.questions[attempt.index - 1]
	if reply[1] > 0 and question.has("thought"):
		_button("Дальше", _thought.bind(question.thought))
	else:
		_button("Дальше", _question)
	learned.emit(reply[3])


func _thought(line: String) -> void:
	_page("Игорь (про себя)", line)
	_button("Дальше", _question)


func _appear(node: Control, delay := 0.0) -> void:
	if animated:
		node.modulate.a = 0.0
		node.create_tween().tween_property(node, "modulate:a", 1.0, 0.25).from(0.0).set_delay(delay)
	else:
		node.modulate.a = 1.0


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or trial != null:
		return
	if event is InputEventMouseButton and undo_choice and undo_choice.visible and not undo_choice.disabled \
			and undo_choice.get_global_rect().has_point(event.position):
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if typing and typing.is_running():
			typing.custom_step(30.0)
		elif reveal and reveal.is_running():
			reveal.custom_step(5.0)
		else:
			return
		get_viewport().set_input_as_handled()


func show_gifts_exhausted() -> void:
	_label("Мне больше нечего тебе подарить.", 24)


func show_gift(id: String) -> void:
	var picture := TextureRect.new()
	var item: Dictionary = preload("../wardrobe/catalog.gd").ITEMS[id]
	var source: Texture2D = item.icon
	var region := Rect2i(item.get("region", Rect2(Vector2.ZERO, source.get_size())))
	var pixels := source.get_image()
	if pixels != null and (not pixels.is_compressed() or pixels.decompress() == OK):
		var bounds := pixels.get_used_rect().intersection(region)
		if bounds.has_area():
			region = bounds
	var crop := AtlasTexture.new()
	crop.atlas = source
	crop.region = Rect2(region)
	crop.filter_clip = true
	picture.texture = crop
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	picture.custom_minimum_size = Vector2(minf(144.0 * region.size.x / region.size.y, 440.0), 144)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	body.add_child(picture)
	_resize.call_deferred()


func result(gift: String, points: int) -> void:
	var story: Dictionary = attempt.story
	var verdict := "Не сложилось"
	var comment: String = "Кажется, мы друг друга не поняли."
	if attempt.score == 100:
		verdict = "Идеальное свидание!"
		comment = story.get("success", "")
	elif attempt.score >= 75:
		verdict = "Свидание удалось!"
		comment = "Спасибо за встречу! Напиши, когда доберёшься."
	elif attempt.score >= 50:
		verdict = "Свидание прошло нормально"
		comment = "Приятно было познакомиться. Может, ещё пересечёмся."
	elif attempt.score >= 25:
		comment = "Давай, пока. Я перезвоню, наверное."
	if story.next.is_empty():
		var campaign := preload("campaign.gd")
		var outcome := campaign.ending(attempt.score, story.threshold, points)
		var ending: Array = campaign.ScriptData.ENDINGS[outcome]
		verdict = ending[0]
		comment = ending[1]
	_page(verdict, comment, "result")
	var heading := body.get_child(0)
	var score := _label("0", 104)
	score.add_theme_color_override("font_color", Color("992a4c"))
	score.autowrap_mode = TextServer.AUTOWRAP_OFF
	body.move_child(heading, 2)
	if gift:
		show_gift(attempt.awarded_gift)
		_single_line(_label("Подарок — " + gift, 24))
	elif attempt.gifts_exhausted:
		show_gifts_exhausted()
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	body.add_child(actions)
	_button("Повторить", replay_requested.emit, actions)
	_button("Домой", returned.emit, actions)
	for button in actions.get_children():
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = true
		button.pressed.connect(func():
			for action in actions.get_children():
				action.disabled = true
		)
	reveal = create_tween()
	reveal.tween_method(func(value: float): score.text = str(roundi(value)), 0.0, float(attempt.score), 1.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for node in body.get_children().slice(2):
		node.modulate.a = 0.0
		reveal.tween_property(node, "modulate:a", 1.0, 0.21)
	reveal.tween_callback(func():
		for button in actions.get_children():
			button.disabled = false
	)
	if not animated:
		reveal.custom_step(5.0)


func _page(title: String, text: String, layout := "talk") -> void:
	if is_instance_valid(trial) and trial.get_parent() == self:
		remove_child(trial)
		trial.queue_free()
	trial = null
	panel.show()
	%Partner.show()
	for container in [body, list]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()
	mode = layout
	card.visible = mode == "dessert"
	var talk := mode in ["talk", "dessert"]
	if layout == "bag":
		var instructions := paper.duplicate() as StyleBoxFlat
		instructions.content_margin_top = 16
		instructions.content_margin_bottom = 36
		panel.add_theme_stylebox_override("panel", instructions)
	else:
		panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if talk else paper)
	var heading := _label(title.to_upper() if talk else title, 23 if talk else 43)
	heading.visible = not title.is_empty()
	if talk:
		heading.add_theme_color_override("font_color", Color("ffd2a2"))
	var line := _label(text, 38 if talk else 29)
	line.visible = not text.is_empty()
	if layout == "result" and attempt.story.get("person") == "person_04":
		line.add_theme_font_size_override("font_size", 24)
	elif layout == "result" and not attempt.story.next.is_empty() and not attempt.story.has("results"):
		_single_line(line)
	_appear(panel)
	if card.visible:
		_appear(card)
	if animated and not text.is_empty() and layout in ["talk", "dessert", "result"]:
		typing = preload("narrative.gd").type_line(line)
	_resize()
	_resize.call_deferred()


func _single_line(label: Label) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.tooltip_text = label.text
	label.mouse_filter = MOUSE_FILTER_PASS
	var font := label.get_theme_font("font")
	var points := label.get_theme_font_size("font_size")
	while points > 20 and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > 560:
		points -= 1
	label.add_theme_font_size_override("font_size", points)


func _label(text: String, points: int, parent: VBoxContainer = null) -> Label:
	if parent == null:
		parent = body
	var label := Label.new()
	var talk := mode in ["talk", "dessert"] and parent == body
	label.size.x = 440 if parent == list else 560
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if talk else HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", points)
	if points >= 29:
		label.add_theme_font_override("font", serif)
	label.add_theme_color_override("font_color", Color("fff6e9" if talk else "662e4a"))
	if talk:
		label.add_theme_color_override("font_shadow_color", Color("2a091bcc"))
		label.add_theme_constant_override("shadow_offset_y", 3)
	parent.add_child(label)
	return label


func _button(title: String, callback: Callable, parent: BoxContainer = null) -> void:
	if parent == null:
		parent = body
	var button := Button.new()
	var talk := mode == "talk"
	var plain := talk or parent == list
	button.size.x = 440
	button.text = title
	if talk:
		button.icon = preload("icons/chevron-right.svg")
		button.add_theme_constant_override("icon_max_width", 26)
		button.add_theme_constant_override("h_separation", 14)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT if talk else HORIZONTAL_ALIGNMENT_CENTER
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = 58 if plain else 76
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 34 if plain else 27)
	button.add_theme_font_override("font", serif)
	for state in ["normal", "hover", "pressed", "focus"]:
		if plain:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
			var ink := "ffe9dd" if talk else "61233b"
			if state != "normal":
				ink = "ffcf80" if talk else "b14f12"
			button.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color(ink))
		else:
			var box := StyleBoxFlat.new()
			box.bg_color = Color("992a4c" if state == "normal" else "74203b")
			box.set_corner_radius_all(38)
			button.add_theme_stylebox_override(state, box)
	parent.add_child(button)
	if mode != "result":
		_appear(button, 0.1 + 0.055 * parent.get_child_count())
	button.pressed.connect(callback, CONNECT_ONE_SHOT)
