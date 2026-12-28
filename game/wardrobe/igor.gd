extends Control

const GarmentFit := preload("garment_fit.gd")
const Catalog := preload("catalog.gd")
const CANVAS := Vector2(939, 1675)
const BASE := preload("01-base-no-lashes.png")
const ARM := preload("03b-arm.png")
const FOREARM := preload("clothing/forearm.png")
# Source coordinates on the left shoe. Each pair has its own mirror axis.
const FITS := {
	"oxfords": {
		"axis": 931, "width": 1.09, "shift": Vector2(-2, 7),
		"edge": [180,1539, 253,1539, 264,1533, 276,1530, 288,1531, 300,1535,
			307,1540, 314,1540, 318,1535, 323,1532, 330,1543, 350,1543, 350,1675, 180,1675]
	},
	"shoes07": {
		"axis": 932, "width": 1.13, "shift": Vector2(-5, 10),
		"edge": [185,1540, 252,1540, 265,1536, 276,1537, 298,1545, 305,1546,
			311,1543, 316,1536, 319,1524, 321,1526, 330,1541, 350,1541, 350,1675, 185,1675]
	},
	"shoes08": {
		"axis": 933, "width": 1.12, "shift": Vector2(-3, 8),
		"edge": [180,1578, 244,1578, 233,1605, 232,1614, 239,1620,
			253,1624, 270,1624, 286,1620, 294,1613, 300,1592, 309,1574,
			312,1561, 312,1554, 313,1549, 316,1552, 322,1563, 330,1572, 350,1572, 350,1675, 180,1675],
		"strap": [219,1574, 241,1578, 262,1585, 284,1587, 309,1585,
			322,1582, 322,1600, 292,1597, 271,1597, 249,1594, 219,1593]
	},
	"shoes10": {
		"axis": 929, "width": 1.12, "shift": Vector2(-5, 13),
		"edge": [125,1487, 260,1487, 278,1491, 291,1492, 311,1498,
			319,1498, 325,1489, 328,1493, 335,1502, 414,1502, 414,1675, 125,1675]
	}
}
const HANDS := preload("05-hands.png")
const LOCKS := preload("06-locks.png")
const CLEAN_BROWS := preload("beauty/clean.png")
const BLACK_GOLD := preload("beauty/eyes07.png")
const GARNET := preload("beauty/eyes14.png")
var outfit := Catalog.HOME.duplicate()


# Keep only the two outfits participating in the crossfade resident.
var clothing_layers := {}
var waist_hand := AtlasTexture.new()
var previous := []
var blend := 1.0
var change: Tween
var floor_shadow := GradientTexture2D.new()


func _ready() -> void:
	waist_hand.atlas = HANDS
	waist_hand.region = Rect2(0, 0, 470, 1675)
	floor_shadow.gradient = Gradient.new()
	floor_shadow.gradient.colors = PackedColorArray([Color("38142380"), Color("38142300")])
	floor_shadow.fill = GradientTexture2D.FILL_RADIAL
	floor_shadow.fill_from = Vector2(0.5, 0.5)
	floor_shadow.fill_to = Vector2(1.0, 0.5)


func wear(ids: Array) -> void:
	previous = outfit
	outfit = Catalog.restore(ids)
	for key in clothing_layers.keys():
		if key not in previous and key not in outfit:
			clothing_layers.erase(key)
	for id in outfit:
		if id not in clothing_layers and id in Catalog.CLOTHING:
			clothing_layers[id] = load(Catalog.ITEMS[id].layer_path)
	if change:
		change.kill()
	blend = 1.0
	if is_visible_in_tree() and previous != outfit:
		blend = 0.0
		change = create_tween()
		change.tween_method(func(value: float):
			blend = value
			queue_redraw()
		, 0.0, 1.0, 0.22)
	queue_redraw()


func _draw() -> void:
	var factor := minf(size.x / CANVAS.x, size.y / CANVAS.y)
	draw_set_transform((size - CANVAS * factor) / 2, 0, Vector2.ONE * factor)
	var parts := _parts(outfit)
	var old := _parts(previous) if blend < 1.0 else parts
	var old_height: float = old.feet.get("base_height", CANVAS.y)
	var new_height: float = parts.feet.get("base_height", CANVAS.y)
	var height := minf(old_height, new_height)
	var region := Rect2(0, 0, CANVAS.x, height)
	var floor_y := lerpf(1653.0, 1632.0, clampf(inverse_lerp(1565.0, CANVAS.y, lerpf(old_height, new_height, blend)), 0.0, 1.0))
	for x in [269, 665]:
		draw_texture_rect(floor_shadow, Rect2(x - 125, floor_y - 32, 250, 64), false)
	draw_texture_rect_region(BASE, region, region)
	# Continue the skin above the bandeau down to the garment neckline.
	# Keep the original underwear when the top slot is empty.
	var old_top: String = old.top.get("garment_id", "")
	var new_top: String = parts.top.get("garment_id", "")
	if old_top != new_top:
		_draw_under_top(old_top, 1.0 - blend)
	_draw_under_top(new_top, 1.0 if old_top == new_top else blend)
	# Fade the exposed leg with the shorter shoe instead of sliding a crop across it.
	if old_height != new_height:
		var legs := Rect2(0, height, CANVAS.x, absf(new_height - old_height))
		var opacity := blend if new_height > old_height else 1.0 - blend
		draw_texture_rect_region(BASE, legs, legs, Color(1, 1, 1, opacity))
	for slot in ["clean_brows"] + Catalog.SHADES.keys() + ["feet", "bottom", "arm", "top", "outerwear", "bag", "forearm", "wrist", "gloves", "hands", "jewelry"]:
		var offset := Vector2(634, 922) if slot == "bag" else Vector2.ZERO
		if slot == "clean_brows":
			offset = Vector2(380, 104)
		elif slot in Catalog.SHADES:
			offset = Vector2(300, 0)
		if slot == "hands" and (not parts.gloves.is_empty() or not old.gloves.is_empty()):
			var coverage := lerpf(float(not old.gloves.is_empty()), float(not parts.gloves.is_empty()), blend)
			draw_texture(parts.hands.layer, offset, Color.WHITE.lerp(Color("332942"), coverage))
			continue
		var before: Texture2D = old[slot].get("layer")
		var after: Texture2D = parts[slot].get("layer")
		if before and before != after:
			_draw_layer(before, offset, 1.0 - blend, old[slot])
		if after:
			_draw_layer(after, offset, 1.0 if before == after else blend, parts[slot])
	draw_texture(LOCKS, Vector2.ZERO)


func _draw_under_top(id: String, opacity: float) -> void:
	if id in ["", "stage-bib", "stage-net"] or opacity <= 0.0:
		return
	var tint := Color(1, 1, 1, opacity)
	var seam := 445.0 if id == "black-satin-top" else 515.0
	if id == "sand-beach":
		seam = 465.0
	elif id == "backstage-bikini-top":
		seam = 506.0
	var chest := PackedVector2Array([Vector2(273, 367), Vector2(662, 367),
			Vector2(662, 440), Vector2(632, seam), Vector2(291, seam), Vector2(273, 440)])
	var uv := PackedVector2Array()
	for p in chest:
		uv.append(Vector2(p.x, remap(p.y, 367, seam, 367, 400)) / CANVAS)
	draw_colored_polygon(chest, tint, uv, BASE)
	if id in ["backstage-bikini-top", "sand-beach", "sand-bows", "milan-cocoa-crop",
			"milan-rhinestone-top", "milan-eagle-tee", "cross-sleeves", "collection-red-tee"]:
		# Sample the abdomen below the band, keeping its sides inside the torso.
		var waist := PackedVector2Array([Vector2(291, seam), Vector2(642, seam),
				Vector2(628, 569), Vector2(631, 600), Vector2(289, 600), Vector2(295, 569)])
		uv.clear()
		for p in waist:
			uv.append(Vector2(clampf(p.x, 299, 624), remap(p.y, seam, 600, 578, 600)) / CANVAS)
		if id == "sand-beach":
			# Blend the exposed midriff into the skin below the bikini.
			var fade := Color(tint, 0.0)
			var transition := PackedVector2Array([Vector2(291,425),Vector2(642,425),waist[1],waist[0]])
			draw_polygon(transition, PackedColorArray([fade, fade, tint, tint]), PackedVector2Array([uv[0],uv[1],uv[1],uv[0]]), BASE)
			draw_colored_polygon(waist, tint, uv, BASE)
		else:
			draw_colored_polygon(waist, tint, uv, BASE)


func _draw_arm_cut(texture: Texture2D, points: PackedVector2Array, tint: Color) -> void:
	# Both arm masks run clockwise. Fade only the cut edge into the fabric.
	var inner := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in points.size():
		var incoming := points[i - 1].direction_to(points[i])
		var outgoing := points[i].direction_to(points[(i + 1) % points.size()])
		var normal := -(incoming + outgoing).orthogonal().normalized()
		var p := points[i] + normal * 1.6
		inner.append(p)
		uv.append(p / CANVAS)
	draw_colored_polygon(inner, tint, uv, texture)
	var clear := Color(tint, 0.0)
	var colors := PackedColorArray([clear, clear, tint, tint])
	for i in points.size():
		var j := (i + 1) % points.size()
		var edge := PackedVector2Array([points[i], points[j], inner[j], inner[i]])
		var coords := PackedVector2Array([points[i] / CANVAS, points[j] / CANVAS, uv[j], uv[i]])
		draw_polygon(edge, colors, coords, texture)


# Visible forearms between each front cuff and the standard hand layer.
const CUFF_CUTS := {
	"peach-robe": [
		[[78,548],[113,564],[141,574],[164,589],[181,597],[202,611],[221,620],[240,626],[265,644],[265,668],[235,698],[75,705]],
		[[708,853],[710,836],[707,800],[700,770],[684,743],[696,719],[718,694],[746,674],[777,655],[780,853]],
	],
	"sand-beach": [
		[[74,527],[109,545],[148,566],[175,581],[196,597],[212,610],[228,616],[265,645],[265,668],[235,698],[74,706]],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[667,692],[700,672],[732,647],[760,624],[778,612],[780,853]],
	],
	"fuchsia-gown": [
		[[88,551],[128,554],[161,567],[182,578],[200,594],[218,608],[237,620],[265,645],[265,668],[235,698],[88,706]],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[661,670],[690,656],[727,645],[758,642],[769,642],[780,853]],
	],
	"striped-denim": [
		[[190,669],[219,644],[241,615],[265,644],[265,668],[234,695],[192,692]],
		[],
	],
	"champagne-shirt": [
		[[175,665],[208,642],[239,615],[265,643],[265,669],[232,699],[177,691]],
		[],
	],
	"lolita-heart": [
		[[174,682],[198,656],[227,625],[250,601],[264,638],[265,665],[235,698],[178,704]],
		[[708,852],[710,836],[705,799],[729,787],[751,773],[766,766],[779,854]],
	],
	"teal-kaftan": [
		[[74,513],[106,531],[134,550],[161,573],[182,599],[199,623],[211,633],[226,637],[241,635],[265,646],[265,668],[235,698],[74,706]],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[679,719],[691,707],[710,682],[724,646],[737,617],[755,591],[774,578],[780,853]],
	],
	"leopard-tee": [
		[],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[661,668],[650,625],[638,600],[633,580],[637,540],[642,526],[686,519],[748,501],[778,854]],
	],
}


func _draw_layer(texture: Texture2D, offset: Vector2, opacity: float, item: Dictionary) -> void:
	var tint := Color(1, 1, 1, opacity)
	if texture == GARNET:
		# Leave out the stray stones beyond the temples without shifting the eyes.
		var stones := Rect2(81, 110, 143, 65)
		draw_texture_rect_region(texture, Rect2(offset + stones.position, stones.size), stones, tint)
		return
	if texture == BLACK_GOLD:
		# Fade the lower shadow into the skin just above the embedded gem.
		for region in [Rect2(0, 0, 184, 360), Rect2(184, 0, 10, 145), Rect2(194, 0, 126, 360)]:
			draw_texture_rect_region(texture, Rect2(offset + region.position, region.size), region, tint, false, false)
		var edge := Rect2(184, 145, 10, 1)
		draw_texture_rect_region(texture, Rect2(offset + edge.position, edge.size), edge, Color(1, 1, 1, opacity * 0.65), false, false)
		return
	if item.has("uniform_cuffs") or item.has("blazer_cuffs"):
		# Follow the cuff at the waist, then draw the free hand over the skirt.
		var waist := PackedVector2Array([Vector2(190, 704), Vector2(210, 678),
			Vector2(230, 656), Vector2(250, 636), Vector2(270, 620),
			Vector2(310, 570), Vector2(420, 570), Vector2(420, 725), Vector2(190, 725)])
		if item.has("blazer_cuffs"):
			waist = PackedVector2Array([Vector2(184, 725), Vector2(319, 570),
				Vector2(420, 570), Vector2(420, 725)])
		_draw_arm_cut(texture, waist, tint)
		var free_hand := Rect2(470, 0, CANVAS.x - 470, CANVAS.y)
		draw_texture_rect_region(texture, free_hand, free_hand, tint)
		return
	if item.has("cuff_id"):
		for cut in CUFF_CUTS[item.cuff_id]:
			if cut.is_empty():
				continue
			var outline := PackedVector2Array()
			for point in cut:
				outline.append(Vector2(point[0], point[1]))
			_draw_arm_cut(texture, outline, tint)
		return
	if item.has("waist_only"):
		draw_texture_rect_region(texture, waist_hand.region, waist_hand.region, tint)
		return
	if item.has("garment_id") and GarmentFit.draw(self, item.garment_id, texture, tint):
		return
	if item.has("wrist_start"):
		var start: float = item.wrist_start
		if start == 630:
			# Follow the lower ruffle before the arm crosses the flared skirt.
			_draw_arm_cut(texture, PackedVector2Array([Vector2(707, 852), Vector2(710, 836),
				Vector2(707, 800), Vector2(700, 770), Vector2(680, 727), Vector2(661, 668),
				Vector2(650, 625), Vector2(642, 600), Vector2(698, 626), Vector2(771, 630),
				Vector2(771, 853)]), tint)
			return
		var points := PackedVector2Array()
		for point in [Vector2(707, 852), Vector2(710, 836), Vector2(707, 800),
				Vector2(700, 770), Vector2(680, 727), Vector2(661, 668),
				Vector2(650, 625), Vector2(638, 600), Vector2(633, 580),
				Vector2(638, 535), Vector2(658, 510), Vector2(751, 510),
				Vector2(771, 716), Vector2(771, 853)]:
			var p: Vector2 = point
			p.y = maxf(p.y, start)
			if p.y == start and start > 510:
				p.x = (696.0 if start == 760 else 633.0 if start == 580 else 638.0) if p.x < 710 else 771.0
			if points.is_empty() or points[-1] != p:
				points.append(p)
		_draw_arm_cut(texture, points, tint)
		return
	if item.has("coat_elbow"):
		var elbow := PackedVector2Array([Vector2(92, 562), Vector2(207, 562),
				Vector2(237, 610), Vector2(259, 635), Vector2(238, 685),
				Vector2(208, 677), Vector2(164, 640), Vector2(127, 603)])
		_draw_arm_cut(texture, elbow, tint)
		return
	if item.has("footwear"):
		Catalog.Footwear.draw(self, item.footwear, texture, BASE, tint)
		return
	var fit: Dictionary = item.get("fit", {})
	if fit.is_empty():
		draw_texture(texture, offset, tint)
		return
	for side in 2:
		if fit.has("strap"):
			# Continue the instep below the base crop, keeping toes under the vamp.
			var skin := PackedVector2Array()
			var uv := PackedVector2Array()
			for point in [Vector2(233, 1583), Vector2(315, 1583),
					Vector2(290, 1630), Vector2(220, 1630)]:
				var pos: Vector2 = point
				if side == 1:
					pos.x = 939 - pos.x
				skin.append(pos)
				var sample_x := clampf(pos.x, 233, 706)
				uv.append(Vector2(sample_x, minf(pos.y, 1600)) / CANVAS)
			draw_colored_polygon(skin, tint, uv, BASE)
		_draw_shoe_piece(texture, tint, fit, side, fit.edge)
		if fit.has("strap"):
			_draw_shoe_piece(texture, tint, fit, side, fit.strap)


func _draw_shoe_piece(texture: Texture2D, tint: Color, fit: Dictionary, side: int, edge: Array) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in range(0, edge.size(), 2):
		var source := Vector2(edge[i], edge[i + 1])
		var pos := source
		pos.x = 281.0 + (source.x - 281.0) * fit.width
		if side == 1:
			source.x = fit.axis - source.x
			pos.x = fit.axis - pos.x
		pos.x += fit.shift[side]
		points.append(pos)
		uv.append(source / CANVAS)
	draw_colored_polygon(points, tint, uv, texture)


func _parts(ids: Array) -> Dictionary:
	var parts := {"feet": {}, "top": {}, "bottom": {}, "bag": {}, "jewelry": {}, "arm": {}, "outerwear": {}, "gloves": {}}
	for id in ids:
		var item: Dictionary = Catalog.ITEMS[id]
		if id in clothing_layers:
			item = item.duplicate()
			item.layer = clothing_layers[id]
			item.garment_id = id
		for slot in item.slots:
			parts[slot] = item
		if FITS.has(id):
			parts.feet = item.duplicate()
			parts.feet.fit = FITS[id]
	parts.clean_brows = {"layer": CLEAN_BROWS} if parts.has("brows") else {}
	for slot in Catalog.SHADES:
		if not parts.has(slot):
			parts[slot] = {}
	parts.forearm = {}
	parts.wrist = {}
	if parts.bottom.has("garment_id") and "bottom" not in parts.top.get("slots", []):
		parts.arm = {"layer": BASE, "wrist_start": 600}
	if parts.outerwear.is_empty():
		for id in ids:
			if CUFF_CUTS.has(id):
				parts.wrist = {"layer": BASE, "cuff_id": id}
			if id == "medical-coat":
				parts.forearm = {"layer": BASE, "coat_elbow": true}
				parts.wrist = {"layer": BASE, "wrist_start": 510}
			if id in ["evening-cape", "stage-net"]:
				parts.forearm = {"layer": FOREARM}
			if id in ["pink-dress", "velvet-slit", "olive-sundress"]:
				parts.wrist = {"layer": BASE, "wrist_start": 580}
			elif id == "tangerine-dress":
				parts.wrist = {"layer": BASE, "wrist_start": 630}
			elif id in ["emerald-dress", "outerwear-spa-robe"]:
				parts.wrist = {"layer": BASE, "wrist_start": 760 if id == "outerwear-spa-robe" else 600}
	if "bottom" in parts.top.get("slots", []):
		parts.bottom = {}
	elif not parts.top.has("garment_id") and parts.arm.is_empty():
		parts.arm = {"layer": ARM}
	var draped: bool = parts.top.get("garment_id", "") in ["ivory-dress", "collection-mermaid"]
	parts.hands = {"layer": waist_hand if draped else parts.top.get("hands", HANDS)}
	if parts.top.get("garment_id", "") == "uniform-suit":
		parts.hands = {"layer": HANDS, "uniform_cuffs": true}
	elif parts.top.get("garment_id", "") == "black-blazer-white-top" and parts.outerwear.is_empty():
		parts.hands = {"layer": HANDS, "blazer_cuffs": true}
	if draped and not parts.gloves.is_empty():
		parts.gloves.waist_only = true
	return parts
