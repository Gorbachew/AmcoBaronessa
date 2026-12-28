extends RefCounted

const PLAIN_LIDS := preload("beauty/portrait/eyes01.png")


# The two looks share the same opacity mask before the white rays are added.
static func mandarin(texture: Texture2D) -> Texture2D:
	var mask := PLAIN_LIDS.get_image()
	var source := texture.get_image()
	if source.is_compressed():
		source.decompress()
	if mask.is_compressed():
		mask.decompress()
	var result := source.duplicate() as Image
	for y in range(144, 329):
		for x in range(131, 675):
			var alpha := mask.get_pixel(x, y).a
			if source.get_pixel(x, y).a <= alpha:
				continue
			if alpha == 0:
				result.set_pixel(x, y, Color.TRANSPARENT)
				continue
			var color := Color(0, 0, 0, 0)
			var weight := 0.0
			for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				for distance in range(1, 21):
					var p: Vector2i = Vector2i(x, y) + direction * distance
					var sample_color := source.get_pixelv(p)
					if sample_color.a == 0:
						break
					if sample_color.a <= mask.get_pixelv(p).a:
						var w := 1.0 / (distance * distance)
						color += sample_color * w
						weight += w
						break
			if weight > 0:
				color = color / weight
			else:
				color = Color("ff7509")
			color.a = alpha
			result.set_pixel(x, y, color)
	return ImageTexture.create_from_image(result)

# Inner corner, lid, outer corner, liner and foil.
const COLORS := {
	"eyes08": ["fff0bb", "efa335", "49200e", "100b10", "fff5c3"],
	"eyes10": ["ffdfc2", "ff6693", "98204c", "601530", "fff1cf"],
	"eyes11": ["ff91ac", "d40844", "610028", "35001b", "ffced9"],
}

# Portrait coordinates from inner to outer corner, before the lower-lid lift.
const LIDS := [
	[[342,262,262],[335,256,265],[320,246,271],[305,238,275],[290,233,276],
	[275,232,275],[260,233,273],[245,237,268],[230,244,261],[218,254,254]],
	[[468,254,254],[480,241,259],[495,230,263],[510,221,264],[525,216,263],
	[540,214,259],[555,216,254],[570,221,247],[585,229,237],[591,232,232]],
]


static func create(look: String) -> Texture2D:
	var image := Image.create(800, 480, false, Image.FORMAT_RGBA8)
	var palette: Array[Color] = []
	for hex in COLORS[look]:
		palette.append(Color(hex))
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	var panther := look == "eyes08"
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
				else:
					color = color.lerp(palette[3], smoothstep(0.4, 1, t) * 0.62)
					alpha *= 0.72
				color.a = alpha
				image.set_pixel(x, y, color)
		if eclipse:
			_orbit(image, lid[-1][0], lid[-1][1], side)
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
