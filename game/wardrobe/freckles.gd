extends RefCounted

# Landmark coordinates traced from the approved portrait, grouped by spot size.
const LARGE := [
	483,45, 405,126, 305,295, 430,255, 548,339, 671,295, 775,188,
	899,182, 906,286, 286,601, 382,637, 501,548, 631,482, 568,526,
	614,556, 849,531, 974,467, 973,571, 918,621, 891,701, 333,736, 649,1027
]
const MEDIUM := [
	552,20, 698,47, 815,63, 326,175, 369,155, 455,97, 254,245, 301,236,
	403,243, 489,249, 528,260, 586,248, 592,215, 645,251, 660,108,
	747,144, 830,123, 879,135, 944,180, 956,240, 961,264, 873,230,
	860,308, 707,331, 499,298, 271,358, 203,437, 239,421, 318,491,
	271,534, 340,564, 393,546, 415,573, 454,594, 450,694, 370,721,
	422,747, 530,515, 565,470, 590,422, 608,445, 632,454, 653,481,
	671,499, 685,534, 623,527, 571,556, 598,547, 646,551, 620,581,
	701,564, 737,532, 766,561, 805,568, 851,485, 908,501, 909,557,
	949,561, 1006,507, 1031,455, 1060,533, 1002,647, 982,685, 832,646,
	734,715, 904,768, 955,730, 868,812, 830,901, 965,876, 956,921,
	270,860, 257,804, 333,867, 386,834, 442,895, 403,953, 445,951,
	501,1042, 575,1080, 596,966, 709,966, 754,1017, 793,1030, 844,988
]
const SMALL := [
	172,370, 190,338, 214,296, 254,169, 280,197, 308,271, 354,203, 391,97,
	423,113, 438,59, 463,173, 522,208, 538,180, 546,280, 488,317, 516,331,
	574,303, 621,308, 637,325, 713,291, 759,273, 780,318, 808,226, 856,167,
	912,114, 927,161, 984,226, 1004,268, 1024,325, 1045,361, 981,408,
	221,513, 255,500, 298,520, 325,535, 351,544, 388,580, 417,532, 450,515,
	467,535, 488,506, 511,521, 525,493, 548,475, 554,452, 586,398, 612,420,
	646,424, 577,444, 591,472, 609,489, 583,496, 566,508, 544,532, 555,548,
	583,537, 583,566, 592,580, 609,570, 636,573, 662,567, 670,542, 649,520,
	620,506, 636,499, 601,518, 687,508, 716,543, 759,511, 797,541, 820,600,
	855,579, 873,564, 880,601, 932,514, 951,482, 998,491, 1019,554, 1036,602,
	911,666, 941,650, 968,710, 899,735, 831,721, 791,687, 778,674, 812,738,
	218,604, 248,640, 275,665, 309,642, 338,672, 355,609, 402,669, 431,620,
	455,643, 477,584, 481,699, 306,779, 362,806, 410,871, 379,903, 365,965,
	507,928, 544,963, 570,994, 612,977, 665,962, 701,996, 733,1041, 770,978,
	795,949, 873,923, 890,868, 968,839, 995,775, 1018,729, 1043,684
]

static var cache := {}


static func texture(card: bool) -> Texture2D:
	if cache.has(card):
		return cache[card]
	var source := preload("beauty/portrait/tone05-card.png") if card else preload("beauty/portrait/tone05.png")
	var paint := source.get_image()
	var origin := Vector2(98, 105) if card else Vector2(348, 468)
	var ratio := Vector2(0.16, 0.17) if card else Vector2(0.635, 0.62)
	for y in range(paint.get_height()):
		for x in range(paint.get_width()):
			var p := (Vector2(x, y) - origin) / ratio
			var c := paint.get_pixel(x, y)
			if not card:
				# Keep the original nose tip and the clean brow layer visible.
				var brow := p - (Vector2(-225, -305) if p.x < 0 else Vector2(235, -325))
				var nose := (p / Vector2(140, 94)).length()
				c.a *= 0.78 * smoothstep(0.58, 1.0, minf(nose, (brow / Vector2(220, 100)).length()))
			var cheek := p - (Vector2(-286, -78) if p.x < 0 else Vector2(305, -103))
			cheek.y += cheek.x * (-0.38 if p.x < 0 else 0.38)
			var sheen := 1.0 - smoothstep(0.0, 1.0, (cheek / Vector2(148, 59)).length())
			paint.set_pixel(x, y, c.blend(Color(1.0, 0.90, 0.81, 0.24 * sheen)))
	for group in [SMALL, MEDIUM, LARGE]:
		var radius := 2.6 if group == SMALL else (4.4 if group == MEDIUM else 6.5)
		for i in range(0, group.size(), 2):
			var point := Vector2(group[i], group[i + 1])
			var center := origin + (point - Vector2(615, 612)) * ratio
			var r := maxf(0.94, radius * ratio.x)
			var opacity := 0.34 + 0.14 * sin(point.x * 0.31 + point.y)
			if group == SMALL:
				opacity *= 0.68
			for y in range(maxi(0, floori(center.y-r)), mini(paint.get_height(), ceili(center.y+r)+1)):
				for x in range(maxi(0, floori(center.x-r)), mini(paint.get_width(), ceili(center.x+r)+1)):
					var d := (Vector2(x, y) - center) / Vector2(r, r * 0.92)
					var a := opacity * (1.0 - smoothstep(0.38, 1.0, d.length()))
					paint.set_pixel(x, y, paint.get_pixel(x, y).blend(Color(0.53, 0.25, 0.10, a)))
	cache[card] = ImageTexture.create_from_image(paint)
	return cache[card]
