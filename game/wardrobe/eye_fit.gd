extends RefCounted

const LIDS := [
	[[342,262,262],[335,256,265],[320,246,271],[305,238,275],[290,233,276],
	[275,232,275],[260,233,273],[245,237,268],[230,244,261],[218,254,254]],
	[[468,254,254],[480,241,259],[495,230,263],[510,221,264],[525,216,263],
	[540,214,259],[555,216,254],[570,221,247],[585,229,237],[591,232,232]],
]

# Portrait pixels from wardrobe-template/eye-contours.json. Each pair of
# cubics describes upper rim, waterline, lash roots, under-eye fold and crease.
const PATHS := [
	[
		[166.5,351,178.75,342,193,331,214.5,331.75,238.25,331.75,264.25,351.75,280,361.25],
		[166.5,351,182,363,209.5,371.5,237,363.25,254.75,360.25,263.75,361.75,280,361.25],
		[166.5,351,181.25,368.75,210.75,374.25,237.25,369,252.5,365.5,266.5,362,280,361.25],
		[164.5,362.25,180.5,380.5,201,385.75,222,383.75,242.25,381.75,258.5,374.5,270.25,368.25],
		[147.75,344.25,160,326.25,181.5,321,205.5,321.25,231.5,321.25,248.25,329.25,268.25,343.75],
	],
	[
		[410.25,354.75,431.25,338,447.75,317.25,477.25,316.75,499.75,315.5,512.75,325,523.5,330.75],
		[410.25,354.75,432.5,348.25,440.5,351,464.25,352.25,489.75,352.75,513.5,342,523.5,330.75],
		[410.25,354.75,433,350.5,439.25,351.75,463.5,356,487.5,359.25,515,345.25,523.5,330.75],
		[420.25,360.5,437.5,363.5,450.75,369.75,468,369.25,488,368.75,511,357.5,522.5,343.25],
		[414,339.25,436,307,469.5,302,496.25,305,516.5,306,528,312.5,538.75,320.75],
	],
]


static func _height(path: Array, x: float) -> float:
	var i := 0 if x < path[6] else 6
	var low := 0.0
	var high := 1.0
	for step in 12:
		var mid := (low + high) * 0.5
		if bezier_interpolate(path[i], path[i+2], path[i+4], path[i+6], mid) < x:
			low = mid
		else:
			high = mid
	return bezier_interpolate(path[i+1], path[i+3], path[i+5], path[i+7], high) - 100.0


static func fit(source: Image, look: String) -> Image:
	if source.is_compressed():
		source.decompress()
	source.convert(Image.FORMAT_RGBA8)
	var result := Image.create_from_data(800, 480, false, Image.FORMAT_RGBA8, source.get_data())
	var guides := LIDS
	for index in 2:
		var side: Array = PATHS[index]
		var lid: Array = guides[index]
		var start: float = side[0][0] + 60.0
		var end: float = side[0][12] + 60.0
		for x in range(floori(start)-22, ceili(end)+23):
			var px := clampf(x, start, end) - 60.0
			var top := _height(side[0], px)
			var rim := _height(side[1], px)
			var roots := _height(side[2], px)
			var fold := maxf(roots+6, _height(side[3], px))
			var crease := minf(top-6, _height(side[4], px))
			var t := inverse_lerp(start, end, x)
			if index == 0:
				t = 1.0 - t
			var sx := lerpf(lid[0][0], lid[-1][0], t)
			var distance := minf(x-start, end-x)
			var join := smoothstep(-22, 0, distance)
			var seg := 0
			while seg < lid.size()-2 and absf(sx-lid[0][0]) > absi(lid[seg+1][0]-lid[0][0]):
				seg += 1
			var a: Array = lid[seg]
			var b: Array = lid[seg+1]
			var f := clampf(inverse_lerp(a[0], b[0], sx), 0, 1)
			var upper := lerpf(a[1], b[1], f)
			var lower := lerpf(a[2], b[2], f)
			var reach := lerpf(8, 17, smoothstep(0, 20, distance))
			for y in range(floori(crease)-25, ceili(fold)+20):
				var sy := float(y)
				var amount := join * smoothstep(crease-25, crease, y)
				var opacity := 1.0
				if y <= (top+rim)*0.5:
					sy = upper - 1 + minf(0, y-top)
					opacity = clampf(top+1-y, 0, 1)
				else:
					var depth := maxf(0, y-roots)/(fold-roots)
					var band := clampf((y-rim)/maxf(1, roots-rim), 0, 1)
					sy = lower + 1 + band * 3 + depth * reach
					sy = lerpf(y + lower - rim, sy, smoothstep(0, 15, distance))
					opacity = clampf(y-rim+1, 0, 1)
					var fade := smoothstep(0.0, 1.0, depth)
					amount *= 1.0-smoothstep(fold, fold+19, y)
					if look != "eyes12":
						opacity *= 1.0 - fade * smoothstep(-1, 16, distance)
					if look == "eyes16" and y > roots+3 and source.get_pixel(x,y).v < 0.18 and source.get_pixel(x,y).a > 0.6:
						continue
				var color := _sample(source, lerpf(x,sx,amount), lerpf(y,sy,amount))
				if look in ["eyes14", "eyes15", "eyes18"] and y > (top+rim)*0.5:
					var pigment := Color("882031")
					if look == "eyes15":
						pigment = Color("ac4219")
					elif look == "eyes18":
						pigment = Color("123e29")
					var outer := smoothstep(0.18, 0.94, t)
					var coverage := smoothstep(-1.5, 6, distance)
					var depth := maxf(0, y-roots)/maxf(1, fold-roots)
					var falloff := 1.0 - smoothstep(0, 0.78 + 0.22*outer, depth)
					var band := smoothstep(rim + 0.5, roots + 2.5, y)
					falloff *= 1.0 - band * (0.53 - 0.18*outer)
					var edge := smoothstep(-1.0, 0.35, y-rim)
					var tint := pigment.darkened(0.21*outer)
					tint = tint.lerp(Color("ffe7ad"), 0.46*(1.0-smoothstep(0, 0.23, t)))
					tint = tint.lerp(color, 0.22 * color.a)
					tint.a = (0.74 + 0.19*outer) * falloff * edge
					color = color.lerp(tint, coverage)
					opacity = lerpf(opacity, 1, coverage)
				color.a *= lerpf(1, opacity, join)
				result.set_pixel(x, y, color)
	if look in ["eyes14", "eyes15", "eyes18"]:
		_smoky(result, look)
	if look == "eyes18":
		_fit_emerald_edges(result)
	return result


# Preserve the painted lid and shimmer. Taper only the edges around the socket.
static func _fit_emerald_edges(image: Image) -> void:
	for index in 2:
		var side: Array = PATHS[index]
		var inner: float = side[0][12 if index == 0 else 0]
		var outer: float = side[0][0 if index == 0 else 12]
		var direction := signf(outer-inner)
		for x in range(135, 665):
			var px := x-60.0
			var t := inverse_lerp(inner, outer, px)
			if t < -0.5 or t > 1.7:
				continue
			var wing := maxf(0, (px-outer)*direction)
			var top := _height(side[0], px)
			var crease := _height(side[4], px)
			var rim := _height(side[1], px)
			var roots := _height(side[2], px)
			var fold := _height(side[3], px)
			var corner := smoothstep(0.65, 1.0, t)
			var height := lerpf(top-crease+17, 30, corner)
			height *= lerpf(0.32, 1.0, smoothstep(-0.02,0.28,t))
			for y in range(145, 312):
				var color := image.get_pixel(x,y)
				var h := top-y-wing*0.32
				var mask := 1.0-smoothstep(height*0.48, height+3, h)
				if y > (top+rim)*0.5 and wing == 0:
					var d := maxf(0, y-roots)/maxf(5,fold-roots)
					var edge := smoothstep(-1, 0.3, y-rim)
					var smoke := Color("004826")
					smoke.a = edge * (1.0-smoothstep(0,0.92,d)) * smoothstep(0,0.18,t)
					color = color.lerp(smoke, 0.26*smoothstep(rim-1,roots+1,y))
				color.a *= mask * smoothstep(-0.07,0.03,t)
				if t > 0.75:
					var taper := smoothstep(0.75,1.0,t)
					var arc := Color("004624")
					var mid := lerpf(top-13, float(side[0][13 if index else 1])-110.0, taper)
					var span := 32.0 - 0.47*wing
					arc.a = (1.0-smoothstep(0,maxf(4,span),absf(y-mid+wing*0.46))) * (1.0-smoothstep(0,42,wing))
					if wing == 0:
						var lower_edge := smoothstep(-1,0.2,y-rim)
						arc.a = maxf(arc.a, (1.0-smoothstep(0.86,1.0,t)) * lower_edge * 0.78 * (1.0-smoothstep(roots, maxf(roots+4,fold), y)))
						arc.a *= maxf(lower_edge, smoothstep(-1,0.2,top-y))
					color = color.lerp(arc,taper)
				image.set_pixel(x,y,color)


# Keep the foil texture, but use one pigment from the lash roots to the soft edge.
static func _smoky(image: Image, look: String) -> void:
	var pigment := Color("e11140")
	if look == "eyes15":
		pigment = Color("ff6509")
	elif look == "eyes18":
		pigment = Color("009950")
	var area := image.get_used_rect()
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := image.get_pixel(x, y)
			if c.a < 0.004:
				continue
			var light := c.get_luminance()
			var shade := pigment * (0.32 + 0.68 * smoothstep(0.0, 0.44, light))
			shade = shade.lerp(Color.WHITE, 0.84 * smoothstep(0.34, 1.0, light))
			shade = shade.lerp(pigment, 0.74 * (1.0-c.a))
			if look == "eyes15":
				shade = shade.lerp(pigment, 0.58 * (1.0 - smoothstep(0.06, 0.42, light)))
			shade.a = c.a
			image.set_pixel(x, y, shade)


static func _sample(image: Image, x: float, y: float) -> Color:
	var i := floori(x)
	var j := floori(y)
	var a := image.get_pixel(i,j).lerp(image.get_pixel(i+1,j),x-i)
	var b := image.get_pixel(i,j+1).lerp(image.get_pixel(i+1,j+1),x-i)
	return a.lerp(b,y-j)
