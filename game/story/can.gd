extends "tap_trial.gd"

const CHALLENGE := {
	"challenge": "can",
	"text": "Видал, как я банку пополам порвал? Держи вторую. Слабо?\n\nНажми на банку 20 раз за 7 секунд!",
	"win": {"text": "Да ты её как бумажную! Давай теперь ты мне огурцы открывать будешь."},
	"loss": {"text": "Ой, ноготь! Давай хоть до маникюрного салона провожу."},
}
const TARGET := 20
var left := 7.0
var taps := 0


func _ready() -> void:
	super()
	hud.goal = "Разорви банку"
	_status()


func _tick(delta: float) -> void:
	left = maxf(0, left - delta)
	_status()
	if left <= 0:
		_finish(false)


func _status() -> void:
	hud.update_info(taps, TARGET, "%d / %d     •     %.1f с" % [taps, TARGET, left])


func _tap(_index: int) -> void:
	taps += 1
	_status()
	if taps == TARGET:
		_finish(true)


func _scale_factor() -> float:
	return size.y / 900.0 * _zoom(0)


func _edge(side: int) -> PackedVector2Array:
	var dent := taps * 2.8
	var h := 193 - taps * 2
	return Transform2D(0, Vector2(side, 1), 0, Vector2.ZERO) * PackedVector2Array([Vector2(86, -h), Vector2(102, -h + 26),
		Vector2(102, -100), Vector2(100 - dent, -54), Vector2(102 - dent * 0.55, -22),
		Vector2(101 - dent, 8), Vector2(101 - dent * 0.3, 54), Vector2(102, h - 24),
		Vector2(88, h)])


func _hit(point: Vector2) -> int:
	var shape := _edge(-1)
	var right := _edge(1)
	right.reverse()
	shape.append_array(right)
	return 0 if Geometry2D.is_point_in_polygon((point - size * Vector2(0.5, 0.54)) / _scale_factor(), shape) else -1


func _draw() -> void:
	var s := _scale_factor()
	draw_set_transform(size * Vector2(0.5, 0.54), 0, Vector2(s, s))
	_oval(Vector2(0, 234), Vector2(132, 20), Color("330c2544"))
	var a := _edge(-1)
	var b := _edge(1)
	for i in 8:
		var offset := Vector2(0, (-32 if i < 4 else 32) if taps == TARGET else 0)
		var quad := PackedVector2Array([a[i], b[i], b[i+1], a[i+1]])
		for j in 4:
			quad[j] += offset
		var red := Color("bf263e").darkened(taps * 0.018 if i in [2, 4] else 0)
		var levels := [0.0, 0.1, 0.25, 0.44, 0.72, 0.87, 1.0]
		var colors := [red.darkened(0.44), red, red.lightened(0.34), red, red.darkened(0.21), red.darkened(0.54), red]
		for j in levels.size() - 1:
			var u: float = levels[j]
			var v: float = levels[j+1]
			var face := PackedVector2Array([quad[0].lerp(quad[1], u), quad[0].lerp(quad[1], v),
				quad[3].lerp(quad[2], v), quad[3].lerp(quad[2], u)])
			draw_polygon(face, PackedColorArray([colors[j], colors[j+1], colors[j+1], colors[j]]))
		for j in [0, 1]:
			draw_line(quad[j], quad[3-j], CREAM if hover == 0 else INK, 5, true)
		for stripe in [[0.10, 4, "d7c3ff80"], [0.21, 14, "fffacd55"], [0.27, 3, "fffacd99"], [0.88, 14, "460a252a"]]:
			draw_line(quad[0].lerp(quad[1], stripe[0]), quad[3].lerp(quad[2], stripe[0]), Color(stripe[2]), stripe[1])
		if i in [1, 6]:
			for t in [0.25, 0.34]:
				draw_line(quad[0].lerp(quad[3], t), quad[1].lerp(quad[2], t), Color("ffdb91"), 3, true)
	for side in [-1, 1]:
		var y: float = side * (193 - taps * 2 + (32 if taps == TARGET else 0))
		_oval(Vector2(0, y), Vector2(92, 12), INK)
		_oval(Vector2(0, y-2), Vector2(89, 10), Color("dedce5"))
		_oval(Vector2(0, y-2), Vector2(76, 6), Color("93899a"))
		if side < 0:
			_oval(Vector2(22, y-2), Vector2(17, 5), INK)
			_oval(Vector2(-8, y-3), Vector2(19, 5), CREAM)
			_oval(Vector2(-13, y-3), Vector2(8, 3), Color("766978"))
	var badge := Vector2(0, -84 if taps < TARGET else -116)
	_oval(badge, Vector2(79, 35), Color("ffdc91"))
	_oval(badge, Vector2(75, 31), Color("712039"))
	_caption(badge + Vector2(0, 12), "ПИВО", 33)
	var seal := Vector2(0, 94 if taps < TARGET else 126)
	draw_circle(seal, 35, Color("691533"))
	draw_arc(seal, 33, 0, TAU, 48, CREAM, 3, true)
	_caption(seal + Vector2(0, 14), "★", 38)
	if done:
		_caption(Vector2(0, 260), "Пополам!" if taps == TARGET else "Ноготь сломан!", 38)
