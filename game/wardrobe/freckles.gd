extends RefCounted

# Approved portrait coordinates, radius and pigment strength.
const SPOTS := [
	Vector4(849,531,8,65), Vector4(456,594,7,62), Vector4(489,186,7,61), Vector4(609,453,6,61),
	Vector4(600,510,7,61), Vector4(600,549,7,60), Vector4(975,465,7,57), Vector4(384,636,7,56),
	Vector4(405,126,7,55), Vector4(672,297,7,55), Vector4(849,654,7,55), Vector4(333,864,6,55),
	Vector4(648,1026,7,55), Vector4(645,252,7,54), Vector4(633,483,7,54), Vector4(909,495,6,54),
	Vector4(504,546,6,54), Vector4(594,216,6,53), Vector4(306,300,6,53), Vector4(588,423,6,53),
	Vector4(321,543,6,53), Vector4(900,192,6,52), Vector4(531,252,7,52), Vector4(972,291,5,52),
	Vector4(552,336,6,52), Vector4(633,519,6,52), Vector4(636,540,6,52), Vector4(765,558,7,52),
	Vector4(834,123,6,51), Vector4(777,180,6,51), Vector4(963,690,6,51), Vector4(279,171,6,50),
	Vector4(699,240,5,50), Vector4(585,246,6,50), Vector4(588,480,5,50), Vector4(942,495,5,50),
	Vector4(891,702,7,50), Vector4(282,804,6,50), Vector4(483,45,8,49), Vector4(804,60,5,49),
	Vector4(879,135,6,49), Vector4(957,330,6,49), Vector4(699,498,6,49), Vector4(564,558,7,49),
	Vector4(633,144,7,48), Vector4(843,156,5,48), Vector4(408,240,6,48), Vector4(1005,264,6,48),
	Vector4(762,273,5,48), Vector4(453,321,5,48), Vector4(267,513,6,48), Vector4(288,531,5,48),
	Vector4(906,765,6,48), Vector4(255,165,5,47), Vector4(528,288,5,47), Vector4(564,492,6,47),
	Vector4(537,531,5,47), Vector4(810,600,7,47), Vector4(330,732,7,47), Vector4(699,48,7,46),
	Vector4(453,99,7,46), Vector4(492,273,6,46), Vector4(1008,387,6,46), Vector4(225,438,7,46),
	Vector4(573,441,5,46), Vector4(663,483,6,46), Vector4(972,618,6,46), Vector4(423,738,6,46),
	Vector4(996,813,6,46), Vector4(606,963,6,46), Vector4(537,969,6,46), Vector4(372,990,5,46),
	Vector4(603,1083,6,46), Vector4(537,144,5,45), Vector4(465,150,5,45), Vector4(330,174,6,45),
	Vector4(948,180,5,45), Vector4(573,303,5,45), Vector4(558,522,6,45), Vector4(675,534,5,45),
	Vector4(624,558,5,45), Vector4(972,567,7,45), Vector4(285,600,7,45), Vector4(267,666,6,45),
	Vector4(477,987,6,45), Vector4(552,18,5,44), Vector4(327,72,5,44), Vector4(654,105,5,44),
	Vector4(801,237,5,44), Vector4(306,288,6,44), Vector4(990,420,5,44), Vector4(672,507,6,44),
	Vector4(654,534,5,44), Vector4(945,537,5,44), Vector4(897,567,6,44), Vector4(657,570,5,44),
	Vector4(1020,597,6,44), Vector4(372,711,5,44), Vector4(831,738,4,44), Vector4(795,930,5,44),
	Vector4(432,57,5,43), Vector4(216,282,6,43), Vector4(1008,525,7,43), Vector4(435,546,4,43),
	Vector4(594,570,5,43), Vector4(756,585,5,43), Vector4(807,684,5,43), Vector4(237,690,6,43),
	Vector4(822,207,6,42), Vector4(198,336,6,42), Vector4(648,453,6,42), Vector4(552,474,5,42),
	Vector4(264,549,4,42), Vector4(636,570,4,42), Vector4(684,576,5,42), Vector4(921,603,7,42),
	Vector4(987,645,5,42), Vector4(870,870,5,42), Vector4(372,168,6,41), Vector4(282,246,6,41),
	Vector4(237,378,5,41), Vector4(1041,381,5,41), Vector4(327,648,5,41), Vector4(315,681,7,41),
	Vector4(375,93,5,40), Vector4(531,510,5,40), Vector4(243,555,5,40), Vector4(729,579,5,40),
	Vector4(1020,639,6,40), Vector4(945,642,5,40), Vector4(732,714,7,40), Vector4(285,846,5,40),
	Vector4(756,954,5,40), Vector4(690,1059,5,40), Vector4(939,288,5,39), Vector4(837,291,6,39),
	Vector4(204,387,6,39), Vector4(588,510,5,39), Vector4(666,561,5,39), Vector4(411,591,4,39),
	Vector4(432,618,5,39), Vector4(810,720,4,39), Vector4(1011,744,4,39), Vector4(234,219,5,38),
	Vector4(585,396,5,38), Vector4(234,492,6,38), Vector4(477,540,5,38), Vector4(1056,564,5,38),
	Vector4(921,639,5,38), Vector4(420,654,4,38), Vector4(843,765,4,38), Vector4(255,825,5,38),
	Vector4(888,837,5,38), Vector4(285,900,5,38), Vector4(522,1086,7,38), Vector4(723,129,4,37),
	Vector4(516,231,5,37), Vector4(348,246,5,37), Vector4(864,291,5,37), Vector4(1026,498,5,37),
	Vector4(735,525,5,37), Vector4(327,582,5,37), Vector4(435,597,5,37), Vector4(849,849,5,37),
	Vector4(924,909,5,37), Vector4(333,915,5,37), Vector4(300,201,4,36), Vector4(228,324,4,36),
	Vector4(1032,438,6,36), Vector4(711,540,6,36), Vector4(927,564,5,36), Vector4(240,594,5,36),
	Vector4(453,693,7,36), Vector4(363,879,4,36), Vector4(453,936,5,36), Vector4(543,342,6,35),
	Vector4(627,435,4,35), Vector4(687,522,5,35), Vector4(543,558,4,35), Vector4(399,564,5,35),
	Vector4(807,564,6,35), Vector4(831,696,5,35), Vector4(969,774,6,35), Vector4(909,258,4,34),
	Vector4(279,330,4,34), Vector4(951,450,5,34), Vector4(576,510,4,34), Vector4(216,522,5,34),
	Vector4(684,966,4,34), Vector4(252,270,5,33), Vector4(237,468,5,33), Vector4(978,744,5,33),
	Vector4(867,96,5,32), Vector4(432,153,4,32), Vector4(579,462,4,32), Vector4(690,543,4,32),
	Vector4(963,648,5,32), Vector4(666,1089,6,32), Vector4(357,108,5,31), Vector4(909,144,5,31),
	Vector4(1050,444,4,31), Vector4(615,492,4,31), Vector4(651,504,5,31), Vector4(525,525,4,31),
	Vector4(426,558,4,31), Vector4(510,570,4,31), Vector4(876,726,5,31), Vector4(423,957,5,31),
	Vector4(606,408,4,30), Vector4(1005,459,4,30), Vector4(705,522,4,30), Vector4(690,708,5,30),
	Vector4(966,876,7,30), Vector4(711,981,5,30), Vector4(348,306,5,29), Vector4(822,507,5,29),
	Vector4(495,516,6,29), Vector4(210,636,4,29), Vector4(264,717,5,29), Vector4(825,963,5,29),
	Vector4(816,270,4,28), Vector4(216,468,4,28), Vector4(660,519,4,28), Vector4(807,528,5,28),
	Vector4(177,531,7,28), Vector4(525,321,4,27), Vector4(651,339,5,27), Vector4(936,468,5,27),
	Vector4(258,480,4,27), Vector4(546,501,4,27), Vector4(576,528,5,27), Vector4(216,552,5,27),
	Vector4(387,747,5,27), Vector4(696,1008,4,27), Vector4(738,21,5,26), Vector4(765,39,5,26),
	Vector4(696,87,5,26), Vector4(300,132,4,26), Vector4(975,258,5,26), Vector4(312,321,4,26),
	Vector4(582,363,5,26), Vector4(612,477,5,26), Vector4(525,546,5,26), Vector4(975,711,5,26),
	Vector4(969,822,5,26), Vector4(666,987,4,26), Vector4(831,990,5,26), Vector4(708,78,5,25),
	Vector4(1005,198,7,25), Vector4(540,216,5,25), Vector4(615,417,4,25), Vector4(582,540,4,25),
	Vector4(873,183,5,24), Vector4(522,219,4,24), Vector4(552,300,4,24), Vector4(999,546,4,24),
	Vector4(495,552,7,24), Vector4(345,624,5,24), Vector4(1014,714,4,24), Vector4(327,885,4,24),
	Vector4(486,60,4,23), Vector4(600,306,4,23), Vector4(828,615,4,23), Vector4(948,315,5,22),
	Vector4(195,411,4,22), Vector4(591,465,4,22), Vector4(192,471,5,22), Vector4(444,480,6,22),
	Vector4(423,486,7,22), Vector4(885,618,5,22), Vector4(1032,546,5,21), Vector4(738,558,5,21),
	Vector4(459,570,5,21), Vector4(492,570,5,21), Vector4(312,126,5,20), Vector4(387,138,4,20),
	Vector4(456,255,4,20), Vector4(945,435,4,20), Vector4(366,489,7,20), Vector4(477,519,4,20),
	Vector4(591,531,4,20), Vector4(540,579,6,20), Vector4(216,594,4,20), Vector4(336,741,9,20),
	Vector4(246,777,4,20), Vector4(555,1074,5,20), Vector4(630,462,5,19), Vector4(1038,489,4,19),
	Vector4(471,558,5,19), Vector4(897,876,4,19), Vector4(462,45,5,18), Vector4(885,75,5,18),
	Vector4(423,93,4,18), Vector4(465,264,4,18), Vector4(618,396,4,18), Vector4(681,480,4,18),
	Vector4(282,540,6,18), Vector4(297,552,5,18), Vector4(927,594,5,18), Vector4(369,615,4,18),
	Vector4(807,708,4,18), Vector4(609,384,5,17), Vector4(972,483,5,17), Vector4(1056,486,4,17),
	Vector4(381,519,4,17), Vector4(651,549,4,17), Vector4(891,552,4,17), Vector4(345,576,7,17),
	Vector4(876,585,4,17), Vector4(417,606,5,17), Vector4(837,675,5,17), Vector4(354,936,4,17),
	Vector4(351,213,5,16), Vector4(291,315,4,16), Vector4(204,462,4,16), Vector4(1017,465,4,16),
	Vector4(714,513,4,16), Vector4(870,540,4,16), Vector4(783,603,5,16), Vector4(771,618,4,16),
	Vector4(471,621,4,16), Vector4(891,636,4,16), Vector4(867,714,4,16), Vector4(255,729,4,16),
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
				var nose := (p / Vector2(140, 94)).length()
				c.a *= 0.78 * smoothstep(0.58, 1.0, nose)
			var cheek := p - (Vector2(-286, -78) if p.x < 0 else Vector2(305, -103))
			cheek.y += cheek.x * (-0.38 if p.x < 0 else 0.38)
			var sheen := 1.0 - smoothstep(0.0, 1.0, (cheek / Vector2(148, 59)).length())
			paint.set_pixel(x, y, c.blend(Color(1.0, 0.90, 0.81, 0.24 * sheen)))
	for spot: Vector4 in SPOTS:
		var center := origin + (Vector2(spot.x, spot.y) - Vector2(615, 612)) * ratio
		var r := maxf(1.0, spot.z * ratio.x * 1.28)
		var opacity := clampf(spot.w / 96.0, 0.12, 0.55)
		for y in range(maxi(0, floori(center.y-r)), mini(paint.get_height(), ceili(center.y+r)+1)):
			for x in range(maxi(0, floori(center.x-r)), mini(paint.get_width(), ceili(center.x+r)+1)):
				var d := (Vector2(x, y) - center) / Vector2(r, r * 0.92)
				var a := opacity * (1.0 - smoothstep(0.16, 1.0, d.length()))
				paint.set_pixel(x, y, paint.get_pixel(x, y).blend(Color(0.59, 0.24, 0.085, a)))
	cache[card] = ImageTexture.create_from_image(paint)
	return cache[card]
