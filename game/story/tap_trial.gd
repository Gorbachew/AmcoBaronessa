extends Control

signal completed(won: bool)

const INK := Color("421c32")
const CREAM := Color("fff1cf")
var hud := preload("trial_hud.gd").new()
var done := false
var hover := -1
var flash := 0.0
var last := -1


func _ready() -> void:
	add_child(hud)
	mouse_exited.connect(func(): hover = -1)
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	if not done:
		flash = maxf(0, flash - delta)
		_tick(delta)
		if not done:
			hover = _hit(get_local_mouse_position())
		queue_redraw()


func _tick(_delta: float) -> void:
	pass


func _hit(_point: Vector2) -> int:
	return -1


func _tap(_index: int) -> void:
	pass


func _gui_input(event: InputEvent) -> void:
	if done or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var index := _hit(event.position)
	if index >= 0:
		last = index
		flash = 0.16
		_tap(index)
		accept_event()


func _zoom(i: int) -> float:
	return 1.0 + (0.055 if hover == i else 0.0) + (flash * 0.45 if last == i else 0.0)


func _finish(won: bool) -> void:
	if done:
		return
	done = true
	queue_redraw()
	await get_tree().create_timer(0.55).timeout
	completed.emit(won)


func _caption(at: Vector2, value: String, height: int, color := CREAM) -> void:
	var font := get_theme_default_font()
	var start := at - Vector2(font.get_string_size(value, 0, -1, height).x / 2, 0)
	draw_string_outline(font, start, value, 0, -1, height, 7, INK)
	draw_string(font, start, value, 0, -1, height, color)


func _oval(at: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 48:
		points.append(at + Vector2.from_angle(i * TAU / 48) * radius)
	draw_colored_polygon(points, color)
