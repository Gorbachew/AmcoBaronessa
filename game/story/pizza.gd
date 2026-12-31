extends "tap_trial.gd"

const CHALLENGE := {
	"challenge": "pizza",
	"text": "Лови енотов в пицце! Набери 15 очков за 20 секунд. Енот даёт +1, а разбудишь Пениса Детрова в ночном колпаке — потеряешь 3.",
	"win": {"text": "Ну всё, можно есть. Тебе кусочек без енота?"},
	"loss": {"text": "Пока мы ловили енотов, они съели всю пепперони!"},
}
const SLOTS := [Vector2.ZERO, Vector2(-270, -114), Vector2(0, -184), Vector2(270, -114),
	Vector2(-270, 114), Vector2(0, 184), Vector2(270, 114)]
var elapsed := 0.0
var next := 0.0
var score := 0
var wave := 0
var targets := {}
var marks := {}


func _ready() -> void:
	super()
	hud.goal = "Лови енотов"
	_status()


func _status() -> void:
	hud.update_info(maxi(score, 0), 15, "%d / 15     •     %d с" % [score, ceili(20 - elapsed)])


func _tick(delta: float) -> void:
	elapsed = minf(20, elapsed + delta)
	for i in marks.keys():
		if elapsed >= marks[i].until:
			marks.erase(i)
	for i in targets.keys():
		if elapsed >= targets[i].until:
			targets.erase(i)
	if elapsed >= next and elapsed < 19.55:
		var free := []
		for i in SLOTS.size():
			if not targets.has(i) and not marks.has(i):
				free.append(i)
		free.shuffle()
		wave += 1
		var duration := 1.15 - elapsed * 0.028
		for j in mini(free.size(), 2 if wave % 3 != 1 else 1):
			targets[free[j]] = {"sleep": j == 1 and wave % 3 == 0, "until": elapsed + duration}
		next = elapsed + randf_range(0.65, 0.84) - elapsed * 0.012
	_status()
	if elapsed >= 20:
		_finish(false)


func _tap(i: int) -> void:
	var penalty: bool = targets[i].sleep
	score += -3 if penalty else 1
	targets.erase(i)
	marks[i] = {"sleep": penalty, "until": elapsed + 0.42}
	_status()
	if score >= 15:
		_finish(true)


func _unit() -> float:
	return minf(size.y / 900, size.x / 1200)


func _hit(point: Vector2) -> int:
	var local := (point - size * Vector2(0.5, 0.57)) / _unit()
	for i in targets:
		var d: Vector2 = (local - SLOTS[i]) / _zoom(i)
		if (d / Vector2(79, 67)).length() <= 1:
			return i
		if targets[i].sleep:
			if ((d + Vector2(0, 42)) / Vector2(70, 32)).length() <= 1 or d.distance_to(Vector2(66, -53)) <= 15:
				return i
		elif Vector2(absf(d.x) - 51, d.y + 50).length() <= 23:
			return i
	return -1


func _draw() -> void:
	var origin := size * Vector2(0.5, 0.57)
	var unit := _unit()
	draw_set_transform(origin, 0, Vector2.ONE * unit)
	draw_texture_rect(preload("supper-table.png"), Rect2(-900, -380, 1800, 900), false)
	_oval(Vector2(0, 40), Vector2(577, 342), Color("38172a55"))
	_oval(Vector2(0, 21), Vector2(570, 335), Color("903754"))
	_oval(Vector2(0, 15), Vector2(565, 331), Color("ffdc9b"))
	_oval(Vector2(0, 14), Vector2(557, 326), Color("fff4df"))
	_oval(Vector2(0, 31), Vector2(550, 316), Color("4a1a25"))
	_oval(Vector2(0, 14), Vector2(532, 310), Color("bc5427"))
	for band in [[530, 305, "973626"], [526, 302, "ce612b"], [522, 300, "ee8835"], [515, 296, "ffc16a"], [504, 290, "ffad47"], [493, 282, "e78038"]]:
		_oval(Vector2.ZERO, Vector2(band[0], band[1]), Color(band[2]))
	_oval(Vector2.ZERO, Vector2(485, 276), Color("c03722"))
	_oval(Vector2.ZERO, Vector2(470, 265), Color("ffdb80"))
	for j in 100:
		var pos := Vector2.from_angle(2.4 * j) * Vector2(438, 245) * sqrt(j / 100.0)
		_oval(pos, Vector2(25 + j % 19, 15), Color("ffefac99" if j % 3 else "ffac5299"))
		if j % 5 == 0:
			_oval(pos, Vector2(17, 10), Color("69332c"))
			_oval(pos, Vector2(9, 5), Color("ffca6a"))
	for j in 52:
		var crust := Vector2.from_angle(j * TAU / 52) * Vector2(508, 291)
		_oval(crust, Vector2(10 + j % 9, 5), Color("db702c88"))
		_oval(crust - Vector2(3, 5), Vector2(8, 3), Color("fff2aa99"))
		var cheese := crust * (0.32 + (j * 17 % 49) * 0.01)
		_oval(cheese, Vector2(13, 7), Color("ed943566"))
		_oval(cheese + Vector2(10, -5), Vector2(5, 3), Color("fff4ba"))
	for k in 6:
		var v := Vector2.from_angle(k * TAU / 6)
		draw_line(Vector2.ZERO, v * Vector2(510, 285), Color("db803a"), 5)
		var p := v * Vector2(407, 218)
		_oval(p, Vector2(37, 22), Color("943026"))
		_oval(p - Vector2(1, 3), Vector2(34, 20), Color("e74a28"))
		for j in 7:
			_oval(p + Vector2.from_angle(j * 2.4) * Vector2(23, 12), Vector2(4, 3), Color("ffab6e"))
		_oval(p + Vector2(12, -9), Vector2(17, 7), Color("649240"))
	for p in SLOTS:
		_oval(p, Vector2(87, 67), Color("dc782f"))
		_oval(p + Vector2(0, 5), Vector2(81, 60), Color("772432"))
		_oval(p, Vector2(80, 57), INK)
		_oval(p - Vector2(0, 9), Vector2(73, 46), Color("260e20"))
	for i in targets:
		draw_set_transform(origin + SLOTS[i] * unit, 0, Vector2.ONE * unit * _zoom(i))
		_icon(targets[i].sleep, hover == i)
	for i in marks:
		draw_set_transform(origin + SLOTS[i] * unit, 0, Vector2.ONE * unit)
		if marks[i].sleep:
			_icon(true, false, true)
		_caption(Vector2(0, -62 if marks[i].sleep else 12), "−3!" if marks[i].sleep else "+1", 42)


func _icon(sleeping: bool, lit: bool, awake := false) -> void:
	var edge := Color.WHITE if lit else INK
	if not sleeping:
		for side in [-1, 1]:
			var ear := Vector2(51*side, -50)
			draw_circle(ear, 23, edge)
			draw_circle(ear, 18, Color("b0a7b0"))
			draw_circle(ear, 11, INK)
	_oval(Vector2.ZERO, Vector2(79, 67), edge)
	_oval(Vector2.ZERO, Vector2(74, 62), Color("ffc19c" if sleeping else "aaa6b5"))
	if sleeping:
		_oval(Vector2(0, -42), Vector2(70, 32), Color("46549f"))
		_oval(Vector2(0, -27), Vector2(75, 12), CREAM)
		draw_circle(Vector2(66, -53), 15, CREAM)
		_caption(Vector2(0, -37), "!" if awake else "Zzz", 27)
		draw_circle(Vector2(0, 32), 12, INK)
	else:
		_oval(Vector2(0, -26), Vector2(60, 33), Color("ccc4d3"))
		_oval(Vector2(0, 25), Vector2(62, 33), CREAM)
		_oval(Vector2(0, 23), Vector2(15, 10), INK)
	for side in [-1, 1]:
		var eye := Vector2(32 * side, 1)
		if sleeping and not awake:
			draw_arc(eye, 14, 0, PI, 14, INK, 5, true)
		else:
			if not sleeping:
				_oval(eye, Vector2(35, 25), Color("342939"))
			draw_circle(eye, 13, Color.WHITE)
			draw_circle(eye, 9, INK)
			draw_circle(eye - Vector2(3, 4), 3, Color.WHITE)
