extends RefCounted

# Inner corner, lid, outer corner, liner and foil.
const COLORS := {
	"eyes08": ["fff0bb", "efa335", "49200e", "100b10", "fff5c3"],
	"eyes10": ["ffdfc2", "ff6693", "98204c", "601530", "fff1cf"],
	"eyes11": ["ff91ac", "d40844", "610028", "35001b", "ffced9"],
	"eyes13": ["fff0fa", "ffacdb", "a62258", "160d1b", "fffaff"],
}

# Portrait coordinates from inner to outer corner, before the lower-lid lift.
const EyeFit := preload("eye_fit.gd")
const LIDS := EyeFit.LIDS


static func create(look: String) -> Texture2D:
	var image := Image.create(800, 480, false, Image.FORMAT_RGBA8)
	var palette: Array[Color] = []
	for hex in COLORS[look]:
		palette.append(Color(hex))
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	var panther := look == "eyes08"
	var chrome := look == "eyes13"
	var eclipse := look == "eyes11"
	for lid in LIDS:
		var side := signi(lid[-1][0] - lid[0][0])
		var segment := 0
		var length := absi(lid[-1][0] - lid[0][0])
		for dx in range(-10, length + 82):
			var x: int = lid[0][0] + side * dx
			while segment < lid.size() - 2 and side * (x - lid[segment + 1][0]) > 0:
				segment += 1
			var a: Array = lid[segment]
			var b: Array = lid[segment + 1]
			var f := clampf(inverse_lerp(a[0], b[0], x), 0.0, 1.0)
			var wing := maxf(dx - length, 0.0)
			var top := lerpf(a[1], b[1], f) - wing * 0.58
			var bottom := lerpf(a[2], b[2], f) - wing * 0.58
			var t := float(dx) / length
			var fade := smoothstep(-10, 9, dx) * (1.0 - smoothstep(0, 80, wing))
			var base := palette[0].lerp(palette[1], smoothstep(0, 0.42, t))
			base = base.lerp(palette[2], smoothstep(0.48, 1.04, t))
			var width := lerpf(1, 13 if panther else 7, smoothstep(0, 1, t))
			width *= 1.0 - smoothstep(0, 74 if panther else 46, wing)
			if chrome:
				width = lerpf(1.6, 15, smoothstep(0.1, 1, t)) * (1.0 - smoothstep(0, 65, wing))
			var height := (34 + 35 * smoothstep(0, 0.65, t)) * (1 - 0.72 * wing / 82)
			for y in range(int(top) - 72, int(bottom) + 32):
				if y > top and y < bottom:
					continue
				var upper := y <= top
				var d := top - y if upper else y - bottom
				var reach := height if upper else 17.0 + 10.0 * minf(t, 1)
				var alpha := fade * (1.0 - smoothstep(0.15, 1, d / reach))
				if alpha < 0.004:
					continue
				var color := base
				if upper:
					var shine := exp(-pow((t - 0.41) / 0.29, 2) - pow((d - 15) / 14, 2))
					color = color.lerp(palette[4], shine * 0.52)
					color = color.lerp(palette[2], smoothstep(23, 45, d) * 0.62)
					var grain := rng.randf()
					color = color.lerp(palette[4], pow(grain, 12) * 0.82)
					color = color.lerp(palette[3], 1 - smoothstep(width - 1, width + 1, d))
					if chrome and wing > 0:
						alpha = maxf(alpha, (1.0 - smoothstep(width - 1, width + 1, d)) * (1.0 - smoothstep(56, 65, wing)))
				else:
					color = color.lerp(palette[3], smoothstep(0.4, 1, t) * 0.62)
					alpha *= 0.72
					if chrome:
						var liner := smoothstep(0.15, 0.9, t) * (1.0 - smoothstep(3, 6, d))
						color = color.lerp(palette[3], liner)
						alpha = maxf(alpha, liner * fade)
				color.a = alpha
				image.set_pixel(x, y, color)
		if eclipse:
			_orbit(image, lid[-1][0], lid[-1][1], side)
	image = EyeFit.fit(image, look)
	return ImageTexture.create_from_image(image)


static func _orbit(image: Image, corner: int, y: int, side: int) -> void:
	for dx in range(-54, 74):
		var x := corner + side * dx
		var line := y - 32.0 - 0.0038 * pow(dx + 22, 2)
		var star := 14.0 if dx > 0 else 8.0
		var u := absf(dx - (42 if dx > 0 else -35))
		for row in range(int(line) - 16, int(line) + 17):
			var v := absf(row - line)
			var glow := exp(-0.035 * (u * u + v * v))
			var rays := maxf(0, 1 - (u + v + u * v * 3) / star)
			var arc := 0.8 * (1 - smoothstep(0, 1.6, v)) * sin(PI * (dx + 54) / 128)
			var light := Color("fff3db")
			light.a = clampf(arc + glow * 0.45 + rays, 0, 1)
			image.set_pixel(x, row, image.get_pixel(x, row).blend(light))
