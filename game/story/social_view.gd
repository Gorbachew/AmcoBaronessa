extends RefCounted

const MUTED := "62758b"
const BLUE := "27629d"
var author: String
var photo: Texture2D
var visible_face: bool
var hue: float
var cover_texture: Texture2D
var cover_button: Button


static func portrait(texture: Texture2D, number: int) -> AtlasTexture:
	var crop := AtlasTexture.new()
	crop.atlas = texture
	var width := texture.get_width()
	var side := width if number == 11 else int(width * 0.65)
	crop.region = Rect2((width - side) * 0.5, 0, side, side)
	return crop


func _init(title: String, texture: Texture2D, number: int, revealed: bool) -> void:
	author = title
	if number == 1:
		cover_texture = preload("sergey-sunset.png")
	elif number == 2:
		var boutique := AtlasTexture.new()
		boutique.atlas = preload("2.png")
		boutique.region = Rect2(0, 0, boutique.atlas.get_width(), 353)
		cover_texture = boutique
	photo = portrait(texture, number)
	visible_face = revealed
	var initials := ""
	for word in preload("draft.gd").CHATS[number].contact.split(" ", false):
		initials += word.left(1).to_upper()
	hue = float(initials.hash() % 360) / 360.0


static func _skin(fill: String, inset := 12) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(fill)
	skin.set_corner_radius_all(12)
	skin.set_border_width_all(1)
	skin.border_color = Color("dce3eb")
	skin.set_content_margin_all(inset)
	return skin


static func _label(value: String, pixels: int, tint: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", Color(tint))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func avatar(side: int) -> Panel:
	var disc := Panel.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.custom_minimum_size = Vector2(side, side)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tint := ShaderMaterial.new()
	tint.shader = preload("phone.gdshader")
	tint.set_shader_parameter("top", Color.from_hsv(hue, 0.15, 1.0))
	tint.set_shader_parameter("bottom", Color.from_hsv(fposmod(hue + 0.07, 1.0), 0.42, 0.91))
	tint.set_shader_parameter("extent", float(side))
	tint.set_shader_parameter("tint_all", true)
	disc.material = tint
	var skin := StyleBoxFlat.new()
	skin.set_corner_radius_all(side / 2)
	skin.corner_detail = 12
	disc.add_theme_stylebox_override("panel", skin)
	var image := TextureRect.new()
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = photo
	image.modulate = Color.WHITE if visible_face else Color.BLACK
	disc.add_child(image)
	var inset := roundf(side / 14.0)
	image.position = Vector2(inset, inset * 2)
	image.size = Vector2.ONE * (side - inset * 2)
	# Keep the phone's rounded viewport as the only CanvasItem clip mask.
	var mask := ShaderMaterial.new()
	mask.shader = preload("avatar.gdshader")
	mask.set_shader_parameter("center", Vector2.ONE * side * 0.5 - image.position)
	mask.set_shader_parameter("radius", side * 0.5)
	image.material = mask
	return disc


static func _cover(canvas: Control) -> void:
	var w := canvas.size.x
	for y in 80:
		var color := Color("172944").lerp(Color("ac7391"), y / 80.0)
		canvas.draw_line(Vector2(0, y), Vector2(w, y), color)
	canvas.draw_circle(Vector2(w * 0.74, 39), 19, Color("ffe6bf"), true, -1, true)
	for i in 23:
		canvas.draw_circle(Vector2(fmod(i * 83.3, w), 4 + i * 17 % 36), 0.8, Color("daebff"))
	for layer in 2:
		var ridge := PackedVector2Array([Vector2(0, 80)])
		for i in 17:
			ridge.append(Vector2(w * i / 16, 51 + layer * 13 + 8 * sin(i * 0.8 + layer * 3) + 4 * cos(i * 2.4)))
		ridge.append(Vector2(w, 80))
		canvas.draw_colored_polygon(ridge, Color("534962" if layer == 0 else "30334a"))


static func _lock(canvas: Control) -> void:
	var ink := Color(MUTED)
	canvas.draw_arc(Vector2(15, 13), 7, PI, TAU, 20, ink, 2, true)
	canvas.draw_rect(Rect2(4, 13, 22, 17), ink, false, 2)
	canvas.draw_circle(Vector2(15, 21), 2, ink)


func header(parent: VBoxContainer, edge: int) -> void:
	var full_width := MarginContainer.new()
	full_width.add_theme_constant_override("margin_left", -edge)
	full_width.add_theme_constant_override("margin_right", -edge)
	parent.add_child(full_width)
	var profile := PanelContainer.new()
	# Only the avatar clips its children. Nested masks hide the portrait.
	var background := _skin("ffffff", 0)
	background.set_corner_radius_all(0)
	background.set_border_width_all(0)
	profile.add_theme_stylebox_override("panel", background)
	full_width.add_child(profile)
	var cover := TextureRect.new()
	cover.custom_minimum_size.y = 80
	cover.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	cover.texture = cover_texture
	if not cover_texture:
		cover.draw.connect(_cover.bind(cover))
	profile.add_child(cover)
	var padding := MarginContainer.new()
	for side in ["left", "right", "bottom", "top"]:
		padding.add_theme_constant_override("margin_" + side, 48 if side == "top" else 12)
	profile.add_child(padding)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	padding.add_child(row)
	row.add_child(avatar(80))
	var title := _label(author, 19, "172536")
	title.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(title)
	if cover_texture and not cover_texture is AtlasTexture:
		cover_button = Button.new()
		cover_button.flat = true
		cover_button.custom_minimum_size.y = 80
		cover_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		cover_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cover_button.add_theme_color_override("font_disabled_color", Color.WHITE)
		cover_button.add_theme_color_override("font_outline_color", Color("172536"))
		cover_button.add_theme_constant_override("outline_size", 5)
		profile.add_child(cover_button)
	var privacy := PanelContainer.new()
	privacy.add_theme_stylebox_override("panel", _skin("ffffff"))
	parent.add_child(privacy)
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 10)
	privacy.add_child(info)
	var lock := Control.new()
	lock.custom_minimum_size = Vector2(30, 34)
	lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lock.draw.connect(_lock.bind(lock))
	info.add_child(lock)
	var summary := VBoxContainer.new()
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(summary)
	summary.add_child(_label("Это закрытый профиль", 16, "172536"))
	summary.add_child(_label("Видны только открытые записи. Нажми на пост о вкусах, чтобы сохранить подсказку.", 14, MUTED))
	parent.add_child(_label("Записи", 18, "172536"))


static func _post_skin(fill: String, illustrated: bool) -> StyleBoxFlat:
	var skin := _skin(fill)
	skin.content_margin_top = 375 if illustrated else 65
	skin.content_margin_bottom = 44
	return skin


func publication(body: String, index: int, illustration: Texture2D = null) -> Button:
	var card := Button.new()
	if illustration:
		var picture := TextureRect.new()
		picture.texture = illustration
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		picture.offset_left = 12
		picture.offset_right = -12
		picture.offset_top = 65
		picture.offset_bottom = 365
	card.text = body
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_theme_font_size_override("font_size", 17)
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		var fill := "ffffff" if state == "normal" else "e4effa"
		card.add_theme_stylebox_override(state, _post_skin(fill, illustration != null) if state != "focus" else StyleBoxEmpty.new())
		card.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", Color("222e3c"))
	var row := HBoxContainer.new()
	card.add_child(row)
	if body == "♥ ♥ ♥":
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			card.add_theme_color_override(state, Color("d63c65"))
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	row.offset_left = 12
	row.offset_right = -12
	row.offset_top = 10
	row.offset_bottom = 54
	row.add_theme_constant_override("separation", 9)
	row.add_child(avatar(40))
	var meta := HBoxContainer.new()
	meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta.add_theme_constant_override("separation", 6)
	row.add_child(meta)
	var title := _label(author, 16, BLUE)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	meta.add_child(title)
	var stamp := "Сегодня" if index == 0 else "Вчера" if index == 1 else "%d дн. назад" % index
	var status := _label("", 13, MUTED)
	status.autowrap_mode = TextServer.AUTOWRAP_OFF
	status.size_flags_horizontal = Control.SIZE_SHRINK_END
	meta.add_child(status)
	card.set_meta("status", status)
	var count := absi(body.hash())
	var footer := HBoxContainer.new()
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_theme_constant_override("separation", 6)
	card.add_child(footer)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_left = 12
	footer.offset_top = -36
	footer.offset_bottom = -9
	footer.offset_right = -12
	for i in 3:
		var symbol := Control.new()
		symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
		symbol.custom_minimum_size = Vector2(18, 18)
		symbol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		symbol.draw.connect(_reaction.bind(symbol, i))
		footer.add_child(symbol)
		var number := _label(str([count % 93 + 4, count % 17, count % 12][i]), 14, MUTED)
		number.autowrap_mode = TextServer.AUTOWRAP_OFF
		number.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		number.custom_minimum_size.x = 24
		footer.add_child(number)
	var date := _label(stamp, 13, MUTED)
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_child(date)
	return card


static func _reaction(canvas: Control, kind: int) -> void:
	var ink := Color(MUTED)
	if kind == 0:
		canvas.draw_texture_rect(preload("icons/heart-fill.svg"), Rect2(0, 0, 18, 18), false, ink)
	elif kind == 1:
		canvas.draw_polyline(PackedVector2Array([Vector2(2, 2), Vector2(16, 2), Vector2(16, 12),
			Vector2(9, 12), Vector2(4, 16), Vector2(4, 12), Vector2(2, 12), Vector2(2, 2)]), ink, 1.5, true)
	else:
		canvas.draw_polyline(PackedVector2Array([Vector2(1, 15), Vector2(3, 9), Vector2(9, 6),
			Vector2(9, 2), Vector2(17, 9), Vector2(9, 15), Vector2(9, 11), Vector2(5, 11), Vector2(1, 15)]), ink, 1.5, true)


static func mark(card: Button, hint: String, fresh: bool) -> void:
	card.disabled = true
	if card.has_meta("cover_button"):
		var cover := card.get_meta("cover_button") as Button
		cover.disabled = true
		cover.text = hint
	var status := card.get_meta("status") as Label
	status.text = "Уже в заметках" if hint else "Прочитано"
	status.modulate.a = 0.0
	var skin := card.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	card.add_theme_stylebox_override("disabled", skin)
	card.add_theme_color_override("font_disabled_color", card.get_theme_color("font_color"))
	var reveal := card.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(status, "modulate:a", 1.0, 0.32)
	if not fresh or hint.is_empty():
		return

	# Grow the space above the reactions while keeping the original post in place.
	var area := Control.new()
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.clip_contents = true
	card.add_child(area)
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	area.offset_left = 12
	area.offset_right = -12
	area.offset_top = card.size.y - skin.content_margin_bottom
	area.offset_bottom = -skin.content_margin_bottom
	var detail := _label(hint, 16, BLUE)
	detail.add_theme_stylebox_override("normal", _skin("f2f6fb", 9))
	area.add_child(detail)
	detail.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	detail.offset_top = 10
	detail.modulate.a = 0.0
	var height := detail.get_combined_minimum_size().y + 10
	reveal.tween_property(skin, "content_margin_bottom", skin.content_margin_bottom + height, 0.36)
	reveal.tween_property(detail, "modulate:a", 1.0, 0.28).set_delay(0.08)
