extends RefCounted

# Neck opening in texture coordinates, left edge, right edge, rim and lowest point.
# The rear collar belongs behind the neck. Keep the front piping visible.
const NECKS := {
	"cocoa-sweatshirt": [369, 550, 263, 310, 2.6],
	"pink-dress": [311, 633, 319, 362, 4.1],
	"ivory-dress": [366, 544, 248, 323, 1.0],
	"tangerine-dress": [384, 551, 280, 310],
	"lolita-heart": [400, 539, 264, 313],
	"striped-denim": [416, 527, 256, 336, 1.1],
	"champagne-shirt": [417, 527, 257, 402, 1.5],
	"leopard-tee": [370, 553, 271, 307],
	"teal-kaftan": [417, 517, 277, 371, 1.1],
	"check-tweed": [408, 532, 259, 283],
	"peach-robe": [412, 516, 259, 291],
	"plaid-shirt": [414, 535, 262, 380, 1.2],
	"ivory-pearls": [412, 525, 255, 430, 2.7],
	"gold-halter": [392, 542, 254, 270],
	"backstage-black-shirt": [400, 537, 261, 365, 1.1],
	"backstage-romance": [383, 548, 275, 302],
	"collection-red-tee": [362, 575, 276, 308],
	"collection-shirt": [376, 544, 256, 405, 1.5],
	"dinner-sky-shirt": [396, 558, 258, 387, 1.4],
	"dinner-zip-polo": [387, 553, 258, 402, 1.5],
	"milan-baseball-jersey": [394, 548, 263, 321, 1.3],
	"milan-charcoal-tee": [367, 560, 274, 301],
	"milan-cocoa-crop": [400, 556, 271, 293],
	"milan-eagle-tee": [377, 557, 267, 300],
	"milan-track-shirt": [397, 536, 256, 325, 1.3],
	"outerwear-biker-jacket": [399, 529, 253, 297],
	"outerwear-black-hoodie": [392, 583, 258, 330],
	"outerwear-bomber": [416, 526, 260, 302],
	"outerwear-spa-robe": [421, 506, 264, 415, 1.7],
	"outerwear-strawberry": [402, 528, 254, 289],
	"resort-bronze": [401, 522, 247, 273],
	"resort-olive": [406, 542, 256, 397, 1.6],
	"resort-stripes": [397, 541, 260, 387, 1.3],
	"evening-jacket": [397, 522, 259, 303],
	"stage-blouse": [373, 526, 269, 390, 1.5],
	"stage-net": [416, 553, 240, 351, 4.0],
}

# Each section maps source Y and two horizontal anchors to model Y and X.
# Pin both canvas edges so a wider bodice leaves the drapes on the arms.
const LEGS := [
	[890, 890, 205, 724, 205, 724], [1000, 1000, 243, 691, 222, 709],
	[1100, 1100, 272, 661, 248, 685], [1160, 1160, 287, 644, 248, 684],
	[1250, 1250, 290, 640, 216, 715], [1380, 1380, 290, 640, 217, 715],
]
const SHIRT := [
	[269,269,339,590,339,590], [303,287,315,622,252,673],
	[335,316,262,673,205,698], [384,380,162,700,135,731],
	[465,465,99,725,83,747], [625,625,150,730,150,730],
]
const LONG_SLEEVE := [
	[269,269,341,592,341,592], [303,286,295,638,262,675],
	[340,324,213,699,192,708], [390,390,155,720,142,731],
	[515,515,125,730,125,730],
]
const BENT_ARM := [
	[325,325,198,657,198,657], [445,445,62,730,46,749],
	[500,500,96,731,48,758], [570,570,143,745,82,768],
	[635,635,196,756,134,774], [697,697,180,761,168,770],
	[801,801,164,730,164,730],
]
const SHAPES := {
	"outerwear-blazer": BENT_ARM, "outerwear-fur": BENT_ARM,
	"outerwear-hoodie": BENT_ARM,
	"outerwear-crochet": [
		[490,490,165,784,165,784], [697,697,222,704,186,749],
		[841,841,228,706,187,749], [1050,1050,192,747,190,749],
	],
	"teal-kaftan": [
		[316,316,302,617,290,629], [387,387,284,661,217,708],
		[510,510,184,758,125,772], [653,653,153,777,140,800],
		[815,815,216,710,167,795], [1012,1012,239,697,154,799],
		[1220,1220,176,763,142,800], [1500,1500,70,869,70,869],
	],
	"outerwear-spa-robe": [
		[275,275,372,565,372,565], [320,302,245,670,186,713],
		[380,367,209,700,119,745], [486,485,148,761,42,780],
		[576,576,116,801,69,809], [680,680,80,843,120,816],
		[823,823,185,720,185,720],
	],
	"check-tweed": [
		[264,264,370,561,370,561], [320,300,269,663,184,710],
		[398,380,184,706,117,738], [491,488,100,716,52,747],
		[607,621,115,746,123,767], [713,713,186,761,186,761],
	],
	"striped-denim": SHIRT, "champagne-shirt": SHIRT, "collection-shirt": SHIRT,
	"resort-olive": LONG_SLEEVE, "resort-stripes": LONG_SLEEVE,
	"dinner-sky-shirt": LONG_SLEEVE, "dinner-zip-polo": LONG_SLEEVE,
	"milan-cocoa-crop": LONG_SLEEVE, "milan-track-shirt": LONG_SLEEVE,
	"outerwear-biker-jacket": LONG_SLEEVE, "outerwear-black-hoodie": LONG_SLEEVE,
	"outerwear-bomber": LONG_SLEEVE, "outerwear-strawberry": LONG_SLEEVE,
	"backstage-black-shirt": LONG_SLEEVE,
	"plaid-shirt": LONG_SLEEVE,
	"ivory-dress": [
		[237, 261, 390, 521, 320, 585], [280, 278, 373, 533, 332, 588],
		[320, 305, 356, 554, 333, 596],
		[377, 348, 317, 600, 266, 664], [435, 417, 295, 623, 244, 686],
		[485, 481, 300, 610, 244, 684], [540, 535, 324, 592, 269, 663],
		[580, 581, 309, 609, 271, 664], [687, 694, 235, 687, 229, 706],
		[840, 840, 139, 785, 120, 789], [1100, 1100, 53, 840, 64, 862],
		[1460, 1445, 48, 922, 37, 903], [1650, 1624, 33, 936, 20, 918],
	],
	"black-satin-skirt": [
		[625,615,290,642,263,655], [700,700,265,667,235,681],
		[780,780,212,719,204,719],
	] + LEGS,
	"black-satin-top": [
		[525,525,269,669,269,669], [590,590,292,645,285,645],
		[615,615,294,644,276,644], [680,680,273,664,252,662],
	],
	"milan-rhinestone-top": [
		[300,300,355,588,355,588], [400,400,333,618,270,668],
		[470,470,331,617,256,665], [540,540,347,597,282,646],
		[585,585,351,592,287,636], [630,630,341,603,329,609],
	],
	"cocoa-joggers": [
		[615,596,322,626,265,648], [700,686,284,666,231,683],
		[780,774,241,707,205,710], [850,850,218,728,196,728],
		[930,930,216,724,211,724], [1100,1100,228,708,228,708],
		[1350,1350,188,735,196,739], [1490,1490,223,700,226,716],
		[1570,1550,233,681,230,713],
	],
	"milan-denim-shorts": [
		[622,606,300,620,267,652], [700,690,271,643,233,680],
		[780,780,213,688,201,708], [900,900,175,735,175,735],
	],
	"evening-blue": LEGS,
	"stage-mint": LEGS,
	"pink-dress": [
		[280,280,610,720,610,695], [380,380,610,802,610,746],
		[445,445,280,650,280,650], [490,490,290,644,256,660],
		[535,535,306,628,274,648], [560,560,294,643,279,650],
		[585,585,280,664,272,664],
		[610,610,262,679,262,679],
		[680,680,215,700,215,700], [917,917,209,700,202,713],
		[1030,1030,245,600,226,600], [1150,1150,261,458,253,443],
		[1280,1280,276,394,222,372], [1390,1390,288,350,236,295],
	],
	"collection-mermaid": [
		[525,525,280,699,280,699], [784,784,156,819,179,766],
		[965,965,211,827,217,746], [1100,1100,282,721,245,693],
		[1230,1230,283,711,209,723], [1450,1450,182,769,161,781],
	],
	"black-velvet": [
		[300,300,120,805,162,766], [407,407,125,805,161,770],
		[541,541,290,653,274,659], [890,890,209,717,209,717],
		[1090,1090,225,689,239,693], [1240,1240,220,707,205,726],
		[1460,1460,190,758,183,764],
	],
	"emerald-dress": [
		[312,312,300,680,300,680], [399,399,305,686,256,679],
		[458,458,236,687,244,684], [570,570,250,666,274,652],
		[810,810,210,719,199,726], [1160,1160,216,718,236,697],
		[1240,1240,199,730,199,730],
	],
	"collection-trousers": [
		[890,890,194,735,194,735], [1100,1100,225,696,234,693],
		[1230,1230,207,718,209,722], [1390,1390,185,725,212,718],
		[1571,1571,195,712,220,713],
	],
}

# Tessellate once per garment. Closely spaced rows keep vertical pleats smooth
# when the anchors move different distances at the bust, waist and hem.
static var meshes := {}

static func draw(node: CanvasItem, id: String, tex: Texture2D, tint: Color) -> bool:
	if not NECKS.has(id) and not SHAPES.has(id):
		return false
	if not meshes.has(id):
		meshes[id] = _mesh(id, tex.get_size())
	node.draw_mesh(meshes[id], tex, Transform2D.IDENTITY, tint)
	return true


static func _mesh(id: String, size: Vector2) -> ArrayMesh:
	var neck: Array = NECKS.get(id, [])
	var rows: Array = SHAPES.get(id, [])
	var xs := PackedFloat32Array([0, size.x])
	if not neck.is_empty():
		for i in 41:
			xs.append(lerpf(neck[0], neck[1], i / 40.0))
		xs.append(neck[0] - 0.1)
		xs.append(neck[1] + 0.1)
	if not rows.is_empty():
		for x in range(12, int(size.x), 12):
			if neck.is_empty() or x < neck[0] or x > neck[1]:
				xs.append(x)
	xs.sort()
	var positions := PackedVector2Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	var previous := [0, 0, 270, 660, 270, 660]
	var ys := rows + [[size.y, size.y, 270, 660, 270, 660]]
	for row in ys:
		var steps := 1 if rows.is_empty() else ceili((row[0] - previous[0]) / 14.0)
		for j in range(0 if positions.is_empty() else 1, steps + 1):
			var y := lerpf(previous[0], row[0], float(j) / steps)
			for i in xs.size():
				var x := xs[i]
				var v := y
				# End each puff sleeve at the front seam, hiding the painted lining.
				var cuff := id == "pink-dress" and (x <= 240 or x >= 696)
				if cuff and y <= 585:
					var dx := x - (133.0 if x <= 240 else 800.0)
					v = minf(v, 564.0 + 0.0016 * dx * dx)
				if not neck.is_empty() and x >= neck[0] and x <= neck[1]:
					var u := absf(2.0 * (x - neck[0]) / (neck[1] - neck[0]) - 1.0)
					var rim := lerpf(neck[3], neck[2], pow(u, neck[4] if neck.size() > 4 else 2.0))
					v = maxf(y, rim)
				var idx := positions.size()
				uv.append(Vector2(x,v) / size)
				var pos := _map_point(x, v, ys, size.x)
				if id == "ivory-dress" and v >= 380.0 and v < 680.0:
					# Fit the bands to each arm without moving the bodice or the train.
					var band := smoothstep(380.0, 420.0, v) * (1.0 - smoothstep(475.0, 680.0, v))
					var left := 1.0 - smoothstep(202.0, 294.0, x)
					var right := smoothstep(597.0, 655.0, x)
					pos.x -= band * (44.0 * left + 20.0 * right)
				if id == "pink-dress" and v >= 380.0 and v < 610.0 and x > 610.0:
					# Move the cuff independently of the waist seam.
					var pin := _map_point(610, v, ys, size.x).x
					var sleeve := remap(x, 610, 630, pin, 640) if x < 630 else remap(x, 630, 721, 640, 645)
					if x > 721:
						sleeve = x - 76.0
					var weight := smoothstep(380.0, 520.0, v) * (1.0 - smoothstep(580.0, 610.0, v))
					pos.x = lerpf(pos.x, sleeve, weight)
				if cuff and y <= 585:
					var taper := smoothstep(541.0, 564.0, v)
					if x <= 240:
						pos.x += 11.0 * taper * (1.0 - smoothstep(96.0, 200.0, x))
					else:
						pos.x -= 17.0 * taper * smoothstep(724.0, 830.0, x)
				positions.append(pos)
				# Leave the transparent gap between the cuff and the skirt unmeshed.
				if cuff and x != 696 and y > 585 and y <= 610:
					continue
				if idx >= xs.size() and i > 0:
					var above := idx - xs.size()
					indices.append_array(PackedInt32Array([above-1, above, idx, above-1, idx, idx-1]))
		previous = row
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _map_point(x: float, y: float, rows: Array, width: float) -> Vector2:
	var a := [0, 0, 270, 660, 270, 660]
	for b in rows:
		if y > b[0]:
			a = b
			continue
		var t := inverse_lerp(a[0], b[0], y)
		var left := lerpf(a[2], b[2], t)
		var right := lerpf(a[3], b[3], t)
		var l := lerpf(a[4], b[4], t)
		var r := lerpf(a[5], b[5], t)
		var dest := remap(x, left, right, l, r)
		if x < left:
			dest = remap(x, 0, left, 0, l)
		elif x > right:
			dest = remap(x, right, width, r, width)
		return Vector2(dest, lerpf(a[1], b[1], t))
	return Vector2(x, y)
