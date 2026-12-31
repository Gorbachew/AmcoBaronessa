extends "tap_trial.gd"

const CHALLENGE := {
	"challenge": "resonance",
	"text": "Пока я тяну ноту, крути ручку. Чем сильнее дрожит стакан, тем ближе резонанс. Появится трещина — задержись на этой частоте!",
	"win": {"text": "Вот это дуэт! Хорошо, что люстра уцелела."},
	"loss": {"text": "У меня воздух кончился, а стакан хоть бы что!"},
}
const BAND := 0.045
const HOLD := 1.6
var target := randf_range(0.16, 0.94)
var dial := 0.0
var remaining := 15.0
var crack := 0.0
var dragging := false
var previous_angle := 0.0
var shattered := false


func _ready() -> void:
	super()
	hud.goal = "Поймай частоту"
	_tick(0)


func _knob() -> Vector2:
	return size * Vector2(0.69, 0.79)


func _dial_zoom() -> float:
	return 1.08 if dragging or hover == 0 else 1.0


func _hit(point: Vector2) -> int:
	return 0 if point.distance_to(_knob()) <= 84 * _dial_zoom() else -1


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed and _hit(event.position) == 0
		previous_angle = (event.position - _knob()).angle()
		if dragging:
			accept_event()
	elif dragging and event is InputEventMouseMotion:
		var offset: Vector2 = event.position - _knob()
		if offset.length() > 12:
			dial = clampf(dial + angle_difference(previous_angle, offset.angle()) / 4.7, 0, 1)
			previous_angle = offset.angle()
		accept_event()


func _tick(delta: float) -> void:
	if absf(target - dial) <= BAND:
		crack = minf(HOLD, crack + minf(delta, remaining))
	remaining = maxf(0, remaining - delta)
	hud.update_info(crack, HOLD, "%d с" % ceili(remaining))
	if crack >= HOLD or remaining <= 0:
		shattered = crack >= HOLD
		_finish(shattered)


func _draw() -> void:
	var h := size.y
	draw_texture_rect(preload("person_14.png"), Rect2(size.x * 0.26 - h * 0.55, h * 0.14, h * 1.1, h * 1.42), false)
	_caption(size * Vector2(0.4, 0.3), "А-а-а…" if not done else "Ох!", 44)
	var k := _knob()
	draw_set_transform(k, 0)
	draw_rect(Rect2(-303, -173, 620, 340), Color("270d2566"))
	draw_rect(Rect2(-310, -184, 620, 340), INK)
	draw_rect(Rect2(-307, -181, 614, 334), Color("ffda99"), false, 4)
	draw_rect(Rect2(-303, -178, 606, 328), Color("975145"))
	draw_rect(Rect2(-290, -166, 580, 304), INK)
	draw_polygon(PackedVector2Array([Vector2(-284,-160), Vector2(284,-160), Vector2(284,132), Vector2(-284,132)]),
		PackedColorArray([Color("ae6156"),Color("783e39"),Color("371a2b"),Color("602534")]))
	for y in range(-154, 132, 7):
		draw_line(Vector2(-282,y), Vector2(282,y), Color("f5b57213"), 2)
	draw_rect(Rect2(-267, -157, 534, 62), INK)
	draw_rect(Rect2(-264, -154, 528, 56), Color("efbd83"), false, 2)
	draw_rect(Rect2(-260, -150, 520, 48), CREAM)
	for i in 41:
		var x := -240 + i * 12
		draw_line(Vector2(x, -148), Vector2(x, -119 if i % 5 == 0 else -133), INK, 2)
	var needle := lerpf(-240, 240, dial)
	draw_line(Vector2(needle, -151), Vector2(needle, -100), Color("ed3752"), 6)
	for side in [-1, 1]:
		var speaker := Vector2(side * 190, 10)
		draw_circle(speaker, 88, INK)
		draw_arc(speaker, 83, 0, TAU, 64, Color("f1b878"), 3, true)
		draw_circle(speaker, 77, Color("2c1722"))
		for i in range(-5, 6):
			var half := sqrt(76 * 76 - i * i * 196)
			var start := speaker + Vector2(-half, i * 14)
			var end := speaker + Vector2(half, i * 14)
			draw_line(start, end, Color("ac6350"), 7, true)
			draw_line(start - Vector2(0, 3), end - Vector2(0, 3), Color("ffdc96"), 2, true)
	draw_circle(Vector2(4, 8), 89, Color("270d2588"))
	draw_set_transform(k, dial * 4.7 - 2.35, Vector2.ONE * _dial_zoom())
	draw_circle(Vector2.ZERO, 84, Color.WHITE if dragging or hover == 0 else Color("daa266"))
	draw_circle(Vector2.ZERO, 76, Color("633744"))
	draw_circle(Vector2.ZERO, 62, INK)
	for i in 32:
		var v := Vector2.from_angle(i * TAU / 32)
		draw_line(v * 65, v * 74, Color("eda97b"), 3, true)
	draw_arc(Vector2.ZERO, 56, PI, 1.5 * PI, 30, Color("ffe7ba88"), 4, true)
	draw_line(Vector2(0, -72), Vector2(0, -42), CREAM, 9)
	var strength := pow(maxf(0, 1 - absf(target - dial) * 1.8), 3)
	draw_set_transform(k + Vector2(sin(remaining * 73) * 12 * strength, -188), 0)
	var glass := PackedVector2Array([Vector2(-94,-244), Vector2(94,-244), Vector2(67,0), Vector2(-67,0), Vector2(-94,-244)])
	if shattered:
		for i in 11:
			var p := Vector2((i - 5) * 39, -15 - (i * 43) % 93)
			draw_colored_polygon(PackedVector2Array([p, p + Vector2(25, -36), p + Vector2(31, 4)]), Color("cbf6ffda"))
		return
	draw_polygon(glass.slice(0, 4), PackedColorArray([Color("dcfbff99"), Color("80badb44"), Color("528ac599"), Color("a6e9ff77")]))
	draw_line(Vector2(78,-230), Vector2(55,-19), Color("bdeeff99"), 14, true)
	draw_line(Vector2(-57,-213), Vector2(-52,-162), Color("ffffff77"), 4, true)
	draw_polyline(glass, Color("edfcff"), 5, true)
	_oval(Vector2(0,-244), Vector2(94,13), Color("e6ffffcc"))
	_oval(Vector2(0,-244), Vector2(88,9), Color("6385a0aa"))
	_oval(Vector2(0,-6), Vector2(67,9), Color("caf4ff"))
	draw_line(Vector2(-74,-214), Vector2(-58,-62), Color("ffffffbb"), 9, true)
	for i in ceili(12 * crack / HOLD):
		var a := Vector2(19 if i % 2 else -9, -244 + i * 20)
		var b := Vector2(-9 if i % 2 else 19, a.y + 20)
		draw_line(a, b, INK, 5, true)
		if i % 3 == 1:
			draw_line(a, a + Vector2(33, 15), INK, 3, true)
