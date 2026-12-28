extends RefCounted

# Neck opening in texture coordinates, left edge, right edge, rim and lowest point.
# The rear collar belongs behind the neck. Keep the front piping visible.
const NECKS := {
	"black-satin-skirt": [289, 643, 644, 662, 2.2],
	"milan-plaid-skirt": [287, 625, 660, 678, 2.3],
	"pink-cami": [287, 649, 365, 365],
	"denim-cami": [289, 649, 392, 392],
	"cocoa-sweatshirt": [369, 550, 263, 310, 2.6],
	"pink-dress": [311, 633, 319, 362, 4.1],
	"ivory-dress": [366, 544, 248, 323, 1.0],
	"tangerine-dress": [384, 557, 320, 354, 2.7],
	"white-tank": [330, 620, 300, 422, 9.0],
	"terracotta-lace": [383, 549, 303, 330, 2.4],
	"lolita-heart": [394, 539, 270, 321, 2.1],
	"striped-denim": [398, 526, 276, 352, 1.25],
	"champagne-shirt": [416, 529, 262, 406, 1.35],
	"leopard-tee": [387, 552, 276, 315, 2.5],
	"check-tweed": [407, 533, 266, 337],
	"peach-robe": [413, 526, 266, 363, 1.4],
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
# Follow the downward slope of Igor's right shoulder without moving the bust.
const STRAP_DROP := {
	"collection-heart": [575, 620, 2, 11],
	"pink-cami": [620, 638, 6, 9],
	"denim-cami": [605, 632, 5, 10],
	"terracotta-lace": [550, 645, 0, 8],
}

const SHAPES := {
	"uniform-suit": [[300,300,270,660,270,660], [450,450,270,660,270,660]],
	"white-empire-dress": [[485,485,270,660,270,660], [590,590,270,660,270,660]],
	"velvet-slit": [
		[316,278,265,680,257,638], [375,364,264,685,267,660],
		[430,430,250,699,252,677], [560,560,293,649,285,642],
		[700,700,227,710,227,710],
	],
	"olive-sundress": [
		[320,281,267,666,279,620], [410,395,267,666,265,662],
		[480,459,217,707,249,686], [560,546,264,654,280,648],
		[600,592,281,637,278,643], [700,700,226,687,226,695],
		[840,840,172,732,172,732],
	],
	"fuchsia-gown": [
		[300,274,227,704,195,710], [380,354,161,767,106,762],
		[450,417,129,802,65,802],
		[485,447,131,795,60,800], [555,507,138,799,65,799],
		[630,587,150,775,84,790], [730,684,200,730,180,745],
		[960,960,180,755,180,755],
	],
	"sand-beach": [
		[304,273,350,590,304,606], [375,335,245,692,173,698],
		[480,479,185,750,100,757], [570,563,125,810,50,816],
		[680,680,100,830,100,830], [830,830,228,722,192,733],
		[1020,1020,228,722,228,722],
	],
	"peach-robe": [
		[266,260,404,538,401,536], [310,280,285,653,225,658],
		[405,369,207,723,140,731], [495,490,159,765,85,775],
		[590,590,115,804,64,809], [720,720,70,830,70,830],
	],
	"coral-tulle-skirt": [
		[635,598,356,598,285,638], [664,633,341,610,270,655],
		[728,707,278,670,232,681], [812,805,218,728,196,733],
		[960,960,110,830,110,830],
	],
	# Match the body at the bust, waist and hips without pulling in the abdomen.
	"white-tank": [
		[300,288,275,675,282,647], [360,360,281,669,278,654],
		[405,405,267,682,263,666], [446,446,249,699,254,677],
		[490,490,273,671,260,667], [520,520,290,653,266,659],
		[550,550,296,640,268,655], [570,570,295,645,268,655],
		[590,590,281,655,267,656],
		[610,610,276,662,263,657], [640,640,258,679,254,662],
		[670,670,242,694,241,674], [700,700,228,708,234,686],
		[720,720,224,714,230,689], [770,770,220,720,222,704],
	],
	"collection-heart": [
		[300,285,315,621,303,616], [383,383,309,628,282,644],
		[430,430,282,658,255,677], [480,480,253,683,257,670],
		[520,520,256,676,270,651], [580,580,277,658,276,645],
		[640,640,268,656,257,661], [702,702,246,671,235,686],
	],
	"pink-cami": [
		[290,292,277,657,283,628], [370,370,276,660,277,647],
		[430,430,239,696,254,678], [480,480,259,674,257,667],
		[535,535,278,654,271,650], [580,580,276,655,273,649],
		[640,640,250,679,255,662], [690,690,231,696,237,684],
		[748,748,220,715,225,700],
	],
	"denim-cami": [
		[294,292,274,665,287,623], [390,390,265,672,273,650],
		[440,440,241,694,254,678], [480,480,259,672,257,668],
		[520,520,280,649,272,650], [568,568,296,630,282,641],
		[600,600,295,628,277,644], [627,627,286,634,269,654],
	],
	"black-mini": [
		[695,677,289,648,244,669], [720,707,279,656,231,685],
		[745,737,251,681,220,697], [800,808,206,723,198,722],
		[890,904,170,760,170,760],
	],
	"milan-plaid-skirt": [
		[658,625,288,624,268,650], [690,659,278,632,249,665],
		[720,693,254,653,233,682], [765,750,220,690,213,703],
		[840,835,165,755,165,755],
	],
	"orange-knit-top": [
		[293,287,305,638,306,620], [380,380,312,630,311,630],
		[490,490,260,673,260,673], [608,608,294,632,281,640],
	],
	"tangerine-dress": [
		[365,365,333,605,333,605], [520,520,325,610,282,646],
		[552,552,339,596,285,638], [606,606,338,596,280,642],
		[665,665,235,685,223,695], [755,755,132,780,132,780],
	],
	"silver-disco": [
		[370,370,270,660,270,660], [465,465,270,660,270,660],
		[515,515,282,643,274,643], [540,540,298,640,281,640], [555,555,309,636,285,642],
		[580,580,323,620,285,644], [610,610,322,619,276,648], [620,620,317,621,272,651],
		[650,650,294,642,263,662], [690,690,261,667,232,681],
		[720,720,241,700,224,707], [765,765,218,720,211,720], [817,817,196,732,196,732],
		[831,831,190,735,190,735], [893,893,190,735,190,735],
	],

	"outerwear-blazer": BENT_ARM, "outerwear-fur": BENT_ARM,
	"outerwear-hoodie": BENT_ARM,
	"outerwear-crochet": [
		[490,490,165,784,165,784], [697,697,222,704,186,749],
		[841,841,228,706,187,749], [1050,1050,192,747,190,749],
	],
	"outerwear-spa-robe": [
		[275,275,372,565,372,565], [320,302,245,670,186,713],
		[380,367,209,700,119,745], [486,485,148,761,42,780],
		[576,576,116,801,69,809], [680,680,80,843,120,816],
		[823,823,185,720,185,720],
	],
	"check-tweed": [
		[264,264,370,561,370,561], [320,296,269,663,214,674],
		[398,380,184,706,135,731], [491,488,100,716,66,748],
		[607,621,115,746,123,767], [670,670,186,761,186,769],
		[735,735,186,761,186,761],
	],
	"collection-shirt": SHIRT,
	"striped-denim": [
		[267,267,387,552,387,552], [302,286,310,620,245,672],
		[340,309,254,679,184,701], [370,342,183,718,145,735],
		[405,397,105,708,96,747], [475,475,80,728,80,747],
		[610,610,150,730,150,730], [752,752,230,767,230,784],
		[817,817,230,764,230,780],
	],
	"champagne-shirt": [
		[269,269,386,553,386,553], [302,284,310,620,243,671],
		[340,308,262,682,187,702], [370,342,217,718,146,737],
		[405,397,135,710,109,743], [470,470,80,728,80,747],
		[610,610,150,730,150,730], [670,670,150,730,150,730],
		[742,742,240,770,240,770], [820,820,240,780,240,780],
	],
	"terracotta-lace": [
		[292,285,395,537,395,537], [315,302,320,616,288,648],
		[368,368,330,606,278,649], [430,430,312,622,252,673],
		[480,480,315,618,255,669], [540,540,323,610,279,645],
		[580,580,316,612,282,639], [638,638,300,626,262,660],
		[706,706,284,642,234,686],
	],
	"leopard-tee": [
		[275,275,380,570,380,570], [306,289,290,660,241,663],
		[350,324,222,728,176,721], [402,389,168,782,120,788],
		[465,463,100,841,79,840], [530,530,220,711,220,711],
		[780,780,215,719,215,719],
	],
	"lolita-heart": [
		[275,275,395,539,395,539], [320,309,211,713,191,717],
		[405,405,135,747,129,749], [430,430,310,628,281,649], [460,460,306,630,263,666],
		[520,520,302,635,276,653], [525,525,302,635,276,652], [529,529,302,636,277,651], [535,535,302,636,277,650], [550,550,301,637,278,647], [570,570,291,641,278,646], [585,585,283,641,278,646],
		[590,590,279,641,270,646], [635,635,230,705,235,705],
		[730,730,110,800,110,800], [835,835,106,824,106,824],
	],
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
		[310,310,300,680,300,680], [390,390,305,686,292,674],
		[410,410,266,687,277,675], [430,430,244,687,267,677],
		[460,460,225,687,257,678], [490,490,223,684,261,667], [525,525,233,670,273,650], [570,570,250,666,274,652],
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
# Front hems in source coordinates. Keep the hanging shirt cuff separate.
const FRONT_HEMS := {
	"champagne-shirt": [[150,679],[166,666],[200,640],[231,617],[235,656],[251,662],[305,687],[370,710],[430,736],[451,757],[482,776],[483,762],[551,740],[579,713],[631,692],[649,671],[650,826],[712,817],[726,811],[752,805],[777,805],[790,810]],
	"leopard-tee": [[220,773],[274,764],[300,753],[353,757],[420,770],[480,774],[553,769],[613,756],[638,755],[664,768],[716,773]],
}


static func _front_edge(points: Array, x: float) -> float:
	for j in range(1, points.size()):
		var a: Array = points[j - 1]
		var b: Array = points[j]
		if x <= b[0]:
			return remap(x, a[0], b[0], a[1], b[1])
	return points[-1][1]


static var meshes := {}
static var silver_panel: ArrayMesh
const SILVER_SHOULDERS := [
	[0,0],[183,0],[220,2],[247,10],[265,24],[315,27],[380,31],
	[460,0],[550,33],[590,27],[625,20],[660,9],[690,0],
]
const SILVER_CARD := preload("icons/silver-disco.png")

static func original(id: String, tex: Texture2D, dense := false) -> ArrayMesh:
	if not NECKS.has(id) and not SHAPES.has(id):
		return null
	# Neck-only meshes have just two rows. Add samples for local fabric edits.
	if dense and not SHAPES.has(id):
		if not meshes.has(id+"#"):
			meshes[id+"#"]=_mesh(id,tex.get_size(),true)
		return meshes[id+"#"]
	if not meshes.has(id):
		meshes[id] = _mesh(id, tex.get_size())
	return meshes[id]


static func draw(node: CanvasItem, id: String, tex: Texture2D, tint: Color) -> bool:
	if not original(id,tex):
		return false
	node.draw_mesh(meshes[id], tex, Transform2D.IDENTITY, tint)
	if id == "silver-disco":
		node.draw_mesh(silver_panel, SILVER_CARD, Transform2D.IDENTITY, tint)
	return true


static func _mesh(id: String, size: Vector2, dense := false) -> ArrayMesh:
	var neck: Array = NECKS.get(id, [])
	var rows: Array = SHAPES.get(id, [])
	var xs := PackedFloat32Array([0, size.x])
	var hem: Array = FRONT_HEMS.get(id, [])
	var drop: Array = STRAP_DROP.get(id, [])
	if id == "fuchsia-gown":
		xs.append_array(PackedFloat32Array([348.1, 588.1]))
	if id == "check-tweed":
		xs.append(240.1)
	if id == "sand-beach":
		xs.append(312.1)
	for point in hem:
		if point[0] % 12 != 0 and (point[0] < neck[0] or point[0] > neck[1]):
			xs.append(point[0])
	if id == "lolita-heart":
		xs.append_array(PackedFloat32Array([299.9, 636.1, 696.1]))
	if id == "silver-disco":
		xs.append_array(PackedFloat32Array([252.1, 636.1]))
	if not neck.is_empty():
		for i in 41:
			xs.append(lerpf(neck[0], neck[1], i / 40.0))
		xs.append(neck[0] - 0.1)
		xs.append(neck[1] + 0.1)
	if dense or not rows.is_empty():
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
		var steps := 1 if rows.is_empty() and not dense else ceili((row[0] - previous[0]) / 14.0)
		var split: bool = id == "striped-denim" and previous[0] == 405
		for j in range(0 if positions.is_empty() or split else 1, steps + 1):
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
				if id == "terracotta-lace" and v < 315:
					v = maxf(v, 307.0 - 0.14 * maxf(0, absf(x - 466) - 83))
				if not hem.is_empty() and x >= hem[0][0] and x <= hem[-1][0]:
					v = minf(v, _front_edge(hem, x))
				var sample_x := x
				var dest := x
				if id == "fuchsia-gown" and y > 500 and y < 606:
					# Keep the two sleeve textures separate from the wider bodice.
					var weight := smoothstep(493, 518, y) * (1.0 - smoothstep(584, 606, y))
					if x <= 348 and x > 218:
						sample_x -= 30.0 * weight * inverse_lerp(218,348,x)
					elif x > 348 and x < 446:
						sample_x += 32.0 * weight * inverse_lerp(446,348,x)
					elif x >= 510 and x <= 588:
						sample_x -= 31.0 * weight * inverse_lerp(510,588,x)
					elif x > 588 and x < 720:
						sample_x += 37.0 * weight * inverse_lerp(720,588,x)
				if id == "check-tweed" and y > 470 and y < 632:
					# Exclude the loose lining between the bent sleeve and the body.
					var edge := _front_edge([[470,240],[490,297],[530,308],[555,296],[570,284],[598,270],[632,240]], y)
					if x > 240 and x < 405:
						sample_x = remap(x,240.1,405,edge,405)
						dest = remap(x,240.1,405,edge - 28.0 * (1.0 - smoothstep(565,616,y)),405)
					elif x <= 240 and x > 160:
						sample_x = remap(x,160,240,160,235)
						dest = sample_x + 22.0 * smoothstep(160,235,x) * (1.0-smoothstep(495,545,y))
				if id == "lolita-heart" and v > 590 and v < 650:
					dest -= 36.0 * (1.0 - smoothstep(590,650,v)) * smoothstep(180,300,x) * (1.0 - smoothstep(300,390,x))
				if id == "lolita-heart" and v > 405 and v <= 590:
					# Bring the bodice to the sleeves while retaining the center lacing.
					var left_edge := _front_edge([[405,300],[430,324],[460,338],[520,351],[550,337],[570,315],[585,296],[590,300]], v)
					var right_edge := _front_edge([[405,636],[430,619],[460,605],[520,590],[550,603],[570,623],[590,636]], v)
					dest -= 36.0 * smoothstep(505,590,v) * smoothstep(180,300,x) * (1.0 - smoothstep(300,390,x))
					if x < 300 and x > 200:
						var sleeve_end := _front_edge([[405,300],[520,299],[550,281],[570,260],[585,255],[590,255]], v)
						sample_x = remap(x, 200, 300, 200, sleeve_end)
					elif x > 636 and x < 710:
						var sleeve_start := _front_edge([[405,636],[460,636],[520,638],[550,640],[570,644],[585,644],[590,636]], v)
						sample_x = remap(x, 636, 710, sleeve_start, 710)
					elif x >= 300 and x < 404:
						sample_x = remap(x, 300, 404, left_edge, 404)
					elif x > 532 and x <= 636:
						sample_x = remap(x, 532, 636, 532, right_edge)
				if id == "silver-disco" and y >= 465 and y <= 620:
					# Split the sleeve from the bodice at the inside of the elbow.
					var edge := 201.0 + (515.0 - y if y < 515 else maxf(0.0, y - 540.0) * 0.55)
					sample_x = minf(x, edge) if x <= 252 else maxf(x, minf(282.0, y - 213.0))
					dest = sample_x
				if id == "silver-disco" and y >= 540 and y <= 720:
					# Join the two fabric edges without stretching the transparent gap.
					var seam := _silver_seam(y)
					var join := (seam.x + seam.y) * 0.5
					if x > 560 and x <= 636:
						sample_x = remap(x, 560, 636, 560, seam.x)
						dest = remap(x, 560, 636, 560, join)
					elif x > 636 and x < 755:
						sample_x = remap(x, 636.1, 755, seam.y, 755)
						dest = remap(x, 636.1, 755, join, 755)
				var idx := positions.size()
				uv.append(Vector2(sample_x,v) / size)
				if id == "striped-denim" and x < 360 and v > 340 and v < 450:
					# Join the three stripes across the overlapping sleeve artwork.
					var weight := 1.0 - smoothstep(320, 360, x)
					var seam := remap(v, 340, 405, 340, 361)
					var stripe := remap(v, 340, 405, 255, 103)
					var sx := remap(v, 340, 405, 255, 228) + (x - stripe) * remap(v, 340, 405, 1, 0.37)
					if row[0] > 405:
						seam = remap(v, 405, 450, 415, 450)
						sx = x
					uv[idx] = Vector2(x, v).lerp(Vector2(sx, seam), weight) / size
				if id == "lolita-heart" and x > 648 and x < 768 and v > 650 and v < 760:
					# Skip the missing fabric between the skirt and cuff.
					var fold := remap(x,648,696,648,681) if x <= 696 else remap(x,696,768,724,768)
					var join := _front_edge([[650,696],[675,683],[695,680],[710,684],[735,692],[760,696]], v)
					dest += (join - 696) * (1.0 - absf(x - 696) / 48.0) if x < 744 else 0.0
					uv[idx].x = lerpf(x, fold, smoothstep(650,686,v) * (1.0 - smoothstep(732,760,v))) / size.x
				var pos := _map_point(dest, v, ys, size.x)
				pos = _fit_edges(id, x, v, pos)
				if id in ["velvet-slit", "olive-sundress", "check-tweed", "sand-beach", "peach-robe", "fuchsia-gown"]:
					# Turn the front towards the cleavage without moving the outside seams.
					if id in ["velvet-slit", "olive-sundress", "sand-beach"]:
						pos.y += (4.0 if id == "olive-sundress" else 14.0) * smoothstep(527,631,x) * (1.0 - smoothstep(330,404,v))
					var center := _map_point(470, v, ys, size.x).x
					var front := smoothstep(232.0, 455.0, x) * (1.0 - smoothstep(494.0, 696.0, x))
					var shift := 491.0 - center
					pos.x += shift * front * (1.0 - smoothstep(498.0, 760.0, v))
				if id in ["sand-beach", "peach-robe", "fuchsia-gown"] and x < 355:
					var lift := smoothstep(340.0, 705.0, v) * (1.0 - smoothstep(746.0, 990.0, v))
					var amount := 162.0 if id == "peach-robe" else 105.0 if id == "sand-beach" else 55.0
					pos.y -= amount * lift * (1.0 - smoothstep(197.0, 355.0, x))
				if id in ["velvet-slit", "olive-sundress"] and x > 520:
					pos.x -= 19.0 * smoothstep(520,635,x) * smoothstep(468,565,v) * (1.0-smoothstep(585,660,v))
				if id == "sand-beach" and x > 280 and x < 402:
					# Bring the mesh tunic to the sleeve at the waist.
					var waist := smoothstep(478,550,v) * (1.0 - smoothstep(582,635,v))
					if x > 312:
						sample_x += 9.0 * waist * (1.0 - smoothstep(318,402,x))
					else:
						sample_x -= 5.0 * waist * smoothstep(280,318,x)
					uv[idx] = Vector2(sample_x,v) / size
				if id in ["peach-robe","sand-beach"] and x > 590:
					pos.y -= 38.0 * smoothstep(465,680,v) * (1.0-smoothstep(765,930,v)) * smoothstep(590,745,x)
				if id in ["striped-denim", "champagne-shirt", "leopard-tee"] and v < 460:
					# Anchor the neckline while spreading fabric over the shoulders.
					var center := 1.0 - smoothstep(40.0, 170.0, absf(x - 469.0))
					pos.x = lerpf(pos.x, x, center * (1.0 - smoothstep(305.0, 460.0, v)))
				if id in ["terracotta-lace", "lolita-heart", "striped-denim", "champagne-shirt", "leopard-tee"]:
					# Keep the front on the bust line independently of sleeve width.
					var front := smoothstep(260, 440, x) * (1.0 - smoothstep(510, 680, x))
					var turn := smoothstep(265, 420, v) * (1.0 - smoothstep(490, 740, v))
					var axis := 474.0 + 19.0 * turn
					var middle := _map_point(469, v, ys, size.x).x
					if id in ["striped-denim", "champagne-shirt", "leopard-tee"]:
						middle = lerpf(469, middle, smoothstep(305, 460, v))
					var placket := 9.0 if id in ["striped-denim", "champagne-shirt"] else 0.0
					pos.x += (axis - middle - placket * smoothstep(305, 395, v)) * front * (1.0 - smoothstep(680, 800, v))
				if id == "terracotta-lace" and v < 375:
					# Lower the two raised tips into the shoulder slope.
					var rim := 1.0 - smoothstep(67, 117, absf(x - 466))
					pos.y += 9.0 * rim * (1.0 - smoothstep(293, 338, v))
				if id == "striped-denim":
					if v < 345:
						pos.y += 8.0 * (1.0 - smoothstep(0, 68, absf(x - 411))) * (1.0 - smoothstep(265, 345, v))
					elif v > 490:
						var body := smoothstep(190, 258, x) * (1.0 - smoothstep(628, 669, x))
						pos.y += (55.0 - 0.00055 * (x - 480) * (x - 480)) * body * smoothstep(490, 663, v)
				if id == "leopard-tee":
					pos.x -= 0.37 * maxf(0.0, x - 664.0) * smoothstep(285, 340, v)
				if id == "lolita-heart" and x > 755:
					var cuff_edge := smoothstep(623, 678, v) * (1.0 - smoothstep(740, 775, v))
					pos.x -= 0.70 * (x - 755) * cuff_edge
				if id in ["striped-denim", "champagne-shirt"] and x > 620:
					var peak := 368.0 if id == "striped-denim" else 365.0
					pos.x -= _front_edge([[320,0],[350,8],[peak,27],[380,0],[410,0]], v) * smoothstep(615, 700, x)
				if id == "lolita-heart":
					pos.x -= _front_edge([[480,0],[500,0],[520,19],[525,25],[529,23],[535,0],[560,0]], v) * smoothstep(680, 755, x)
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
				if id == "silver-disco":
					# Keep the bent sleeve in place as the bodice widens.
					if x <= 252:
						pos.x = sample_x
					if x > 680:
						pos.y += 15.0 * smoothstep(715.0, 817.0, v) * smoothstep(680.0, 715.0, x)
				if not drop.is_empty() and pos.x > 530 and v < 394:
					var slope := remap(clampf(pos.x, drop[0], drop[1]), drop[0], drop[1], drop[2], drop[3])
					pos.y += slope * (1.0 - smoothstep(305.0, 394.0, v))
				if id == "silver-disco" and v < 450:
					var rise := _front_edge(SILVER_SHOULDERS, x)
					pos.y -= rise * (1.0 - smoothstep(318.0, 450.0, v))
				if id == "emerald-dress" and v < 425:
					var strap := smoothstep(505.0, 595.0, x) * (1.0 - smoothstep(634.0, 687.0, x))
					pos.y -= remap(clampf(x, 595.0, 642.0), 595.0, 642.0, 18.0, 8.0) * strap * (1.0 - smoothstep(310.0, 425.0, v))
				if id == "fuchsia-gown" and (is_equal_approx(x,348.1) or is_equal_approx(x,588.1)):
					pos = positions[-1]
				if id == "sand-beach" and is_equal_approx(x,312.1):
					pos = positions[-1]
					positions.append(pos)
					continue
				positions.append(pos)
				if id == "fuchsia-gown" and (is_equal_approx(x,348.1) or is_equal_approx(x,588.1)):
					continue
				if id == "check-tweed" and y > 470 and y < 632 and is_equal_approx(x,240.1):
					continue
				if id == "lolita-heart" and is_equal_approx(x,696.1):
					positions[idx] = positions[idx-1]
					continue
				if id == "lolita-heart" and y > 405 and y <= 590 and (x == 300 or is_equal_approx(x, 636.1)):
					continue
				if id == "silver-disco":
					# Omit detached lining beyond the cuff and skirt.
					if y > 817 and (x <= 180 or x > 744):
						continue
					if y > 465 and y <= 620 and is_equal_approx(x, 252.1):
						continue
				# Leave the transparent gap between the cuff and the skirt unmeshed.
				if cuff and x != 696 and y > 585 and y <= 610:
					continue
				if idx >= xs.size() and i > 0 and not (split and j == 0):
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
	if id == "silver-disco":
		silver_panel = _silver_bodice(arrays, size)
	return mesh


# The fitted sleeves cut across the bust. Recover the uninterrupted fabric
# from the original card using the source rows in wardrobe-template/fitting/Bake.ps1.
static func _silver_bodice(arrays: Array, size: Vector2) -> ArrayMesh:
	var coords: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var colors := PackedColorArray()
	for i in coords.size():
		var p := coords[i] * size
		var t := clampf((p.y - 270.0) / 147.0, 0.0, 1.0)
		var u := clampf((p.y - 417.0) / 163.0, 0.0, 1.0)
		var left := -4.0 - 23.0 * t + 285.0 * u
		var right := 936.0 + 31.0 * t - 294.0 * u
		coords[i] = Vector2(remap(p.x, left, right, 0.24 * u, 1.0 - 0.26 * u), 0.23 * t + 0.18 * u)
		var side := minf(absf(p.x - 284.0), absf(p.x - 630.0))
		var weight := (1.0 - smoothstep(43.0, 92.0, side)) * smoothstep(306.0, 343.0, p.y)
		colors.append(Color(1, 1, 1, weight * (1.0 - smoothstep(452.0, 497.0, p.y))))
	var panel := ArrayMesh.new()
	arrays[Mesh.ARRAY_TEX_UV] = coords
	arrays[Mesh.ARRAY_COLOR] = colors
	panel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return panel


# Last opaque bodice pixel and first opaque sleeve pixel, by texture row.
const SILVER_SEAM := [
	[540,636,636], [550,635,638], [560,629,642], [580,615,643],
	[600,614,647], [620,618,650], [640,630,653], [660,644,662],
	[680,658,670], [700,671,677], [710,677,681], [720,636,636],
]


static func _silver_seam(y: float) -> Vector2:
	for i in range(1, SILVER_SEAM.size()):
		var a: Array = SILVER_SEAM[i - 1]
		var b: Array = SILVER_SEAM[i]
		if y <= b[0]:
			return Vector2(a[1], a[2]).lerp(Vector2(b[1], b[2]), inverse_lerp(a[0], b[0], y))
	return Vector2(636, 636)


static func _fit_edges(id: String, x: float, y: float, pos: Vector2) -> Vector2:
	match id:
		"uniform-suit":
			# Round the outer shoulder into the sleeve.
			pos.x += 12.0 * smoothstep(622,690,x) * (1.0 - smoothstep(353,480,y))
			pos.y += 8.0 * smoothstep(555,653,x) * (1.0 - smoothstep(297,360,y))
		"black-velvet":
			var shoulder := 1.0 - smoothstep(310,390,x)
			pos.x -= 36.0 * shoulder * (1.0 - smoothstep(400,510,y))
			pos.y -= 24.0 * shoulder * (1.0 - smoothstep(328,431,y))
			var lining := (1.0 - smoothstep(210,272,x)) + smoothstep(666,722,x)
			pos.y -= 53.0 * lining * smoothstep(390,494,y) * (1.0 - smoothstep(500,610,y))
			pos.x -= 24.0 * smoothstep(670,795,x) * (1.0 - smoothstep(425,510,y))
		"white-empire-dress":
			# Carry the ruffle across the bent arm, pinning the bodice.
			var cuff := smoothstep(65,165,x) * (1.0 - smoothstep(196,266,x)) * smoothstep(456,567,y)
			pos.x += 40.0 * cuff
			pos.y -= (14.0 + 13.0 * smoothstep(164,207,x)) * cuff
		"silver-disco":
			var cuff := smoothstep(535,635,y) * (1.0 - smoothstep(218,266,x)) * (1.0 - smoothstep(676,741,y))
			pos.x += 10.0 * cuff
			pos.y += 8.0 * cuff
		"tangerine-dress":
			var neckline := (1.0 - smoothstep(76,146,absf(x-470))) * (1.0 - smoothstep(355,515,y))
			pos.y += (26.0 + 34.0 * (1.0 - smoothstep(0,93,absf(x-470)))) * neckline
			pos.x += 17.0 * neckline
		"white-tank", "orange-knit-top":
			var knit := id == "orange-knit-top"
			var strap := 1.0 - smoothstep(304,389,y)
			var slope := remap(clampf(x,595,650),595,650,3,10)
			pos.y += (-1.0 if x < 470 else slope) * strap
			var side := smoothstep(77,166,absf(x-470))
			var armhole := smoothstep(340,433,y) * (1.0 - smoothstep(460,521,y))
			pos.x += (1.0 - smoothstep(45,157,absf(x-470))) * (18.0 if knit else 10.0) * smoothstep(305,420,y) * (1.0 - smoothstep(473,595,y))
			if knit and x < 470:
				pos.x += 9.0 * side * armhole
				pos.y -= 24.0 * side * armhole
			elif knit and x > 545 and y > 360 and y < 600:
				# Follow the far underarm crease, then round the bust back to the ribs.
				var inset := _front_edge([[360,0],[390,-9],[410,-11],[420,-5],
					[430,2],[440,8],[450,13],[457,16],[465,12],[480,6],
					[500,5],[520,10],[540,17],[560,18],[580,11],[600,0]], y)
				pos.x -= inset * smoothstep(545,640,x)
	return pos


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
