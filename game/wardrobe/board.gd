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
var scroll := ScrollContainer.new()
var thumbnails := {}
var drag_start := 0.0
var scroll_start := 0
var tracking := false
var dragging := false
var drag_card: Button
var glide: Tween
var last_motion_ms := 0
var drag_speed := 0.0
var makeup_slot := "tone"
var groups := HBoxContainer.new()
var reset_button := _button("", 18)
const RESET_LABELS := ["Без одежды", "Без причёски"]
const CLEAR_MAKEUP := "clear_makeup"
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
	add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 18
	for icon in ["increment", "decrement", "increment_highlight", "decrement_highlight", "increment_pressed", "decrement_pressed"]:
		bar.add_theme_icon_override(icon, ImageTexture.new())
	for state in ["scroll", "scroll_focus", "grabber", "grabber_highlight", "grabber_pressed"]:
		var track: bool = state.begins_with("scroll")
		var fill := "893e59" if track else "e88999"
		if state == "grabber_highlight":
			fill = "ffb8b2"
		elif state == "grabber_pressed":
			fill = "c55273"
		var skin := _style(fill, "d99f79" if track else "ffe3bd", 9)
		skin.shadow_size = 0
		skin.set_border_width_all(2)
		skin.content_margin_top = 2 if track else 18
		skin.content_margin_bottom = skin.content_margin_top
		bar.add_theme_stylebox_override(state, skin)
	var padding := MarginContainer.new()
	padding.size_flags_horizontal = SIZE_EXPAND_FILL
	padding.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.add_child(padding)
	for side in ["top", "bottom", "left", "right"]:
		padding.add_theme_constant_override("margin_" + side, 12)
	var center := CenterContainer.new()
	padding.add_child(center)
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
	reset_button.toggle_mode = false
	reset_button.custom_minimum_size.x = 180
	reset_button.pressed.connect(func(): reset_requested.emit(tab))
	add_child(reset_button)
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
	visibility_changed.connect(_stop_scroll)
	visibility_changed.connect(_reveal_clothing)
	resized.connect(_layout)
	_layout()
	show_tab(0)


func _stop_scroll() -> void:
	if glide:
		glide.kill()
		glide = null
	tracking = false
	dragging = false
	drag_speed = 0.0


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or preview.visible:
		tracking = false
		return
	if event is InputEventMouseButton and event.pressed:
		_stop_scroll()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			if tracking and dragging and Time.get_ticks_msec() - last_motion_ms < 75 and absf(drag_speed) > 60:
				var target := scroll.scroll_vertical + clampf(drag_speed * 0.09, -150.0, 150.0)
				glide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				glide.tween_property(scroll, "scroll_vertical", roundi(target), 0.27)
			tracking = false
			dragging = false
			return
		var bar := scroll.get_v_scroll_bar()
		var point := scroll.get_local_mouse_position()
		var hovered := get_viewport().gui_get_hovered_control()
		if hovered != scroll and (hovered == null or not scroll.is_ancestor_of(hovered)):
			return
		if bar.visible and Rect2(Vector2.ZERO, scroll.size).has_point(point) and not bar.get_rect().has_point(point):
			drag_card = hovered as Button
			tracking = true
			drag_start = point.y
			last_motion_ms = Time.get_ticks_msec()
			scroll_start = scroll.scroll_vertical
	elif tracking and event is InputEventMouseMotion:
		if (event.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			tracking = false
			return
		var distance := drag_start - scroll.get_local_mouse_position().y
		if not dragging:
			if absf(distance) < 7:
				return
			dragging = true
			# Cancel the pending click before the pointer is released.
			if is_instance_valid(drag_card):
				drag_card.disabled = true
				drag_card.disabled = false
		var now := Time.get_ticks_msec()
		var elapsed := maxi(now - last_motion_ms, 4)
		var previous := scroll.scroll_vertical
		scroll.scroll_vertical = scroll_start + roundi(distance)
		var speed := (scroll.scroll_vertical - previous) * 1000.0 / elapsed
		drag_speed = lerpf(drag_speed, speed, minf(elapsed / 32.0, 1.0))
		last_motion_ms = now
		get_viewport().set_input_as_handled()


# These sheets already contain a frame, pin and sometimes a printed caption.
const SWATCH_AREAS := {
	"eyes": Rect2i(23, 41, 402, 169),
	"eyeliner": Rect2i(36, 44, 376, 143),
	"lips": Rect2i(16, 40, 416, 170),
	"special": Rect2i(20, 39, 408, 155),
}

func _swatch(image: Image, category: String, id: String) -> ImageTexture:
	var sample := image.get_region(SWATCH_AREAS[category])
	sample.convert(Image.FORMAT_RGBA8)
	# The second lipstick sheet has higher captions. Keep the low tips at the sides.
	if category == "lips" and id.right(2).to_int() >= 15:
		sample.fill_rect(Rect2i(70, 159, 276, 11), Color.TRANSPARENT)
	if category == "lips":
		sample.fill_rect(Rect2i(190, 0, 36, 4), Color.TRANSPARENT)
	elif id in ["special04", "special06", "special07", "special08", "special09", "special10"]:
		sample.fill_rect(Rect2i(172, 0, 64, 15), Color.TRANSPARENT)
	sample.resize(sample.get_width() / 2, sample.get_height() / 2, Image.INTERPOLATE_LANCZOS)
	var paper := sample.get_pixel(2, 4)
	for y in sample.get_height():
		for x in sample.get_width():
			var c := sample.get_pixel(x, y)
			var delta := Vector3(c.r - paper.r, c.g - paper.g, c.b - paper.b).length()
			c.a *= smoothstep(0.055, 0.145, delta)
			sample.set_pixel(x, y, c)
	return ImageTexture.create_from_image(sample)


func _thumbnail(id: String, item: Dictionary) -> Texture2D:
	if thumbnails.has(id):
		return thumbnails[id]
	var source: Texture2D = item.icon
	var region := Rect2i(item.get("region", Rect2(Vector2.ZERO, source.get_size())))
	var pixels := source.get_image()
	if pixels != null and (not pixels.is_compressed() or pixels.decompress() == OK):
		var category: String = item.get("category", "")
		if pixels.get_size() == Vector2i(448, 268) and category in SWATCH_AREAS:
			source = _swatch(pixels, category, id)
			pixels = source.get_image()
			region = Rect2i(Vector2i.ZERO, pixels.get_size())
		var bounds := pixels.get_used_rect().intersection(region)
		if bounds.has_area():
			region = bounds
	var crop := AtlasTexture.new()
	crop.atlas = source
	crop.region = Rect2(region)
	crop.filter_clip = true
	thumbnails[id] = crop
	return crop


func _card_width() -> float:
	return clampf(floorf((scroll.size.x - 74) / 3), 1, 208)


func _layout() -> void:
	heading.size = Vector2(310, 60)
	heading.position = Vector2((size.x - 310) / 2, 4)
	tabs.position = Vector2(0, size.y + 20)
	tabs.size = Vector2(size.x, 78)
	groups.position = Vector2(42, 75)
	groups.size = Vector2(size.x - 84, 44)
	var top := 128 if tab == 2 else 70
	scroll.position = Vector2(36, top)
	reset_button.position = Vector2((size.x - 180) / 2, size.y - 66)
	scroll.size = Vector2(size.x - 72, size.y - top - (72 if tab < RESET_LABELS.size() else 40))
	for card in cards.get_children():
		card.custom_minimum_size.x = _card_width()
	preview.position = Vector2(36, 68)
	preview.size = size - Vector2(72, 110)


func _group(selected: Button) -> void:
	makeup_slot = Catalog.BEAUTY.keys()[selected.get_index()]
	for button in groups.get_children():
		button.set_pressed_no_signal(button == selected)
	show_tab(2)


func _inspect(id: String) -> void:
	picture.texture = Catalog.ITEMS[id].icon
	caption.text = Catalog.ITEMS[id].title + "\nПока без примерки"
	preview.show()


func show_tab(index: int) -> void:
	_stop_scroll()
	if (index == 2) != (tab == 2):
		makeup_focus.emit(index == 2)
	if index != tab:
		for node in [cards, empty, heading]:
			node.modulate.a = 0.0
			node.create_tween().tween_property(node, "modulate:a", 1.0, 0.2)
	tab = index
	scroll.scroll_vertical = 0
	_layout()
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
	reset_button.visible = tab < RESET_LABELS.size()
	if reset_button.visible:
		reset_button.text = RESET_LABELS[tab]
	for id in matches:
		var item: Dictionary = {"title": "Без макияжа"} if id == CLEAR_MAKEUP else Catalog.ITEMS[id]
		var card := _button("", 16)
		card.custom_minimum_size = Vector2(_card_width(), 192)
		var icon := TextureRect.new()
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = preload("clear-makeup.svg") if id == CLEAR_MAKEUP else _thumbnail(id, item)
		card.add_child(icon)
		icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 14)
		icon.offset_bottom = -48
		var title := Label.new()
		title.mouse_filter = MOUSE_FILTER_IGNORE
		title.text = item.title
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.max_lines_visible = 2
		title.add_theme_font_size_override("font_size", 15)
		title.add_theme_constant_override("line_spacing", 0)
		title.name = "Title"
		card.add_child(title)
		title.set_anchors_preset(PRESET_BOTTOM_WIDE)
		title.offset_left = 6
		title.offset_right = -6
		title.offset_top = -47
		title.offset_bottom = -5
		if id == CLEAR_MAKEUP:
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
	_reveal_clothing()


func _reveal_clothing() -> void:
	if tab != 0 or not is_visible_in_tree():
		return
	await RenderingServer.frame_post_draw
	if tab != 0 or not is_visible_in_tree():
		return
	for id in outfit:
		for card in cards.get_children():
			if card.get_meta("id") == id:
				scroll.ensure_control_visible(card)
				return


func mark(ids: Array) -> void:
	outfit = ids
	for card in cards.get_children():
		var id: String = card.get_meta("id")
		if id == CLEAR_MAKEUP:
			card.tooltip_text = "Снять весь макияж"
			continue
		card.set_pressed_no_signal(id in ids)
		var title := card.get_node("Title") as Label
		title.add_theme_color_override("font_color", Color.WHITE if id in ids else Color("722f48"))
		card.tooltip_text = "Снять повторным нажатием" if id in ids else Catalog.ITEMS[id].title
