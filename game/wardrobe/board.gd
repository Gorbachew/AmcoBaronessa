extends Panel

signal chosen(id: String)
const Catalog := preload("catalog.gd")
var gifts: Array = []
var tab := 0
var outfit := Catalog.HOME.duplicate()
var cards := GridContainer.new()
var tabs := HBoxContainer.new()
var heading := Label.new()
var empty := Label.new()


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
		var fill := "ffc4cb" if active else ("fff5e7" if state == "hover" else "ffe4d7")
		var edge := "ab375b" if active else "bd8864"
		button.add_theme_stylebox_override(state, _style(fill, edge, 14) if state != "focus" else StyleBoxEmpty.new())
		button.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("722f48"))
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
	ribbon.fill_to = Vector2(0.083, 0.065)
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
	cards.columns = 2
	for axis in ["h_separation", "v_separation"]:
		cards.add_theme_constant_override(axis, 24)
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
		var button := _button(Catalog.TABS[index], 19)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.pressed.connect(show_tab.bind(index))
		tabs.add_child(button)
	resized.connect(_layout)
	show_tab(0)


func _layout() -> void:
	heading.size = Vector2(310, 60)
	heading.position = Vector2((size.x - 310) / 2, 4)
	tabs.position = Vector2(0, size.y + 20)
	tabs.size = Vector2(size.x, 78)


func show_tab(index: int) -> void:
	tab = index
	heading.text = Catalog.TABS[index]
	for button in tabs.get_children():
		button.set_pressed_no_signal(button.get_index() == tab)
	for child in cards.get_children():
		cards.remove_child(child)
		child.queue_free()
	for id in Catalog.ITEMS:
		var item: Dictionary = Catalog.ITEMS[id]
		if item.tab != tab or (id in ["gold", "bag"] and id not in gifts):
			continue
		var card := _button(item.title, 23)
		card.custom_minimum_size = Vector2(222, 218)
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.expand_icon = true
		card.add_theme_constant_override("icon_max_width", 166)
		card.icon = item.icon
		if item.has("region"):
			var crop := AtlasTexture.new()
			crop.atlas = item.icon
			crop.region = item.region
			card.icon = crop
		card.pressed.connect(chosen.emit.bind(id))
		cards.add_child(card)
		var pin := Panel.new()
		pin.mouse_filter = MOUSE_FILTER_IGNORE
		pin.add_theme_stylebox_override("panel", _style("fff2db", "d59879", 10))
		pin.size = Vector2(20, 20)
		pin.position = Vector2(101, -8)
		card.add_child(pin)
		card.set_meta("id", id)
	empty.visible = cards.get_child_count() == 0
	mark(outfit)


func mark(ids: Array) -> void:
	outfit = ids
	for card in cards.get_children():
		var id: String = card.get_meta("id")
		card.set_pressed_no_signal(id in ids)
		card.text = ("✓ " if id in ids else "") + Catalog.ITEMS[id].title
