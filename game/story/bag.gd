extends Control

signal completed(won: bool)

const GAZES := [Vector2.DOWN, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]
const WARNING := 0.55
const RELEASE_TIME := 1.0
const RETURN_TIME := 0.35
const MAX_PULL_SPEED := 1.8 # Долей полного пути в секунду.
const JERK_TOLERANCE := 0.16
const WATCH_TIME := RELEASE_TIME + 0.15
const TRAVEL := 390.0
const CENTER := Vector2(660, 756)
var hud := preload("trial_hud.gd").new()
var microphone := false
var origin := CENTER
var direction := Vector2.RIGHT
var distance := TRAVEL
var actor := TextureRect.new()
var paint := ShaderMaterial.new()
var hint := Label.new()
var previous_hint: Label
var hint_transition: Tween
var fade := TextureRect.new()
var phase := 0
var gaze := Vector2.DOWN
var remaining := WATCH_TIME
var progress := 0.0
var holding := false
var grip := 0.0
var last_pull_ms := 0
var excess_pull := 0.0
var slipping := false
var zoom := 1.0


func _ready() -> void:
	if microphone:
		origin = Vector2(535, 722)
		direction = Vector2(0.23, -1).normalized()
		distance = 520.0
		paint.shader = preload("microphone.gdshader")
		actor.texture = preload("shaman.png")
	else:
		paint.shader = preload("robber.gdshader")
		actor.texture = preload("robber.png")
	hud.goal = "Плавно тяни микрофон вверх" if microphone else "Плавно тяни сумочку вправо"
	add_child(hud)
	actor.material = paint
	actor.mouse_filter = MOUSE_FILTER_IGNORE
	actor.show_behind_parent = true
	add_child(actor)
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("26091800"), Color("26091899")])
	gradient.fill_to = Vector2.DOWN
	fade.texture = gradient
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(fade)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 32)
	hint.add_theme_color_override("font_shadow_color", Color("290e20aa"))
	hint.add_theme_constant_override("shadow_offset_y", 2)
	hint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(hint)
	previous_hint = hint.duplicate(0) as Label
	add_child(previous_hint)
	_refresh_hint()
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	if size.y <= 0:
		return
	var margin := get_global_rect().position
	fade.position = Vector2(-margin.x, size.y - 175)
	fade.size = Vector2(get_viewport_rect().size.x, 175 + margin.y)
	hint.size = Vector2(size.x, 54)
	hint.position = Vector2(0, size.y - 74)
	previous_hint.size = hint.size
	previous_hint.position = hint.position
	zoom = size.y / 1280.0
	actor.scale = Vector2.ONE * zoom
	actor.position = Vector2(size.x * 0.38 - actor.texture.get_width() * 0.5 * zoom, 0)
	_update_item()


func _update_item() -> void:
	hud.update_info(progress, 1, "Отпусти, когда он посмотрит вниз")
	paint.set_shader_parameter("pull", progress * distance)
	if not microphone:
		paint.set_shader_parameter("reach", progress)
	queue_redraw()


func _process(delta: float) -> void:
	# Start the release window only after the downward pose has been drawn.
	if not _watching() or gaze == _target_gaze():
		remaining -= delta
		if _watching() and holding and remaining <= WATCH_TIME - RELEASE_TIME:
			_finish(false)
			return
	if remaining <= 0:
		phase = (phase + 1) % GAZES.size()
		remaining = WATCH_TIME if _watching() else randf_range(1.7, 2.6)
	if not holding and progress > 0.0:
		progress = move_toward(progress, 0.0, delta / (8.0 if microphone else RETURN_TIME))
		_update_item()
	gaze = gaze.move_toward(_target_gaze(), delta * 10)
	paint.set_shader_parameter("gaze", gaze)
	_refresh_hint()
	queue_redraw()


func _target_gaze() -> Vector2:
	if microphone and _watching():
		return Vector2(0.35, 1.0)
	return Vector2(0.3 + progress * 0.7, 1.0) if _watching() else GAZES[phase]


func _refresh_hint() -> void:
	var warning := not _watching() and remaining < WARNING
	if _watching():
		if microphone:
			_show_hint("Отпусти микрофон! У тебя секунда." if holding else "Он смотрит на микрофон. Подожди…", holding)
			return
		_show_hint("Отпусти сумку! У тебя секунда." if holding else "Он смотрит на сумку. Подожди…", holding)
	elif warning:
		_show_hint("Отпусти!" if holding else "Сейчас посмотрит вниз…", true)
	else:
		_show_hint("Он отвлёкся. Тяни микрофон вверх ↑" if microphone else "Он отвлёкся. Тяни сумочку вправо →")


func _show_hint(message: String, urgent := false) -> void:
	if hint.text == message:
		return
	if hint_transition:
		hint_transition.kill()
	previous_hint.text = hint.text
	previous_hint.modulate = hint.modulate
	hint.text = message
	hint.modulate = Color("ffd699") if urgent else Color("fff6e9")
	hint.modulate.a = 0.0
	var duration := 0.14 if urgent else 0.28
	hint_transition = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	hint_transition.tween_property(previous_hint, "modulate:a", 0.0, duration * 0.6)
	hint_transition.tween_property(hint, "modulate:a", 1.0, duration).set_ease(Tween.EASE_OUT)


func _watching() -> bool:
	return GAZES[phase] == Vector2.DOWN


func _center() -> Vector2:
	return actor.position + origin * zoom + direction * progress * distance * zoom


func _gui_input(event: InputEvent) -> void:
	if slipping:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			holding = false
		elif Rect2(_center() - Vector2(120, 84) * zoom, Vector2(240, 168) * zoom).has_point(event.position):
			if _watching() and gaze == _target_gaze():
				_finish(false)
				return
			grip = (event.position - _center()).dot(direction)
			last_pull_ms = Time.get_ticks_msec()
			excess_pull = 0.0
			holding = true
	elif event is InputEventMouseMotion and holding and not _watching():
		var next := clampf(((event.position - actor.position - origin * zoom).dot(direction) - grip) / (distance * zoom), 0, 1)
		var now := Time.get_ticks_msec()
		# Пауза перед рывком не даёт запаса скорости.
		var dt := minf((now - last_pull_ms) * 0.001, 0.08)
		last_pull_ms = now
		excess_pull = maxf(0.0, excess_pull + absf(next - progress) - MAX_PULL_SPEED * dt)
		if excess_pull > JERK_TOLERANCE:
			_finish(false)
			return
		progress = next
		_update_item()
		if progress >= 1:
			slipping = true
			holding = false
			set_process(false)
			_show_hint("Получилось!")
			var slip := create_tween()
			slip.tween_method(_slide_off, 0.0, 1.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			slip.tween_interval(0.16)
			slip.tween_callback(_finish.bind(true))


func _slide_off(value: float) -> void:
	paint.set_shader_parameter("slip", value)


func _finish(won: bool) -> void:
	holding = false
	set_process(false)
	completed.emit(won)


func _draw() -> void:
	var warning := not _watching() and remaining < WARNING
	if not slipping and not _watching() and not warning:
		var tip := _center() + direction * ((72 if microphone else 174) + 7 * sin(remaining * 6)) * zoom
		for dy in [-17, 17]:
			draw_line(tip, tip + Vector2(-18, dy).rotated(direction.angle()) * zoom, Color("fff1bb"), 5, true)
