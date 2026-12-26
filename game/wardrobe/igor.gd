extends Control

const Catalog := preload("catalog.gd")
const CANVAS := Vector2(939, 1675)
const BASE := preload("01-base.png")
const ARM := preload("03b-arm.png")
const HANDS := preload("05-hands.png")
const LOCKS := preload("06-locks.png")
const CLEAN_BROWS := preload("beauty/clean.png")
var outfit := Catalog.HOME.duplicate()


var previous := []
var blend := 1.0
var change: Tween
var floor_shadow := GradientTexture2D.new()


func _ready() -> void:
	floor_shadow.gradient = Gradient.new()
	floor_shadow.gradient.colors = PackedColorArray([Color("38142380"), Color("38142300")])
	floor_shadow.fill = GradientTexture2D.FILL_RADIAL
	floor_shadow.fill_from = Vector2(0.5, 0.5)
	floor_shadow.fill_to = Vector2(1.0, 0.5)


func wear(ids: Array) -> void:
	previous = outfit
	outfit = Catalog.restore(ids)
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
	var height := lerpf(old.feet.get("base_height", CANVAS.y), parts.feet.get("base_height", CANVAS.y), blend)
	var region := Rect2(0, 0, CANVAS.x, height)
	var floor_y := lerpf(1653.0, 1632.0, inverse_lerp(1565.0, CANVAS.y, height))
	for x in [269, 665]:
		draw_texture_rect(floor_shadow, Rect2(x - 125, floor_y - 32, 250, 64), false)
	draw_texture_rect_region(BASE, region, region)
	for slot in ["clean_brows"] + Catalog.SHADES.keys() + ["feet", "bottom", "arm", "top", "bag", "hands", "jewelry"]:
		var offset := Vector2(634, 922) if slot == "bag" else Vector2.ZERO
		if slot == "clean_brows":
			offset = Vector2(380, 104)
		elif slot in Catalog.SHADES:
			offset = Vector2(300, 0)
		var before: Texture2D = old[slot].get("layer")
		var after: Texture2D = parts[slot].get("layer")
		if before and before != after:
			draw_texture(before, offset, Color(1, 1, 1, 1.0 - blend))
		if after:
			draw_texture(after, offset, Color(1, 1, 1, 1.0 if before == after else blend))
	draw_texture(LOCKS, Vector2.ZERO)


func _parts(ids: Array) -> Dictionary:
	var parts := {"feet": {}, "top": {}, "bottom": {}, "bag": {}, "jewelry": {}, "arm": {}}
	for id in ids:
		var item: Dictionary = Catalog.ITEMS[id]
		for slot in item.slots:
			parts[slot] = item
	parts.clean_brows = {"layer": CLEAN_BROWS} if parts.has("brows") else {}
	for slot in Catalog.SHADES:
		if not parts.has(slot):
			parts[slot] = {}
	if parts.top.has("hands"):
		parts.bottom = {}
	else:
		parts.arm = {"layer": ARM}
	parts.hands = {"layer": parts.top.get("hands", HANDS)}
	return parts
