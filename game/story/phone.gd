extends ColorRect

signal selected(id: String)
signal dismissed
signal fitting
signal switched(number: int)

const Draft := preload("draft.gd")
var panel := PanelContainer.new()
var column := VBoxContainer.new()
var chat_area := MarginContainer.new()
var scroll := ScrollContainer.new()
var messages := VBoxContainer.new()
var actions := VBoxContainer.new()
var clock := Label.new()
var icons := HBoxContainer.new()
var heading := Label.new()
var next_id := ""
var notes := PanelContainer.new()
var facts := VBoxContainer.new()
var navigation := HBoxContainer.new()
var tap_start := Vector2.ZERO
var tapping := false
var closing := false
var previous_count := 0
var contact_number := 0
var contacts := false
var tracking_contacts := false
var dragging_contacts := false
var scroll_start := 0
var scroll_velocity := 0.0
var last_drag_ms := 0
var inertia: Tween
var debug_contacts := false
var progress_data: Dictionary
var caption := Label.new()
var back := Button.new()


func _ready() -> void:
	add_child(panel)
	color = Color.TRANSPARENT
	var frame := _box("ffffff", 26)
	frame.set_corner_radius_all(64)
	frame.set_border_width_all(10)
	frame.border_color = Color("201a20")
	frame.shadow_color = Color("29152933")
	frame.shadow_size = 14
	frame.shadow_offset = Vector2(0, 7)
	panel.add_theme_stylebox_override("panel", frame)
	var status := HBoxContainer.new()
	column.add_child(status)

	clock.text = Time.get_time_string_from_system().left(5)
	clock.add_theme_color_override("font_color", Color.BLACK)
	clock.add_theme_font_size_override("font_size", 20)
	clock.custom_minimum_size.x = 80
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_child(clock)
	status.add_spacer(false)
	var island := Panel.new()
	island.custom_minimum_size = Vector2(135, 32)
	island.add_theme_stylebox_override("panel", _box("121014", 15))
	status.add_child(island)
	status.add_spacer(false)
	icons.custom_minimum_size.x = 80
	icons.alignment = BoxContainer.ALIGNMENT_END
	status.add_child(icons)
	for texture in [preload("icons/reception-4.svg"), preload("icons/wifi.svg"), preload("icons/battery-full.svg")]:
		icons.add_child(_icon(texture, 28 if texture == preload("icons/battery-full.svg") else 22))
	column.add_child(navigation)
	back.text = "Чаты"
	back.flat = true
	back.custom_minimum_size.x = 80
	back.add_theme_font_size_override("font_size", 19)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		back.add_theme_color_override(state, Color("0065cc"))
	for state in ["normal", "hover", "pressed", "focus"]:
		back.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	back.pressed.connect(_back)
	navigation.add_child(back)
	panel.add_child(column)
	column.add_theme_constant_override("separation", 8)
	navigation.add_child(heading)
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 80
	navigation.add_child(spacer)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("662e4a"))
	heading.add_theme_font_size_override("font_size", 36)
	var divider := ColorRect.new()
	divider.color = Color("24243820")
	divider.custom_minimum_size.y = 1
	column.add_child(divider)
	# Clip at the phone bezel, keeping the resting message positions inset.
	column.add_child(chat_area)
	chat_area.size_flags_vertical = SIZE_EXPAND_FILL
	chat_area.add_child(scroll)
	var inset := MarginContainer.new()
	inset.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(inset)
	for side in ["margin_left", "margin_right"]:
		var gap := int(frame.content_margin_left) - frame.border_width_left
		chat_area.add_theme_constant_override(side, -gap)
		inset.add_theme_constant_override(side, gap)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	inset.add_child(messages)
	messages.size_flags_horizontal = SIZE_EXPAND_FILL
	messages.add_theme_constant_override("separation", 12)
	column.add_child(actions)
	actions.add_theme_constant_override("separation", 8)
	var bar := Panel.new()
	bar.custom_minimum_size = Vector2(128, 6)
	bar.size_flags_horizontal = SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("panel", _box("17171a", 0))
	column.add_child(bar)
	column.add_child(notes)
	column.move_child(notes, bar.get_index())
	notes.size_flags_vertical = SIZE_EXPAND_FILL
	notes.hide()
	notes.add_theme_stylebox_override("panel", _box("fffcf4", 14))
	var stack := VBoxContainer.new()
	notes.add_child(stack)
	stack.add_theme_constant_override("separation", 18)
	caption.text = "Заметки"
	caption.add_theme_font_size_override("font_size", 24)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_color", Color("29241e"))
	stack.add_child(caption)
	var viewport := ScrollContainer.new()
	viewport.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	viewport.size_flags_vertical = SIZE_EXPAND_FILL
	viewport.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	stack.add_child(viewport)
	facts.size_flags_horizontal = SIZE_EXPAND_FILL
	facts.add_theme_constant_override("separation", 16)
	viewport.add_child(facts)
	_button("Готово", _back, stack)
	var done := stack.get_child(-1) as Button
	for state in ["normal", "hover", "pressed"]:
		done.add_theme_stylebox_override(state, _box("ffefc2", 10))
		done.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("905600"))


func _input(event: InputEvent) -> void:
	if closing or not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()
		return
	if contacts and not notes.visible:
		_scroll_contacts(event)
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if notes.visible:
		return
	if event.pressed:
		tapping = false
		var target := get_viewport().gui_get_hovered_control()
		while target:
			if target is BaseButton or target is ScrollBar:
				return
			target = target.get_parent_control()
		tapping = true
		tap_start = event.position
	elif tapping:
		tapping = false
		if next_id and tap_start.distance_to(event.position) < 10:
			get_viewport().set_input_as_handled()
			selected.emit(next_id)


func _scroll_contacts(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_stop_inertia()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		tracking_contacts = event.pressed and scroll.get_global_rect().has_point(event.position)
		if tracking_contacts:
			dragging_contacts = false
			scroll_velocity = 0.0
			tap_start = event.position
			scroll_start = scroll.scroll_vertical
		elif dragging_contacts:
			if Time.get_ticks_msec() - last_drag_ms < 80 and absf(scroll_velocity) > 60:
				var bar := scroll.get_v_scroll_bar()
				var travel := clampf(scroll_velocity * 0.1, -130.0, 130.0)
				var target := clampf(scroll.scroll_vertical + travel, 0.0, maxf(0.0, bar.max_value - bar.page))
				inertia = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				inertia.tween_property(scroll, "scroll_vertical", roundi(target), 0.2)
			# The row receives the release after _input.
			set_deferred("dragging_contacts", false)
	elif tracking_contacts and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var delta_y: float = event.position.y - tap_start.y
		if dragging_contacts or absf(delta_y) >= 10:
			dragging_contacts = true
			last_drag_ms = Time.get_ticks_msec()
			scroll_velocity = -event.velocity.y
			scroll.scroll_vertical = scroll_start - roundi(delta_y)


func _stop_inertia() -> void:
	if inertia:
		inertia.kill()
		inertia = null


func _open_contact(number: int) -> void:
	if not dragging_contacts:
		switched.emit(number)


func _appear(node: Control, delay := 0.0) -> void:
	node.modulate.a = 0.0
	node.create_tween().tween_property(node, "modulate:a", 1.0, 0.22).set_delay(delay)


func arrange(area: Rect2) -> void:
	panel.size = Vector2(minf(400, area.size.x), minf(820, area.size.y))
	panel.position = area.get_center() + Vector2(area.size.x * 0.235, 0) - panel.size / 2


func _back() -> void:
	_stop_inertia()
	if closing:
		return
	tapping = false
	if notes.visible:
		notes.hide()
		chat_area.show()
		actions.show()
		_appear(actions)
		actions.get_child(0).grab_focus()
	elif contacts or next_id == Draft.FIRST:
		dismissed.emit()
	else:
		_show_contacts()


func _clear_rows() -> void:
	for container in [messages, actions]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()


func _show_contacts() -> void:
	contacts = true
	tracking_contacts = false
	dragging_contacts = false
	next_id = ""
	_clear_rows()
	heading.text = "Чаты"
	back.text = "Выйти"
	var campaign := preload("campaign.gd")
	var last := campaign.LAST if debug_contacts else campaign.current(progress_data)
	for n in range(1, last + 1):
		var contact: String = Draft.CHATS[n].contact
		var best: int = progress_data.get("best", {}).get(campaign.key(n), -1)
		var row := Button.new()
		row.pressed.connect(_open_contact.bind(n))
		messages.add_child(row)
		_appear(row)
		row.custom_minimum_size.y = 82
		for state in ["normal", "hover", "pressed"]:
			var fill := "eaf3ff" if n == contact_number else "f5f5f7"
			row.add_theme_stylebox_override(state, _box(fill if state == "normal" else "d3e6ff", 12))
		var content := HBoxContainer.new()
		row.add_child(content)
		content.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
		content.add_theme_constant_override("separation", 10)
		var crop := AtlasTexture.new()
		crop.atlas = campaign.portrait(n)
		var width := crop.atlas.get_width()
		var side := width if n == 11 else int(width * 0.65)
		crop.region = Rect2((width - side) * 0.5, 0, side, side)
		var circle := Panel.new()
		circle.custom_minimum_size = Vector2(56, 56)
		circle.size_flags_vertical = SIZE_SHRINK_CENTER
		var disc := StyleBoxFlat.new()
		var initials := ""
		for word in contact.split(" ", false):
			initials += word.left(1).to_upper()
		var hue := float(initials.hash() % 360) / 360.0
		var tint := _gradient(Color.from_hsv(hue, 0.15, 1.0),
				Color.from_hsv(fposmod(hue + 0.07, 1.0), 0.42, 0.91), 56.0)
		tint.set_shader_parameter("tint_all", true)
		circle.material = tint
		disc.set_corner_radius_all(28)
		disc.corner_detail = 12
		circle.add_theme_stylebox_override("panel", disc)
		circle.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		content.add_child(circle)
		var avatar := _icon(crop, 48)
		circle.add_child(avatar)
		avatar.position = Vector2(4, 8)
		if best < 0 and not debug_contacts:
			avatar.modulate = Color.BLACK
		avatar.size = Vector2(48, 48)
		var name_label := Label.new()
		name_label.text = contact
		name_label.size_flags_horizontal = SIZE_EXPAND_FILL
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_label.add_theme_font_size_override("font_size", 18)
		name_label.add_theme_color_override("font_color", Color("25252a"))
		content.add_child(name_label)
		if campaign.key(n) in progress_data.get("completed", []):
			var check := Label.new()
			check.text = "✓"
			check.add_theme_color_override("font_color", Color("0074ed"))
			content.add_child(check)
		if best >= 0:
			var heart := _icon(preload("icons/heart-fill.svg"), 18)
			heart.modulate = Color("d63c65")
			content.add_child(heart)
			var score := Label.new()
			score.text = "%d/100" % best
			score.add_theme_color_override("font_color", Color("662e4a"))
			content.add_child(score)
			row.tooltip_text = "Лучший результат"
		for child in content.get_children():
			child.mouse_filter = MOUSE_FILTER_IGNORE
		content.mouse_filter = MOUSE_FILTER_IGNORE
	scroll.scroll_vertical = 0


func display(chat: RefCounted, hints: Array, replay: bool, profile: Dictionary, unlock_all := false, show_list := false) -> void:
	_stop_inertia()
	debug_contacts = OS.is_debug_build() and unlock_all
	if contacts or next_id == Draft.FIRST:
		_appear(navigation)
	var entering := not visible
	var old_count: int = previous_count if contact_number == chat.number and not entering and not contacts else chat.history.size()
	contact_number = chat.number
	previous_count = chat.history.size()
	tapping = false
	next_id = ""
	notes.hide()
	_clear_rows()
	contacts = false
	progress_data = profile
	back.text = "Чаты"
	chat_area.show()
	actions.show()
	show()
	var list_only := debug_contacts and show_list
	var intro: bool = chat.history.is_empty() and not list_only
	var frame := panel.get_theme_stylebox("panel") as StyleBoxFlat
	frame.bg_color = Color("913757") if intro else Color.WHITE
	panel.material = _gradient(Color("662453"), Color("e48286"), 820.0) if intro else null
	icons.modulate = Color.WHITE if intro else Color.BLACK
	clock.add_theme_color_override("font_color", icons.modulate)
	navigation.get_child(0).visible = not intro
	navigation.get_child(2).visible = not intro
	clock.text = "" if intro else Time.get_time_string_from_system().left(5)
	heading.text = Time.get_time_string_from_system().left(5) if intro else chat.contact
	heading.add_theme_color_override("font_color", Color.WHITE if intro else Color("1d1921"))
	heading.add_theme_font_size_override("font_size", 76 if intro else 23)
	if list_only:
		_show_contacts()
		return
	if intro:
		next_id = Draft.FIRST
		var note := Button.new()
		note.text = chat.dialogue.get("notice", chat.lines[Draft.FIRST].text)
		var sender := Label.new()
		sender.text = chat.contact
		sender.add_theme_font_size_override("font_size", 21)
		sender.add_theme_color_override("font_color", Color("211922"))
		sender.add_theme_constant_override("outline_size", 2)
		sender.add_theme_color_override("font_outline_color", Color("211922"))
		sender.position = Vector2(17, 10)
		note.add_child(sender)
		var now := Label.new()
		now.text = "сейчас"
		now.add_theme_font_size_override("font_size", 17)
		now.add_theme_color_override("font_color", Color("756f78"))
		note.add_child(now)
		now.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT, PRESET_MODE_MINSIZE, 16)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.alignment = HORIZONTAL_ALIGNMENT_LEFT
		note.add_theme_font_size_override("font_size", 20)
		for state in ["normal", "hover", "pressed"]:
			var skin := _box("ffffffef" if state == "normal" else "ffffff", 17)
			skin.content_margin_top = 44
			note.add_theme_stylebox_override(state, skin)
			note.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("39202d"))
		note.pressed.connect(selected.emit.bind(Draft.FIRST))
		messages.add_child(note)
		note.add_theme_color_override("font_focus_color", Color("39202d"))
		note.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		note.grab_focus()
		_appear(note, 0.16)
		return
	for id in chat.history:
		var line: Dictionary = chat.lines[id]
		var fresh := messages.get_child_count() >= old_count
		if fresh and old_count > 0 and not line.has("mine"):
			var indicator := Label.new()
			indicator.text = "Печатает..."
			indicator.add_theme_color_override("font_color", Color("707078"))
			indicator.add_theme_font_size_override("font_size", 18)
			indicator.visible_characters = indicator.text.length() - 2
			messages.add_child(indicator)
			var dots := indicator.create_tween()
			for count in [2, 3]:
				dots.tween_interval(0.33)
				dots.tween_callback(indicator.set_visible_characters.bind(indicator.text.length() - 3 + count))
			_appear(indicator)
			scroll.set_deferred("scroll_vertical", 100000)
			await get_tree().create_timer(1.0).timeout
			if not is_instance_valid(indicator) or indicator.get_parent() != messages or closing or not visible:
				return
			messages.remove_child(indicator)
			indicator.queue_free()
		_bubble(line.text, line.has("mine"), fresh, chat.times.get(id, "--:--"))
	var choices: Array = chat.options()
	if choices.size() == 1:
		next_id = choices[0]
	for id in choices:
		var title: String = chat.lines[id].text
		if choices.size() == 1 and not chat.lines[id].has("mine"):
			title = "Дальше"
		_button(title + "  →", selected.emit.bind(id))
	if choices.is_empty():
		if not hints.is_empty():
			for child in facts.get_children():
				facts.remove_child(child)
				child.queue_free()
			for hint in hints:
				var entry := HBoxContainer.new()
				entry.add_theme_constant_override("separation", 12)
				var lower: String = hint.to_lower()
				var negative := lower.contains("не люб") or lower.contains("не нрав")
				var heart := _icon(preload("icons/heartbreak-fill.svg") if negative else preload("icons/heart-fill.svg"), 22)
				heart.modulate = Color("736477" if negative else "d63c65")
				entry.add_child(heart)
				var text := Label.new()
				text.text = hint
				text.size_flags_horizontal = SIZE_EXPAND_FILL
				text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				text.add_theme_font_size_override("font_size", 21)
				text.add_theme_color_override("font_color", Color("39202d"))
				entry.add_child(text)
				facts.add_child(entry)
			_button("Заметки", func():
				chat_area.hide()
				actions.hide()
				notes.show()
				_appear(notes)
				notes.get_child(0).get_child(-1).grab_focus()
			)
		_button("Повторить встречу" if replay else "Открыть гардероб  →", fitting.emit)
	for action in actions.get_children():
		_appear(action)
	actions.get_child(0).grab_focus()
	await get_tree().process_frame
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func _bubble(content: String, mine: bool, animate: bool, timestamp: String) -> void:
	var row := MarginContainer.new()
	row.add_theme_constant_override("margin_left" if mine else "margin_right", 44)
	messages.add_child(row)
	var label := Label.new()
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE if mine else Color("19191b"))
	var skin := _box("007aff" if mine else "eeeef1", 13)
	skin.content_margin_bottom = 24
	label.add_theme_stylebox_override("normal", skin)
	if mine:
		label.material = _gradient(Color("168bff"), Color("006ada"), 110.0)
	row.add_child(label)
	var stamp := Label.new()
	stamp.text = timestamp
	stamp.add_theme_font_size_override("font_size", 14)
	var ink := Color("d8efff" if mine else "6b6b75")
	stamp.add_theme_color_override("font_color", ink)
	stamp.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_child(stamp)
	stamp.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE)
	stamp.position -= Vector2(36 if mine else 12, 4)
	if mine:
		for i in 2:
			var tick := Line2D.new()
			tick.points = PackedVector2Array([Vector2(0, 5), Vector2(4, 9), Vector2(13, 0)])
			tick.width = 1.8
			tick.antialiased = true
			tick.default_color = ink
			tick.position = Vector2(stamp.size.x + 6 + i * 5, stamp.size.y * 0.5 - 4)
			stamp.add_child(tick)
			if animate and i == 1:
				tick.hide()
				tick.create_tween().tween_callback(tick.show).set_delay(0.5)
	if animate:
		var start := 400 if mine else -400
		var move := _offset_bubble.bind(row, mine)
		move.call(start)
		row.create_tween().tween_method(move, start, 0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _offset_bubble(offset: int, row: MarginContainer, mine: bool) -> void:
	# Keep the text width fixed while the container positions the bubble.
	row.add_theme_constant_override("margin_left", (44 if mine else 0) + offset)
	row.add_theme_constant_override("margin_right", (0 if mine else 44) - offset)


func _button(title: String, callback: Callable, parent: VBoxContainer = actions) -> void:
	var button := Button.new()
	button.text = title.trim_suffix("  →")
	if title.ends_with("→"):
		var arrow := _icon(preload("icons/chevron-right.svg"), 18)
		arrow.modulate = Color("0074ed")
		button.add_child(arrow)
		arrow.set_anchors_preset(PRESET_CENTER_RIGHT)
		arrow.offset_left = -32
		arrow.offset_right = -14
		arrow.offset_top = -9
		arrow.offset_bottom = 9
	button.custom_minimum_size.y = 54
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT if title.ends_with("→") else HORIZONTAL_ALIGNMENT_CENTER
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 19)
	for state in ["normal", "hover", "pressed"]:
		var skin := _box("eaf3ff" if state == "normal" else "d3e6ff", 9)
		skin.content_margin_left = 16
		skin.content_margin_right = 38 if title.ends_with("→") else 16
		button.add_theme_stylebox_override(state, skin)
		button.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("0074ed" if state == "normal" else "003e88"))
	button.add_theme_color_override("font_focus_color", Color("005bbc"))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.pressed.connect(callback)
	parent.add_child(button)


func _box(fill: String, inset: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(fill)
	box.set_corner_radius_all(inset + 6)
	box.set_content_margin_all(inset)
	return box

func _icon(texture: Texture2D, width: int) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(width, width)
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	return icon


func _gradient(top: Color, bottom: Color, extent: float) -> ShaderMaterial:
	var material_ui := ShaderMaterial.new()
	material_ui.shader = preload("phone.gdshader")
	material_ui.set_shader_parameter("top", top)
	material_ui.set_shader_parameter("bottom", bottom)
	material_ui.set_shader_parameter("extent", extent)
	return material_ui
