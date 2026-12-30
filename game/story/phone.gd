extends ColorRect

signal selected(id: String)
signal dismissed
signal fitting
signal switched(number: int)

const Feed := preload("social_view.gd")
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
var page_mask := PanelContainer.new()
var page_bounds := MarginContainer.new()
var page_inset := MarginContainer.new()
var page_scroll := ScrollContainer.new()
var checked_posts := {}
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
var wheel_target := 0.0
var scroll_velocity := 0.0
var last_drag_ms := 0
var inertia: Tween
var debug_contacts := false
var progress_data: Dictionary
var paper: StyleBoxFlat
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
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	bar.size_flags_horizontal = SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("panel", _box("17171a", 0))
	column.add_child(bar)
	column.add_child(notes)
	column.move_child(notes, bar.get_index())
	notes.size_flags_vertical = SIZE_EXPAND_FILL
	_close_page()
	paper = _box("fffbef", 15)
	paper.border_color = Color("efe4cb")
	paper.set_border_width_all(1)
	notes.add_theme_stylebox_override("panel", paper)
	notes.draw.connect(_paper_lines)
	var stack := VBoxContainer.new()
	notes.add_child(stack)
	stack.add_theme_constant_override("separation", 18)
	caption.text = "Заметки"
	caption.add_theme_font_size_override("font_size", 23)
	var name_inset := _box("00000000", 5)
	name_inset.content_margin_right = 38
	caption.add_theme_stylebox_override("normal", name_inset)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_color", Color("29241e"))
	stack.add_child(caption)
	page_scroll.follow_focus = true
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page_bounds.size_flags_vertical = SIZE_EXPAND_FILL
	page_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	stack.add_child(page_bounds)
	page_bounds.add_child(page_mask)
	page_mask.add_child(page_scroll)
	facts.size_flags_horizontal = SIZE_EXPAND_FILL
	facts.add_theme_constant_override("separation", 16)
	page_inset.size_flags_horizontal = SIZE_EXPAND_FILL
	page_scroll.add_child(page_inset)
	page_inset.add_child(facts)


func _input(event: InputEvent) -> void:
	if closing or not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()
		return
	_scroll_list(event, page_scroll if notes.visible else scroll)
	if contacts or notes.visible or dragging_contacts:
		tapping = false
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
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


func _scroll_list(event: InputEvent, list: ScrollContainer) -> void:
	var in_chat := list == scroll and not contacts
	if event is InputEventMouseButton and event.pressed:
		if in_chat and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and list.get_global_rect().has_point(event.position):
			var bar := list.get_v_scroll_bar()
			var direction := 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
			var start := wheel_target if inertia and inertia.is_running() and (wheel_target - list.scroll_vertical) * direction > 0 else float(list.scroll_vertical)
			_stop_inertia()
			wheel_target = clampf(start + direction * 78.0 * event.factor, 0.0, maxf(0.0, bar.max_value - bar.page))
			inertia = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			inertia.tween_property(list, "scroll_vertical", roundi(wheel_target), 0.28)
			get_viewport().set_input_as_handled()
			return
		_stop_inertia()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		tracking_contacts = event.pressed and list.get_global_rect().has_point(event.position)
		if tracking_contacts:
			dragging_contacts = false
			scroll_velocity = 0.0
			tap_start = event.position
			scroll_start = list.scroll_vertical
		elif dragging_contacts:
			if Time.get_ticks_msec() - last_drag_ms < 80 and absf(scroll_velocity) > 60:
				var bar := list.get_v_scroll_bar()
				var duration := 0.52 if in_chat else 0.2
				var limit := 420.0 if in_chat else 130.0
				var travel := clampf(scroll_velocity * duration * 0.5, -limit, limit)
				var target := clampf(list.scroll_vertical + travel, 0.0, maxf(0.0, bar.max_value - bar.page))
				inertia = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				inertia.tween_property(list, "scroll_vertical", roundi(target), duration)
			# The row receives the release after _input.
			set_deferred("dragging_contacts", false)
	elif tracking_contacts and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var delta_y: float = event.position.y - tap_start.y
		if dragging_contacts or absf(delta_y) >= 10:
			dragging_contacts = true
			last_drag_ms = Time.get_ticks_msec()
			scroll_velocity = -event.velocity.y
			list.scroll_vertical = scroll_start - roundi(delta_y)


func _stop_inertia() -> void:
	wheel_target = scroll.scroll_vertical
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
		_close_page()
		heading.text = Draft.CHATS[contact_number].contact
		back.text = "Чаты"
		tracking_contacts = false
		dragging_contacts = false
		chat_area.show()
		actions.show()
		_appear(actions)
		_focus_action()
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
		var person := Feed.new(contact, campaign.portrait(n), n, best >= 0 or debug_contacts)
		content.add_child(person.avatar(56))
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


func display(chat: RefCounted, story: Dictionary, learn: Callable, replay: bool, profile: Dictionary, unlock_all := false, show_list := false) -> void:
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
	_close_page()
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
		var known: Array = profile.get("facts", {}).get(story.person, []).duplicate()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		actions.add_child(row)
		_nav_item(row, "Заметки", _show_notes.bind(story.facts, known))
		_nav_item(row, "Соцсети", _show_feed.bind(story, known, learn))
		_nav_item(row, "Гардероб", fitting.emit)
		if replay:
			row.get_child(2).tooltip_text = "Повторить встречу"
	for action in actions.get_children():
		_appear(action)
	_focus_action()
	await get_tree().process_frame
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func _close_page() -> void:
	notes.hide()
	(panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color.WHITE
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("1d1921"))
	navigation.get_child(2).show()


func _page(title: String, subtitle: String = "") -> void:
	for child in facts.get_children():
		facts.remove_child(child)
		child.queue_free()
	chat_area.hide()
	actions.hide()
	back.text = "Назад"
	heading.text = title
	caption.visible = not subtitle.is_empty()
	caption.text = subtitle
	facts.add_theme_constant_override("separation", 16 if caption.visible else 9)
	notes.queue_redraw()
	# Extend the feed to the inner bezel, keeping ordinary posts inset.
	var frame := panel.get_theme_stylebox("panel") as StyleBoxFlat
	if caption.visible:
		page_mask.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED
		page_mask.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		var mask := StyleBoxFlat.new()
		mask.bg_color = frame.bg_color
		mask.corner_radius_bottom_left = frame.corner_radius_bottom_left - frame.border_width_left
		mask.corner_radius_bottom_right = frame.corner_radius_bottom_right - frame.border_width_right
		mask.corner_detail = 16
		page_mask.add_theme_stylebox_override("panel", mask)
		page_mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var edge := int(frame.content_margin_left) - frame.border_width_left if not caption.visible else 0
	var gap := column.get_theme_constant("separation") if not caption.visible else 0
	for side in ["margin_left", "margin_right"]:
		page_bounds.add_theme_constant_override(side, -edge)
		page_inset.add_theme_constant_override(side, edge)
	page_bounds.add_theme_constant_override("margin_top", -gap)
	var bottom := edge + gap + 6 if not caption.visible else 0
	page_bounds.add_theme_constant_override("margin_bottom", -bottom)
	page_inset.add_theme_constant_override("margin_bottom", bottom)
	if caption.visible:
		notes.add_theme_stylebox_override("panel", paper)
	else:
		(panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color("edf1f5")
		notes.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		heading.add_theme_color_override("font_color", Color("265d95"))
	notes.show()
	_appear(notes)
	back.grab_focus()
	page_scroll.scroll_vertical = 0


func _paper_lines() -> void:
	if not caption.visible:
		return
	var width := notes.size.x
	for y in range(60, int(notes.size.y) - 12, 28):
		notes.draw_line(Vector2(10, y), Vector2(width - 10, y), Color("e4e6df"))
	notes.draw_line(Vector2(31, 52), Vector2(31, notes.size.y - 10), Color("efc9c4"))
	notes.draw_colored_polygon(PackedVector2Array([Vector2(width - 45, 0), Vector2(width - 23, 0),
		Vector2(width - 23, 42), Vector2(width - 34, 34), Vector2(width - 45, 42)]), Color("d9607e"))


func _show_notes(descriptions: Dictionary, known: Array) -> void:
	_page("Заметки", Draft.CHATS[contact_number].contact)
	for key in known:
		if not descriptions.has(key):
			continue
		var hint: String = descriptions[key]
		var lower := hint.to_lower()
		var negative := lower.contains("не люб") or lower.contains("не нрав")
		var category := "На свидании"
		var accent := Color("a13d60")
		var fill := "ffe6ed"
		if key in ["style", "white"]:
			category = "Образ"
			accent = Color("645097")
			fill = "eee8ff"
		elif key in ["lemon_tart", "share"]:
			category = "Десерт"
			accent = Color("895615")
			fill = "ffedbf"
		if negative:
			category = "Не нравится"
		var card := PanelContainer.new()
		var skin := _box(fill, 13)
		skin.set_corner_radius_all(10)
		skin.shadow_color = Color("54332418")
		skin.shadow_offset = Vector2(1, 3)
		skin.shadow_size = 2
		card.add_theme_stylebox_override("panel", skin)
		facts.add_child(card)
		var stack := VBoxContainer.new()
		card.add_child(stack)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 7)
		stack.add_child(row)
		var heart := _icon(preload("icons/heartbreak-fill.svg") if negative else preload("icons/heart-fill.svg"), 16)
		heart.modulate = accent
		row.add_child(heart)
		var tag := Label.new()
		tag.text = category
		tag.add_theme_font_size_override("font_size", 15)
		tag.add_theme_color_override("font_color", accent)
		row.add_child(tag)
		var text := Label.new()
		text.text = hint
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_theme_font_size_override("font_size", 19)
		text.add_theme_color_override("font_color", Color("342a38"))
		stack.add_child(text)
	if not facts.get_child_count():
		_message("Здесь появятся подсказки для свидания. Загляни в соцсеть и нажми на пост о вкусах собеседника.")


func _message(content: String) -> void:
	var label := Label.new()
	label.text = content
	label.add_theme_stylebox_override("normal", _box("fff0ca", 14))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color("615571"))
	facts.add_child(label)


func _show_feed(story: Dictionary, known: Array, learn: Callable) -> void:
	_page("ВПодгляде")
	var revealed: bool = story.id in progress_data.get("best", {})
	var author: String = story.name if revealed else Draft.CHATS[contact_number].contact
	var feed := Feed.new(author, story.portrait, contact_number, revealed)
	feed.header(facts, page_inset.get_theme_constant("margin_left"))
	var seen: Array = checked_posts.get_or_add(contact_number, [])
	var posts := preload("social.gd").posts(contact_number, story.get("hint", ""))
	for i in posts.size():
		var post: Array = posts[i]
		var card := feed.publication(post[1], i, post[2] if post.size() > 2 else null)
		facts.add_child(card)
		if post[0] == "sunset" and feed.cover_button:
			card.set_meta("cover_button", feed.cover_button)
			feed.cover_button.pressed.connect(_read_post.bind(card, post, story.facts, known, seen, learn, true))
		if post[0] in known or post[1] in seen:
			Feed.mark(card, story.facts.get(post[0], ""), false)
		else:
			card.pressed.connect(_read_post.bind(card, post, story.facts, known, seen, learn))


func _read_post(card: Button, post: Array, descriptions: Dictionary, known: Array, seen: Array, learn: Callable, from_cover := false) -> void:
	if dragging_contacts or card.disabled:
		return
	var key: String = post[0]
	if key:
		if not learn.call(key):
			return
		known.append(key)
	else:
		seen.append(post[1])
	Feed.mark(card, descriptions.get(key, ""), true)
	if not key or from_cover:
		return
	var initial_scroll := page_scroll.scroll_vertical
	await get_tree().create_timer(0.38).timeout
	if initial_scroll != page_scroll.scroll_vertical or tracking_contacts:
		return
	if is_instance_valid(card) and card.get_parent() == facts and notes.visible:
		var overflow := card.get_global_rect().end.y - page_scroll.get_global_rect().end.y
		if overflow > 0:
			_stop_inertia()
			inertia = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			inertia.tween_property(page_scroll, "scroll_vertical", initial_scroll + ceili(overflow), 0.24)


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


func _nav_item(row: HBoxContainer, title: String, callback: Callable) -> void:
	var item := Button.new()
	item.text = title
	item.size_flags_horizontal = SIZE_EXPAND_FILL
	item.custom_minimum_size.y = 68
	item.add_theme_font_size_override("font_size", 15)
	for state in ["normal", "hover", "pressed"]:
		var skin := _box("f1f6fc" if state == "normal" else "dfedff", 8)
		skin.content_margin_top = 38
		skin.set_corner_radius_all(17)
		item.add_theme_stylebox_override(state, skin)
		item.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("2164ac"))
	item.add_theme_color_override("font_focus_color", Color("2164ac"))
	item.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	item.draw.connect(_nav_icon.bind(item, row.get_child_count()))
	item.pressed.connect(callback)
	row.add_child(item)


func _nav_icon(item: Button, index: int) -> void:
	var ink := Color("2275cd")
	item.draw_set_transform(Vector2(roundf(item.size.x / 2.0), 23))
	match index:
		0:
			item.draw_rect(Rect2(-9, -10, 18, 21), ink, false, 2, true)
			for y in [-5, 0, 5]:
				item.draw_line(Vector2(-12, y), Vector2(-7, y), ink, 2, true)
				item.draw_line(Vector2(-4, y), Vector2(5 if y != 5 else 2, y), ink, 2, true)
		1:
			item.draw_circle(Vector2.ZERO, 11, ink, false, 2, true)
			item.draw_line(Vector2(-11, 0), Vector2(11, 0), ink, 2, true)
			item.draw_set_transform(Vector2(roundf(item.size.x / 2.0), 23), 0, Vector2(0.5, 1))
			item.draw_circle(Vector2.ZERO, 11, ink, false, 3, true)
		2:
			item.draw_arc(Vector2(0, -8), 3.5, PI, TAU + 1.15, 20, ink, 2, true)
			item.draw_polyline(PackedVector2Array([Vector2(1.5, -5), Vector2(0, -3), Vector2(0, -1),
				Vector2(-13, 7), Vector2(-12, 9), Vector2(12, 9), Vector2(13, 7), Vector2(0, -1)]), ink, 2, true)
	item.draw_set_transform(Vector2.ZERO)


func _focus_action() -> void:
	var first := actions.get_child(0)
	if first is HBoxContainer:
		first = first.get_child(0)
	first.grab_focus()


func _button(title: String, callback: Callable, parent: BoxContainer = actions) -> void:
	var button := Button.new()
	button.size_flags_horizontal = SIZE_EXPAND_FILL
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
