extends Control

const GarmentFit := preload("garment_fit.gd")
const Catalog := preload("catalog.gd")
const CANVAS := Vector2(939, 1675)
const BASE := preload("01-base-no-lashes.png")
const SLEEK_BASE := preload("igor-sleek.png")
const ARM := preload("03b-arm.png")
const FOREARM := preload("clothing/forearm.png")
# Source coordinates on the left shoe. Each pair has its own mirror axis.
const FITS := {
	"oxfords": {
		"axis": 931, "width": 1.09, "shift": Vector2(-2, 7),
		"edge": [180,1539, 253,1539, 264,1533, 276,1530, 288,1531, 300,1535,
			307,1540, 314,1540, 318,1535, 323,1532, 330,1543, 350,1543, 350,1675, 180,1675]
	}
}
const HANDS := preload("05-hands.png")
const BAG_HANDS := preload("bag-hands.png")
static var bag_body: ImageTexture
const FaceTone := preload("face_tone.gd")
const FACE_DETAIL := preload("beauty/portrait/face.png")
const CLEAN_BROWS := preload("beauty/clean.png")
var outfit := Catalog.HOME.duplicate()


# Keep only the two outfits participating in the crossfade resident.
const FitData = preload("fit_data.gd")
var fitted = preload("fit_mesh.gd").new()
var draft := {}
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

var outfit_layers := {}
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


const DIRECT_LAYERS := ["orange-season-top", "orange-season-pants",
		"chocolate-top", "chocolate-skirt",
		"gamer-shirt", "moon-glow-top", "velvet-slit", "check-tweed", "olive-sundress",
		"uniform-suit", "uniform-skirt", "lolita-heart", "striped-denim", "champagne-shirt", "leopard-tee",
		"fuchsia-gown", "sand-beach", "peach-robe",
		"beige-knot", "denim-pleats", "sand-bows", "denim-cami", "cross-sleeves", "pink-cami",
		"plaid-shirt", "ivory-pearls", "silver-shoulder", "gold-halter",
		"backstage-bikini-bottom", "backstage-bikini-top",
		"backstage-black-shirt", "backstage-pearls", "backstage-romance",
		"collection-heart", "collection-mermaid", "collection-python",
		"collection-red-tee", "collection-shirt", "collection-shorts",
		"collection-train", "collection-trousers",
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
	for key in outfit_layers.keys():
		if key not in previous and key not in outfit:
			outfit_layers.erase(key)
			fitted.last.erase(key)
			fitted.last.erase(key+"#")
			for part in fitted.last.keys():
				if part.begins_with(key+"@"):
					fitted.last.erase(part)
	for id in outfit:
		if id not in outfit_layers and Catalog.ITEMS[id].has("layer_path"):
			outfit_layers[id] = load(Catalog.ITEMS[id].layer_path)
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


static func layer_offset(slot: String, texture: Texture2D = null) -> Vector2:
	if slot == "hair" and texture:
		return Vector2(floorf((CANVAS.x - texture.get_width()) / 2.0), 0)
	if slot == "bag":
		var width := texture.get_width() if texture else 200
		return Vector2(734 - floorf(width * 0.5), 910)
	if slot=="clean_brows":
		return Vector2(380,104)
	return Vector2(300,0) if slot in Catalog.SHADES else Vector2.ZERO

static var softened_hair: Dictionary = {}


func _soften_hair(texture: Texture2D) -> Texture2D:
	if softened_hair.has(texture):
		return softened_hair[texture]
	var source := texture.get_image()
	if source.is_compressed() and source.decompress() != OK:
		return texture
	var left := int(layer_offset("hair", texture).x)
	var area := Rect2i(374 - left, 57, 162, 151)
	if not Rect2i(Vector2i.ZERO, source.get_size()).encloses(area):
		return texture
	# Read the original alpha so the fade cannot spread as we edit pixels.
	var mask := source.get_region(area)
	for y in range(57, 208):
		var eyes := 1.0 - smoothstep(5.0, 29.0, absf(y - 139.0))
		var depth := 6 + roundi(6.0 * eyes)
		for x in range(374, 536):
			var radius := Vector2((x - 455.0) / 81.0, (y - 132.0) / 76.0).length()
			if radius >= 1.0:
				continue
			var color := source.get_pixel(x - left, y)
			if color.a < 0.01:
				continue
			# Look toward open skin, down through bangs and inward at the temples.
			var inward := 1 if x < 455 else -1
			var vertical := 1 if y < 145 else -1
			for d in range(1, depth + 1):
				var u := x - 374
				var v := y - 57
				if mask.get_pixel(u + inward * d, v).a < 0.25 or mask.get_pixel(u, v + vertical * d).a < 0.25:
					var fade := (1.0 - smoothstep(0.0, float(depth), d)) * (0.65 + 0.18 * eyes)
					color.a *= 1.0 - fade * (1.0 - smoothstep(0.81, 1.0, radius))
					source.set_pixel(x - left, y, color)
					break
	if source.has_mipmaps():
		source.generate_mipmaps()
	softened_hair[texture] = ImageTexture.create_from_image(source)
	return softened_hair[texture]


static var smooth_head: ImageTexture
static var portrait_skin: ImageTexture

func _portrait_skin() -> Texture2D:
	if portrait_skin != null:
		return portrait_skin
	var face := FACE_DETAIL.get_image()
	if face.is_compressed() and face.decompress() != OK:
		return FACE_DETAIL
	# Fade the 4x portrait inside the jaw so its old back hair stays hidden.
	for y in range(460, 840):
		var row := 55.0 + y / 4.0
		var left := 385.0 + clampf((row - 192.0) * 0.21, 0.0, 5.0) + clampf((row - 216.0) * 0.5, 0.0, 4.0)
		var right := 528.0 - clampf((row - 192.0) * 0.29, 0.0, 7.0)
		var strength := smoothstep(170.0, 189.0, row)
		for x in range(180):
			for pixel in [x, 719 - x]:
				var column: float = 365.0 + pixel / 4.0
				var edge := minf(column - left, right - column)
				var color := face.get_pixel(pixel, y)
				color.a *= lerpf(1.0, smoothstep(1.0, 7.0, edge), strength)
				face.set_pixel(pixel, y, color)
	portrait_skin = ImageTexture.create_from_image(face)
	return portrait_skin

func _sleek_head() -> Texture2D:
	if smooth_head != null:
		return smooth_head
	var source := SLEEK_BASE.get_image()
	if source.is_compressed() and source.decompress() != OK:
		return SLEEK_BASE
	var skin := source.get_region(Rect2i(0, 0, 939, 320))
	# Match the cheek tint at the temples and soften the central forehead highlight.
	for x in range(387, 521):
		var distance := absf(x - 454.0)
		var hairline := 42.0 + 0.011 * distance * distance
		var center := 1.0 - smoothstep(5.0, 42.0, distance)
		var shift := Color(1, 0, 8, 0).lerp(Color(-3, -6, -2, 0), center) / 255.0
		for y in range(42, 119):
			var fade := smoothstep(hairline, hairline + 15.0, y)
			fade *= 1.0 - smoothstep(98.0, 111.0 + 8.0 * center, y)
			fade *= 1.0 - smoothstep(52.0, 67.0, distance)
			skin.set_pixel(x, y, skin.get_pixel(x, y) + shift * fade)
	# Bridge the horizontal seam between rows 186 and 187 inside the cheek.
	for x in range(385, 407):
		var weight := smoothstep(385.0, 388.0, x) * (1.0 - smoothstep(398.0, 406.0, x))
		var above := skin.get_pixel(x, 181)
		var below := skin.get_pixel(x, 192)
		for y in range(182, 192):
			var original := skin.get_pixel(x, y)
			var gradient := above.lerp(below, (y - 181) / 11.0)
			gradient.a = original.a
			skin.set_pixel(x, y, original.lerp(gradient, weight))
	smooth_head = ImageTexture.create_from_image(skin)
	return smooth_head

func _bag_body() -> Texture2D:
	if bag_body == null:
		var body := BASE.get_image()
		if body.is_compressed():
			body.decompress()
		body.convert(Image.FORMAT_RGBA8)
		# The relaxed fingers are also painted on the body. Follow the thigh edge.
		for y in range(875, 1014):
			var left := mini(697, roundi(693 - (y - 940) * 0.27))
			body.fill_rect(Rect2i(left, y, 790 - left, 1), Color.TRANSPARENT)
		bag_body = ImageTexture.create_from_image(body)
	return bag_body

func _draw() -> void:
	var factor := minf(size.x / CANVAS.x, size.y / CANVAS.y)
	draw_set_transform((size - CANVAS * factor) / 2, 0, Vector2.ONE * factor)
	var parts := _parts(outfit)
	var old := _parts(previous) if blend < 1.0 else parts
	var old_height: float = old.feet.get("base_height", CANVAS.y)
	var new_height: float = parts.feet.get("base_height", CANVAS.y)
	var height := minf(old_height, new_height)
	var head := Rect2(0, 0, CANVAS.x, 320)
	var region := Rect2(0, head.end.y, CANVAS.x, height - head.end.y)
	const FLOOR_Y := 1653.0
	for x in [269, 665]:
		draw_texture_rect(floor_shadow, Rect2(x - 125, FLOOR_Y - 32, 250, 64), false)
	# Only hairstyle 21 needs the back hair painted into the original base.
	draw_texture_rect_region(BASE if "hair21" in outfit else _sleek_head(), head, head)
	active_arms=arms_for(parts)
	var grip: bool = hands_visible and not parts.bag.is_empty() and parts.handwear.is_empty() \
		and parts.hands.layer != waist_hand and active_arms[1].get("hand", 0) != 2
	var body := _bag_body() if grip else BASE
	draw_texture_rect_region(body, region, region)
	var detail := smoothstep(0.85, 1.25, factor)
	if detail > 0.0:
		draw_texture_rect(_portrait_skin(), Rect2(365, 55, 180, 210), false, Color(1, 1, 1, detail))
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
	var makeup := Catalog.SHADES.keys()
	makeup.erase("brows")
	for slot in ["clean_brows"] + makeup + ["brows", "feet", "bottom", "arm", "top", "outerwear", "belt", "bag", "forearm", "wrist", "hands",
			"handwear", "bracelet", "ring", "jewelry", "hair", "earrings", "earmuffs", "eyewear", "headwear", "clips"]:
		var offset := layer_offset(slot)
		if slot in ["arm","wrist","forearm"] and not masks_visible:
			continue
		if slot=="wrist":
			for side in 2:
				var mask: Dictionary = active_arms[side]
				if overrides_arm(side) and mask.arm!=2:
					_draw_fitted_arm(mask,side,Color.WHITE,body)
		if slot=="hands":
			if not hands_visible:
				continue
			var wrists := arms_for(parts,"wrists")
			if grip or wrists!=[{},{}] or active_arms[0].get("hand",0) or active_arms[1].get("hand",0):
				var color := Color.WHITE
				for side in 2:
					var mode: int = active_arms[side].get("hand",0)
					if mode==2:
						continue
					if not wrists[side].is_empty():
						var source: Texture2D = HANDS if mode==1 else parts.hands.layer
						if grip and side == 1:
							source = BAG_HANDS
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
					if grip and side == 1:
						layer = BAG_HANDS
					if layer.get_width()>side*470:
						draw_texture_rect_region(layer,hand_rect,hand_rect,color)
				continue
		var before: Texture2D = old[slot].get("layer")
		var after: Texture2D = parts[slot].get("layer")
		if before and before != after:
			_draw_layer(before, layer_offset(slot, before), 1.0 - blend, old[slot])
		if after:
			_draw_layer(after, layer_offset(slot, after), 1.0 if before == after else blend, parts[slot])

func overrides_arm(side: int) -> bool:
	var a: Dictionary = active_arms[side]
	return a.get("mode",0)!=0 or a.get("arm",0)!=0


static var bronze_skin: ImageTexture
static var rounded_skin: ImageTexture


func _rounded_skin() -> ImageTexture:
	if rounded_skin != null:
		return rounded_skin
	var skin := BASE.get_image()
	var patch := Image.create_empty(390, 149, false, Image.FORMAT_RGBA8)
	for x in range(273, 663):
		# Two arcs meet at the existing crease, offset by the torso turn.
		var radius := 108.0 if x < 490 else 86.0
		var u := absf(x - 490.0) / radius - 1.0
		var arc := sqrt(maxf(0.0, 1.0 - u * u))
		var edge := lerpf(461.0 if u < 0.0 else 420.0, 513.0, arc)
		for y in range(367, 516):
			var depth := edge - y
			if depth <= 0.0:
				break
			var source_y := remap(y, 367, edge, 367, 400)
			var row := floori(source_y)
			var color := skin.get_pixel(x, row).lerp(skin.get_pixel(x, row + 1), source_y - row)
			var shade := 1.0 - smoothstep(0.0, 44.0, depth)
			color = color.lerp(Color("793726"), 0.36 * shade)
			color.a *= smoothstep(0.0, 4.0, depth) * smoothstep(0, 9, mini(x - 273, 662 - x))
			patch.set_pixel(x - 273, y - 367, color)
	rounded_skin = ImageTexture.create_from_image(patch)
	return rounded_skin


func _draw_bronze_skin(tint: Color) -> void:
	# Blend into the abdomen along the curved lower edges of the bust.
	if bronze_skin == null:
		var skin := BASE.get_image()
		var patch := Image.create_empty(160, 140, false, Image.FORMAT_RGBA8)
		for x in range(410, 570):
			var distance := absf(x - 490.0)
			var edge := 451.0 + sqrt(distance * (144.0 - distance))
			for y in range(375, 515):
				var depth := y - edge
				var source_y := remap(y, 367, 506, 367, 400)
				var row := floori(source_y)
				var chest := skin.get_pixel(x, row).lerp(skin.get_pixel(x, row + 1), source_y - row)
				var belly := skin.get_pixel(x, 578)
				var color := chest.lerp(belly, smoothstep(-5.0, 4.0, depth))
				var shade := smoothstep(-35.0, 0.0, depth) * (1.0 - smoothstep(0.0, 24.0, depth))
				color = color.lerp(Color("793726"), 0.39 * shade)
				color.a = smoothstep(402, 438, y) * (1.0 - smoothstep(65, 80, distance))
				patch.set_pixel(x - 410, y - 375, color)
		bronze_skin = ImageTexture.create_from_image(patch)
	draw_texture(bronze_skin, Vector2(410, 375), tint)


func _draw_under_top(id: String, opacity: float) -> void:
	if id in ["", "stage-bib", "stage-net"] or opacity <= 0.0:
		return
	var tint := Color(1, 1, 1, opacity)
	var rounded := id not in ["black-satin-top", "sand-beach", "backstage-bikini-top"]
	var seam := 449.0 if rounded else 445.0
	if id == "sand-beach":
		seam = 465.0
	elif id == "backstage-bikini-top":
		seam = 506.0
	var uv := PackedVector2Array()
	if not rounded:
		var chest := PackedVector2Array([Vector2(273, 367), Vector2(662, 367),
				Vector2(662, 440), Vector2(632, seam), Vector2(291, seam), Vector2(273, 440)])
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
		if id == "backstage-bikini-top":
			_draw_bronze_skin(tint)
	if rounded:
		draw_texture(_rounded_skin(), Vector2(273, 367), tint)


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


static var bronze_hips: ImageTexture


func _draw_bronze_hips(offset: Vector2, tint: Color) -> void:
	# Continue the thigh shading up to the ties, following the original silhouette.
	if bronze_hips == null:
		var skin := BASE.get_image()
		var patch := Image.create_empty(500, 100, false, Image.FORMAT_RGBA8)
		patch.fill(Color.TRANSPARENT)
		for y in range(715, 815):
			var edge := 205
			while edge < 250 and skin.get_pixel(edge, y).a < 0.5:
				edge += 1
			var weight := smoothstep(715, 728, y) * (1.0 - smoothstep(787, 815, y))
			for x in range(edge, 316):
				var sample_x := 207.0 + x - edge + skin.get_pixel(edge, y).a - 0.75
				var column := floori(sample_x)
				var color := skin.get_pixel(column, 823).lerp(skin.get_pixel(column + 1, 823), sample_x - column)
				color.a = skin.get_pixel(x, y).a * weight * (1.0 - smoothstep(297, 316, x))
				patch.set_pixel(x - 205, y - 715, color)
			for x in range(651, 694):
				var color := skin.get_pixel(x, 786)
				color.a = weight * smoothstep(730, 741, y) * (1.0 - smoothstep(763, 776, y))
				patch.set_pixel(x - 205, y - 715, color)
		bronze_hips = ImageTexture.create_from_image(patch)
	draw_texture(bronze_hips, offset + Vector2(205, 715), tint)


static var brow_masks := {}

func _brow_patch(source: Texture2D) -> Texture2D:
	if brow_masks.has(source):
		return brow_masks[source]
	var pixels := source.get_image()
	if pixels.is_compressed() and pixels.decompress() != OK:
		return source
	pixels.convert(Image.FORMAT_RGBA8)
	# Trace each brow separately in canvas coordinates, away from the hairline.
	var offset := Vector2i(380, 104) if source == CLEAN_BROWS else Vector2i(300, 0)
	var bounds := pixels.get_used_rect()
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var px := x + offset.x
			var left := px < 452
			var u := (px - 414.0) / 26.0 if left else (px - 490.0) / 26.0
			var arch := 121.0 + 6.0 * u * u if left else 117.0 + 7.0 * u * u - 3.0 * u
			var dy := absf(y + offset.y - arch)
			var color := pixels.get_pixel(x, y)
			var coverage := (1.0 - smoothstep(0.83, 1.09, absf(u))) * (1.0 - smoothstep(5.0, 10.0, dy))
			if source == CLEAN_BROWS:
				# Cover the low inner tips without widening the selectable brows.
				var tip := Vector2(429, 129) if left else Vector2(465, 126)
				var delta := (Vector2(px, y + offset.y) - tip) / Vector2(14, 7)
				coverage = maxf(coverage, 1.0 - smoothstep(0.63, 1.0, delta.length()))
			color.a *= coverage
			color.a *= smoothstep(0.0, 4.0, mini(y - bounds.position.y, bounds.end.y - 1 - y))
			pixels.set_pixel(x, y, color)
	brow_masks[source] = ImageTexture.create_from_image(pixels)
	return brow_masks[source]

const EyeLooks := preload("eye_looks.gd")
var _eye_looks := {}


var _lip_meshes := {}

func _lip_mesh(id: String) -> ArrayMesh:
	if _lip_meshes.has(id):
		return _lip_meshes[id]
	# Source landmarks in makeup coordinates. Ignore glitter and ornaments outside the lip.
	var rim := [207,201,196,194,196,194,195,198,203,205]
	var seam := [209,208.5,207,206.5,206.8,206,205.8,206.5,207,207]
	var lower := [211,216,220,221,222,221,220,217,212,209]
	match id:
		"lips02": rim = [207,200,196,194,196,194,194,197,202,205]
		"lips03","lips04","lips09","lips10":
			rim = [207,201,196,194,195.5,194,194.5,197.5,202.5,205]
			seam = [209,208.5,207,206,206.5,205.8,205.7,206.3,207,207]
			lower = [210,215,218.5,220,220.5,220.5,219,216,211,208]
		"lips05","lips06":
			rim = [205,200,197,195,196,195,195.5,197.5,201,203]
			seam = [208,207.5,206.3,205.8,206,205.5,205.2,205.8,206,205.5]
			lower = [210,216,219,220,221,221,220,217,212,208]
		"lips07","lips08":
			rim = [206,199.5,195,193,194.5,193,194,197,202,205]
			seam = [209,208.5,206.5,206,206,205,205,206,207,207]
		"lips11","lips12","lips13":
			rim = [206,199,195,193.5,195,193.5,194,196,201,204]
			seam = [210,209,207.5,206.5,207,206.5,205.8,206.5,207.5,208]
		"lips14","lips15","lips16","lips18","lips19","lips22":
			rim = [205,199,195,194,196,194,194,197,202,204]
			seam = [209,209,207.8,207,207.5,207,206.5,207,207.5,207.5]
		"lips20":
			rim = [204,198,192,190.5,192,190.5,192,196,200,202]
			seam = [206,205,204,203.5,204,203.5,203.5,204,204,204]
			lower = [209,215,218,219,220,219,218,215,210,207]
		"lips21":
			rim = [206,201,196,195,197,195,194,197,202,203]
			seam = [209,208.5,207.5,206.5,206.5,206.5,205.8,206.5,206.5,206]
			lower = [210,215,218.5,219.5,220.5,220.5,219,216,211,208]
	# Columns on Igor's portrait, from the left corner through Cupid's bow.
	var xs := [130,136,142,147,153,159,165,171,177,180]
	# Follow the raised lip border above the pigment, tapering to the fixed corners.
	var upper := [205.3,199.1,194.1,192.0,193.1,191.3,192.7,195.5,200.0,202.5]
	var crease := [206.4,206.5,205.5,205.1,204.9,204.6,204.5,204.7,204,203.3]
	var bottom := [207.6,214,217.2,218.5,219,218.6,217.2,214.2,208,204.6]
	var crop := Rect2(65,55,180,210) if id == "lips20" else Rect2(0,0,320,360)
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	for k in range(-2, xs.size() + 2):
		var j := clampi(k, 0, xs.size() - 1)
		var x: float = xs[j]
		var start := points.size()
		var source := [crop.position.y, rim[j], seam[j], lower[j], crop.end.y]
		var dest := [crop.position.y, upper[j], crease[j], bottom[j], crop.end.y]
		# Translate decorations beyond the corners without flattening their height.
		if k < 0 or k >= xs.size():
			x = 126 if k < 0 else 184
			if k == -2 or k == xs.size() + 1:
				x = crop.position.x if k < 0 else crop.end.x
			var dy: float = crease[j] - seam[j]
			dest[1] = rim[j] + dy
			dest[3] = lower[j] + dy
		var dst_x := x
		if id not in ["lips15","lips16","lips18","lips20"]:
			if k == -1 or k == xs.size():
				dst_x = 129 if k == -1 else 181
				dest[1] = upper[j]
				dest[3] = bottom[j]
		for row in source.size():
			points.append(Vector2(dst_x, dest[row]))
			uv.append((Vector2(x, source[row]) - crop.position) / crop.size)
		if start > 0:
			for i in range(start, start + 4):
				indices.append_array(PackedInt32Array([i-5,i,i+1,i-5,i+1,i-4]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_lip_meshes[id] = mesh
	return mesh

func _draw_layer(texture: Texture2D, offset: Vector2, opacity: float, item: Dictionary) -> void:
	var tint := Color(1, 1, 1, opacity)
	if item.get("garment_id", "") == "orange-season-pants":
		tint = Color(1, 0.88, 0.68, opacity)
	if item.get("robe_cuffs", false):
		# Follow the inner edges of the rolled sleeves.
		_draw_arm_cut(texture, PackedVector2Array([
			Vector2(150, 676), Vector2(165, 652), Vector2(193, 627),
			Vector2(227, 604), Vector2(264, 587), Vector2(292, 583),
			Vector2(460, 583), Vector2(460, 780), Vector2(150, 780)]), tint)
		_draw_arm_cut(texture, PackedVector2Array([
			Vector2(580, 777), Vector2(695, 757), Vector2(759, 757),
			Vector2(805, 764), Vector2(900, 761), Vector2(900, 1050),
			Vector2(580, 1050)]), tint)
		return
	if texture == CLEAN_BROWS or item.get("fit_id", "") == "brows01":
		draw_texture(_brow_patch(texture), offset, tint)
		return
	if item.get("garment_id", "") == "backstage-bikini-bottom":
		_draw_bronze_hips(offset, tint)
	# All shades share the portrait contour, including the 4x ink overlay.
	var lip_id: String = item.get("fit_id", "")
	if lip_id.begins_with("lips") and lip_id not in ["lips12", "lips17"] and draft.get("id") != lip_id:
		draw_mesh(_lip_mesh(lip_id), texture, Transform2D(0.0, offset), tint)
		return
	if item.get("face_paint", false):
		draw_texture_rect(texture, Rect2(365, 55, 180, 210), false, tint)
		return
	if item.get("category") == "eyes" and texture.resource_path.get_file().begins_with("eyes"):
		var look := texture.resource_path.get_file().get_basename()
		if not _eye_looks.has(look):
			if look in EyeLooks.COLORS:
				_eye_looks[look] = EyeLooks.create(look)
			else:
				var portrait: Texture2D = load("res://wardrobe/beauty/portrait/" + look + ".png")
				_eye_looks[look] = ImageTexture.create_from_image(EyeLooks.EyeFit.fit(portrait.get_image(), look))
		draw_texture_rect(_eye_looks[look], Rect2(offset + Vector2(50, 80), Vector2(200, 120)), false, tint)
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
	if item.has("fit_id") and not item.has("fit"):
		var id: String = item.fit_id
		var d := settings(id)
		if not d.is_empty() and (d.has("cuts") or not d.delta.is_empty() or FitData.transform(d)!=Transform2D.IDENTITY):
			var base: ArrayMesh = null if id in DIRECT_LAYERS else GarmentFit.original(id,texture,not d.delta.is_empty())
			if fitted.draw(self,id,texture,tint,d,base,false,offset):
				if id=="silver-disco":
					fitted.draw(self,id,GarmentFit.SILVER_CARD,tint,d,GarmentFit.silver_panel,true)
				return
	if texture == ARM or (texture == FOREARM and (overrides_arm(0) or overrides_arm(1))):
		for side in 2:
			if overrides_arm(side):
				continue
			# The upper left of ARM contains a detached lock of hair over the armpit.
			var start_y := 490 if texture == ARM and side == 0 else 0
			var r := Rect2(side * 470, start_y, 470 - side, CANVAS.y - start_y)
			draw_texture_rect_region(texture, r, r, tint)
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
	var fit: Dictionary = item.get("fit", {})
	if fit.is_empty():
		draw_texture(texture, offset, tint)
		return
	var render := _shoe_renderer(item.fit_id)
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
		_draw_shoe_piece(texture, tint, fit, side, fit.edge, render)
		if fit.has("strap"):
			_draw_shoe_piece(texture, tint, fit, side, fit.strap, render)


func _draw_shoe_piece(texture: Texture2D, tint: Color, fit: Dictionary, side: int, edge: Array, render: Callable) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in range(0, edge.size(), 2):
		var source := Vector2(edge[i], edge[i + 1])
		var pos := source
		pos.x = 281.0 + (source.x - 281.0) * fit.width
		# Keep the Oxford collar anchored and bring the toe under the foot.
		pos.x += 16.0 * clampf(inverse_lerp(1540, 1665, source.y), 0.0, 1.0)
		if side == 1:
			source.x = fit.axis - source.x
			pos.x = fit.axis - pos.x
		pos.x += fit.shift[side]
		points.append(pos)
		uv.append(source / CANVAS)
	if render.is_valid():
		render.call(points,uv,texture,tint)
	else:
		draw_colored_polygon(points, tint, uv, texture)


func _shoe_renderer(id: String) -> Callable:
	var d := settings(id)
	if d.is_empty() or (not d.has("cuts") and d.delta.is_empty() and FitData.transform(d)==Transform2D.IDENTITY):
		return Callable()
	# Keep the skin between the back and front pieces in body coordinates.
	var counter := [0]
	return func(points,uv,texture,tint):
		var key := id+"@"+str(counter[0])
		counter[0]+=1
		fitted.draw_piece(self,key,texture,tint,d,points,uv)


func _parts(ids: Array) -> Dictionary:
	var parts := {"hair": {}, "feet": {}, "top": {}, "bottom": {}, "bag": {}, "jewelry": {}, "arm": {}, "outerwear": {}}
	for slot in Catalog.ACCESSORY_SLOTS:
		parts[slot] = {}
	parts.handwear = {}
	parts.earmuffs = {}
	for id in ids:
		var item: Dictionary = Catalog.ITEMS[id]
		if id in outfit_layers:
			item = item.duplicate()
			item.layer = outfit_layers[id]
			if id in Catalog.CLOTHING:
				item.garment_id = id
		else:
			item=item.duplicate()
		item.fit_id=id
		if "hair" in item.slots and item.get("layer"):
			item.layer = _soften_hair(item.layer)
		for slot in item.slots:
			if slot == "gloves":
				parts.handwear = item
				if id == "collection-gloves" and "outerwear-spa-robe" in ids:
					item.robe_cuffs = true
			elif id == "painted-earmuffs":
				parts.earmuffs = item
			else:
				parts[slot] = item
		if FITS.has(id):
			parts.feet = item.duplicate()
			parts.feet.fit = FITS[id]
	if "brows01" in ids:
		parts.brows = {"layer": FaceTone.natural_brows(FACE_DETAIL), "face_paint": true}
	elif "brows10" in ids:
		parts.erase("brows")
	if parts.has("tone"):
		parts.tone = parts.tone.duplicate()
		var tone_id: String = parts.tone.layer.resource_path.get_file().get_basename()
		if tone_id == "tone06":
			parts.tone.face_paint = true
			parts.tone.layer = preload("freckles.gd").texture(false)
		elif tone_id == "tone07":
			parts.tone.face_paint = true
			parts.tone.layer = FaceTone.golden_relief(false)
		elif tone_id in ["tone04", "tone05"]:
			parts.tone.face_paint = true
			parts.tone.layer = FaceTone.portrait_tone(tone_id)
		elif tone_id in ["tone01", "tone02", "tone03"]:
			parts.tone.face_paint = true
			parts.tone.layer = FaceTone.porcelain(tone_id, BASE, FACE_DETAIL, true)
		else:
			parts.tone.layer = FaceTone.layer(tone_id, parts.tone.layer, BASE, CLEAN_BROWS, true)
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
			if id == "orange-season-top":
				parts.wrist = {"layer": BASE, "wrist_start": 535}
			elif id in ["pink-dress", "velvet-slit", "olive-sundress", "riviera-blue-rose"]:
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
	return parts
