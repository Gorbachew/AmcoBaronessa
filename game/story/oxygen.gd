extends Control

signal completed(won: bool)

const GOAL := 12
const TOP := 90.0
const INK := Color("382338")
var remaining := 25.0
var air := 0
var delay := 0.0
var bubbles: Array[Dictionary] = []
var bursts: Array[Dictionary] = []
var last_lanes: Array = []
var hud := preload("trial_hud.gd").new()


func _ready() -> void:
	hud.goal = "Лопай прозрачные пузырьки"
	add_child(hud)
	_update_hud()


func _update_hud() -> void:
	hud.update_info(air, GOAL, "%d / %d     •     %d с" % [air, GOAL, ceili(remaining)])


func _spawn() -> void:
	var lanes := range(7).filter(func(lane): return lane not in last_lanes)
	lanes.shuffle()
	last_lanes = lanes.slice(0, 2)
	for i in 2:
		var value := 1 if i == 0 else (-3 if randf() < 0.35 else -1)
		bubbles.append({"lane": lanes[i], "value": value, "phase": randf() * TAU,
			"progress": 0.0, "zoom": 1.0, "pos": Vector2.ZERO, "radius": 0.0})


func _process(delta: float) -> void:
	if not is_visible_in_tree() or size.y < 240:
		return
	remaining = maxf(0, remaining - delta)
	_update_hud()
	if remaining <= 0:
		_finish(false)
		return
	delay -= delta
	if delay <= 0:
		delay += 0.62
		_spawn()
	var mouse := get_local_mouse_position()
	var lane_width := size.x / 7.0
	var scale_factor := minf(1, minf(lane_width / 190, (size.y - TOP) / 740))
	for b in bubbles:
		b.progress += delta / 5.0
		var t: float = b.progress
		var radius := (64.0 if b.value == -3 else 46.0) * scale_factor
		var x: float = (b.lane + 0.5 + 0.11 * sin(t * 9 + b.phase)) * lane_width
		b.pos = Vector2(x, lerpf(size.y + radius, TOP, t))
		b.radius = radius * smoothstep(0, radius, b.pos.y - TOP)
		var hover: bool = mouse.distance_to(b.pos) <= b.radius * b.zoom
		b.zoom = move_toward(b.zoom, 1.08 if hover else 1.0, delta * 0.85)
		b.radius *= b.zoom
	bubbles = bubbles.filter(func(b): return b.progress < 1)
	for burst in bursts:
		burst.age += delta
	bursts = bursts.filter(func(b): return b.age < 0.65)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not is_processing() or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	for i in range(bubbles.size() - 1, -1, -1):
		var b := bubbles[i]
		if event.position.distance_to(b.pos) > b.radius:
			continue
		bubbles.remove_at(i)
		air = maxi(0, air + b.value)
		_update_hud()
		b.age = 0.0
		bursts.append(b)
		queue_redraw()
		if air >= GOAL:
			_finish(true)
		return


func _finish(won: bool) -> void:
	set_process(false)
	completed.emit(won)


func _draw() -> void:
	draw_rect(Rect2(-global_position, get_viewport_rect().size), Color("09244242"))
	for b in bubbles:
		_bubble(b, b.radius, b.zoom > 1.01)
	for b in bursts:
		var t: float = b.age / 0.65
		if t < 0.16:
			_bubble(b, b.radius * (1 + t), true)
		var color := Color("a4ffff" if b.value > 0 else "ffacac", 1 - t * t)
		for i in 10:
			var direction := Vector2.RIGHT.rotated(i * TAU / 10)
			draw_circle(b.pos + direction * b.radius * (0.7 + t), 5 * (1 - t), color, true, -1, true)
		var pos := Vector2(b.pos.x - 45, clampf(b.pos.y - t * 65, 130, size.y - 16))
		var label := "%+d" % b.value
		draw_string_outline(ThemeDB.fallback_font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, 90, 40, 9, Color(INK, color.a))
		draw_string(ThemeDB.fallback_font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, 90, 40, color)


func _bubble(b: Dictionary, radius: float, highlight: bool) -> void:
	if radius < 1:
		return
	draw_set_transform(b.pos, 0, Vector2.ONE * radius / 50)
	var tint := Color("83faff") if b.value == 1 else Color("c2ff76") if b.value == -1 else Color("ff978d")
	var center := Vector2.ZERO
	draw_circle(center, 50, Color("123a6080" if b.value == 1 else "322236ed"), true, -1, true)
	for i in 9:
		draw_circle(center, 49 - i * 1.6, Color(tint, 0.5 - i * 0.055), false, 1.9, true)
	if b.value < 0:
		for i in 6:
			draw_circle(Vector2.RIGHT.rotated(i * TAU / 6) * 17, 24, Color(tint, 0.14), true, -1, true)
		if b.value == -1:
			_skull()
		else:
			_inmate(-1)
			_inmate(1)
	draw_circle(center, 50, Color.WHITE if highlight else tint, false, 4 if highlight else 2, true)
	draw_arc(center, 42, 3.64, 4.35, 18, Color("ffffffee"), 5, true)
	draw_circle(Vector2(-9, -41), 3, Color.WHITE, true, -1, true)
	draw_arc(center, 44, 0.28, 1.44, 24, Color("ffe6ffcc"), 3, true)
	draw_arc(center, 39, 1.5, 2.45, 16, Color(tint, 0.75), 2, true)
	draw_set_transform(Vector2.ZERO)


func _skull() -> void:
	var bone := Color("f6ffd4")
	draw_circle(Vector2(0, -5), 24, bone, true, -1, true)
	draw_rect(Rect2(-13, 9, 26, 16), bone)
	for side in [-1, 1]:
		draw_circle(Vector2(side * 10, -4), 7, INK, true, -1, true)
		draw_line(Vector2(side * 5, 17), Vector2(side * 5, 26), INK, 3)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 3), Vector2(-4, 11), Vector2(4, 11)]), INK)


func _inmate(side: int) -> void:
	var p := Vector2(side * 16, 5 + side * 4)
	draw_circle(p, 18, INK, true, -1, true)
	draw_circle(p, 16, Color("ffc19c"), true, -1, true)
	draw_circle(p + Vector2(0, -13), 14, INK, true, -1, true)
	draw_rect(Rect2(p + Vector2(-15, -10), Vector2(30, 13)), Color("ffc19c"))
	for y in [-20, -12]:
		draw_line(p + Vector2(-13, y), p + Vector2(13, y), Color("fff0d6"), 4, true)
	for s in [-1, 1]:
		draw_line(p + Vector2(s * 12, -3), p + Vector2(s * 2, 1), INK, 3, true)
		draw_circle(p + Vector2(s * 6, 3), 2, INK)
	draw_arc(p + Vector2(0, 16), 7, 3.7, 5.72, 10, INK, 3 if side == 1 else 5, true)
