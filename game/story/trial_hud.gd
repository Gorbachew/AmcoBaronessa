extends Control

var fade := TextureRect.new()
var caption := Label.new()
var gauge := ProgressBar.new()
var goal := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	offset_bottom = 112
	z_index = 8
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("260918dc"), Color("26091800")])
	gradient.fill_to = Vector2.DOWN
	fade.texture = gradient
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(fade)
	set_notify_transform(true)
	resized.connect(_fit_fade)
	get_viewport().size_changed.connect(_fit_fade)
	_fit_fade()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 32)
	caption.add_theme_color_override("font_color", Color("fff6e9"))
	caption.add_theme_color_override("font_shadow_color", Color("290e20aa"))
	caption.add_theme_constant_override("shadow_offset_y", 2)
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(caption)
	caption.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	caption.position.y = 13
	gauge.show_percentage = false
	gauge.mouse_filter = MOUSE_FILTER_IGNORE
	gauge.step = 0.001
	for part in ["background", "fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("471930b0" if part == "background" else "ffd699")
		style.set_corner_radius_all(5)
		gauge.add_theme_stylebox_override(part, style)
	add_child(gauge)
	gauge.anchor_left = 0.24
	gauge.anchor_right = 0.76
	gauge.offset_top = 66
	gauge.offset_bottom = 76

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and is_node_ready():
		_fit_fade()

func _fit_fade() -> void:
	var origin := get_global_rect().position
	fade.position = -origin
	fade.size = Vector2(get_viewport_rect().size.x, origin.y + size.y)

func update_info(value: float, limit: float, detail := "") -> void:
	caption.text = goal if detail.is_empty() else goal + "     •     " + detail
	gauge.max_value = limit
	gauge.value = value
