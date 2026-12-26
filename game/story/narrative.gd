extends RefCounted


static func duration(text: String) -> float:
	return clampf(text.length() * 0.026, 0.3, 5.0)


static func type_line(line: Label, delay := 0.0) -> Tween:
	line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	line.visible_ratio = 0.0
	var typing := line.create_tween()
	typing.tween_property(line, "visible_ratio", 1.0, duration(line.text)).set_delay(delay)
	return typing
