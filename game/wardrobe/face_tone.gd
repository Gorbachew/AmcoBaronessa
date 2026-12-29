extends RefCounted

# Local coordinates in the 320 x 360 beauty layers.
const OPENINGS := [
	[104,142, 111,139, 119,137, 128,139, 136,145, 122,147, 112,146],
	[168,143, 176,136, 184,133, 192,133, 198,135, 191,141, 181,144],
	[129,208, 144,195, 150,194, 154,196, 160,194, 167,195, 181,206,
		171,216, 161,221, 149,222, 139,218],
]
static var cache := {}
const VEILS := {
	"tone04": Color(0.71,0.31,0.17,0.18), "tone05": Color(0.89,0.61,0.46,0.24),
	"tone07": Color(0.70,0.31,0.12,0.26),
	"tone09": Color(0.94,0.81,0.74,0.08),
}


static var openings: Image

# The 4x portrait starts at (365, 55) on the wardrobe canvas.
const HALF := "M352 29 C490 26 607 115 640 262 C663 367 643 504 599 614 C565 699 461 805 352 808 Z"
const HEART := "M342 303 C251 91 97 55 60 290 C29 503 185 790 348 808 C492 803 662 552 641 300 C614 42 430 84 342 303 Z"
const MELTING := """
M62 438
C97 438 87 560 104 560 C123 560 98 472 128 472
C164 472 132 632 163 632 C190 632 156 506 189 506
C209 506 194 548 211 548 C231 548 211 474 247 474
C278 474 273 520 352 520 C429 520 426 470 456 470
C489 470 468 546 488 546 C507 546 489 502 511 502
C543 502 513 623 541 623 C571 623 540 469 573 469
C599 469 580 555 599 555 C616 555 603 435 639 435
C622 614 489 808 352 808 C212 808 77 620 62 438 Z
"""
const FEATURES := """
<path fill="black" d="M151 354 Q209 302 281 362 Q204 382 151 354 Z
M409 355 C437 325 468 299 532 331 Q500 366 409 355 Z
M258 606 C291 583 309 539 353 558 C394 535 433 579 463 594
C431 635 407 654 355 656 Q293 659 258 606 Z"/>
"""

static var bare_patch: Texture2D

static func portrait_brows(detail: Texture2D) -> Texture2D:
	if bare_patch != null:
		return bare_patch
	var face := detail.get_image()
	var patch := Image.create_empty(720,840,false,Image.FORMAT_RGBA8)
	# Each point gives x and two skin samples outside the hairs, above the eyelid.
	for guides in [
		[Vector3(88,276,320), Vector3(130,250,297), Vector3(160,244,293),
			Vector3(220,254,307), Vector3(267,268,325), Vector3(299,280,333), Vector3(331,280,333)],
		[Vector3(332,265,330), Vector3(363,265,330), Vector3(398,253,320), Vector3(440,233,301),
			Vector3(475,222,285), Vector3(512,219,275), Vector3(545,226,280), Vector3(593,254,302)]
	]:
		for i in range(1, guides.size()):
			var a: Vector3 = guides[i-1]
			var b: Vector3 = guides[i]
			for x in range(int(a.x), int(b.x)):
				var bounds := a.lerp(b, inverse_lerp(a.x,b.x,x))
				bounds.y -= 14.0
				var edge := smoothstep(0.0, 15.0, minf(x-guides.front().x, guides.back().x-x))
				edge *= smoothstep(0.0, 52.0, absf(x-331.5))
				var upper := Color(0,0,0,0)
				var lower := Color(0,0,0,0)
				for dx in range(-10,11):
					for dy in range(3):
						upper += face.get_pixel(x+dx, int(bounds.y)-dy)
						lower += face.get_pixel(x+dx, int(bounds.z)+dy)
				for y in range(int(bounds.y), int(bounds.z)):
					var t := inverse_lerp(bounds.y, bounds.z, y)
					var color := upper.lerp(lower,t) / 63.0
					color.a = edge * smoothstep(0.0, 24.0, y-bounds.y) * smoothstep(0.0, 12.0, bounds.z-y)
					patch.set_pixel(x,y,color)
	# Blend lighting across the forehead before restoring the fine skin grain.
	var light := face.get_region(Rect2i(60,180,560,180))
	light.blend_rect(patch,Rect2i(60,180,560,180),Vector2i.ZERO)
	light.resize(16,12,Image.INTERPOLATE_LANCZOS)
	light.resize(560,180,Image.INTERPOLATE_CUBIC)
	for x in range(88,593):
		var sx := 135 + absi(x-135) if x < 535 else 1070-x
		for y in range(205,334):
			var color := patch.get_pixel(x,y)
			if color.a == 0.0:
				continue
			var opacity := color.a
			color = color.lerp(light.get_pixel(x-60,y-180),0.88)
			var sy := 155 + (y-205) % 62
			var local := Color(0,0,0,0)
			for dx in [-4,0,4]:
				for dy in [-4,0,4]:
					local += face.get_pixel(sx+dx,sy+dy)
			color += face.get_pixel(sx,sy) - local / 9.0
			color.a = opacity
			patch.set_pixel(x,y,color)
	patch.fix_alpha_edges()
	bare_patch = ImageTexture.create_from_image(patch)
	return bare_patch


static func natural_brows(detail: Texture2D) -> Texture2D:
	if cache.has("natural_brows"):
		return cache["natural_brows"]
	var face := detail.get_image()
	var skin := portrait_brows(detail).get_image()
	var hairs := Image.create_empty(720, 840, false, Image.FORMAT_RGBA8)
	# Recover only the dark strokes so the skin underneath keeps its makeup.
	for y in range(210, 335):
		for x in range(90, 590):
			var clean := skin.get_pixel(x, y)
			if clean.a == 0:
				continue
			var original := face.get_pixel(x, y)
			var delta := clean.r - original.r
			var alpha := clampf(delta / maxf(clean.r - 0.12, 0.01), 0.0, 1.0)
			if alpha > 0.0:
				var color := (original - clean * (1.0 - alpha)) / alpha
				color.a = alpha * clean.a * smoothstep(0.01, 0.05, delta)
				hairs.set_pixel(x, y, color)
	hairs.fix_alpha_edges()
	cache["natural_brows"] = ImageTexture.create_from_image(hairs)
	return cache["natural_brows"]


static func porcelain(id: String, base: Texture2D, detail: Texture2D, bare: bool) -> Texture2D:
	var key := id + ("_bare" if bare else "")
	if cache.has(key):
		return cache[key]
	var heart := id == "tone03"
	var mask := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="720" height="840">'
	var outline := MELTING if id == "tone02" else (HEART if heart else HALF)
	svg += '<path fill="white" d="%s"/>' % outline
	if mask.load_svg_from_string(svg + FEATURES + "</svg>") != OK:
		return null
	var face := base.get_image().get_region(Rect2i(365,55,180,210))
	face.resize(720,840,Image.INTERPOLATE_CUBIC)
	face.blend_rect(detail.get_image(), Rect2i(0,0,720,840), Vector2i.ZERO)
	if bare:
		face.blend_rect(portrait_brows(detail).get_image(), Rect2i(0,0,720,840),Vector2i.ZERO)
	for y in range(840):
		for x in range(720):
			var m := mask.get_pixel(x,y)
			if m.a == 0.0:
				continue
			var skin := face.get_pixel(x,y)
			var light := skin.r * 0.56 + skin.g * 0.44
			var value := clampf(0.43 + light * 0.64, 0.0, 1.0)
			var paint := Color(value, value*0.982, value*0.989)
			if heart:
				var cheek := Vector2(158 if x < 350 else 547, 464)
				var d := ((Vector2(x,y)-cheek)/Vector2(156,139)).length()
				paint = paint.lerp(Color(0.98,0.49,0.57),0.57*(1.0-smoothstep(0.0,1.0,d)))
			else:
				paint = paint.lerp(Color.WHITE,smoothstep(0.86,0.96,light))
			paint.a = m.a * m.r * 0.96 * smoothstep(0.27,0.74,light)
			mask.set_pixel(x,y,paint)
	mask.fix_alpha_edges()
	cache[key] = ImageTexture.create_from_image(mask)
	return cache[key]
static var brow_patch: Texture2D


static func brows_only(clean: Texture2D) -> Texture2D:
	if brow_patch == null:
		var image: Image = clean.get_image().duplicate()
		for y in image.get_height():
			for x in image.get_width():
				var pixel := image.get_pixel(x,y)
				var end := 29 if x < 70 else 25
				pixel.a *= 1.0 - smoothstep(end-3, end, y)
				image.set_pixel(x,y,pixel)
		brow_patch = ImageTexture.create_from_image(image)
	return brow_patch


static func _openings() -> Image:
	var holes := Image.create_empty(320, 360, false, Image.FORMAT_RGBA8)
	for points in OPENINGS:
		var polygon := PackedVector2Array()
		for i in range(0, points.size(), 2):
			polygon.append(Vector2(points[i], points[i+1]))
		for y in range(int(polygon[0].y)-16, int(polygon[0].y)+17):
			for x in range(int(polygon[0].x)-2, int(polygon[0].x)+55):
				var coverage := 0.0
				for dx in [0.0, 0.5, 1.0]:
					for dy in [0.0, 0.5, 1.0]:
						if Geometry2D.is_point_in_polygon(Vector2(x+dx, y+dy), polygon):
							coverage += 1.0 / 9.0
				holes.set_pixel(x, y, Color(1,1,1,coverage))
	return holes


# Apply the same frost blush to the matte portrait and its wardrobe card.
static func _frost_color(p: Vector2) -> Color:
	var left := p.x < 152
	var cheek := Vector2(110, 168) if left else Vector2(194, 164)
	var offset := p - cheek
	offset.y += offset.x * (-0.20 if left else 0.20)
	var blush := 1.0 - smoothstep(0.0, 1.0, (offset / Vector2(30, 20)).length())
	var hollow := offset - Vector2(-7 if left else 7, 17)
	var contour := 1.0 - smoothstep(0.0, 1.0, (hollow / Vector2(19, 16)).length())
	var nose := 1.0 - smoothstep(0.0, 1.0, ((p - Vector2(152, 174)) / Vector2(16, 13)).length())
	var chin := 1.0 - smoothstep(0.0, 1.0, ((p - Vector2(157, 240)) / Vector2(25, 17)).length())
	var warmth := 0.30 * blush + 0.36 * nose + 0.26 * chin
	return Color(0.48, 0.26, 0.21, 0.12 * contour).blend(Color(0.96, 0.34, 0.45, warmth))


# Face coordinates and soft radii keep the pattern fixed at both display scales.
const FRECKLES := [
	Vector3(99,159,1.2), Vector3(105,166,1.5), Vector3(111,157,1.0),
	Vector3(116,162,1.7), Vector3(119,170,1.1), Vector3(124,159,1.3),
	Vector3(129,165,1.4), Vector3(136,161,1.1), Vector3(141,166,1.3),
	Vector3(146,160,1.6), Vector3(151,163,1.1), Vector3(156,157,1.2),
	Vector3(161,164,1.5), Vector3(169,159,1.0), Vector3(176,164,1.3),
	Vector3(181,156,1.6), Vector3(187,161,1.1), Vector3(190,168,1.4),
	Vector3(195,155,1.2), Vector3(201,160,1.7), Vector3(207,153,1.1)
]


static func _freckle_color(p: Vector2) -> Color:
	var left := p.x < 152
	var d := p - (Vector2(111, 169) if left else Vector2(193, 165))
	d.y += d.x * (-0.22 if left else 0.22)
	var blush := 1.0 - smoothstep(0.0, 1.0, (d / Vector2(29, 19)).length())
	var sheen := 1.0 - smoothstep(0.0, 1.0, ((d + Vector2(0, 10)) / Vector2(20, 7)).length())
	var tint := Color(0.95, 0.39, 0.44, 0.14 * blush).blend(Color(1.0, 0.89, 0.76, 0.18 * sheen))
	if p.y >= 151 and p.y <= 172:
		for dot: Vector3 in FRECKLES:
			var distance := p.distance_to(Vector2(dot.x, dot.y))
			if distance < dot.z:
				var opacity := (0.18 + 0.09 * dot.z) * (1.0 - smoothstep(0.2, dot.z, distance))
				return tint.blend(Color(0.48, 0.24, 0.13, opacity))
	return tint


# Keep the nose highlight. Brows are drawn separately above the foundation.
static func _skin_weight(p: Vector2) -> float:
	var nose := (p - Vector2(152, 175)) / Vector2(23, 16)
	return smoothstep(0.55, 1.0, nose.length())


static func portrait_tone(id: String) -> Texture2D:
	var key := id + "_portrait"
	if cache.has(key):
		return cache[key]
	var base := preload("beauty/tone04.png") if id == "tone04" else preload("beauty/portrait/tone05.png")
	var paint := base.get_image()
	for y in range(544):
		for x in range(720):
			var p := Vector2(x, y) / 4.0 + Vector2(65, 55)
			var weight := _skin_weight(p)
			if id == "tone04":
				# The slicked-back hairstyle exposes the edge of the painted forehead.
				var border := 32.0 + 0.0016 * (x-346.0) * (x-346.0)
				weight *= smoothstep(border, border+100.0, y)
			if weight < 1.0:
				var c := paint.get_pixel(x, y)
				c.a *= weight
				paint.set_pixel(x, y, c)
	cache[key] = ImageTexture.create_from_image(paint)
	return cache[key]


static func _relief_weight(delta: Vector2, radius: Vector2) -> float:
	return 1.0 - smoothstep(0.0, 1.0, (delta / radius).length())


static func golden_relief(card: bool) -> Texture2D:
	var key := "tone07_card" if card else "tone07"
	if cache.has(key):
		return cache[key]
	var base := preload("beauty/portrait/tone05-card.png") if card else portrait_tone("tone05")
	var paint := base.get_image()
	# Coordinates relative to the nose tip, shared by the card and portrait.
	var origin := Vector2(98, 105) if card else Vector2(348, 468)
	var scale_factor := 1.26 if card else 4.0
	for y in range(paint.get_height()):
		for x in range(paint.get_width()):
			var p := (Vector2(x, y) - origin) / scale_factor
			var left := p.x < 0
			var side := Vector2(absf(p.x), p.y + (0.0 if left else 4.0))
			var ridge := (side - Vector2(44, -10)).rotated(0.54)
			var cheek := _relief_weight(ridge, Vector2(29, 15))
			var arch := _relief_weight(side - Vector2(44, -42), Vector2(15, 6))
			var corner := _relief_weight(p - (Vector2(-16, -26) if left else Vector2(16, -28)), Vector2(5, 5))
			var bridge := _relief_weight(p + Vector2(0, 19), Vector2(3.6, 18))
			var tip := _relief_weight(p, Vector2(6, 4))
			var cupid := _relief_weight(Vector2(p.x - 2, p.y - 20 + absf(p.x - 2) * 0.28), Vector2(9, 1.8))
			var weight := maxf(0.56 * cheek, maxf(0.34 * arch, 0.82 * corner))
			weight = maxf(weight, maxf(0.50 * bridge, maxf(0.88 * tip, 0.68 * cupid)))
			if weight > 0.0:
				# Stable fine shimmer, averaged on the smaller wardrobe card.
				var grain := float(hash(Vector2i(x, y)) & 1023) / 1023.0
				var sparkle := (0.08 + 0.48 * smoothstep(0.55, 0.95, grain)) if card else smoothstep(0.62, 0.98, grain)
				var color := paint.get_pixel(x, y).blend(Color(1.0, 0.76, 0.32, 0.64 * weight))
				var light := 0.68 * weight * weight + 0.68 * sqrt(weight) * sparkle
				paint.set_pixel(x, y, color.blend(Color(1.0, 0.98, 0.86, minf(light, 1.0))))
	cache[key] = ImageTexture.create_from_image(paint)
	return cache[key]


static func _glow_color(p: Vector2) -> Color:
	var left := p.x < 152
	var d := p - (Vector2(107, 163) if left else Vector2(198, 159))
	d = d.rotated(0.52 if left else -0.52)
	var cheek := 1.0 - smoothstep(0.0, 1.0, (d / Vector2(11, 20)).length())
	var brow := p - (Vector2(113, 128) if left else Vector2(190, 124))
	brow.y -= 0.023 * brow.x * brow.x
	var arch := 1.0 - smoothstep(0.0, 1.0, (brow / Vector2(12, 3.5)).length())
	var bridge := 1.0 - smoothstep(0.0, 1.0, ((p - Vector2(152, 154)) / Vector2(3.4, 17)).length())
	var tip := 1.0 - smoothstep(0.0, 1.0, ((p - Vector2(152, 172)) / Vector2(6, 4)).length())
	var cupid := 1.0 - smoothstep(0.0, 1.0, ((p - Vector2(154, 191.5)) / Vector2(7, 2.4)).length())
	var weight := maxf(cheek, maxf(0.48 * arch, maxf(0.54 * bridge, maxf(tip, 0.65 * cupid))))
	# Fixed flecks stay in place when the wardrobe redraws.
	var grain := float(hash(Vector2i((p * 4.0).round())) & 1023) / 1023.0
	var sparkle := smoothstep(0.67, 0.95, grain)
	return Color(0.97, 0.98, 1.0, 0.27 * weight + 0.73 * sqrt(weight) * sparkle)


static func matte_card(id: String) -> Texture2D:
	var card := preload("beauty/portrait/tone05-card.png").get_image()
	for y in range(40 if id == "tone09" else 70, card.get_height()):
		for x in range(200):
			var p := (Vector2(x, y) - Vector2(98, 105)) / 1.26 + Vector2(152, 172)
			var tint: Color
			match id:
				"tone06": tint = _freckle_color(p)
				"tone09": tint = _glow_color(p)
				_: tint = _frost_color(p)
			card.set_pixel(x, y, card.get_pixel(x, y).blend(tint))
	return ImageTexture.create_from_image(card)


static func layer(id: String, source: Texture2D, base: Texture2D, clean: Texture2D, bare: bool) -> Texture2D:
	var key := id + ("_bare" if bare else "")
	if cache.has(key):
		return cache[key]
	if id in ["tone06", "tone10"]:
		var matte := layer("tone05", preload("beauty/tone05.png"), base, clean, bare).get_image()
		if id == "tone06":
			for y in range(145, 190):
				for x in range(80, 224):
					matte.set_pixel(x, y, matte.get_pixel(x, y).blend(_freckle_color(Vector2(x, y))))
		else:
			var overlay := source.get_image()
			matte.blend_rect(overlay, Rect2i(Vector2i.ZERO, overlay.get_size()), Vector2i.ZERO)
		cache[key] = ImageTexture.create_from_image(matte)
		return cache[key]
	if openings == null:
		openings = _openings()
	var frost := id == "tone08"
	var glow := id == "tone09"
	var paint: Image = preload("beauty/tone05.png").get_image() if frost or glow else source.get_image().duplicate()
	var skin := base.get_image().get_region(Rect2i(300, 0, 320, 360))
	var patch := brows_only(clean).get_image()
	if bare:
		skin.blend_rect(patch, Rect2i(Vector2i.ZERO, patch.get_size()), Vector2i(80, 104))
	var porcelain := id in ["tone01", "tone02", "tone03"]
	var strength := 1.65
	for y in range(62, 259):
		for x in range(77, 229):
			var c := paint.get_pixel(x, y)
			var face := skin.get_pixel(x, y)
			c.a = 1.0 - pow(1.0 - c.a, strength)
			if frost or glow or id == "tone05":
				# The low-resolution matte contains fragments of the original brows.
				c.a *= smoothstep(128.0, 141.0, y)
				c.a *= _skin_weight(Vector2(x, y))
			var fill := 0.0
			if id != "tone02" and y >= 100 and y <= 165:
				var left := x < 150
				var center := Vector2(118, 134) if left else Vector2(185, 131)
				var radius := Vector2(37, 32)
				fill = 1.0 - smoothstep(0.78, 1.0, ((Vector2(x,y)-center)/radius).length())
				if id == "tone01":
					fill *= smoothstep(150, 153, x)
				if id == "tone03":
					fill *= smoothstep(0, 2, absf(x-150) - maxf(0, (131-y)*0.46))
			if porcelain and y >= 158:
				var d := ((Vector2(x,y)-Vector2(155,205))/Vector2(37,25)).length()
				fill = 1.0 - smoothstep(0.83, 1.0, d)
				if id == "tone01":
					fill *= smoothstep(153, 155, x)
			if porcelain and fill > 0.0:
				var shade := clampf((face.r + face.g) * 0.47 + 0.21, 0.0, 1.0)
				var white := Color(0.95,0.93,0.95) * shade
				white.a = 0.96 * smoothstep(0.25, 0.72, face.r)
				white.a *= fill * (1.0 - smoothstep(0.55,0.99,c.a))
				c = c.blend(white)
			elif fill > 0.0:
				var veil: Color = VEILS["tone05" if frost else id]
				veil.a *= fill * smoothstep(0.3,0.85,face.r)
				c = veil.blend(c)
			if id == "tone05" and x >= 138 and x <= 166 and y >= 160 and y <= 184:
				# Soften the highlight without the dark stripe baked into the matte layer.
				var tip := ((Vector2(x, y) - Vector2(152, 172)) / Vector2(14, 12)).length()
				var matte_tip: Color = VEILS["tone05"]
				c = matte_tip.lerp(c, smoothstep(0.42, 1.0, tip))
			if frost:
				c.a *= 0.55
				c = c.blend(_frost_color(Vector2(x, y)))
			elif glow:
				c.a *= 0.25
				if y >= 120 and y <= 194:
					c = c.blend(_glow_color(Vector2(x, y)))
			# Preserve the original brow hairs, not the skin around them.
			if not bare and y >= 110 and y <= 130 and x >= 88 and x <= 212:
				var hair := patch.get_pixel(x-80, y-104)
				var contrast := (hair.r - face.r) * hair.a
				c.a *= 1.0 - smoothstep(0.06, 0.38, contrast)
			c.a *= 1.0 - openings.get_pixel(x,y).a
			paint.set_pixel(x,y,c)
	paint.fix_alpha_edges()
	cache[key] = ImageTexture.create_from_image(paint)
	return cache[key]
