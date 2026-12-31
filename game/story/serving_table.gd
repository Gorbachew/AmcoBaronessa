extends Control

var hud := preload("trial_hud.gd").new()
var table := Control.new()
var dishes: Array[TextureButton] = []
var badges: Array[Label] = []
var motions := {}
var slide := Control.new()

func _setup_table() -> void:
	table.size = Vector2(1600, 900)
	slide.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(slide)
	slide.add_child(table)
	resized.connect(_layout)
	_layout()
	var marble := TextureRect.new()
	marble.texture = preload("supper-table.png")
	marble.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marble.mouse_filter = MOUSE_FILTER_IGNORE
	_place(marble, Rect2(-72, 174, 1744, 872))
	add_child(hud)

func _enter() -> void:
	table.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var entrance := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrance.tween_property(slide, "position:y", 0.0, 0.65).from(950.0)
	entrance.tween_callback(func(): table.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED)

func _layout() -> void:
	table.scale = Vector2.ONE * minf(size.x / table.size.x, size.y / table.size.y)
	table.position = (size - table.size * table.scale) * Vector2(0.5, 1.0)

func _style(bg: String, edge: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(bg)
	style.border_color = Color(edge)
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	return style

func _place(node: Control, rect: Rect2) -> void:
	table.add_child(node)
	node.position = rect.position
	node.size = rect.size

func _dish(sheet: Image, region: Rect2i, center: Vector2, width: float, title: String) -> void:
	var i := dishes.size()
	var crop := sheet.get_region(region)
	var dish := TextureButton.new()
	dish.texture_normal = ImageTexture.create_from_image(crop)
	dish.texture_click_mask = BitMap.new()
	dish.texture_click_mask.create_from_image_alpha(crop, 0.3)
	dish.ignore_texture_size = true
	dish.stretch_mode = TextureButton.STRETCH_SCALE
	dish.focus_mode = Control.FOCUS_NONE
	dish.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	dish.tooltip_text = title
	var mat := ShaderMaterial.new()
	mat.shader = preload("serving.gdshader")
	dish.material = mat
	var extent := Vector2(region.size) * width / region.size.x
	_place(dish, Rect2(center - extent / 2, extent))
	dish.pivot_offset = extent / 2
	dish.mouse_entered.connect(_hover.bind(i, true))
	dish.mouse_exited.connect(_hover.bind(i, false))
	dish.pressed.connect(_eat.bind(i))
	dishes.append(dish)
	var badge := Label.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 24)
	badge.z_index = 3
	_place(badge, Rect2(center + Vector2(-34, extent.y * 0.28 - 14), Vector2(68,42)))
	badges.append(badge)

func _animate(i: int, factor: float, lit: bool) -> Tween:
	if motions.has(i):
		motions[i].kill()
	var dish := dishes[i]
	dish.material.set_shader_parameter("lit", lit)
	dish.z_index = 2 if lit else 0
	var motion := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motions[i] = motion
	motion.tween_property(dish, "scale", Vector2.ONE * factor, 0.13)
	return motion

func _hover(i: int, active: bool) -> void:
	if not dishes[i].disabled and _available():
		_animate(i, 1.08 if active else 1.0, active)


func _available() -> bool:
	return true

func _eat(_i: int) -> void:
	pass
