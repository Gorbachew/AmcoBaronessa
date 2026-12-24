extends Control

const Catalog := preload("wardrobe/catalog.gd")
const Campaign := preload("story/campaign.gd")
var story: Dictionary
var outfit := Catalog.HOME.duplicate()

var profile := preload("res://profile.gd").new()
var opened := false
var slide: Tween
var progress := 0.0
var safe: Rect2
var chat := preload("story/conversation.gd").new()


func _ready() -> void:
	$Error.visible = not profile.load_or_create()
	outfit = Catalog.restore(profile.data.get("outfit"))
	$Wardrobe.gifts = profile.data.get("gifts", [])
	for id in ["gold", "bag"]:
		if id not in $Wardrobe.gifts:
			outfit.erase(id)
	$Igor.wear(outfit)
	$Wardrobe.mark(outfit)
	$Wardrobe.chosen.connect(_equip)
	for button in [$Settings, $Toggle, $Options/Motion, $Phone, $Go]:
		button.add_theme_font_size_override("font_size", 32)
		button.add_theme_color_override("font_color", Color("662e4a"))
		button.add_theme_color_override("font_hover_color", Color("662e4a"))
		button.add_theme_color_override("font_pressed_color", Color("662e4a"))
		button.add_theme_stylebox_override("normal", _frame("ffebed", 40))
		button.add_theme_stylebox_override("hover", _frame("fff7ec", 40))
		button.add_theme_stylebox_override("pressed", _frame("f9c4d2", 40))
	$Options.add_theme_stylebox_override("panel", _frame("f9d5ddef", 34))
	$Settings.pressed.connect(_settings)
	$Toggle.pressed.connect(_toggle)
	$Options/Motion.toggled.connect(_motion)
	$Phone.pressed.connect(_show_chat)
	$Chat.selected.connect(_advance)
	$Chat.fitting.connect(_fit)
	$Go.pressed.connect(_meet)
	$Meeting.learned.connect(_learn)
	$Meeting.finished.connect(_finish)
	$Meeting.returned.connect(_home)
	$Chat.switched.connect(_switch)
	$Meeting.earned.connect(_earn)
	$Options/NewGame.pressed.connect($Reset.popup_centered)
	$Reset.confirmed.connect(_reset)
	_select(Campaign.current(profile.data))
	resized.connect(_layout)
	_layout()
	if chat.steps.size() <= 1:
		_show_chat()


func _show_chat() -> void:
	if $Options.visible:
		_settings()
	var hints := []
	for fact in profile.data.get("facts", {}).get(story.person, []):
		if fact in story.facts:
			hints.append(story.facts[fact])
	$Chat.display(chat, hints, story.id in profile.data.get("best", {}), profile.data)


func _advance(id: String) -> void:
	chat.advance(id)
	$Go.visible = opened and chat.options().is_empty()
	_show_chat()
	if not profile.data.is_empty():
		$Error.visible = not profile.save(chat.snapshot(profile.data))


func _fit() -> void:
	$Chat.hide()
	if not opened:
		_toggle()


func _equip(id: String) -> void:
	outfit = Catalog.equip(outfit, id)
	$Igor.wear(outfit)
	$Wardrobe.mark(outfit)
	if not profile.data.is_empty():
		var next := profile.data.duplicate()
		next.outfit = outfit
		$Error.visible = not profile.save(next)


func _frame(fill: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color("b58065")
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color("54203f55")
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 5)
	return style


func _layout() -> void:
	safe = Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var area := Rect2(DisplayServer.get_display_safe_area())
		if area.has_area():
			safe = safe.intersection(get_screen_transform().affine_inverse() * area)
	safe = safe.grow(-32)
	$Igor.size = Vector2(safe.size.x * 0.42, safe.size.y)
	$Igor.position = safe.position + Vector2(safe.size.x * 0.035, 0)
	$Settings.size = Vector2(234, 88)
	$Settings.position = safe.position
	$Options.position = safe.position + Vector2(0, 104)
	$Options.size = Vector2(444, 230)
	$Error.position = safe.position + Vector2(0, 250)
	$Toggle.size = Vector2(250, 88)
	$Toggle.position = safe.end - $Toggle.size
	$Phone.size = $Toggle.size
	$Phone.position = $Toggle.position - Vector2(270, 0)
	$Go.size = Vector2(280, 88)
	$Go.position = $Phone.position - Vector2(300, 0)
	$Meeting.arrange(safe)
	$Chat.arrange(safe)
	$Wardrobe.size = Vector2(minf(safe.size.x * 0.52, 820), safe.size.y - 216)
	_place_panel(progress)


func _place_panel(value: float) -> void:
	progress = value
	$Wardrobe.visible = value > 0
	$Wardrobe.position = Vector2(lerpf(size.x + 16, safe.end.x - $Wardrobe.size.x, value), safe.position.y)


func _toggle() -> void:
	opened = not opened
	$Go.visible = opened and chat.options().is_empty()
	$Toggle.text = "Закрыть" if opened else "Гардероб"
	if slide:
		slide.kill()
	var target := 1.0 if opened else 0.0
	if $Options/Motion.button_pressed:
		slide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		slide.tween_method(_place_panel, progress, target, 0.32)
	else:
		_place_panel(target)


func _settings() -> void:
	$Options.visible = not $Options.visible
	$Settings.text = "Закрыть" if $Options.visible else "Настройки"


func _motion(enabled: bool) -> void:
	$Options/Motion.text = "Анимация панели  ✓" if enabled else "Анимация панели  ×"


func _meet() -> void:
	if opened:
		_toggle()
	if $Options.visible:
		_settings()
	for node in [$Settings, $Toggle, $Phone, $Igor]:
		node.hide()
	$Meeting.start(story, outfit)


func _learn(fact: String) -> void:
	if not fact or profile.data.is_empty():
		return
	var next := profile.data.duplicate(true)
	var facts: Dictionary = next.get_or_add("facts", {})
	var known: Array = facts.get_or_add(story.person, [])
	if fact not in known:
		known.append(fact)
		$Error.visible = not profile.save(next)


func _select(n: int) -> void:
	story = Campaign.story(n)
	chat.select(n, story, profile.data)
	$Go.visible = opened and chat.options().is_empty()


func _switch(n: int) -> void:
	if n >= 1 and n <= Campaign.current(profile.data):
		_select(n)
		_show_chat()


func _reset() -> void:
	if not profile.data.is_empty() and profile.save({"version": profile.VERSION, "count": 0}):
		get_tree().reload_current_scene()
	else:
		$Error.show()


func _earn(id: String) -> void:
	if profile.data.is_empty() or id in $Wardrobe.gifts:
		return
	var next := profile.data.duplicate(true)
	next.get_or_add("gifts", []).append(id)
	$Error.visible = not profile.save(next)
	if not $Error.visible:
		$Wardrobe.gifts = next.gifts
		$Wardrobe.show_tab($Wardrobe.tab)
		$Meeting._label("В гардеробе — " + Catalog.ITEMS[id].title, 24)


func _finish() -> void:
	var previous := Campaign.current(profile.data)
	var next: Dictionary = $Meeting.attempt.finish(profile.data)
	var saved := not profile.data.is_empty() and profile.save(next)
	$Error.visible = not saved
	var gift := ""
	if saved and story.gift in next.get("gifts", []) and story.gift not in $Wardrobe.gifts:
		gift = Catalog.ITEMS[story.gift].title
		$Wardrobe.gifts = next.gifts
		$Wardrobe.show_tab($Wardrobe.tab)
	$Meeting.result(int(next.best[story.id]), gift, saved and Campaign.current(next) > previous, Campaign.total(next))


func _home() -> void:
	$Meeting.hide()
	for node in [$Settings, $Toggle, $Phone, $Igor]:
		node.show()
	var latest := Campaign.current(profile.data)
	if latest > chat.number:
		_switch(latest)
