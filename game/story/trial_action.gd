extends Button

func _init() -> void:
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(360, 84)
	add_theme_font_size_override("font_size", 34)
	add_theme_color_override("font_color", Color("fff3dc"))
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("882345")
		if state == "hover":
			box.bg_color = Color("ad3d60")
		elif state.contains("pressed"):
			box.bg_color = Color("651637")
		box.border_color = Color("fff6d8" if state.begins_with("hover") else "ffda99")
		box.set_border_width_all(4 if state.begins_with("hover") else 3)
		box.set_corner_radius_all(42)
		box.shadow_color = Color("44142c66")
		box.shadow_size = 7
		box.shadow_offset = Vector2(0, 4)
		add_theme_stylebox_override(state, box)
		add_theme_color_override("font_" + state + "_color", Color("fff3dc"))

func place_bottom() -> void:
	set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM, PRESET_MODE_MINSIZE)
	position.y -= 26
