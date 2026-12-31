extends "tap_trial.gd"

const CHALLENGE := {
	"challenge": "hearts",
	"text": "Гарик и Тимур наперебой зовут тебя к себе. Нажимай на сердечки и отвечай по очереди. Продержись шесть ответов, сохранив оба сердца!",
	"win": {"text": "Тимур, подвинься. Ставим третий стул посередине!"},
	"loss": {"text": "Кажется, один из нас тут лишний…"},
}
const NAMES := ["Тимур", "Гарик"]
const QUESTIONS := [
	[
		["Потанцуем?", "Веди, я доверяю!", "Ты мне каблук сломаешь."],
		["А если я подарю тебе розу?", "Засушу на память.", "Лучше деньгами."],
		["Куда сбежим после съёмок?", "На крышу, встречать рассвет.", "Я уже такси себе вызвал."],
		["Можно я тебе завтра позвоню?", "Давай сегодня!", "У меня телефон в отпуске."],
	],
	[
		["Как тебе моя новая шутка?", "Я до сих пор хрюкаю!", "Вчера у Тимура лучше вышло."],
		["Возьмёшь меня в караоке?", "Только если споём дуэтом!", "Только гардеробщиком."],
		["Будешь со мной картошку?", "Давай одну на двоих.", "У тебя и так две порции."],
		["Что скажешь про мой пиджак?", "Тебе идёт. Дай примерить!", "Диван у бабушки такой же."],
	],
]
var attention := [70.0, 70.0]
var decks := [[], []]
var speaker := -1
var turns := 0
var dialog := VBoxContainer.new()
var feedback := ""


func _ready() -> void:
	super()
	hud.goal = "Удержи оба сердца"
	add_child(dialog)
	dialog.add_theme_constant_override("separation", 12)
	_status()


func _status() -> void:
	hud.update_info(turns, 6, "Ответы %d / 6" % turns)


func _tick(delta: float) -> void:
	if speaker >= 0:
		return
	for i in 2:
		attention[i] = maxf(0, attention[i] - delta * 5)
		if attention[i] <= 0:
			_finish(false)
			return


func _center(i: int) -> Vector2:
	return size * Vector2(0.25 + 0.5 * i, 0.39)


func _heart(i: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in 64:
		var t := TAU * k / 64
		points.append(_center(i) + Vector2(16 * pow(sin(t), 3),
			-13*cos(t) + 5*cos(2*t) + 2*cos(3*t) + cos(4*t)) * size.y * 0.007 * _zoom(i))
	points.append(points[0])
	return points


func _hit(point: Vector2) -> int:
	if speaker < 0:
		for i in 2:
			if Geometry2D.is_point_in_polygon(point, _heart(i)):
				return i
	return -1


func _tap(index: int) -> void:
	speaker = index
	if decks[index].is_empty():
		decks[index] = QUESTIONS[index].duplicate()
		decks[index].shuffle()
	var row: Array = decks[index].pop_back()
	var question := Label.new()
	question.text = NAMES[index] + " — " + row[0]
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question.add_theme_font_size_override("font_size", 32)
	question.add_theme_constant_override("outline_size", 9)
	dialog.add_child(question)
	var order := [1, 2]
	order.shuffle()
	for choice in order:
		var button := preload("trial_action.gd").new()
		button.text = row[choice]
		button.custom_minimum_size = Vector2(760, 84)
		button.add_theme_font_size_override("font_size", 28)
		button.pressed.connect(_answer.bind(choice == 1))
		dialog.add_child(button)
	dialog.reset_size()
	dialog.set_anchors_and_offsets_preset(PRESET_CENTER, PRESET_MODE_KEEP_SIZE)
	dialog.show()


func _answer(good: bool) -> void:
	if speaker < 0 or done:
		return
	dialog.hide()
	for child in dialog.get_children():
		dialog.remove_child(child)
		child.queue_free()
	attention[speaker] = clampf(attention[speaker] + (30 if good else -35), 0, 100)
	attention[1-speaker] = maxf(0, attention[1-speaker] - 15)
	feedback = NAMES[speaker] + (" улыбается!" if good else " обиделся…")
	speaker = -1
	turns += 1
	_status()
	if attention.min() <= 0 or turns == 6:
		_finish(attention.min() > 0)


func _draw() -> void:
	var portrait := preload("person_11.png")
	var width := size.y * portrait.get_width() / portrait.get_height()
	draw_texture_rect(portrait, Rect2((size.x-width)/2, 94, width, size.y), false)
	if speaker >= 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color("270e26aa"))
		return
	for i in 2:
		var p := _center(i)
		var heart := _heart(i)
		draw_colored_polygon(heart, Color("982345"))
		draw_colored_polygon(Transform2D(0, Vector2.ONE * 0.91, 0, p * 0.09 - Vector2(0, 4)) * heart, Color("d92d5a"))
		_oval(p + Vector2(-51, -54) * _zoom(i), Vector2(17, 7), Color("fff5cc80"))
		draw_polyline(heart, Color.WHITE if hover == i else CREAM, 6, true)
		_caption(p + Vector2(0, 12), NAMES[i], 32)
		var bar := Rect2(p + Vector2(-110, 135), Vector2(220, 22))
		draw_rect(bar.grow(4), INK)
		bar.size.x *= attention[i] / 100
		draw_rect(bar, Color("ffcb73"))
	_caption(size * Vector2(0.5, 0.82), feedback, 34)
