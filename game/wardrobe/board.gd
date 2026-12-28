extends Panel

signal chosen(id: String)
signal reset_requested(category: int)
signal makeup_focus(active: bool)
const Catalog := preload("catalog.gd")
var gifts: Array = []
var tab := 0
var outfit := Catalog.HOME.duplicate()
var cards := GridContainer.new()
var tabs := HBoxContainer.new()
var heading := Label.new()
var empty := Label.new()
const PAGE_SIZE := 6
var page := 0
var makeup_slot := "tone"
var groups := HBoxContainer.new()
var pager := HBoxContainer.new()
var reset_button := _button("", 18)
const RESET_LABELS := ["Без одежды", "Без причёски"]
const CLEAR_MAKEUP := "clear_makeup"
var counter := Label.new()
var preview := PanelContainer.new()
var picture := TextureRect.new()
var caption := Label.new()


func _style(fill: String, edge: String, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(fill)
	box.border_color = Color(edge)
	box.set_border_width_all(3)
	box.set_corner_radius_all(radius)
	box.shadow_color = Color("60233a55")
	box.shadow_size = 6
	box.shadow_offset = Vector2(0, 4)
	return box


func _button(title: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = title
	button.toggle_mode = true
	button.add_theme_font_size_override("font_size", font_size)
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var active: bool = state.contains("pressed")
		var fill := "ad3158" if active else ("fff5e7" if state == "hover" else "ffe4d7")
		var edge := "ab375b" if active else "bd8864"
		button.add_theme_stylebox_override(state, _style(fill, edge, 14) if state != "focus" else StyleBoxEmpty.new())
		button.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color.WHITE if active else Color("722f48"))
	return button


func _ready() -> void:
	add_theme_stylebox_override("panel", _style("e9a7a5", "c08b58", 46))
	var satin := TextureRect.new()
	satin.mouse_filter = MOUSE_FILTER_IGNORE
	satin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var ribbon := GradientTexture2D.new()
	ribbon.gradient = Gradient.new()
	ribbon.gradient.colors = PackedColorArray([
		Color("c67b81"), Color("fac1b7"), Color("ffdfc9"), Color("e4a096"),
		Color("b86976"), Color("eba69f"), Color("ffd8c6"), Color("c67b81")
	])
	ribbon.gradient.offsets = PackedFloat32Array([0, 0.18, 0.25, 0.39, 0.65, 0.8, 0.88, 1])
	ribbon.fill_to = Vector2(0.65, 0.48)
	ribbon.repeat = GradientTexture2D.REPEAT
	satin.texture = ribbon
	var mask := _style("ffffff", "ffffff", 41)
	mask.shadow_size = 0
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", mask)
	frame.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	add_child(frame)
	frame.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 5)
	frame.add_child(satin)
	satin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var inset := Panel.new()
	add_child(inset)
	inset.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 26)
	inset.add_theme_stylebox_override("panel", _style("b86f7d", "ffe3bd", 30))
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.add_child(cards)
	cards.columns = 3
	for axis in ["h_separation", "v_separation"]:
		cards.add_theme_constant_override(axis, 16)
	center.add_child(empty)
	empty.text = "В этой категории пока нет вещей"
	empty.add_theme_font_size_override("font_size", 26)
	add_child(heading)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_theme_stylebox_override("normal", _style("ffe4c9", "bb805a", 26))
	heading.add_theme_color_override("font_color", Color("873954"))
	heading.add_theme_font_size_override("font_size", 30)
	add_child(tabs)
	tabs.add_theme_constant_override("separation", 8)
	for index in Catalog.TABS.size():
		var button := _button(Catalog.TABS[index], 18)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.size_flags_stretch_ratio = 1.26 if Catalog.TABS[index] == "Украшения" else 1.0
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			var skin := button.get_theme_stylebox(state) as StyleBoxFlat
			skin.set_corner_radius_all(24)
			skin.content_margin_left = 8
			skin.content_margin_right = 8
			skin.set_border_width_all(2)
			skin.border_width_bottom = 5
		button.pressed.connect(show_tab.bind(index))
		tabs.add_child(button)
	add_child(groups)
	for slot in Catalog.BEAUTY:
		var group := _button(Catalog.BEAUTY[slot], 17)
		group.size_flags_horizontal = SIZE_EXPAND_FILL
		group.pressed.connect(_group.bind(group))
		groups.add_child(group)
	groups.get_child(0).set_pressed_no_signal(true)
	add_child(pager)
	pager.alignment = BoxContainer.ALIGNMENT_CENTER
	var back := _button("‹", 29)
	var forward := _button("›", 29)
	for arrow in [back, forward]:
		arrow.toggle_mode = false
		arrow.custom_minimum_size.x = 68
	back.pressed.connect(_turn.bind(-1))
	forward.pressed.connect(_turn.bind(1))
	counter.custom_minimum_size.x = 105
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter.add_theme_color_override("font_color", Color("722f48"))
	pager.add_child(back)
	pager.add_child(counter)
	pager.add_child(forward)
	reset_button.toggle_mode = false
	reset_button.custom_minimum_size.x = 180
	reset_button.pressed.connect(func(): reset_requested.emit(tab))
	pager.add_child(reset_button)
	add_child(preview)
	preview.hide()
	preview.add_theme_stylebox_override("panel", _style("fff5e7", "bd8864", 24))
	var box := VBoxContainer.new()
	preview.add_child(box)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_color_override("font_color", Color("722f48"))
	caption.add_theme_font_size_override("font_size", 24)
	box.add_child(caption)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_child(picture)
	var close := _button("Вернуться к карточкам", 20)
	close.toggle_mode = false
	close.pressed.connect(preview.hide)
	box.add_child(close)
	resized.connect(_layout)
	_layout()
	show_tab(0)


func _layout() -> void:
	heading.size = Vector2(310, 60)
	heading.position = Vector2((size.x - 310) / 2, 4)
	tabs.position = Vector2(0, size.y + 20)
	tabs.size = Vector2(size.x, 78)
	groups.position = Vector2(42, 75)
	groups.size = Vector2(size.x - 84, 44)
	pager.position = Vector2(0, size.y - 91)
	pager.size = Vector2(size.x, 48)
	preview.position = Vector2(36, 68)
	preview.size = size - Vector2(72, 110)


func _group(selected: Button) -> void:
	makeup_slot = Catalog.BEAUTY.keys()[selected.get_index()]
	for button in groups.get_children():
		button.set_pressed_no_signal(button == selected)
	show_tab(2)


func _turn(step: int) -> void:
	page += step
	_refresh()


func _inspect(id: String) -> void:
	picture.texture = Catalog.ITEMS[id].icon
	caption.text = Catalog.ITEMS[id].title + "\nПока без примерки"
	preview.show()


func show_tab(index: int) -> void:
	if (index == 2) != (tab == 2):
		makeup_focus.emit(index == 2)
	if index != tab:
		for node in [cards, empty, heading]:
			node.modulate.a = 0.0
			node.create_tween().tween_property(node, "modulate:a", 1.0, 0.2)
	tab = index
	page = 0
	_refresh()


func _refresh() -> void:
	preview.hide()
	groups.visible = tab == 2
	heading.text = Catalog.TABS[tab]
	for button in tabs.get_children():
		button.set_pressed_no_signal(button.get_index() == tab)
	for child in cards.get_children():
		cards.remove_child(child)
		child.queue_free()
	var matches := []
	if tab == 2:
		matches.append(CLEAR_MAKEUP)
	for id in Catalog.ITEMS:
		var item: Dictionary = Catalog.ITEMS[id]
		if item.tab != tab or not Catalog.available(id, gifts):
			continue
		if tab == 2 and item.category != makeup_slot:
			continue
		matches.append(id)
	var pages := maxi(1, ceili(float(matches.size()) / PAGE_SIZE))
	page = clampi(page, 0, pages - 1)
	reset_button.visible = tab < RESET_LABELS.size()
	if reset_button.visible:
		reset_button.text = RESET_LABELS[tab]
	for index in 3:
		pager.get_child(index).visible = pages > 1
	pager.visible = pages > 1 or reset_button.visible
	counter.text = "%d / %d" % [page + 1, pages]
	pager.get_child(0).disabled = page == 0
	pager.get_child(2).disabled = page == pages - 1
	for id in matches.slice(page * PAGE_SIZE, (page + 1) * PAGE_SIZE):
		var item: Dictionary = {"title": "Без макияжа"} if id == CLEAR_MAKEUP else Catalog.ITEMS[id]
		var card := _button(item.title, 16)
		card.custom_minimum_size = Vector2(208, 192)
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.expand_icon = true
		card.add_theme_constant_override("icon_max_width", 166)
		card.icon = item.get("icon")
		if item.has("region"):
			var crop := AtlasTexture.new()
			crop.atlas = item.icon
			crop.region = item.region
			card.icon = crop
		if id == CLEAR_MAKEUP:
			card.icon = preload("clear-makeup.svg")
			card.toggle_mode = false
			card.pressed.connect(reset_requested.emit.bind(2))
		elif item.get("preview", false):
			card.toggle_mode = false
			card.pressed.connect(_inspect.bind(id))
		else:
			card.pressed.connect(chosen.emit.bind(id))
		cards.add_child(card)
		var pin := Panel.new()
		pin.mouse_filter = MOUSE_FILTER_IGNORE
		pin.add_theme_stylebox_override("panel", _style("fff2db", "d59879", 10))
		pin.size = Vector2(20, 20)
		card.add_child(pin)
		pin.set_anchors_preset(PRESET_CENTER_TOP)
		pin.offset_left = -10
		pin.offset_right = 10
		pin.offset_top = -8
		pin.offset_bottom = 12
		card.set_meta("id", id)
	empty.visible = cards.get_child_count() == 0
	mark(outfit)


func mark(ids: Array) -> void:
	outfit = ids
	for card in cards.get_children():
		var id: String = card.get_meta("id")
		if id == CLEAR_MAKEUP:
			card.tooltip_text = "Снять весь макияж"
			continue
		card.set_pressed_no_signal(id in ids)
		card.tooltip_text = "Снять повторным нажатием" if id in ids else Catalog.ITEMS[id].title
