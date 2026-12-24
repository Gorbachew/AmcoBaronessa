extends Control

const Catalog := preload("catalog.gd")
const CANVAS := Vector2(939, 1675)
const BASE := preload("01-base.png")
const ARM := preload("03b-arm.png")
const HANDS := preload("05-hands.png")
const LOCKS := preload("06-locks.png")
var outfit := Catalog.HOME.duplicate()


func wear(ids: Array) -> void:
	outfit = Catalog.restore(ids)
	queue_redraw()


func _draw() -> void:
	var factor := minf(size.x / CANVAS.x, size.y / CANVAS.y)
	draw_set_transform((size - CANVAS * factor) / 2, 0, Vector2.ONE * factor)
	var parts := {}
	for id in outfit:
		var item: Dictionary = Catalog.ITEMS[id]
		for slot in item.slots:
			parts[slot] = item
	# Closed shoes replace the toes. Keep every layer at its original origin.
	var region := Rect2(0, 0, CANVAS.x, parts.feet.get("base_height", CANVAS.y))
	draw_texture_rect_region(BASE, region, region)
	draw_texture(parts.feet.layer, Vector2.ZERO)
	if parts.top != parts.bottom:
		draw_texture(parts.bottom.layer, Vector2.ZERO)
		draw_texture(ARM, Vector2.ZERO)
	draw_texture(parts.top.layer, Vector2.ZERO)
	if parts.has("bag"):
		draw_texture(parts.bag.layer, Vector2(634, 922))
	draw_texture(parts.top.get("hands", HANDS), Vector2.ZERO)
	if parts.has("jewelry"):
		draw_texture(parts.jewelry.layer, Vector2.ZERO)
	draw_texture(LOCKS, Vector2.ZERO)
