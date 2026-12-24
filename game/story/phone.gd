extends ColorRect

signal selected(id: String)
signal fitting
signal switched(number: int)

const Draft := preload("draft.gd")
var panel := PanelContainer.new()
var column := VBoxContainer.new()
var scroll := ScrollContainer.new()
var messages := VBoxContainer.new()
var actions := VBoxContainer.new()
var heading := Label.new()


func _ready() -> void:
	add_child(panel)
	panel.add_theme_stylebox_override("panel", _box("ffeff1", 26))
	panel.add_child(column)
	column.add_theme_constant_override("separation", 16)
	column.add_child(heading)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("662e4a"))
	heading.add_theme_font_size_override("font_size", 36)
	column.add_child(HSeparator.new())
	column.add_child(scroll)
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(messages)
	messages.size_flags_horizontal = SIZE_EXPAND_FILL
	messages.add_theme_constant_override("separation", 12)
	column.add_child(actions)
	actions.add_theme_constant_override("separation", 10)


func arrange(area: Rect2) -> void:
	panel.size = Vector2(minf(680, area.size.x), minf(820, area.size.y))
	panel.position = area.end - panel.size


func display(chat: RefCounted, hints: Array, replay: bool, profile: Dictionary) -> void:
	for container in [messages, actions]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()
	show()
	var intro: bool = chat.history.is_empty()
	heading.text = "Игорь" if intro else chat.contact
	var campaign := preload("campaign.gd")
	var limit := campaign.current(profile)
	if limit > 1:
		var picker := OptionButton.new()
		picker.add_theme_font_size_override("font_size", 23)
		for n in range(1, limit + 1):
			var name_text: String = Draft.CONTACT if n == 1 else campaign.ScriptData.DATES[n].contact
			var best: int = profile.get("best", {}).get(campaign.key(n), -1)
			picker.add_item("%d. %s%s" % [n, name_text, "  •  %d/100" % best if best >= 0 else ""])
		picker.select(chat.number - 1)
		picker.item_selected.connect(func(index: int): switched.emit(index + 1))
		actions.add_child(picker)
	if intro:
		_bubble(Draft.INTRO, true)
	else:
		for id in chat.history:
			var line: Dictionary = chat.lines[id]
			_bubble(line.text, line.has("reaction"))
	var choices: Array = chat.options()
	for id in choices:
		var title: String = chat.lines[id].text
		if intro:
			title = "Прочитать сообщение"
		elif choices.size() == 1 and not chat.lines[id].has("reaction"):
			title = "Дальше"
		_button(title, selected.emit.bind(id))
	if choices.is_empty():
		for hint in hints:
			_bubble(hint, true)
		_button("Повторить встречу" if replay else "К примерке", fitting.emit)
	if not intro:
		_button("В комнату", hide, true)
	actions.get_child(0).grab_focus()
	await get_tree().process_frame
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func _bubble(content: String, mine: bool) -> void:
	var row := MarginContainer.new()
	row.add_theme_constant_override("margin_left" if mine else "margin_right", 64)
	messages.add_child(row)
	var label := Label.new()
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("50223b"))
	label.add_theme_stylebox_override("normal", _box("f6cedd" if mine else "fffaf4", 16))
	row.add_child(label)


func _button(title: String, callback: Callable, secondary := false) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 68
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 25)
	for state in ["normal", "hover", "pressed"]:
		var fill := "853e60" if secondary else "a34870"
		button.add_theme_stylebox_override(state, _box(fill if state == "normal" else "702c50", 10))
	button.pressed.connect(callback)
	actions.add_child(button)


func _box(fill: String, inset: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(fill)
	box.set_corner_radius_all(inset + 6)
	box.set_content_margin_all(inset)
	return box
