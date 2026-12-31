extends Control

signal completed(won: bool)

const CHALLENGE := {
	"challenge": "rhyme",
	"text": "Собери песню! Нажми на рифму для золотой строки или перетащи слово в любой пропуск. Три ошибки — проигрыш.",
	"win": {"text": "Всё, записываем! А краба берём на бэк-вокал."},
	"loss": {"text": "Кажется, мы с тобой поём разные песни…"},
}
const INTRO := ["На сцену вышел важный краб,", "Принёс в горшке", "баобаб"]
const VERSES := [
	["Под бас качнулся целый зал,", "И даже кактус", "танцевал"],
	["Мы пели хором до утра,", "Кричала публика:", "«Ура!»"],
	["Я спел про море и песок,", "А краб залез на", "усилок"],
	["Я попросил ещё куплет,", "А краб унёс мой", "кларнет"],
	["Под самый громкий барабан", "На сцену вышел", "пеликан"],
	["С балкона крикнули мне «Бис!»", "Я поклонился и", "завис"],
]
const GOLD := Color("ffdb93")
const INK := Color("391b40")
var hud := preload("trial_hud.gd").new()
var verses := []
var order := [0, 1, 2, 3]
var solved := []
var errors := 0
var held := -1
var start := Vector2.ZERO
var pointer := Vector2.ZERO
var wrong := -1
var flash := 0.0
var done := false
var font := ThemeDB.fallback_font


static func practice() -> Dictionary:
	return {"name": "Иван", "background": preload("7.png"), "portrait": preload("person_7.png"),
		"criteria": [], "questions": [CHALLENGE]}


func _ready() -> void:
	verses = VERSES.duplicate()
	verses.shuffle()
	verses = [INTRO] + verses.slice(0, 3)
	order.shuffle()
	if order == [0, 1, 2, 3]:
		order.reverse()
	hud.goal = "Подбери рифмы"
	texture_filter = TEXTURE_FILTER_LINEAR
	add_child(hud)
	_update_hud()


func _update_hud() -> void:
	hud.update_info(solved.size(), 4, "%d / 4     •     Ошибки %d/3" % [solved.size(), errors])


func _next() -> int:
	for i in 4:
		if i not in solved:
			return i
	return -1


func _slot(i: int) -> Rect2:
	return Rect2(size.x * 0.5 + 206, 154 + i * 127, 267, 58)


func _card(i: int) -> Rect2:
	return Rect2(size.x * 0.5 - 620 + order.find(i) * 314, size.y - 143, 298, 93)


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseMotion:
		pointer = event.position
		queue_redraw()
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	pointer = event.position
	if event.pressed:
		start = pointer
		for i in 4:
			if i not in solved and _card(i).has_point(pointer):
				held = i
	elif held >= 0:
		var word := held
		held = -1
		if pointer.distance_to(start) < 14:
			_place(word, _next())
		else:
			for i in 4:
				if i not in solved and _slot(i).grow(22).has_point(pointer):
					_place(word, i)
					break
	queue_redraw()


func _place(word: int, slot: int) -> void:
	wrong = -1
	if word == slot:
		solved.append(word)
	else:
		errors += 1
		wrong = slot
	flash = 0.5
	_update_hud()
	if solved.size() == 4 or errors == 3:
		done = true
		await get_tree().create_timer(0.75).timeout
		completed.emit(solved.size() == 4)


func _process(delta: float) -> void:
	if flash > 0:
		flash = maxf(0, flash - delta)
		queue_redraw()


func _box(rect: Rect2, fill: Color, edge: Color, radius: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_corner_radius_all(radius)
	box.set_border_width_all(2)
	box.shadow_size = 7
	box.shadow_color = Color("210e3655")
	draw_style_box(box, rect)


func _text(word: String, rect: Rect2, color: Color, height: int) -> void:
	draw_string(font, rect.position + Vector2(0, rect.size.y / 2 + height * 0.34), word,
		HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, height, color)


func _draw() -> void:
	var x := size.x / 2
	draw_rect(Rect2(-global_position, get_viewport_rect().size), Color("210f383d"))
	draw_texture_rect(preload("person_7.png"), Rect2(x - 726, 105, 320, 570), false)
	_box(Rect2(x - 365, 101, 915, 522), Color("271333df"), Color("f6c2daaa"), 32)
	for i in 4:
		var slot := _slot(i)
		var row := verses[i] as Array
		var active := i == _next() or (held >= 0 and slot.grow(22).has_point(pointer))
		var ink := GOLD if active else Color("ffebf5")
		var pos := Vector2(x - 312, slot.position.y - 4)
		draw_string(font, pos, row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, ink)
		draw_string(font, pos + Vector2(0, 46), row[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 34, ink)
		if i < 3:
			draw_line(pos + Vector2(0, 70), pos + Vector2(810, 70), Color("ffc5e142"), 2)
		if i in solved:
			_box(slot, Color("26565e"), Color("a3f4db"), 15)
			_text(row[2], slot, Color("c2ffeb"), 34)
		elif wrong == i and flash > 0:
			_box(slot, Color("902951"), Color("ff979e"), 15)
			_text("Мимо", slot, Color.WHITE, 30)
		else:
			_box(slot, Color("623856" if active else "20102d"), ink, 15)
			_text("…" if not active else "?", slot, ink, 34)
	for i in 4:
		if i in solved or i == held:
			continue
		var card := _card(i)
		var hover := held < 0 and card.has_point(pointer)
		_word(i, card.grow(5) if hover else card, hover)
	if held >= 0:
		_word(held, Rect2(pointer - Vector2(145, 84), Vector2(290, 76)), true)


func _word(i: int, rect: Rect2, lit: bool) -> void:
	_box(rect, Color("fff3dc" if lit else "ffe0eb"), Color.WHITE if lit else GOLD, 22)
	_text(verses[i][2], rect, INK, 36)
