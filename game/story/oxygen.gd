extends Control

signal completed(won: bool)

const GOAL := 12
const RADIUS := 38.0
var remaining := 25.0
var air := 0
var delay := 0.0
var bubbles: Array[Dictionary] = []


func _process(delta: float) -> void:
	if not is_visible_in_tree() or size.y < 160:
		return
	remaining -= delta
	if remaining <= 0:
		_finish(false)
		return
	for bubble in bubbles:
		bubble.pos.y -= delta * bubble.speed
	bubbles = bubbles.filter(func(b): return b.pos.y > 64 + b.radius)
	delay -= delta
	if delay <= 0:
		delay = 0.86
		var lanes := [0, 1, 2, 3]
		lanes.shuffle()
		for i in 3:
			var x: float = size.x * (lanes[i] + randf_range(0.39, 0.61)) / 4.0
			var radius := 55.0 if i == 2 else RADIUS
			bubbles.append({"pos": Vector2(x, size.y - radius), "radius": radius,
				"speed": randf_range(115, 145), "value": [1, -1, -3][i]})
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	for i in range(bubbles.size() - 1, -1, -1):
		if event.position.distance_to(bubbles[i].pos) <= bubbles[i].radius:
			air = maxi(0, air + bubbles[i].value)
			bubbles.remove_at(i)
			if air >= GOAL:
				_finish(true)
			queue_redraw()
			return


func _finish(won: bool) -> void:
	set_process(false)
	completed.emit(won)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("102b42"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(0, 37), "Дай Юре подышать!     %d / %d     %d с" % [air, GOAL, ceili(remaining)], HORIZONTAL_ALIGNMENT_CENTER, size.x, 26)
	draw_rect(Rect2(24, 53, size.x - 48, 10), Color("395670"))
	draw_rect(Rect2(24, 53, (size.x - 48) * air / GOAL, 10), Color("67eced"))
	for bubble in bubbles:
		var p: Vector2 = bubble.pos
		var value: int = bubble.value
		var tint := Color("58dbff") if value == 1 else Color("b0df70") if value == -1 else Color("fa879e")
		draw_circle(p, bubble.radius, Color(tint, 0.22 if value == 1 else 0.65))
		draw_circle(p, bubble.radius, tint, false, 3, true)
		draw_arc(p, 30, 3.65, 4.4, 14, Color.WHITE, 3, true)
		if value == -3:
			draw_circle(p + Vector2(0, -10), 16, Color("efbd92"))
			for side in [-1, 1]:
				draw_line(p + Vector2(side * 10, -15), p + Vector2(side * 3, -11), Color.BLACK, 3)
				draw_circle(p + Vector2(side * 6, -8), 2, Color.BLACK)
			draw_line(p + Vector2(-6, -3), p + Vector2(6, -3), Color.BLACK, 2)
			for y in [-28, -24, -20]:
				draw_line(p + Vector2(-14, y), p + Vector2(14, y), Color.WHITE, 2)
		draw_string(font, p + Vector2(-30, 26 if value == -3 else 9), "%+d" % value, HORIZONTAL_ALIGNMENT_CENTER, 60, 23)
