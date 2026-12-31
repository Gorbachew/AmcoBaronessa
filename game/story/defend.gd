extends Control

signal completed(won: bool)

const CHALLENGE := {
	"challenge": "defend",
	"text": "Защити любимого! Зажми кнопку мыши и смахивай помидоры, яйца и бутылки. Букеты пропускай. Продержись 30 секунд. Три ошибки — проигрыш.",
	"win": {"text": "Вот это реакция! Цветы тебе. Все до одного."},
	"loss": {"text": "Слушай, а в следующем туре давай просто посидим дома?"},
}
const LIMIT := 30.0
const FLIGHT := 1.85
const FLOWERS := 3
const INK := Color("472036")
var hud := preload("trial_hud.gd").new()
var elapsed := 0.0
var next_wave := 0.0
var mistakes := 0
var objects: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var trail: Array[Dictionary] = []
var dragging := false
var previous := Vector2.ZERO
var done := false


static func practice() -> Dictionary:
	return {"name": "Слава", "background": preload("8.png"), "portrait": preload("person_8.png"),
		"criteria": [], "questions": [CHALLENGE]}


func _ready() -> void:
	hud.goal = "Отбивай всё, кроме цветов"
	texture_filter = TEXTURE_FILTER_LINEAR
	add_child(hud)
	_update_hud()


func _update_hud() -> void:
	hud.update_info(elapsed, LIMIT, "%d с     •     Ошибки %d/3" % [ceili(LIMIT - elapsed), mistakes])


func _wave() -> void:
	var side := 1 if randf() < 0.5 else -1
	var bouquet := randf() < 0.55
	var count := 2 if elapsed > 4 and randf() < 0.65 else 1
	for i in count:
		_throw(randi_range(0, 2), side, 0.82 if i == 0 else 0.46)
	if bouquet:
		_throw(FLOWERS, -side, randf_range(0.52, 0.86))


func _throw(kind: int, side: int, height: float) -> void:
	objects.append({"kind": kind, "side": side, "height": height, "t": 0.0,
		"spin": randf_range(-2.2, 2.2) if kind != FLOWERS else side * 0.5})


func _pos(o: Dictionary) -> Vector2:
	var t: float = o.t
	var x: float = 0.5 + o.side * (0.54 - 0.49 * t)
	var y: float = lerpf(o.height, 0.44, t) - 0.2 * sin(PI * t)
	return size * Vector2(x, y)


func _process(delta: float) -> void:
	if done:
		return
	elapsed = minf(LIMIT, elapsed + delta)
	if elapsed >= next_wave and elapsed + FLIGHT < LIMIT:
		_wave()
		next_wave = elapsed + randf_range(1.95, 2.2)
	for o in objects.duplicate():
		o.t = minf(1, o.t + delta / FLIGHT)
		if o.t >= 1:
			_resolve(o, false)
			if done:
				return
	for list in [trail, effects]:
		while not list.is_empty() and list[0].until < elapsed:
			list.pop_front()
	_update_hud()
	queue_redraw()
	if elapsed >= LIMIT:
		_finish(true)


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			previous = event.position
			trail.clear()
			trail.append({"pos": previous, "until": elapsed + 0.17})
		elif dragging:
			_swipe(event.position)
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		_swipe(event.position)


func _swipe(to: Vector2) -> void:
	if previous.distance_to(to) < 5:
		return
	trail.append({"pos": to, "until": elapsed + 0.17})
	for o in objects.duplicate():
		var origin := _pos(o)
		var a := (previous - origin).rotated(-o.spin * o.t)
		var b := (to - origin).rotated(-o.spin * o.t)
		if _hit(o.kind, a, b):
			_resolve(o, true)
			if done:
				break
	previous = to


func _hit(kind: int, a: Vector2, b: Vector2) -> bool:
	# Round fruit, an oval egg, and the separate necks and stems of long objects.
	match kind:
		0: return _near(a, b, Vector2.ZERO, 44)
		1: return _near(a * Vector2(1.23, 1), b * Vector2(1.23, 1), Vector2.ZERO, 43)
		2: return _near(a, b, Vector2(0, 12), 26, 22) or _near(a, b, Vector2(0, -37), 12, 16)
		_: return _near(a, b, Vector2(0, -15), 46) or _near(a, b, Vector2(0, 31), 17, 15)


func _near(a: Vector2, b: Vector2, center: Vector2, radius: float, half_length := 0.0) -> bool:
	var axis := Vector2(0, half_length)
	if half_length == 0:
		return Geometry2D.get_closest_point_to_segment(center, a, b).distance_to(center) <= radius
	var points := Geometry2D.get_closest_points_between_segments(a, b, center - axis, center + axis)
	return points[0].distance_to(points[1]) <= radius


func _resolve(o: Dictionary, swiped: bool) -> void:
	objects.erase(o)
	var mistake: bool = swiped == (o.kind == FLOWERS)
	if mistake:
		mistakes += 1
	var label := "Цветы!" if swiped and mistake else "Попал!" if mistake else "Отбито!" if swiped else "Спасибо!"
	effects.append({"pos": _pos(o), "bad": mistake, "text": label, "until": elapsed + 0.56})
	_update_hud()
	if mistakes >= 3:
		_finish(false)


func _finish(won: bool) -> void:
	done = true
	queue_redraw()
	await get_tree().create_timer(0.55).timeout
	completed.emit(won)


func _draw() -> void:
	draw_rect(Rect2(-global_position, get_viewport_rect().size), Color("36133945"))
	var h := size.y * 0.84
	draw_texture_rect(preload("person_8.png"), Rect2((size.x - h / 2) / 2, size.y * 0.14, h / 2, h), false)
	for o in objects:
		var p := _pos(o)
		for j in 3:
			var offset := Vector2(o.side * (63 + j * 11), (j - 1) * 13)
			draw_line(p + offset, p + offset + Vector2(o.side * 32, 0), Color("fff3d57a"), 4, true)
		draw_set_transform(p, o.spin * o.t)
		_item(o.kind)
	draw_set_transform(Vector2.ZERO)
	for i in range(1, trail.size()):
		var width: float = clampf((trail[i].until - elapsed) * 68, 1, 12)
		draw_line(trail[i-1].pos, trail[i].pos, Color("f779bd99"), width * 2, true)
		draw_line(trail[i-1].pos, trail[i].pos, Color("fffadd"), width, true)
	for fx in effects:
		var t: float = (fx.until - elapsed) / 0.56
		var p: Vector2 = fx.pos
		var color := Color("ff9f9f" if fx.bad else "fff2aa", minf(1, t * 3))
		for j in 9:
			draw_circle(p + Vector2.RIGHT.rotated(TAU * j / 9) * (92 - 58 * t), t * 6, color)
		p += Vector2(-100, 40 * t - 45)
		p.x = clampf(p.x, 0, size.x - 200)
		draw_string_outline(ThemeDB.fallback_font, p, fx.text, HORIZONTAL_ALIGNMENT_CENTER, 200, 34, 9, Color(INK, color.a))
		draw_string(ThemeDB.fallback_font, p, fx.text, HORIZONTAL_ALIGNMENT_CENTER, 200, 34, color)


func _disc(x: float, y: float, radius: float, color: String) -> void:
	draw_circle(Vector2(x,y), radius, Color(color), true, -1, true)


func _item(kind: int) -> void:
	match kind:
		0:
			_disc(0, 0, 45, "6e2339")
			_disc(0, 0, 42, "c32840")
			_disc(-3, -5, 37, "f44540")
			_disc(-9, -10, 26, "ff644a")
			for i in 5:
				draw_line(Vector2(0,-29), Vector2(0,-29) + Vector2(22,0).rotated(i * TAU / 5), Color("45783b"), 8, true)
			_disc(-21, -12, 6, "ffdfb4")
			_disc(-28, -3, 3, "ffdfb4")
		1:
			for i in 4:
				var outline := PackedVector2Array()
				for j in 48:
					var v := Vector2.RIGHT.rotated(j * TAU / 48)
					outline.append(Vector2(v.x * (34 + 5 * v.y - i * 4) - i * 2, v.y * (44 - i * 4) - i * 2))
				draw_colored_polygon(outline, Color(["824649","e0a57b","ffdfb2","fff3d9"][i]))
			_disc(-13,-18,6,"ffffff")
		2:
			for part in [[-55,-5,25],[-15,33,51]]:
				var a := Vector2(0, part[0])
				var b := Vector2(0, part[1])
				draw_line(a,b,INK,part[2]+5,true)
				draw_line(a,b,Color("247363"),part[2],true)
				draw_line(a + Vector2(-part[2]*0.26,0),b + Vector2(-part[2]*0.26,0),Color("8fdba7"),5,true)
			_disc(0,-11,25,"247363")
			draw_rect(Rect2(-25,-4,50,27),Color("ffe5a7"))
			_disc(0,9,10,"a33950")
			draw_rect(Rect2(-15,-61,30,11),Color("f7bb67"))
		_:
			draw_colored_polygon(PackedVector2Array([Vector2(-45,-8),Vector2(45,-8),Vector2(10,55),Vector2(-10,55)]),Color("fff3c9"))
			draw_line(Vector2(-17,32),Vector2(17,32),Color("d53973"),10,true)
			for p in [Vector2(-26,-13),Vector2(25,-12),Vector2(0,-36),Vector2(0,-4)]:
				_disc(p.x,p.y,25,"39745c")
				for j in 6:
					var v: Vector2 = p + Vector2(12,0).rotated(j * TAU / 6)
					_disc(v.x,v.y,11,"ff82b7" if p.y < -10 else "ffeff6")
				_disc(p.x,p.y,9,"ffbf48")
