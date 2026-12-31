extends Control

const Catalog := preload("wardrobe/catalog.gd")
const Campaign := preload("story/campaign.gd")
var story: Dictionary
var outfit := Catalog.HOME.duplicate()

var profile := preload("res://profile.gd").new()
var opened := false
var slide: Tween
var phone_slide: Tween
var phone_fraction := 0.0
var portrait_zoom := 1.0
var makeup_focus := 0.0
var makeup_tween: Tween
var portrait_material := ShaderMaterial.new()
var close_settings := Button.new()
var debug_toggle: CheckButton
var saved_profile: Dictionary
var progress := 0.0
var safe: Rect2
var chat := preload("story/conversation.gd").new()
var replaying_chat := false


var menu := VBoxContainer.new()
var title := Label.new()
var playing := false
static var restarting := false
@onready var options := $Modal/Options/Stack



var fit_button: Button
var fit_editor: Control
var games_button: Button
var games: ColorRect
var practice: Control
var games_menu: CenterContainer
var games_return: Button


func _games_available() -> bool:
	return not opened and not $Wardrobe.visible and $Toggle.visible and not $Modal.visible and not $Chat.visible and not is_instance_valid(fit_editor) and not is_instance_valid(games)


func _open_games() -> void:
	if not _games_available():
		return
	$Wardrobe.process_mode = Node.PROCESS_MODE_DISABLED
	games = ColorRect.new()
	games.color = Color("30102199")
	add_child(games)
	games.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	games_menu = CenterContainer.new()
	games.add_child(games_menu)
	games_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", $Modal/Options.get_theme_stylebox("panel"))
	games_menu.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var list := GridContainer.new()
	list.columns = 2
	list.add_theme_constant_override("h_separation", 14)
	list.add_theme_constant_override("v_separation", 8)
	var heading := Label.new()
	heading.text = "Мини-игры"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 42)
	heading.add_theme_color_override("font_color", Color("66213c"))
	stack.add_child(heading)
	stack.add_child(list)
	var choices := {
		"Выбери десерт": preload("story/sergey.gd").DATA,
		"Стащи сумочку": Campaign.Episodes.bag,
		"Стрим Меддисона": Campaign.Episodes.stream,
		"24 атмосферы": preload("story/vih.gd").practice(),
		"Дай Юре подышать": preload("story/yura.gd").practice(),
		"Мне буквально полкубика": preload("story/chin.gd").practice(),
		"Собери песню": preload("story/rhyme.gd").practice(),
		"Защити любимого": preload("story/defend.gd").practice(),
		"Вытяни микрофон": Campaign.Episodes.mic,
		"Слабо?": _trial_practice(10),
		"Усиди на двух стульях": _trial_practice(11),
		"Еноты в пицце": _trial_practice(12),
		"Модный приговор": _trial_practice(13),
		"Поймай частоту": _trial_practice(14),
		"Не упади в обморок": _trial_practice(15),
		"В гардероб": null,
	}
	for item in choices:
		var button := %Back.duplicate(0) as Button
		button.text = item
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		list.add_child(button)
		button.show()
		button.pressed.connect(_practice.bind(choices[item]) if choices[item] != null else _games_back)
	list.get_child(0).grab_focus()


func _trial_practice(number: int) -> Dictionary:
	var episode := Campaign.story(number)
	return {"name": episode.name, "background": episode.background, "portrait": episode.portrait,
		"criteria": [], "questions": [episode.questions.back()]}


func _practice(episode: Dictionary) -> void:
	games_menu.hide()
	var data := episode.duplicate()
	data.erase("welcome")
	if not data.questions[0].has("menu"):
		data.questions = [data.questions[0]]
	practice = preload("story/meeting.tscn").instantiate()
	games.add_child(practice)
	practice.arrange(safe)
	practice.finished.connect(_games_back)
	practice.start(data, outfit)
	games_return = %Back.duplicate(0) as Button
	games_return.text = "‹ Мини-игры"
	games_return.custom_minimum_size = Vector2(250, 64)
	games_return.size = games_return.custom_minimum_size
	games_return.position = safe.position
	games.add_child(games_return)
	games_return.show()
	games_return.pressed.connect(_games_back)


func _games_back() -> void:
	if is_instance_valid(practice):
		practice.queue_free()
		practice = null
		games_return.queue_free()
		games_menu.show()
		return
	games.queue_free()
	games = null
	$Wardrobe.process_mode = Node.PROCESS_MODE_INHERIT

func _fit_available() -> bool:
	return opened and $Wardrobe.visible and $Toggle.visible and not $Modal.visible and not $Chat.visible and not is_instance_valid(fit_editor) and not is_instance_valid(games)

func _edit_fit():
	if not fit_button or not _fit_available() or fit_button.disabled:
		return
	fit_editor=preload("wardrobe/fit_editor.gd").new()
	fit_editor.outfit=outfit.duplicate()
	get_viewport().gui_release_focus()
	$Wardrobe.process_mode=Node.PROCESS_MODE_DISABLED
	fit_editor.tree_exited.connect(func():
		$Wardrobe.process_mode=Node.PROCESS_MODE_INHERIT
		%Igor.queue_redraw())
	add_child(fit_editor)

func _fit_visibility():
	fit_button.visible=_fit_available()
	games_button.visible = _games_available()
	fit_button.disabled=outfit.is_empty()
	fit_button.text="Выберите вещь" if fit_button.disabled else "Посадка"

func _ready() -> void:
	if preload("wardrobe/fit_data.gd").enabled():
		fit_button=Button.new()
		fit_button.add_theme_font_size_override("font_size",24)
		fit_button.size=Vector2(230,64)
		fit_button.position=Vector2(32,136)
		fit_button.hide()
		add_child(fit_button)
		fit_button.pressed.connect(_edit_fit)
		games_button = fit_button.duplicate(0) as Button
		games_button.text = "Мини-игры"
		games_button.position = fit_button.position
		games_button.pressed.connect(_open_games)
		add_child(games_button)
		get_tree().process_frame.connect(_fit_visibility)
	var ui_font := FontVariation.new()
	ui_font.base_font = preload("res://fonts/Nunito.ttf")
	ui_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 650}
	theme = Theme.new()
	theme.default_font = ui_font
	$Error.visible = not profile.load_or_create()
	_restore_outfit()
	if OS.is_debug_build():
		debug_toggle = CheckButton.new()
		debug_toggle.text = "Открыть всех персонажей"
		debug_toggle.tooltip_text = "Тестовый режим. Изменения не сохраняются."
		debug_toggle.add_theme_font_size_override("font_size", 26)
		for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			debug_toggle.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("662e4a"))
		options.add_child(debug_toggle)
		options.move_child(debug_toggle, %NewGame.get_index())
		debug_toggle.toggled.connect(_debug_characters)
	$Wardrobe.chosen.connect(_equip)
	$Wardrobe.reset_requested.connect(_reset_category)
	$Wardrobe.reset_all_requested.connect(func(): _apply_outfit(Catalog.HOME.duplicate()))
	portrait_material.shader = preload("wardrobe/portrait.gdshader")
	$Wardrobe.makeup_focus.connect(_focus_makeup)
	_setup_controls()


func _restore_outfit() -> void:
	$Wardrobe.gifts = profile.data.get("gifts", [])
	outfit = Catalog.restore(profile.data.get("outfit")).filter(
		func(id): return Catalog.available(id, $Wardrobe.gifts))
	%Igor.wear(outfit)
	$Wardrobe.mark(outfit)


func _debug_characters(enabled: bool) -> void:
	if not OS.is_debug_build():
		return
	profile.temporary = enabled
	if enabled:
		saved_profile = profile.data.duplicate(true)
	else:
		profile.data = saved_profile
		saved_profile = {}
		_restore_outfit()
		$Wardrobe.show_tab($Wardrobe.tab)
		_select(Campaign.current(profile.data))
	$Chat.contacts = false


func _setup_controls() -> void:
	for button in [$Settings, $Toggle, %Exit, $Phone, $Go, %NewGame, %MainMenu, %Back]:
		button.add_theme_font_size_override("font_size", 32)
		button.add_theme_color_override("font_color", Color("662e4a"))
		button.add_theme_color_override("font_hover_color", Color("662e4a"))
		button.add_theme_color_override("font_pressed_color", Color("662e4a"))
		button.add_theme_color_override("font_focus_color", Color("662e4a"))
		button.add_theme_color_override("font_hover_pressed_color", Color("662e4a"))
		button.add_theme_stylebox_override("normal", _frame("ffebda", 40))
		button.add_theme_stylebox_override("hover", _frame("fff7ec", 40))
		button.add_theme_stylebox_override("pressed", _frame("f9c4d2", 40))
		button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var paper := _frame("fff0df", 36)
	paper.set_content_margin_all(38)
	$Modal/Options.add_theme_stylebox_override("panel", paper)
	for button in options.get_children():
		if button is Button:
			button.custom_minimum_size = Vector2(480, 72)
	$Modal.add_child(close_settings)
	close_settings.icon = preload("story/icons/x-lg.svg")
	close_settings.expand_icon = true
	close_settings.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_settings.add_theme_constant_override("icon_max_width", 30)
	close_settings.size = Vector2(64, 64)
	close_settings.tooltip_text = "Закрыть"
	close_settings.pressed.connect(_back)
	for state in ["normal", "hover", "pressed", "focus"]:
		close_settings.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		close_settings.add_theme_color_override("icon_" + state + "_color", Color("cc2958" if state == "hover" else "772646"))
	$Settings.pressed.connect(_settings)
	$Toggle.pressed.connect(_toggle)
	%MainMenu.pressed.connect(get_tree().reload_current_scene)
	%Exit.pressed.connect(get_tree().quit)
	$Phone.pressed.connect(_show_chat.bind(true))
	$Chat.selected.connect(_advance)
	$Chat.fitting.connect(_fit)
	$Chat.dismissed.connect(_leave_phone)
	$Go.pressed.connect(_meet)
	$Meeting.learned.connect(_learn)
	$Meeting.finished.connect(_finish)
	$Meeting.returned.connect(_home)
	$Meeting.replay_requested.connect(_meet)
	$Chat.switched.connect(_switch.bind(true))
	$Meeting.earned.connect(_earn)
	%NewGame.pressed.connect(_new_game)
	%Back.pressed.connect(_back)
	_select(Campaign.current(profile.data))
	resized.connect(_layout)
	_layout()
	_front()
	_home_icon($Settings, "Настройки", preload("story/icons/gear-fill.svg"))
	_home_icon($Phone, "Телефон", preload("story/icons/smartphone.svg"))
	_home_icon($Toggle, "Гардероб", preload("story/icons/hanger.svg"))
	_layout()
	$Chat.visibility_changed.connect(_controls)
	_controls()
	if restarting:
		restarting = false
		_begin()
	else:
		menu.create_tween().tween_property(menu, "modulate:a", 1.0, 0.32).from(0.0)


func _controls() -> void:
	var room: bool = playing and not $Chat.visible and not $Meeting.visible
	if room and not $Settings.visible:
		_room_transition()
	for node in [$Settings, $Toggle, $Phone]:
		node.visible = room
	$Go.visible = room and opened and chat.options().is_empty()
	_layout()


func _front() -> void:
	add_child(menu)
	move_child($Modal, -1)
	move_child($Error, -1)
	menu.add_theme_constant_override("separation", 15)
	title.text = "Баронесса\nде Синяк"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 88)
	title.add_theme_color_override("font_color", Color("66213c"))
	title.add_theme_constant_override("line_spacing", -18)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Georgia", "Times New Roman"])
	font.font_italic = true
	title.add_theme_font_override("font", font)
	menu.add_child(title)
	%Heading.add_theme_font_override("font", font)
	var resume := $Phone.duplicate(0) as Button
	var has_save := profile.data.has("chats") or profile.data.has("outfit")
	resume.text = "Продолжить" if has_save else "Новая игра"
	resume.pressed.connect(_begin.bind(has_save))
	menu.add_child(resume)
	_primary(resume)
	_primary($Go)
	for item in ["Новая игра", "Настройки"]:
		if item == "Новая игра" and not has_save:
			continue
		var button := $Phone.duplicate(0) as Button
		button.text = item
		menu.add_child(button)
		if item == "Новая игра":
			button.pressed.connect(_confirm)
		else:
			button.pressed.connect(_settings)
	for child in menu.get_children():
		if child is Button:
			child.custom_minimum_size.y = 78


func _primary(button: Button) -> void:
	button.add_theme_color_override("font_focus_color", Color("fff3dc"))
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, _frame("902243" if state == "normal" else "ac385b", 40))
		button.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("fff3dc"))


func _begin(resuming := false) -> void:
	playing = true
	menu.hide()
	$Modal.hide()
	_controls()
	if resuming:
		return
	if profile.temporary:
		_show_chat(true)
	elif chat.history.is_empty() and chat.dialogue.has("intro"):
		_intro()
	else:
		_show_chat()


func _intro() -> void:
	_room_line(chat.dialogue.intro, _show_chat, true)


func _room_line(text: String, on_finished: Callable, zoom_in := false) -> void:
	var opening := Button.new()
	add_child(opening)
	opening.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var line := Label.new()
	opening.add_child(line)
	line.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 84)
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.add_theme_color_override("font_shadow_color", Color("240818"))
	line.add_theme_constant_override("shadow_offset_y", 3)
	line.text = text
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.add_theme_font_override("font", title.get_theme_font("font"))
	line.add_theme_font_size_override("font_size", 36)
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.offsets = PackedFloat32Array([0.54, 0.96])
	fade.gradient.colors = PackedColorArray([Color("26091800"), Color("371024bb")])
	fade.fill_to = Vector2.DOWN
	var backdrop := StyleBoxTexture.new()
	backdrop.texture = fade
	backdrop.set_content_margin_all(84)
	for state in ["normal", "pressed", "hover", "focus", "disabled"]:
		opening.add_theme_stylebox_override(state, backdrop)
	# Keep the portrait centred as the camera pulls back to the full room.
	opening.self_modulate.a = 0.0
	var reveal := opening.create_tween()
	reveal.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if zoom_in:
		reveal.tween_method(_zoom_room, 1.0, 4.8, 1.35)
		reveal.tween_interval(0.18)
		reveal.tween_method(_zoom_room, 4.8, 1.0, 2.15)
	var typing := preload("story/narrative.gd").type_line(line)
	typing.pause()
	reveal.tween_property(opening, "self_modulate:a", 1.0, 0.35)
	reveal.tween_callback(typing.play)
	opening.grab_focus()
	opening.pressed.connect(func():
		if reveal.is_running():
			reveal.custom_step(30.0)
			return
		if typing.is_running():
			typing.custom_step(30.0)
			return
		opening.disabled = true
		var exit := opening.create_tween()
		exit.tween_property(opening, "modulate:a", 0.0, 0.24)
		exit.tween_callback(opening.queue_free)
		on_finished.call()
	)
	for node in [$Settings, $Phone, $Toggle, $Go]:
		node.hide()


func _zoom_room(zoom: float) -> void:
	var texture_size: Vector2 = $Room.texture.get_size()
	var covered := texture_size * maxf(size.x / texture_size.x, size.y / texture_size.y)
	var pivot := size * 0.5 + covered * (Vector2(0.438, 0.17) - Vector2(0.5, 0.5)) * (4.8 / 3.8)
	for node in [$Room, %Igor]:
		node.pivot_offset = pivot - node.position
		node.scale = Vector2.ONE * zoom


func _show_chat(resume_screen := false) -> void:
	$Modal.hide()
	var entering: bool = not $Chat.visible
	if resume_screen and $Chat.contacts and not profile.temporary:
		$Chat.show()
	else:
		$Chat.display(chat, story, _learn, story.id in profile.data.get("best", {}), profile.data, profile.temporary, resume_screen)
	if entering:
		if opened:
			_toggle()
		_place_phone(phone_fraction)
		_move_phone(1.0)


func _advance(id: String) -> void:
	if $Chat.closing:
		return
	chat.advance(id)
	if not replaying_chat and not profile.data.is_empty():
		$Error.visible = not profile.save(chat.snapshot(profile.data))
	_show_chat()


func _fit() -> void:
	if $Chat.closing:
		return
	if chat.dialogue.has("after"):
		_leave_phone()
		phone_slide.tween_callback(_room_line.bind(chat.dialogue.after, _open_wardrobe))
		return
	if not opened:
		_toggle()
	_leave_phone()


func _open_wardrobe() -> void:
	_controls()
	if not opened:
		_toggle()


func _leave_phone() -> void:
	_move_phone(0.0)


func _move_phone(target: float) -> void:
	if phone_slide:
		phone_slide.kill()
	phone_slide = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	$Chat.closing = target == 0.0
	phone_slide.tween_method(_place_phone, phone_fraction, target, 0.38)
	phone_slide.parallel().tween_method(_place_igor, portrait_zoom, target, 0.38)
	if target == 0.0:
		phone_slide.tween_callback($Chat.hide)


func _place_phone(value: float) -> void:
	phone_fraction = value
	$Chat.position.y = (1.0 - value) * size.y


func _focus_makeup(active: bool) -> void:
	if makeup_tween:
		makeup_tween.kill()
	makeup_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	makeup_tween.tween_method(func(value: float):
		makeup_focus = value
		_place_igor(portrait_zoom)
	, makeup_focus, 1.0 if active else 0.0, 0.32)


func _place_igor(requested_zoom: float) -> void:
	portrait_zoom = requested_zoom
	var zoom := minf(portrait_zoom, 1.0 - progress)
	%Igor.size = safe.size * Vector2(lerpf(0.42, 0.47, zoom), lerpf(1.0, 1.48, zoom))
	%Igor.position = safe.position + Vector2(safe.size.x * 0.035 * (1.0 - zoom), 0)
	var focus := makeup_focus * progress
	%Igor.material = portrait_material if focus > 0.5 else null
	if focus > 0.0:
		# Keep the head centered in the left pane as the full sprite grows.
		var height := minf(safe.size.y * 4.2, safe.size.x * 2.5)
		var portrait := Vector2(%Igor.CANVAS.x / %Igor.CANVAS.y, 1.0) * height
		var origin := safe.position + Vector2(safe.size.x * 0.245 - portrait.x * 0.5, 0)
		%Igor.size = %Igor.size.lerp(portrait, focus)
		%Igor.position = %Igor.position.lerp(origin, focus)


func _room_transition() -> void:
	for node in [$Settings, $Toggle, $Phone, $Go]:
		node.modulate.a = 0.0
		node.create_tween().tween_property(node, "modulate:a", 1.0, 0.3).from(0.0)


func _equip(id: String) -> void:
	_apply_outfit(Catalog.equip(outfit, id))


func _reset_category(category: int) -> void:
	_apply_outfit(outfit.filter(func(id): return Catalog.ITEMS[id].tab != category))


func _apply_outfit(ids: Array) -> void:
	outfit = ids
	%Igor.wear(outfit)
	$Wardrobe.mark(outfit)
	if not profile.data.is_empty():
		var next := profile.data.duplicate()
		next.outfit = outfit
		$Error.visible = not profile.save(next)


func _frame(fill: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color("d9a77f")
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
	menu.size = Vector2(570, 0)
	menu.position = safe.get_center() + Vector2(safe.size.x * 0.21, 0) - menu.size / 2
	$Settings.size = Vector2(80, 80)
	$Settings.position = safe.position
	_center_dialog()
	$Error.position = safe.position + Vector2(0, 250)
	$Toggle.size = Vector2(108, 72)
	$Toggle.position = safe.end - $Toggle.size
	$Phone.size = $Toggle.size
	$Phone.position = $Toggle.position - Vector2($Phone.size.x + 20, 0)
	$Go.size = Vector2(280, 88)
	$Go.position = $Phone.position - Vector2(300, 8)
	$Meeting.arrange(safe)
	if is_instance_valid(practice):
		practice.arrange(safe)
		games_return.position = safe.position
	$Chat.arrange(safe)
	$Wardrobe.size = Vector2(minf(safe.size.x * 0.52, 820), safe.size.y - 180)
	_place_phone(phone_fraction)
	_place_panel(progress)


func _place_panel(value: float) -> void:
	progress = value
	_place_igor(portrait_zoom)
	$Wardrobe.visible = value > 0
	$Wardrobe.position.y = safe.position.y
	$Wardrobe.position.x = lerpf(size.x + 16, safe.end.x - $Wardrobe.size.x, value)


func _toggle(animate := true) -> void:
	opened = not opened
	$Go.visible = not $Chat.visible and opened and chat.options().is_empty()
	$Toggle.tooltip_text = "Закрыть" if opened else "Гардероб"
	$Toggle.icon = preload("story/icons/return.svg") if opened else preload("story/icons/hanger.svg")
	if slide:
		slide.kill()
	var target := 1.0 if opened else 0.0
	if not animate:
		_place_panel(target)
		return
	slide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide.tween_method(_place_panel, progress, target, 0.32)


func _home_icon(button: Button, title: String, texture: Texture2D) -> void:
	button.text = ""
	button.tooltip_text = title
	if button != $Settings:
		button.icon = texture
		$Wardrobe.style_tab(button)
		return
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.draw.connect(_draw_home_icon.bind(button, texture))
	button.mouse_entered.connect(button.queue_redraw)
	button.mouse_exited.connect(button.queue_redraw)


func _draw_home_icon(button: Button, texture: Texture2D) -> void:
	var hover := button.is_hovered() or button.is_pressed()
	var rect := Rect2(10, 10, 60, 60)
	button.draw_texture_rect(texture, rect.grow(3), false, Color("fff5df"))
	button.draw_texture_rect(texture, rect, false, Color("cf285c" if hover else "832043"))


func _center_dialog() -> void:
	$Modal/Options.reset_size()
	$Modal/Options.position = safe.get_center() - $Modal/Options.size / 2
	close_settings.position = $Modal/Options.position + Vector2($Modal/Options.size.x - 74, 10)


func _dialog(confirm: bool) -> void:
	%Heading.text = "Новая игра" if confirm else "Настройки"
	%Warning.visible = confirm
	if debug_toggle:
		debug_toggle.visible = not confirm
	%MainMenu.visible = playing and not confirm
	%Exit.visible = not confirm
	%NewGame.visible = confirm or playing
	%NewGame.text = "Начать заново" if confirm else "Новая игра"
	%Back.visible = confirm
	%Back.text = "Отмена"
	close_settings.visible = not confirm
	%Back.size_flags_horizontal = SIZE_SHRINK_CENTER
	$Modal.show()
	_center_dialog()
	_center_dialog.call_deferred()
	if confirm:
		%Back.grab_focus()
	else:
		close_settings.grab_focus()
	$Modal/Options.create_tween().tween_property($Modal/Options, "modulate:a", 1.0, 0.2).from(0.0)


func _settings() -> void:
	_dialog(false)


func _confirm() -> void:
	_dialog(true)


func _new_game() -> void:
	if %Warning.visible:
		_reset()
	else:
		_confirm()


func _back() -> void:
	if playing and %Warning.visible:
		_settings()
	else:
		$Modal.hide()


func _input(event: InputEvent) -> void:
	if is_instance_valid(games):
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_games_back()
		return
	if is_instance_valid(fit_editor):
		return
	if fit_button and _fit_available() and event is InputEventKey and event.pressed and event.keycode==KEY_F7:
		get_viewport().set_input_as_handled()
		_edit_fit()
		return
	if $Modal.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _meet() -> void:
	if opened:
		_toggle()
	$Modal.hide()
	for node in [$Settings, $Toggle, $Phone]:
		node.hide()
	var date := story.duplicate(true)
	if date.get("event_gift") == "lost-pink" and "lost-pink" in $Wardrobe.gifts:
		date.questions.back().text = "Игорь, спокойно. Твоя сумочка уже дома. А у него откуда ещё одна такая же?!"
		date.erase("event_gift")
	$Meeting.start(date, outfit)


func _learn(fact: String) -> bool:
	if not fact or profile.data.is_empty():
		return false
	var next := profile.data.duplicate(true)
	var facts: Dictionary = next.get_or_add("facts", {})
	var known: Array = facts.get_or_add(story.person, [])
	if fact not in known:
		known.append(fact)
		$Error.visible = not profile.save(next)
		return not $Error.visible
	return true


func _select(n: int) -> void:
	replaying_chat = false
	story = Campaign.story(n)
	chat.select(n, story, profile.data)
	$Go.visible = not $Chat.visible and opened and chat.options().is_empty()


func _switch(n: int, from_contacts := false) -> void:
	if $Chat.visible and $Chat.closing:
		return
	if n >= 1 and n <= (Campaign.LAST if profile.temporary else Campaign.current(profile.data)):
		_select(n)
		if from_contacts and chat.options().is_empty():
			replaying_chat = true
			chat.restore({})
			chat.advance(chat.options()[0])
		if not $Chat.visible and chat.history.is_empty() and chat.dialogue.has("intro"):
			_intro()
		else:
			_show_chat()


func _reset() -> void:
	if not profile.data.is_empty() and profile.save({"version": profile.VERSION, "count": 0}):
		restarting = true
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
		var item: Dictionary = Catalog.ITEMS[id]
		$Meeting.show_gift(id)
		$Meeting._label("В гардеробе — сумочка «" + item.title + "»", 24)


func _finish() -> void:
	var next: Dictionary = $Meeting.attempt.finish(profile.data)
	var saved := not profile.data.is_empty() and profile.save(next)
	$Error.visible = not saved
	var gift := ""
	var awarded: String = $Meeting.attempt.awarded_gift
	if saved and not awarded.is_empty():
		gift = Catalog.ITEMS[awarded].title
		if story.has("gift_pool"):
			var kind := {0: "топ", 2: "тени", 3: "сумочка", 4: "кулон", 5: "туфли"}
			if awarded == "countess-boots":
				kind[5] = "ботильоны"
			elif awarded == "orange-season-top":
				kind[0] = "кофта"
			elif awarded == "orange-season-pants":
				kind[0] = "брюки"
			elif awarded == "chocolate-skirt":
				kind[0] = "юбка"
			gift = kind[Catalog.ITEMS[awarded].tab] + " «" + gift + "»"
		$Wardrobe.gifts = next.gifts
		$Wardrobe.show_tab($Wardrobe.tab)
	$Meeting.result(gift, Campaign.total(next))


func _home() -> void:
	var fade := create_tween()
	fade.tween_property($Meeting, "modulate:a", 0.0, 0.25)
	await fade.finished
	$Meeting.hide()
	_controls()
	for node in [$Settings, $Toggle, $Phone, %Igor]:
		node.show()
	var latest := Campaign.current(profile.data)
	if not profile.temporary and latest > chat.number:
		_switch(latest)
