extends Control

signal completed(won: bool)

const CHALLENGE := {
	"challenge": "chin",
	"text": "Мне буквально полкубика!\nУдерживай кнопку и отпусти, когда золотая полоска дойдёт до зелёной зоны.",
	"win": {"text": "Идеально! Вот что значит вовремя остановиться."},
	"loss": {"text": "Так, зеркало пока уберём. Я же просил ровно полкубика!"},
}
const WIDTH := 0.16
const DURATION := 2.8
var target := randf_range(0.4, 0.78)
var amount := 0.0
var holding := false
var done := false
var hud := preload("trial_hud.gd").new()
var mirror := TextureRect.new()
var button := preload("trial_action.gd").new()
var marker := ColorRect.new()


static func practice() -> Dictionary:
	return {"name": "Косметолог", "background": preload("6.png"), "portrait": null,
		"criteria": [], "questions": [CHALLENGE]}


func _ready() -> void:
	hud.goal = "Отпусти в зелёной зоне"
	add_child(hud)
	var zone := Panel.new()
	zone.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("57e3a299")
	style.border_color = Color("ccffe4")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	zone.add_theme_stylebox_override("panel", style)
	hud.gauge.add_child(zone)
	zone.anchor_left = target
	zone.anchor_right = target + WIDTH
	zone.set_offset(SIDE_TOP, -5)
	zone.offset_bottom = 15
	marker.mouse_filter = MOUSE_FILTER_IGNORE
	marker.color = Color("fff5cd")
	hud.gauge.add_child(marker)
	marker.size = Vector2(5, 28)
	mirror.texture = preload("../wardrobe/01-base.png")
	mirror.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mirror.mouse_filter = MOUSE_FILTER_IGNORE
	mirror.material = ShaderMaterial.new()
	mirror.material.shader = preload("chin.gdshader")
	mirror.material.set_shader_parameter("locks", preload("../wardrobe/06-locks.png"))
	add_child(mirror)
	button.text = "Удерживай"
	button.button_down.connect(_begin)
	button.button_up.connect(_release)
	add_child(button)
	resized.connect(_layout)
	_layout()
	_update()


func _layout() -> void:
	var diameter := minf(size.x - 60, maxf(1, size.y - 270))
	mirror.size = Vector2.ONE * diameter
	mirror.position = Vector2(size.x * 0.5, size.y * 0.5 - 16) - mirror.size * 0.5
	button.place_bottom()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-global_position, get_viewport_rect().size), Color("4a112931"))
	var center := mirror.get_rect().get_center()
	var r := mirror.size.x / 2
	draw_circle(center + Vector2(0, 8), r + 19, Color("46132b40"), true, -1, true)
	for band in [[16, "995b46"], [14, "ffe9be"], [10, "d69663"], [6, "ffdf9c"], [3, "995b46"]]:
		draw_circle(center, r + band[0], Color(band[1]), true, -1, true)


func _begin() -> void:
	if not done:
		holding = true
		_update()


func _process(delta: float) -> void:
	if holding:
		amount = minf(1, amount + delta / DURATION)
		_update()
		if amount >= 1:
			_release()


func _in_zone() -> bool:
	return amount >= target and amount <= target + WIDTH


func _update() -> void:
	hud.update_info(amount, 1.0)
	marker.anchor_left = amount
	marker.anchor_right = amount
	marker.position = Vector2(hud.gauge.size.x * amount - 2.5, -9)
	mirror.material.set_shader_parameter("amount", amount)
	if holding:
		button.text = "Отпусти!" if _in_zone() else ("Поздно!" if amount > target else "Держи…")


func _release() -> void:
	if not holding or done:
		return
	done = true
	holding = false
	var won := _in_zone()
	button.text = "Точно!" if won else ("Слишком рано" if amount < target else "Слишком поздно")
	button.disabled = true
	await get_tree().create_timer(0.65).timeout
	completed.emit(won)
