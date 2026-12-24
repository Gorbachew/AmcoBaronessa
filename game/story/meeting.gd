extends Control

signal returned
signal learned(fact: String)
signal finished
signal earned(id: String)

var attempt: RefCounted
var body := VBoxContainer.new()
var panel := PanelContainer.new()


func _ready() -> void:
	add_child(panel)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("fff3eff5")
	frame.set_corner_radius_all(32)
	frame.set_content_margin_all(24)
	frame.border_color = Color("cd9d72")
	frame.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", frame)
	panel.add_child(body)
	body.add_theme_constant_override("separation", 14)


func arrange(area: Rect2) -> void:
	var width := minf(600, area.size.x * 0.4)
	panel.size.x = width
	panel.position = area.get_center() - Vector2(width, panel.size.y) / 2
	for actor in [$Igor, $Partner]:
		actor.size = Vector2((area.size.x - width) / 2, area.size.y)
		actor.position = area.position
	$Partner.position.x = area.end.x - $Partner.size.x


func start(data: Dictionary, outfit: Array) -> void:
	attempt = preload("attempt.gd").new(data, outfit)
	$Background.texture = data.background
	$Partner.texture = data.portrait
	$Igor.wear(outfit)
	show()
	if not data.has("welcome"):
		_question()
		return
	var perfect: bool = attempt.score == 50
	_page(data.name, data.welcome if perfect else data.hint)
	_label("Первое впечатление   %d / 50" % attempt.score, 24)
	_button("Дальше", _question)
	if not perfect:
		learned.emit("style")


func _question() -> void:
	if attempt.index == attempt.story.questions.size():
		finished.emit()
		return
	var question: Dictionary = attempt.story.questions[attempt.index]
	_page(attempt.story.name, question.text)
	if question.has("challenge"):
		_button("Начать", _play.bind(question.challenge, attempt.index))
		return
	for i in question.answers.size():
		_button(question.answers[i][0], _answer.bind(i))


func _play(kind: String, step: int) -> void:
	_page(attempt.story.name, attempt.story.questions[step].instructions)
	var trial := preload("challenge.gd").new()
	trial.kind = kind
	body.add_child(trial)
	trial.completed.connect(_react.bind(step), CONNECT_ONE_SHOT)


func _react(won: bool, step: int) -> void:
	var reaction: Dictionary = attempt.resolve(step, won)
	if reaction.is_empty():
		return
	_page(attempt.story.name, reaction.text)
	if won and attempt.story.get("event_gift", ""):
		earned.emit(attempt.story.event_gift)
	_label("%+d баллов" % reaction.points, 24)
	_button("Дальше", _question)


func _answer(choice: int) -> void:
	var reply: Array = attempt.answer(choice)
	_page(attempt.story.name, reply[2])
	_label("%+d баллов" % reply[1], 24)
	_button("Дальше", _question)
	learned.emit(reply[3])


func result(best: int, gift: String, opened: bool, points: int) -> void:
	var story: Dictionary = attempt.story
	var won: bool = attempt.score >= story.threshold
	if story.next.is_empty():
		var campaign := preload("campaign.gd")
		var outcome := campaign.ending(attempt.score, story.threshold, points)
		var ending: Array = campaign.ScriptData.ENDINGS[outcome]
		_page(ending[0], ending[1])
		_label("Для свадьбы — 100 на №15 и %d за №1–14. Сейчас %d." % [campaign.TARGET, points], 23)
	else:
		_page("Свидание удалось!" if won else "Не сложилось", story.success if won else story.failure)
	_label("Итог   %d / 100     •     Порог   %d\nЛучший результат   %d" % [attempt.score, story.threshold, best], 26)
	if gift:
		_label("Подарок в гардеробе — " + gift, 24)
	if opened:
		_label("Открыта следующая встреча", 24)
	if not won:
		_label("Подсказки и повтор — в телефоне", 24)
	_button("Домой", returned.emit)


func _page(title: String, text: String) -> void:
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	_label(title, 34)
	body.add_child(HSeparator.new())
	_label(text, 29)
	_resize.call_deferred()


func _resize() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	panel.size.y = panel.get_combined_minimum_size().y
	panel.position.y = (size.y - panel.size.y) / 2


func _label(text: String, points: int) -> void:
	var label := Label.new()
	label.custom_minimum_size.x = 460
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", Color("662e4a"))
	body.add_child(label)


func _button(title: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 76
	button.add_theme_font_size_override("font_size", 25)
	for state in ["normal", "hover", "pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("a34870" if state == "normal" else "763052")
		box.set_corner_radius_all(22)
		button.add_theme_stylebox_override(state, box)
	body.add_child(button)
	button.pressed.connect(callback, CONNECT_ONE_SHOT)

