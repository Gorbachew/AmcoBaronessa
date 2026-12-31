extends "tap_trial.gd"

const CHALLENGE := {
	"challenge": "pulse",
	"text": "Игорь, можно я подойду поближе?\n\nНажимай «Дышать», чтобы пульс не достиг предела до конца последней реплики.",
	"win": {"text": "Игорь, у тебя такое спокойное лицо. А я вот волнуюсь…"},
	"loss": {"text": "Давай присядем. Я рядом."},
}
const LINES := ["Тебе очень идёт этот свет.", "У тебя невероятные глаза.", "Обожаю твою улыбку.", "Игорь, ты просто чудо.", "Я весь вечер ждал этой встречи."]
var breath := preload("trial_action.gd").new()
var beat := 32.0
var line := -1
var delay := 0.6
var faint := 0.0
var outfit: Array
var igor := preload("res://wardrobe/igor.gd").new()


func _ready() -> void:
	super()
	igor.show_behind_parent = true
	igor.mouse_filter = MOUSE_FILTER_IGNORE
	igor.hide()
	add_child(igor)
	igor.wear(outfit)
	igor.show()
	resized.connect(_place_igor)
	_place_igor()
	breath.text = "Дышать"
	breath.hide()
	breath.button_down.connect(_breathe)
	add_child(breath)
	breath.place_bottom()
	hud.goal = "Сдерживай пульс"
	_refresh()


func _refresh() -> void:
	hud.update_info(beat, 100, "%d / 100     •     Реплика %d/5" % [int(beat), line + 1])


func _breathe() -> void:
	if done or faint > 0 or line < 0:
		return
	flash = 0.16
	beat = maxf(0, beat - 12)
	_refresh()


func _tick(delta: float) -> void:
	if faint > 0:
		breath.hide()
		faint += delta
		if faint >= 3.8:
			_finish(false)
		return
	while delta > 0:
		var step := minf(delay, delta)
		if line >= 0:
			beat = minf(100, beat + step * (10 + 5 * line))
		delta -= step
		delay -= step
		if beat >= 100:
			breath.hide()
			faint = 0.001
			break
		if delay <= 0:
			if line == LINES.size() - 1:
				_finish(true)
				break
			line += 1
			breath.show()
			delay = randf_range(2.4, 3.2)
	_refresh()


func _place_igor() -> void:
	igor.size = Vector2(1.05, 1.48) * size.y
	igor.position = Vector2(size.x * 0.74 - igor.size.x / 2, size.y * (0.15 + smoothstep(0, 1.65, faint)))


func _draw() -> void:
	var h := size.y
	var zoom := 1.28 + maxf(line, 0) * 0.17
	draw_texture_rect(preload("person_15.png"), Rect2(size.x * 0.28 - h * zoom * 0.39, h * 0.13, h * zoom * 0.78, h * zoom), false)
	if faint > 0:
		_place_igor()
		if faint > 0.8:
			_caption(size * Vector2(0.46, 0.37), "Игорь?", 48)
		if faint > 1.8:
			_caption(size * Vector2(0.68, 0.88), "Я здесь, любимый", 44)
		return
	if line < 0:
		return
	_caption(size * Vector2(0.5, 0.65), LINES[line], 43)
	if flash > 0:
		_caption(breath.position + Vector2(408, 52), "−12", 32)
