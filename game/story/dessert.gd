extends "serving_table.gd"

signal completed(won: bool)
var question: Dictionary
var selection := -1

func _ready() -> void:
	_setup_table()
	hud.goal = "Выбери десерт"
	hud.update_info(0, 1, "0 / 1")
	for i in question.menu.size():
		var image: Image = question.menu[i].get_image()
		if image.is_compressed():
			image.decompress()
		image.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		var center := Vector2(335 + 465 * i, 530 if i != 1 else 448)
		_dish(image, Rect2i(-16, -16, 544, 544), center, 412, question.answers[i][0])
		var label := badges[i]
		label.size = Vector2(340, 50)
		label.position = center + Vector2(-170, 212)
		label.text = question.answers[i][0]
		label.add_theme_stylebox_override("normal", _style("78283e", "ffdfa0", 25))
	_enter()

func _available() -> bool:
	return selection < 0

func _eat(i: int) -> void:
	if not _available():
		return
	selection = i
	for j in dishes.size():
		dishes[j].disabled = true
		_animate(j, 1.13 if j == i else 1.0, j == i)
	hud.update_info(1, 1, question.answers[i][0])
	await get_tree().create_timer(0.45).timeout
	if is_inside_tree():
		completed.emit(question.answers[i][1] > 0)
