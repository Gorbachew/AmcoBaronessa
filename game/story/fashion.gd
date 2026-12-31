extends "tap_trial.gd"

const CHALLENGE := {
	"challenge": "fashion",
	"text": "Оцени пять образов вместе со мной. Угадаешь мою оценку — получишь 2 очка, промахнёшься на один балл — 1 очко. Дальше — минус 1. Набери хотя бы 6!",
	"win": {"text": "Да мы с тобой можем вести показ вдвоём!"},
	"loss": {"text": "Вкусы у нас разные. Зато скучно не будет!"},
}
const GRADES := {3: 1, 4: 2, 5: 3, 6: 5, 7: 4, 8: 3, 10: 2, 11: 4, 12: 1, 14: 5}
var lineup := GRADES.keys()
var models: Array[Texture2D] = []
var round_index := 0
var score := 0
var reveal := 0.0
var change := 0
var entrance := 0.35


func _ready() -> void:
	super()
	lineup.shuffle()
	for i in 5:
		models.append(load("res://story/person_%d.png" % lineup[i]))
	hud.goal = "Угадай оценку"
	_refresh()


func _refresh() -> void:
	hud.update_info(score, 6, "Очки %d (цель 6)     •     Образ %d/5" % [score, round_index + 1])


func _tick(delta: float) -> void:
	entrance = maxf(0, entrance - delta)
	if reveal <= 0:
		return
	reveal -= delta
	if reveal <= 0:
		if round_index == 4:
			reveal = 1
			_finish(score >= 6)
		else:
			round_index += 1
			entrance = 0.35
			_refresh()


func _card(i: int) -> Vector2:
	return size * Vector2(0.5, 0.89) + Vector2((i - 2) * 144, 0)


const CARD := Rect2(-56, -67, 112, 134)

func _hit(point: Vector2) -> int:
	if reveal <= 0 and entrance <= 0:
		for i in 5:
			if CARD.has_point((point - _card(i)) / _zoom(i)):
				return i
	return -1


func _tap(i: int) -> void:
	var gap := absi(i + 1 - int(GRADES[lineup[round_index]]))
	change = 2 if gap == 0 else (1 if gap == 1 else -1)
	score += change
	reveal = 1.45
	_refresh()


func _draw() -> void:
	var h := size.y
	var judge := preload("person_13.png")
	draw_texture_rect(judge, Rect2(size.x * 0.22 - h * 0.52, h * 0.14, h * 1.04, h * 1.34), false)
	var model := models[round_index]
	var height := h * 0.68
	var width := height * model.get_width() / model.get_height()
	var center := size.x * 0.62
	_oval(Vector2(center, h * 0.815), Vector2(width * 0.43, 16), Color("590f2444"))
	draw_texture_rect(model, Rect2(center - width / 2, h * 0.135, width, height), false, Color(1, 1, 1, 1 - entrance / 0.35))
	for i in 5:
		var active := i == hover or (reveal > 0 and i == last)
		draw_set_transform(_card(i), 0, Vector2.ONE * _zoom(i))
		draw_rect(Rect2(-52, -60, 112, 134), Color("38172a66"))
		draw_rect(CARD, Color("983052") if active else INK)
		draw_rect(Rect2(-53, -64, 106, 128), Color.WHITE if active else Color("eabd80"), false, 4)
		draw_rect(Rect2(-45, -56, 90, 112), CREAM, false, 1)
		for y in [-47, 47]:
			draw_colored_polygon(PackedVector2Array([Vector2(-7, y), Vector2(0, y-5), Vector2(7, y), Vector2(0, y+5)]), CREAM)
		_caption(Vector2(0, 23), str(i + 1), 66)
	draw_set_transform(Vector2.ZERO)
	if reveal > 0:
		_caption(size * Vector2(0.34, 0.53), "Алексей  •  %d" % GRADES[lineup[round_index]], 42)
		_caption(_card(last) - Vector2(0, 86), "%+d" % change, 46, Color("bdfbd3") if change > 0 else Color("ffa5b4"))
