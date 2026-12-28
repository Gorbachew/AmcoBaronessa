extends RefCounted

# Card coordinates use a 190 px wide preview unless noted. The original
# full-size layers use a 200 x 305 window starting at (180, 1370).
# Each entry locates one unobstructed shoe. Negative width flips its toe.
# anchor x, sole y, horizontal scale, vertical scale, leg cut, outline.
const CLOSED := {
	"shoes16": [69,178,-1.7,1.8,1440, [18,40,52,40,63,42,76,41,91,36,95,85,101,119,102,134,115,146,121,181,15,181]],
	"shoes17": [45,159,-1.7,1.78,1545, [3,65,21,65,35,78,40,86,47,85,53,76,67,68,88,84,92,102,103,116,122,132,123,164,1,164]],
	"shoes18": [42,162,-1.75,1.74,1540, [0,76,23,76,32,89,44,92,51,86,58,74,78,71,91,99,105,117,119,137,123,166,0,166]],
	"shoes19": [61,179,-3.69,3.54,1120, [31,23,46,22,61,18,85,17,84,112,92,145,116,167,119,184,30,184]],
	"shoes20": [68,188,-3.47,3.35,1120, [31,22,59,23,98,12,90,127,95,156,111,172,119,192,32,192]],
	"backstage-red-platform": [58,151,-1.51,1.62,1540, [8,44,42,44,54,57,64,57,76,44,88,43,96,54,107,60,104,68,108,80,120,91,128,102,130,114,135,131,135,157,8,157]],
	"collection-loafers": [58,151,1.78,1.58,1550, [5,75,31,75,42,66,55,63,70,65,83,74,94,83,94,156,5,156]],
	"milan-green-sneakers": [65,111,1.67,1.63,1542, [0,12,46,12,58,14,73,17,89,14,95,36,100,43,92,60,84,86,83,114,0,114]],
	"milan-sun-sneakers": [146,165,1.21,1.51,1545, [28,143,40,119,72,104,97,85,113,72,127,71,143,86,154,91,165,80,174,59,184,57,184,172,26,172]],
	"milan-western-boots": [39,190,-2.25,2.12,1378, [0,24,17,24,40,45,65,21,70,105,68,135,70,152,87,169,108,185,108,195,0,195]],
	"resort-boots": [56,176,-1.91,1.83,1420, [13,25,53,26,85,22,81,91,92,117,112,136,122,154,129,181,10,181]],
}

# Heel anchor x, sole y, scales, toe centre x/y and width, rear outline,
# followed by the vamp and any straps which pass in front of the foot.
const HEELS := {
	"shoes01": [110,297,1.17,1, 83,282,83, [], [12,237,53,244,63,248,90,250,105,246,116,233,122,203,133,156,136,118,174,118,174,304,12,304]],
	"shoes02": [113,295,1.14,1, 82,260,83, [], [12,224,51,228,65,235,88,240,111,238,119,232,125,205,136,167,137,107,169,107,169,305,12,305], [71,116,79,120,91,124,108,123,147,107,154,106,154,122,132,134,93,136,72,131]],
	"shoes03": [115,293,1.23,1, 74,240,83, [], [12,199,50,207,69,215,91,219,108,218,114,213,122,176,130,152,130,91,168,91,168,305,12,305], [75,97,90,102,110,101,146,88,146,106,111,115,74,115]],
	"shoes04": [111,293,1.23,1, 81,282,84, [], [10,236,48,241,59,246,88,248,107,245,114,236,126,185,134,127,167,127,167,305,10,305]],
	"shoes05": [97,293,1.08,1, 67,242,73, [], [9,197,47,205,60,220,82,223,97,216,107,171,120,126,119,100,150,112,150,305,9,305], [52,25,76,36,113,45,120,14,161,9,165,109,132,107,111,58,65,44,52,36], [56,64,68,78,119,97,127,112,108,104,59,87], [58,110,69,120,119,145,119,159,61,128], [62,171,72,164,115,149,117,158,73,173,64,184]],
	"shoes06": [103,293,1.13,1, 74,289,79, [], [22,230,54,226,79,238,113,230,119,246,114,267,92,283,85,275,71,265,54,262,34,270,29,277], [65,106,81,117,136,151,132,164,66,124], [64,158,80,141,148,105,143,125,82,153,67,169]],
	"shoes11": [110,294,1.22,1, 78,282,82, [], [12,230,44,240,67,244,91,244,104,240,113,228,129,155,128,117,165,117,165,305,12,305]],
	"shoes12": [108,290,1.09,1, 73,282,81, [], [26,264,39,243,57,235,76,237,100,248,111,263,106,275,99,262,75,249,56,245,43,251,31,269], [71,94,85,103,132,104,146,96,146,111,120,117,75,112]],
	"shoes13": [102,295,1.24,1, 76,275,78, [], [15,243,42,241,67,243,98,245,116,255,124,275,124,305,15,305], [28,239,43,228,118,201,125,206,106,213,54,232,29,246], [43,214,78,226,114,244,118,258,101,247,42,219]],
	"cinderella": [147,165,1.49,1.42, 114,158,66, [54,165,95,126,109,117,127,83,151,35,190,32,190,170,54,170], [54,160,91,129,93,131,110,136,127,134,137,123,161,67,168,39,190,39,190,170,54,170]],
	"shoes21": [39,159,-1.52,1.69, 75,152,52, [0,57,51,57,88,106,96,123,126,146,129,167,0,167], [32,125,57,131,82,132,95,125,103,133,128,151,128,166,32,166], [17,78,59,88,79,99,91,117,87,124,74,106,51,94,18,85], [62,135,72,119,76,108,81,110,76,122,67,137]],
	"shoes22": [40,165,-1.55,1.54, 76,159,56, [6,41,77,41,78,112,102,134,126,153,126,172,6,172], [20,85,36,95,55,134,71,138,88,134,90,132,107,141,125,157,125,173,20,173], [23,50,73,55,75,66,21,63]],
	"shoes23": [39,170,-1.43,1.54, 83,156,58, [6,48,38,48,64,88,84,119,103,125,126,142,137,175,6,175], [7,49,26,60,48,106,66,128,84,132,99,128,101,123,124,141,138,153,138,174,6,174]],
	"shoes24": [150,147,1.36,1.42, 112,136,58, [68,148,91,110,103,96,131,84,157,66,190,66,190,155,67,155], [69,146,88,113,104,96,102,105,110,108,140,102,162,94,148,126,79,154,59,153]],
	"shoes25": [142,161,1.48,1.43, 107,150,55, [57,160,96,121,116,91,134,52,153,34,190,31,190,170,55,170], [57,160,95,122,105,126,118,123,129,110,156,67,179,52,185,158,51,167]],
	"shoes26": [133,166,1.69,1.34, 103,133,53, [64,147,69,128,84,116,100,98,101,12,181,9,181,172,62,172], [64,145,70,126,91,108,111,115,119,111,135,86,154,46,153,29,181,30,181,170,61,170], [100,23,126,25,156,17,158,37,106,48,105,40,151,32,151,28,104,34], [98,77,122,84,149,96,145,107,117,94,98,89]],
	"shoes27": [58,169,-1.68,1.44, 82,137,52, [0,2,79,2,80,54,89,87,105,95,119,115,121,175,0,175], [0,3,80,3,78,28,62,31,49,36,46,64,55,100,75,96,88,98,99,90,116,108,121,140,121,174,0,174], [42,51,54,63,68,68,81,61,85,67,75,74,57,74,43,61]],
	"shoes28": [147,116,1.52,1.95, 99,108,56, [46,115,86,83,112,77,145,52,167,23,190,27,190,120,47,120], [46,115,83,82,98,88,115,86,131,78,165,39,177,27,190,30,190,120,45,120]],
	"collection-clear-mules": [54,160,1.59,1.37, 52,153,58, [0,20,95,20,95,174,0,174], [14,110,39,104,74,106,91,114,90,136,68,130,33,130,14,137]],
	"collection-gold-mules": [57,169,1.66,1.34, 53,158,52, [0,56,94,56,94,175,0,175], [10,99,26,110,52,104,77,106,88,94,93,139,72,142,54,133,33,138,12,149]],
}

static func cut(id: String) -> int:
	return CLOSED[id][4] if CLOSED.has(id) else 1480


static func draw(node: CanvasItem, id: String, shoe: Texture2D, base: Texture2D, tint: Color, render:=Callable()) -> void:
	var closed := CLOSED.has(id)
	var spec: Array = CLOSED[id] if closed else HEELS[id]
	var native := id.begins_with("shoes") and id.right(2).to_int() <= 13
	var src := Vector2(180, 1370) if native else Vector2.ZERO
	var unit := 1.0 if native else shoe.get_width() / 190.0
	if id == "milan-western-boots" or id == "milan-sun-sneakers":
		unit = shoe.get_height() / 204.0
	var uv_scale := Vector2.ONE * unit / shoe.get_size()
	for side in 2:
		var direction := 1.0 if side == 0 else -1.0
		var scale := Vector2(direction * spec[2], spec[3])
		var anchor := 286.0 if side == 0 else 648.0
		var origin := Vector2(anchor, 1666) - Vector2(spec[0], spec[1]) * scale
		if closed:
			var drift := 0.0
			if cut(id) < 1200:
				drift = 54.0 if side == 0 else -75.0
			elif cut(id) < 1420:
				drift = 12.0 if side == 0 else -18.0
			_piece(node, render, shoe, tint, spec[5], origin, scale, src, uv_scale, drift)
			continue
		var back: Array = spec[7]
		if back.is_empty():
			back = [0,0,200,0,200,305,0,305]
		_piece(node, render, shoe, tint, back, origin, scale, src, uv_scale)
		if native:
			# Hide the rear of ankle straps behind the lower leg.
			var leg := Rect2(175 if side == 0 else 540, 1365, 226, 115)
			node.draw_texture_rect_region(base, leg, leg, tint)
		var toe := origin + Vector2(spec[4], spec[5]) * scale
		_foot(node, base, tint, side, toe, absf(scale.x) * spec[6])
		for i in range(8, spec.size()):
			_piece(node, render, shoe, tint, spec[i], origin, scale, src, uv_scale)


static func _piece(node: CanvasItem, render: Callable, texture: Texture2D, tint: Color, edge: Array,
		origin: Vector2, scale: Vector2, src: Vector2, uv_scale: Vector2, drift := 0.0) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in range(0, edge.size(), 2):
		var p := Vector2(edge[i], edge[i + 1])
		var dest := origin + p * scale
		dest.x += drift * (1666.0 - dest.y) / (1666.0 - origin.y)
		points.append(dest)
		uv.append(src / texture.get_size() + p * uv_scale)
	if render.is_valid():
		render.call(points,uv,texture,tint)
	else:
		node.draw_colored_polygon(points, tint, uv, texture)


# Map ankle, instep, ball and toes separately so the heel can lift.
static func _foot(node: CanvasItem, base: Texture2D, tint: Color, side: int, toe: Vector2, width: float) -> void:
	var ankle := Vector2(286 if side == 0 else 648, 1480)
	var rows := [Vector3(286,1480,68), Vector3(284,1520,80), Vector3(277,1580,88),
		Vector3(274,1610,108), Vector3(274,1658,108)]
	var centers := [ankle, Vector2(lerpf(ankle.x, toe.x, 0.19), lerpf(ankle.y, toe.y, 0.29)), ankle.lerp(toe, 0.57),
		ankle.lerp(toe, 0.83), toe]
	var widths := [68.0, 75.0, width * 0.98, width, width]
	var prev := PackedVector2Array()
	var prev_uv := PackedVector2Array()
	for i in rows.size():
		var row: Vector3 = rows[i]
		var x := row.x if side == 0 else 939.0 - row.x
		if side == 1 and i < 2:
			x -= 5.0
		var half := Vector2(widths[i] * 0.5, 0)
		var points := PackedVector2Array([centers[i] - half, centers[i] + half])
		var uv := PackedVector2Array([Vector2(x - row.z / 2, row.y) / base.get_size(),
			Vector2(x + row.z / 2, row.y) / base.get_size()])
		if i > 0:
			node.draw_colored_polygon(PackedVector2Array([prev[0], prev[1], points[1], points[0]]),
				tint, PackedVector2Array([prev_uv[0], prev_uv[1], uv[1], uv[0]]), base)
		prev = points
		prev_uv = uv
