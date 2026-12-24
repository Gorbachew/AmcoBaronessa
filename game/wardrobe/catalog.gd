extends RefCounted

const TABS := ["Одежда", "Причёски", "Макияж", "Сумочки", "Украшения", "Обувь"]
# Keys are stable profile IDs. A dress occupies both clothing slots.
const ITEMS := {
	"bag": {"title": "Сумка", "tab": 3, "slots": ["bag"], "tags": ["bag"],
		"icon": preload("bag.svg"), "layer": preload("bag.svg")},
	"gold": {"title": "Золотое украшение", "tab": 4, "slots": ["jewelry"], "tags": ["elegant"],
		"icon": preload("gold.png"), "region": Rect2(330, 230, 255, 185), "layer": preload("gold.png")},
	"top": {"title": "Атласный топ", "tab": 0, "slots": ["top"], "tags": ["home", "satin"],
		"icon": preload("icons/top.png"), "layer": preload("04-top.png")},
	"shorts": {"title": "Шорты", "tab": 0, "slots": ["bottom"], "tags": ["home", "satin"],
		"icon": preload("icons/shorts.png"), "layer": preload("03-shorts.png")},
	"dress": {"title": "Платье дивы", "tab": 0, "slots": ["top", "bottom"], "tags": ["glamour"],
		"icon": preload("icons/dress.png"), "layer": preload("dress.png"), "hands": preload("hands.png")},
	"slippers": {"title": "Тапочки", "tab": 5, "slots": ["feet"], "tags": ["home"],
		"icon": preload("icons/slippers.png"), "layer": preload("02-slippers.png")},
	"oxfords": {"title": "Оксфорды", "tab": 5, "slots": ["feet"], "tags": ["classic"],
		"icon": preload("oxfords.png"), "region": Rect2(198, 1490, 545, 185),
		"layer": preload("oxfords.png"), "base_height": 1565},
}
const HOME := ["top", "shorts", "slippers"]


static func equip(current: Array, id: String) -> Array:
	if id in ["gold", "bag"] and id in current:
		var removed := current.duplicate()
		removed.erase(id)
		return removed
	var result := [id]
	var occupied: Array = ITEMS[id].slots.duplicate()
	# Restore the missing half of the pyjamas when taking off a dress.
	for candidate in current + HOME:
		if not ITEMS.has(candidate):
			continue
		var slots: Array = ITEMS[candidate].slots
		if slots.any(func(slot): return slot in occupied):
			continue
		result.append(candidate)
		occupied.append_array(slots)
	return result


static func restore(saved: Variant) -> Array:
	var result := HOME.duplicate()
	if saved is Array:
		for id in saved:
			if id is String and ITEMS.has(id):
				result = equip(result, id)
	return result
