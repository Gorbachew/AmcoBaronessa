extends Control

signal completed(won: bool)

const GRACE := 0.45
const TRAVEL := 320.0
const INK := Color("652847")
const GOLD := Color("d59950")
var kind: String
var done := false
var elapsed := 0.0
var bag_x := -1.0
var grip := 0.0
var height := 0.0
var holding := false
var down := false
var left := true
var gaze_time := 1.8
var held_down := 0.0
var distance := 0.0
var sampled_at := 0.0


func _ready() -> void:
	if kind == "bag":
		left = false
		gaze_time = 1.15
	custom_minimum_size.y = 300 if kind == "bag" else 520
	mouse_default_cursor_shape = CURSOR_POINTING_HAND


func _process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	queue_redraw()
	if kind == "bag":
		gaze_time -= delta
		if gaze_time <= 0:
			left = not left
			gaze_time = randf_range(1.7, 2.6) if left else 1.15
			if holding and not left:
				_finish(false)
		return
	gaze_time -= delta
	if not holding:
		height = maxf(0, height - 23 * delta)
	elif down:
		held_down += delta
		if held_down >= GRACE:
			_finish(false)
			return
	if gaze_time <= 0:
		if down:
			down = false
			left = not left
			gaze_time = randf_range(1.3, 2.4)
		elif randf() < 0.7:
			_look_down()
		else:
			left = not left
			gaze_time = randf_range(0.7, 1.3)


func _look_down() -> void:
	down = true
	held_down = 0
	gaze_time = randf_range(1.0, 1.5)


func _bag_center() -> Vector2:
	return Vector2(size.x - 90 if bag_x < 0 else bag_x, 160)


func _center() -> Vector2:
	return _bag_center() if kind == "bag" else Vector2(size.x / 2, 435 - height)


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			holding = false
			return
		if not Rect2(_center() - Vector2(75, 75), Vector2(150, 150)).has_point(event.position):
			return
		if kind == "bag":
			if not left:
				_finish(false)
				return
			holding = true
			grip = event.position.x - _center().x
		elif down:
			_finish(false)
		else:
			holding = true
			distance = 0
			sampled_at = elapsed
	elif event is InputEventMouseMotion and holding and not down:
		if kind == "bag":
			bag_x = clampf(event.position.x - grip, 85, size.x - 90)
			if bag_x <= 115:
				_finish(true)
			return
		var dt := elapsed - sampled_at
		# Allow small input bursts, but don't bank speed while stationary.
		distance = maxf(0, distance - 520 * dt) + event.relative.length()
		sampled_at = elapsed
		if distance > 42:
			_look_down()
			return
		height = clampf(height - event.relative.y, 0, TRAVEL)
		if height >= TRAVEL:
			_finish(true)


func _finish(won: bool) -> void:
	done = true
	holding = false
	completed.emit(won)


func _draw() -> void:
	var c := _center()
	var font := ThemeDB.fallback_font
	if kind == "bag":
		var status := "Отвернулся • Тяни!" if left else "Смотрит на сумку • Жди"
		draw_string(font, Vector2(0, 35), status, HORIZONTAL_ALIGNMENT_CENTER, size.x, 27, Color("317557") if left else Color("b02036"))
		draw_rect(Rect2(10, 78, 175, 164), Color("45996d"), false, 4)
		draw_string(font, Vector2(10, 280), "К Игорю", HORIZONTAL_ALIGNMENT_CENTER, 175, 25, INK)
		draw_line(Vector2(205, 160), Vector2(size.x - 175, 160), GOLD, 5)
		for dy in [-14, 14]:
			draw_line(Vector2(205, 160), Vector2(225, 160 + dy), GOLD, 5)
		draw_arc(c - Vector2(0, 24), 36, PI, TAU, 40, GOLD, 10, true)
		draw_rect(Rect2(c - Vector2(68, 24), Vector2(136, 84)), INK)
		draw_line(c - Vector2(68, 0), c + Vector2(68, 0), GOLD, 3)
		draw_circle(c, 9, GOLD)
		return
	var title := "Смотрит влево" if left else "Смотрит вправо"
	if down:
		title = "Смотрит вниз! Отпусти!" if holding else "Смотрит вниз • Жди"
	draw_string(font, Vector2(0, 32), title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color("b02036") if down else INK)
	draw_line(Vector2(c.x, 115), Vector2(c.x, 435), Color("e6c6c6"), 10)
	draw_line(Vector2(c.x, 435), c, GOLD, 10)
	draw_line(c, c + Vector2(0, 65), INK, 31)
	draw_circle(c - Vector2(0, 16), 39, INK)
	draw_circle(c - Vector2(0, 16), 33, Color("ba809b"))
	for y in [-12, 0, 12]:
		draw_line(c + Vector2(-26, y - 16), c + Vector2(26, y - 16), INK, 4)
	draw_string(font, Vector2(c.x + 82, 280), "%d%%" % floori(100 * height / TRAVEL), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, INK)

