extends Control

signal completed(won: bool)

const GAZES := [Vector2.DOWN, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]
const WARNING := 0.55
const CENTER := Vector2(660, 756)
var actor := TextureRect.new()
var paint := ShaderMaterial.new()
var badge := StyleBoxFlat.new()
var phase := 0
var remaining := 1.15
var gaze := Vector2.DOWN
var progress := 0.0
var holding := false
var grip := 0.0
var travel := 0.0
var zoom := 1.0


func _ready() -> void:
	paint.shader = preload("robber.gdshader")
	actor.texture = preload("robber.png")
	actor.material = paint
	actor.mouse_filter = MOUSE_FILTER_IGNORE
	actor.show_behind_parent = true
	add_child(actor)
	badge.set_corner_radius_all(24)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	zoom = size.y / 1280.0
	actor.scale = Vector2.ONE * zoom
	actor.position = Vector2(size.x * 0.38 - 512 * zoom, 0)
	travel = size.x * 0.86 - actor.position.x - CENTER.x * zoom
	_update_bag()


func _update_bag() -> void:
	paint.set_shader_parameter("pull", progress * travel / zoom)
	queue_redraw()


func _process(delta: float) -> void:
	remaining -= delta
	if remaining <= 0:
		phase = (phase + 1) % GAZES.size()
		remaining = 1.15 if _watching() else randf_range(1.7, 2.6)
		if holding and _watching():
			_finish(false)
			return
	var target: Vector2 = GAZES[phase]
	if _watching():
		target.x = 0.3 + progress * 0.7
	gaze = gaze.move_toward(target, delta * 10)
	paint.set_shader_parameter("gaze", gaze)
	queue_redraw()


func _watching() -> bool:
	return GAZES[phase] == Vector2.DOWN


func _center() -> Vector2:
	return actor.position + CENTER * zoom + Vector2.RIGHT * progress * travel


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			holding = false
		elif Rect2(_center() - Vector2(120, 84) * zoom, Vector2(240, 168) * zoom).has_point(event.position):
			if _watching():
				_finish(false)
				return
			grip = event.position.x - _center().x
			holding = true
	elif event is InputEventMouseMotion and holding:
		progress = clampf((event.position.x - grip - actor.position.x - CENTER.x * zoom) / travel, 0, 1)
		_update_bag()
		if progress >= 1:
			_finish(true)


func _finish(won: bool) -> void:
	holding = false
	set_process(false)
	completed.emit(won)


func _draw() -> void:
	var warning := not _watching() and remaining < WARNING
	var status := "Смотрит вниз • Жди" if _watching() else ("Отпусти!" if warning else "Тяни вправо →")
	badge.bg_color = Color("89263bee") if warning or _watching() else Color("492033ed")
	var origin := Vector2(size.x * 0.86 - 140, _center().y + 116 * zoom)
	draw_style_box(badge, Rect2(origin, Vector2(280, 54)))
	draw_string(ThemeDB.fallback_font, origin + Vector2(0, 36), status, HORIZONTAL_ALIGNMENT_CENTER, 280, 24, Color.WHITE)
	if not _watching() and not warning:
		var tip := _center() + Vector2(174 + 7 * sin(remaining * 6), 0) * zoom
		for dy in [-17, 17]:
			draw_line(tip, tip + Vector2(-18, dy) * zoom, Color("fff1bb"), 5, true)
