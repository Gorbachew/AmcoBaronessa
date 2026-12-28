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
const FaceTone := preload("face_tone.gd")
const FACE_DETAIL := preload("beauty/portrait/face.png")
const CLEAN_BROWS := preload("beauty/clean.png")
const GARNET := preload("beauty/eyes14.png")
var outfit := Catalog.HOME.duplicate()


# Keep only the two outfits participating in the crossfade resident.
const FitData = preload("fit_data.gd")
var fitted = preload("fit_mesh.gd").new()
var draft := {}
var locks_visible := true
var hands_visible := true
var masks_visible := true
var active_arms := [{},{}]

func settings(id: String) -> Dictionary:
	return draft if draft.get("id")==id else FitData.lookup(id)

func arms_for(parts: Dictionary,key: String="arms") -> Array:
	var result := [{},{}]
	for slot in ["bottom","top","outerwear"]:
		var id: String = parts[slot].get("fit_id","")
		if id.is_empty():
			continue
		var arms: Array = settings(id).get(key,[{},{}])
		for side in 2:
			if not arms[side].is_empty():
				result[side]=arms[side]
	return result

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


const DIRECT_LAYERS := ["velvet-slit", "check-tweed", "olive-sundress",
		"fuchsia-gown", "sand-beach", "peach-robe",
		"beige-knot", "denim-pleats", "sand-bows", "denim-cami", "cross-sleeves", "pink-cami",
		"plaid-shirt", "ivory-pearls", "silver-shoulder", "gold-halter",
		"backstage-bikini-bottom", "backstage-bikini-top",
		"backstage-black-shirt", "backstage-pearls", "backstage-romance",
		"collection-heart", "collection-mermaid", "collection-python",
		"collection-red-tee", "collection-shirt", "collection-shorts",
		"collection-train", "collection-trousers", "collection-gloves",
		"dinner-floral-lace", "dinner-lace-up", "dinner-sky-shirt",
		"dinner-zip-polo", "milan-baseball-jersey", "milan-charcoal-tee",
		"milan-cocoa-crop", "milan-denim-shorts", "milan-eagle-tee",
		"milan-pink-leopard", "milan-plaid-skirt", "milan-rhinestone-top",
		"milan-track-shirt", "outerwear-biker-jacket", "outerwear-black-hoodie",
		"outerwear-blazer", "outerwear-bomber", "outerwear-crochet",
		"outerwear-fur", "outerwear-hoodie", "outerwear-spa-robe",
		"outerwear-strawberry", "resort-bronze", "resort-olive",
		"resort-stripes", "resort-swim", "evening-blue",
		"evening-cape", "evening-jacket", "evening-skirt",
		"stage-blouse", "stage-mint", "stage-net",
		"stage-raspberry", "stage-bib",
		"painted-folk-embroidery", "painted-khokhloma", "painted-leather-skinny",
		"painted-indigo-wide", "painted-cabaret", "painted-camellia",
		"painted-graphite-fur", "painted-noir-pleats", "painted-washed-wrap",
		"brunch-linen-tie", "brunch-ring-bandeau", "brunch-wrap",
		"outerwear-ice-denim", "riviera-blue-rose", "look-garnet-ruffles",
		"look-gingham", "look-porcelain", "look-truffle-polo",
		"look-a41d", "look-black-top", "look-bloom",
		"look-cable", "look-mint", "look-mona",
		"look-rock", "look-stripes", "look-white-tee",
		"look-zip-knit", "look-shorts", "look-tutu",
		"look-corset", "look-beach", "look-cardigan",
		"look-leather", "look-shearling"]


func wear(ids: Array) -> void:
	previous = outfit
	outfit = Catalog.restore(ids)
	for key in clothing_layers.keys():
		if key not in previous and key not in outfit:
			clothing_layers.erase(key)
			fitted.last.erase(key)
			fitted.last.erase(key+"#")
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
	var detail := smoothstep(0.85, 1.25, factor)
	if detail > 0.0:
		draw_texture_rect(FACE_DETAIL, Rect2(365, 55, 180, 210), false, Color(1, 1, 1, detail))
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
	active_arms=arms_for(parts)
	for slot in ["clean_brows"] + Catalog.SHADES.keys() + ["feet", "bottom", "arm", "top", "outerwear", "bag", "forearm", "wrist", "gloves", "hands", "jewelry"]:
		var offset := Vector2(634, 922) if slot == "bag" else Vector2.ZERO
		if slot == "clean_brows":
			offset = Vector2(380, 104)
		elif slot in Catalog.SHADES:
			offset = Vector2(300, 0)
		if slot in ["arm","wrist","forearm"] and not masks_visible:
			continue
		if slot=="wrist":
			for side in 2:
				var mask: Dictionary = active_arms[side]
				if overrides_arm(side) and mask.arm!=2:
					_draw_fitted_arm(mask,side)
		if slot=="hands":
			if not hands_visible:
				continue
			var wrists := arms_for(parts,"wrists")
			if wrists!=[{},{}] or active_arms[0].get("hand",0) or active_arms[1].get("hand",0):
				var color := Color.WHITE if parts.gloves.is_empty() else Color("332942")
				for side in 2:
					var mode: int = active_arms[side].get("hand",0)
					if mode==2:
						continue
					if not wrists[side].is_empty():
						var source: Texture2D = HANDS if mode==1 else parts.hands.layer
						if source==waist_hand:
							if side==1:
								continue
							source=HANDS
						_draw_fitted_arm(wrists[side],side,color,source)
						continue
					if side==0 and mode==0 and (parts.hands.has("uniform_cuffs") or parts.hands.has("blazer_cuffs")):
						_draw_layer(HANDS,offset,1.0,parts.hands.merged({"left_only":true}))
						continue
					var hand_rect := Rect2(side*470,0,470-side,1675)
					var layer: Texture2D = HANDS if mode==1 else parts.hands.layer
					if layer.get_width()>side*470:
						draw_texture_rect_region(layer,hand_rect,hand_rect,color)
				continue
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
	if locks_visible:
		draw_texture(LOCKS, Vector2.ZERO)

func overrides_arm(side: int) -> bool:
	var a: Dictionary = active_arms[side]
	return a.get("mode",0)!=0 or a.get("arm",0)!=0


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


# Fade only skin near the editable seam. Keep the existing edge treatment
# along the body contour and leave the separate hand layer untouched.
var cuff_cache := [{},{},{},{}]
var mask_sources := [{},{}]

static func cuff_span(id: String,side: int,raw: Array) -> Vector2i:
	var first := 0
	var last := raw.size()-3
	if side:
		last=raw.size()-1
		first=1
		while first<last-2 and raw[first+1][0]<raw[first][0]:
			first+=1
	elif id in ["silver-disco","champagne-shirt","striped-denim","lolita-heart"]:
		last=raw.size()-4
	return Vector2i(first,last)

func _draw_fitted_arm(mask: Dictionary, side: int, tint:=Color.WHITE, texture: Texture2D=BASE) -> void:
	var points: PackedVector2Array = mask.outline if mask.has("outline") else FitData.visible_area(mask,side)
	var width: float = mask.get("softness",FitData.DEFAULT_SOFTNESS)
	if width<=0 or points.is_empty():
		_draw_arm_cut(texture,points,tint)
		return
	var kind := int(mask.get("wrist",false))
	var index := side+2*kind
	var cached: Dictionary = cuff_cache[index]
	if cached.get("mask")!=mask or cached.get("source")!=texture:
		if mask_sources[kind].get("texture")!=texture:
			var image := texture.get_image()
			if image.is_compressed():
				image.decompress()
			image.convert(Image.FORMAT_RGBA8)
			mask_sources[kind]={"texture":texture,"image":image}
		var arm_source: Image = mask_sources[kind].image
		var bounds := Rect2(points[0],Vector2.ZERO)
		for p in points:
			bounds=bounds.expand(p)
		var region := Rect2i(bounds.grow(4))
		var patch := arm_source.get_region(region)
		for i in range(1,mask.line.size()):
			var a: Vector2 = mask.line[i-1]+mask.offset-Vector2(region.position)
			var b: Vector2 = mask.line[i]+mask.offset-Vector2(region.position)
			var box := Rect2i(Rect2(a,b-a).abs().grow(width+1)).intersection(Rect2i(Vector2i.ZERO,region.size))
			for y in range(box.position.y,box.end.y):
				for x in range(box.position.x,box.end.x):
					var p := Vector2(x+0.5,y+0.5)
					var distance := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
					if distance<width:
						var color := patch.get_pixel(x,y)
						var source := arm_source.get_pixel(x+region.position.x,y+region.position.y)
						color.a=minf(color.a,source.a*smoothstep(0,width,distance))
						patch.set_pixel(x,y,color)
		cached={"source":texture,"mask":mask.duplicate(true),"texture":ImageTexture.create_from_image(patch),"region":Rect2(region)}
		cuff_cache[index]=cached
	_draw_arm_cut(cached.texture,points,tint,cached.region)


func _draw_arm_cut(texture: Texture2D, points: PackedVector2Array, tint: Color, region := Rect2(Vector2.ZERO,CANVAS)) -> void:
	# Both arm masks run clockwise. Fade only the cut edge into the fabric.
	if points.size()<3:
		return
	var inner := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in points.size():
		var incoming := points[i - 1].direction_to(points[i])
		var outgoing := points[i].direction_to(points[(i + 1) % points.size()])
		var normal := -(incoming + outgoing).orthogonal().normalized()
		var p := points[i] + normal * 1.6
		inner.append(p)
		uv.append((p-region.position)/region.size)
	if Geometry2D.triangulate_polygon(inner).is_empty():
		uv.clear()
		for p in points:
			uv.append((p-region.position)/region.size)
		draw_colored_polygon(points,tint,uv,texture)
		return
	draw_colored_polygon(inner, tint, uv, texture)
	var clear := Color(tint, 0.0)
	var colors := PackedColorArray([clear, clear, tint, tint])
	for i in points.size():
		var j := (i + 1) % points.size()
		var edge := PackedVector2Array([points[i], points[j], inner[j], inner[i]])
		var coords := PackedVector2Array([(points[i]-region.position)/region.size, (points[j]-region.position)/region.size, uv[j], uv[i]])
		if not Geometry2D.triangulate_polygon(edge).is_empty():
			draw_polygon(edge, colors, coords, texture)


# Visible forearms between each front cuff and the standard hand layer.
const CUFF_CUTS := {
	"black-velvet": [
		[[105,409],[142,399],[192,391],[215,391],[221,412],[238,464],[207,492],[105,475]],
		[[707,852],[710,836],[707,800],[700,770],[680,727],[661,668],[650,625],
		 [639,600],[637,582],[639,564],[644,546],[652,528],[662,509],[669,491],
		 [674,471],[676,451],[676,433],[674,414],[674,395],
		 [703,396],[733,402],[751,510],[771,716],[771,853]],
	],
	"silver-disco": [
		[[175,668],[197,646],[220,622],[240,604],[260,630],[276,651],[221,704],[176,691]],
		[],
	],
	"peach-robe": [
		[[78,548],[113,564],[141,574],[164,589],[181,597],[202,611],[221,620],[240,626],[265,644],[265,668],[235,698],[75,705]],
		[[708,853],[710,836],[707,800],[700,770],[684,743],[696,719],[718,694],[746,674],[777,655],[780,853]],
	],
	"sand-beach": [
		[[74,527],[109,545],[148,566],[175,581],[196,597],[212,610],[228,616],[265,645],[265,668],[235,698],[74,706]],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[667,692],[700,672],[732,647],[760,624],[778,612],[780,853]],
	],
	"fuchsia-gown": [
		[[92,573],[123,582],[142,600],[155,612],[179,614],[202,618],[227,627],[248,638],[265,649],[265,668],[235,698],[92,706]],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[662,681],[692,669],[724,661],[755,656],[780,655],[780,853]],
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
		[[52,458],[80,475],[110,503],[145,530],[180,552],[205,567],[223,583],[235,601],[241,620],[243,637],[265,646],[265,668],[235,698],[52,706]],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[665,681],[671,669],[680,653],[690,633],[700,615],[710,602],[720,595],[730,586],[740,575],[750,565],[775,547],[780,853]],
	],
	"leopard-tee": [
		[],
		[[708,853],[710,836],[707,800],[700,770],[680,727],[661,668],[650,625],[638,600],[633,580],[637,540],[642,526],[686,519],[748,501],[778,854]],
	],
}


var _shadow_mesh: ArrayMesh
const EyeLooks := preload("eye_looks.gd")
var _eye_looks := {}


func _build_shadow_mesh() -> ArrayMesh:
	# Columns in the 4× portrait crop: x, lower lid, lift toward the waterline.
	var guides := [
		[0, 254, 0], [218, 254, 0], [230, 261, 3], [250, 270, 5],
		[275, 275, 6], [300, 275, 6], [325, 269, 4], [342, 262, 0],
		[468, 254, 0], [485, 260, 4], [505, 264, 6], [530, 262, 6],
		[555, 254, 5], [580, 240, 3], [591, 232, 0], [800, 232, 0],
	]
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for guide in guides:
		var lid: float = guide[1]
		var lift: float = guide[2]
		var start := vertices.size()
		# Keep the upper lid fixed and soften the shift below the lash line.
		for y in [0.0, lid - 10.0, lid, lid + 4.0, lid + 32.0, 480.0]:
			var source := Vector2(guide[0], y)
			var shift := lift if y == lid or y == lid + 4.0 else 0.0
			vertices.append((source - Vector2(0, shift)) / 4.0)
			uvs.append(source / Vector2(800, 480))
		if start > 0:
			for i in range(start, start + 5):
				indices.append_array(PackedInt32Array([i - 6, i, i + 1, i - 6, i + 1, i - 5]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _draw_layer(texture: Texture2D, offset: Vector2, opacity: float, item: Dictionary) -> void:
	var tint := Color(1, 1, 1, opacity)
	if item.get("face_paint", false):
		draw_texture_rect(texture, Rect2(365, 55, 180, 210), false, tint)
		return
	if item.get("face_paint", false):
		draw_texture_rect(texture, Rect2(365, 55, 180, 210), false, tint)
		return
	if item.get("category") == "eyes" and texture.resource_path.get_file().begins_with("eyes"):
		if _shadow_mesh == null:
			_shadow_mesh = _build_shadow_mesh()
		var look := texture.resource_path.get_file().get_basename()
		if not _eye_looks.has(look):
			if look in EyeLooks.COLORS:
				_eye_looks[look] = EyeLooks.create(look)
			elif look in ["eyes12", "eyes13", "eyes14", "eyes16", "eyes17"]:
				# Use the existing decorated artwork in the portrait coordinate system.
				var image := texture.get_image()
				if image.is_compressed():
					image.decompress()
				var crop := image.get_region(Rect2i(50, 80, 200, 120))
				if texture == GARNET:
					crop.fill_rect(Rect2i(0, 0, 31, 120), Color.TRANSPARENT)
					crop.fill_rect(Rect2i(174, 0, 26, 120), Color.TRANSPARENT)
					crop.fill_rect(Rect2i(0, 0, 200, 30), Color.TRANSPARENT)
					crop.fill_rect(Rect2i(0, 95, 200, 25), Color.TRANSPARENT)
				_eye_looks[look] = ImageTexture.create_from_image(crop)
			else:
				var portrait: Texture2D = load("res://wardrobe/beauty/portrait/" + look + ".png")
				_eye_looks[look] = EyeLooks.mandarin(portrait) if look == "eyes15" else portrait
		draw_mesh(_shadow_mesh, _eye_looks[look], Transform2D(0.0, offset + Vector2(50, 80)), tint)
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
		if item.has("left_only"):
			return
		var free_hand := Rect2(470, 0, CANVAS.x - 470, CANVAS.y)
		draw_texture_rect_region(texture, free_hand, free_hand, tint)
		return
	if item.has("cuff_id"):
		for side in 2:
			if overrides_arm(side):
				continue
			var cut: Array = CUFF_CUTS[item.cuff_id][side]
			if cut.is_empty():
				continue
			var outline := PackedVector2Array()
			for point in cut:
				outline.append(Vector2(point[0], point[1]))
			var span := cuff_span(item.cuff_id,side,cut)
			_draw_fitted_arm({"outline":outline,"line":outline.slice(span.x,span.y),"offset":Vector2.ZERO},side,tint)
		return
	if item.has("waist_only"):
		draw_texture_rect_region(texture, waist_hand.region, waist_hand.region, tint)
		return
	if item.has("fit_id"):
		var id: String = item.fit_id
		var d := settings(id)
		if not d.is_empty() and (d.has("cuts") or not d.delta.is_empty() or FitData.transform(d)!=Transform2D.IDENTITY):
			var base: ArrayMesh = null if id in DIRECT_LAYERS else GarmentFit.original(id,texture,not d.delta.is_empty())
			if fitted.draw(self,id,texture,tint,d,base):
				if id=="silver-disco":
					fitted.draw(self,id,GarmentFit.SILVER_CARD,tint,d,GarmentFit.silver_panel,true)
				return
	if texture==FOREARM or texture==ARM:
		if overrides_arm(0) or overrides_arm(1):
			for side in 2:
				if not overrides_arm(side):
					var r := Rect2(side*470,0,470-side,1675)
					draw_texture_rect_region(texture,r,r,tint)
			return
	if item.get("garment_id", "") in DIRECT_LAYERS:
		draw_texture(texture, Vector2.ZERO, tint)
		return
	if item.has("garment_id") and GarmentFit.draw(self, item.garment_id, texture, tint):
		return
	if item.has("wrist_start"):
		if overrides_arm(1):
			return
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
		if overrides_arm(0):
			return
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
		if item.tab==0:
			item=item.duplicate()
			item.fit_id=id
		for slot in item.slots:
			parts[slot] = item
		if FITS.has(id):
			parts.feet = item.duplicate()
			parts.feet.fit = FITS[id]
	if "brows01" in ids:
		parts.erase("brows")
	if parts.has("tone"):
		parts.tone = parts.tone.duplicate()
		var tone_id: String = parts.tone.layer.resource_path.get_file().get_basename()
		if tone_id in ["tone01", "tone03"]:
			parts.tone.face_paint = true
			parts.tone.layer = FaceTone.porcelain(tone_id, BASE, FACE_DETAIL, parts.has("brows"))
		else:
			parts.tone.layer = FaceTone.layer(tone_id, parts.tone.layer, BASE, CLEAN_BROWS, parts.has("brows"))
	parts.clean_brows = {"layer": FaceTone.brows_only(CLEAN_BROWS)} if parts.has("brows") else {}
	if parts.has("brows") and parts.get("tone", {}).get("face_paint", false):
		parts.clean_brows = {"layer": FaceTone.portrait_brows(FACE_DETAIL), "face_paint": true}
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
