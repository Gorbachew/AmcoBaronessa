extends RefCounted

const TABS := ["Одежда", "Причёски", "Макияж", "Сумочки", "Украшения", "Обувь"]
# Keys are stable profile IDs. A dress occupies both clothing slots.
const BEAUTY := {"tone": "Тон", "brows": "Брови", "eyes": "Макияж глаз", "lips": "Помады", "special": "Грим"}
const SHADES := {
	"tone": ["Фарфоровая полумаска", "Тающий тон", "Театральное сердце", "Бархат и розы", "Матовая вуаль", "Веснушки", "Золотой рельеф", "С мороза", "Лёгкое сияние"],
	"brows": ["Натуральные", "Соболиные", "Ниточки", "Ламинирование", "Стерва", "Кукольные", "Обесцвеченные", "Графичные", "Брежневские", "Без бровей"],
	"eyes": ["Манго и лайм", "Северное сияние", "Закат на Бали", "Радужная призма", "Дымчатый бархат", "Розовая искра", "Чёрное золото", "Взгляд пантеры", "Ледяная лагуна", "Розовое шампанское", "Затмение", "Карамель", "Шипы", "Гранат", "Мандарин", "Клякса"],
	"eyeliner": ["Кобальт", "Красная дорожка", "Изумруд", "Аметист", "Барби", "Жидкое золото", "Лунное серебро", "Классика", "Первый снег"],
	"lips": ["Малиновый шёлк", "Чёрный лак", "Терракота", "Коралловый поцелуй", "Пыльная роза", "Абрикосовый мусс", "Вишнёвое вино", "Розовая глазурь", "Алый бархат", "Сливовый блеск", "Красная дорожка", "Звёздная пыль", "Какао с молоком", "Зацелованные губы", "Затмение", "Карамель", "Шипы", "Гранат", "Мандарин", "Клякса"],
	"special": ["Сусальное золото", "Лунное серебро", "Самоцветы", "Звёздная пыль", "Гербарий", "Жемчужная россыпь", "Хрустальные стрелки", "Он не перезвонил", "После свидания", "Баронесса де Синяк"],
}
const JEWELRY_PREVIEWS := [
	"Витая цепь", "Серьги с ониксом", "Кошачий глаз", "Золотая монета",
	"Рубиновый бант", "Серьги-доллары", "Золотой медальон", "Кристальный сад",
	"Изумрудное колье", "Коралловый браслет", "Солнечные подвески", "Красный коралл",
	"Двойной браслет", "Морские подвески", "Жемчужная нить", "Малахитовые бусы",
	"Гранатовые бусы", "Крупный жемчуг", "Алые бусы", "Чёрные капли",
	"Цепь с кольцом", "Сапфировое колье", "Сапфировые серьги",
	"Цветочный кокошник", "Кокошник с подвесками", "Жемчужный кокошник", "Овальные очки",
	"Золотые диски", "Серьги-шандельеры", "Мятое серебро", "Золотые кольца",
	"Серебряные капли", "Серебряный перстень", "Персиковые капли", "Розовый риф",
	"Жемчуг с рубинами", "Набор из пяти золотых колец", "Набор из шести серебряных колец",
	"Зелёный агат", "Бордовый клевер", "Шесть золотых браслетов",
	"Чёрный глянец", "Розовые авиаторы", "Дымка в золоте", "Небо в гранях",
	"Янтарная кошка", "Круглые очки «Эспрессо»", "Розовая пантера", "Неоновый визор",
]
const BAG_PREVIEWS := [
	"Розовое сердце", "Чёрная с платком", "Карамельная замша", "Слоновая кость",
	"Плетёная с медальоном", "Фуксия", "Лазурь", "Тауп",
	"Чёрная с замочком", "Белая мини", "Алый клатч", "Сиреневая",
	"Фисташка", "Апельсин", "Изумруд", "Черника со сливками", "Клатч с самоцветами",
	"Лавандовый мех", "Курочка", "Жемчужная", "Шоппер с Кридом",
	"Апельсиновый лёд", "Серебряный атлас", "Золотая сетка",
	"Золотой узел", "Шампань", "Бирюзовый бархат",
	"Белые перья", "Вязаная слива", "Ромашковый луг",
]
const SHOE_PREVIEWS := {
	"shoes01": "Алые лодочки", "shoes02": "Бежевые с ремешком",
	"shoes03": "Белая платформа", "shoes04": "Бежевые лодочки",
	"shoes05": "Синие с лентами", "shoes06": "Апельсиновые босоножки",
	"shoes07": "Коричневые туфли", "shoes08": "Балетки «Зебра»",
	"shoes10": "Крокодилы", "shoes11": "Чёрные шпильки",
	"shoes12": "Золотые босоножки", "shoes13": "Серебряные туфли",
	"cinderella": "Туфли Золушки",
	"shoes16": "Чёрные берцы", "shoes17": "Белые кроссовки",
	"shoes18": "Кроссовки в полоску", "shoes19": "Шоколадные ботфорты",
	"shoes20": "Рыжие ботфорты", "shoes21": "Туфли с ремешками",
	"shoes22": "Змеиный принт", "shoes23": "Пудровая танкетка",
	"shoes24": "Лаймовые мюли", "shoes25": "Изумрудные слингбэки",
	"shoes26": "Розовая платформа", "shoes27": "Банты и жемчуг",
	"shoes28": "Леопардовые лодочки",
}
const PREVIEWS := {
	"pink-dress": "Розовое платье",
	"black-satin-top": "Атласный топ · чёрный",
	"black-satin-skirt": "Атласная юбка",
	"cocoa-sweatshirt": "Свитшот «Какао»",
	"cocoa-joggers": "Джоггеры «Какао»",
	"ivory-dress": "Платье айвори",
	"medical-coat": "Медицинский халат",
	"pearl-suit-blazer": "Жакет с жемчугом",
	"pearl-suit-trousers": "Чёрные брюки",
	"taupe-dress": "Платье с рюшами",
	"uniform-suit": "Военная форма",
	"white-empire-dress": "Белое платье ампир",
	"black-blazer-white-top": "Жакет с белым топом",
	"black-mini": "Чёрная мини-юбка",
	"black-velvet": "Чёрный бархат",
	"silver-disco": "Серебро диско",
	"emerald-dress": "Изумрудное платье",
	"tangerine-dress": "Платье «Мандариновое облако»",
	"coral-tulle-skirt": "Коралловая юбка из фатина",
	"white-tank": "Белая майка",
	"orange-knit-top": "Оранжевый вязаный кроп-топ",
	"terracotta-lace": "Ажурный топ «Терракота»",
	"lolita-heart": "Платье «Зефирное сердце»",
	"striped-denim": "Чёрная джинсовка с лампасами",
	"champagne-shirt": "Атласная рубашка «Шампань»",
	"leopard-tee": "Леопардовая футболка",
	"teal-kaftan": "Кафтан «Морская глубина»",
	"velvet-slit": "Бархатное мини с разрезом",
	"check-tweed": "Твидовый жакет в клетку",
	"olive-sundress": "Оливковый сарафан в цветочек",
	"fuchsia-gown": "Бальное платье «Фуксия»",
	"sand-beach": "Купальник с сетчатой туникой",
	"peach-robe": "Персиковый халат с сорочкой",
	"beige-knot": "Бежевый топ на завязках",
	"denim-pleats": "Белая юбка с джинсовой кокеткой",
	"sand-bows": "Песочный топ с тремя бантами",
	"denim-cami": "Джинсовый топ на бретелях",
	"cross-sleeves": "Топ с перекрёстными бретелями и рукавами",
	"pink-cami": "Нежно-розовая атласная майка",
	"plaid-shirt": "Чёрно-белая рубашка в клетку",
	"ivory-pearls": "Жакет «Жемчужная россыпь»",
	"silver-shoulder": "Серебряный топ на одно плечо",
	"gold-halter": "Топ «Золотая сетка»",
}
const BASIC := {
	"clutch": {"title": "Пудровый клатч", "tab": 3, "slots": ["bag"], "tags": ["bag"],
		"icon": preload("clutch.svg"), "layer": preload("clutch.svg")},
	"onyx": {"title": "Колье с ониксом", "tab": 4, "slots": ["jewelry"], "tags": [],
		"icon": preload("onyx.png"), "region": Rect2(330, 230, 255, 145), "layer": preload("onyx.png")},
	"bag": {"title": "Сумка", "tab": 3, "slots": ["bag"], "tags": ["bag"], "gift": true,
		"icon": preload("bag.svg"), "layer": preload("bag.svg")},
	"gold": {"title": "Золотое украшение", "tab": 4, "slots": ["jewelry"], "tags": ["elegant"], "gift": true,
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
const LOOK_PREVIEWS := {
	0: {
		"look-a41d": "Кружевное бюстье",
		"look-baseball-jersey": "Бейсбольная рубашка",
		"look-black-top": "Чёрный лонгслив",
		"look-bloom": "Худи с вышивкой",
		"look-cable": "Свитер с косами",
		"look-charcoal-tee": "Графитовая футболка",
		"look-cocoa-crop": "Топ «Шоколад»",
		"look-eagle-tee": "Орёл и бахрома",
		"look-mint": "Мятная блузка",
		"look-mona": "Мона Лиза",
		"look-pink-leopard": "Розовый леопард",
		"look-rhinestone-top": "Топ со стразами",
		"look-rock": "Рок-худи",
		"look-stripes": "Голубая полоска",
		"look-track-shirt": "Рубашка с лампасами",
		"look-white-tee": "Белая футболка",
		"look-zip-knit": "Шоколадное поло",
		"look-denim-shorts": "Джинсовые бермуды",
		"look-plaid-skirt": "Юбка в клетку",
		"look-shorts": "Спортивные шорты",
		"look-tights": "Чёрные колготки",
		"look-tutu": "Пачка с цепочками",
		"look-corset": "Корсетное мини",
		"look-beach": "Пляжная накидка",
		"look-biker-jacket": "Косуха",
		"look-black-hoodie": "Толстовка на молнии",
		"look-cardigan": "Кремовый кардиган",
		"look-leather": "Кожаная куртка",
		"look-shearling": "Куртка-авиатор",
		"look-spa-robe": "Махровый халат",
	},
	1: {
		"look-3b84": "Влажные волны",
		"look-chestnut-clips": "Каштан с заколками",
		"look-curl": "Медовые локоны",
		"look-emo": "Алые пряди",
		"look-lob": "Каре с омбре",
		"look-volume": "Пышное омбре",
		"look-waves": "Хвост набок",
	},
	3: {
		"look-bag": "Сумка-багет",
		"look-bear": "Розовый мишка",
		"look-cognac-scarf-bag": "Коньячная с платком",
		"look-monogram-bag": "Мини-саквояж",
		"look-orange-scarf-bag": "Апельсин с платком",
		"look-quilted-bag": "Стёганая на цепочке",
		"look-raffia": "Шоппер с бахромой",
	},
	4: {
		"look-backward-cap": "Кепка назад",
		"look-bandana": "Голубая бандана",
		"look-braid": "Кольцо-коса",
		"look-cascade": "Золотой каскад",
		"look-clover": "Браслет с клевером",
		"look-dog-tag": "Двойная цепь с жетоном",
		"look-flowers": "Серьги-цветы",
		"look-gloves": "Кожаные перчатки",
		"look-headband": "Шёлковый ободок",
		"look-hoops": "Дутые серьги",
		"look-mitts": "Полосатые митенки",
		"look-onyx": "Чёрный клевер",
		"look-rectangle-shades": "Узкие очки",
		"look-shield-shades": "Чёрный визор",
		"look-silver-buckle": "Ремень с пряжкой",
		"look-tassels": "Серьги-кисти",
		"look-triangle-pendant": "Треугольный кулон",
	},
	5: {
		"look-boots": "Замшевые угги",
		"look-green-sneakers": "Зелёные кроссовки",
		"look-sun-sneakers": "Кеды с солнцем",
		"look-western-boots": "Казаки",
	},
}

static var ITEMS: Dictionary = _build_items()


static func _build_items() -> Dictionary:
	var items := BASIC.duplicate()
	for id in PREVIEWS:
		items[id] = {"title": PREVIEWS[id], "tab": 0,
			"icon": load("res://wardrobe/icons/%s.png" % id), "preview": true}
	for id in SHOE_PREVIEWS:
		items[id] = {"title": SHOE_PREVIEWS[id], "tab": 5,
			"icon": load("res://wardrobe/icons/%s.png" % id), "preview": true}
	for i in JEWELRY_PREVIEWS.size():
		var id := "jewel%02d" % (i + 1)
		items[id] = {"title": JEWELRY_PREVIEWS[i], "tab": 4, "preview": true,
			"icon": load("res://wardrobe/icons/%s.png" % id)}
	for i in BAG_PREVIEWS.size():
		var id := "bag%02d" % (i + 1)
		items[id] = {"title": BAG_PREVIEWS[i], "tab": 3, "preview": true,
			"icon": load("res://wardrobe/icons/%s.png" % id)}
	for number in range(1, 21):
		var id := "hair%02d" % number
		items[id] = {"title": "Причёска №%02d" % number, "tab": 1, "preview": true,
			"icon": load("res://wardrobe/icons/%s.png" % id)}
	for slot in SHADES:
		for i in SHADES[slot].size():
			var id := "%s%02d" % [slot, i + 1]
			var path := "res://wardrobe/beauty/" + id
			items[id] = {"title": SHADES[slot][i], "tab": 2, "slots": [slot], "tags": [],
				"category": "eyes" if slot == "eyeliner" else slot,
				"icon": load(path + "-card.png"), "layer": load(path + ".png")}
	for tab in LOOK_PREVIEWS:
		for id in LOOK_PREVIEWS[tab]:
			items[id] = {"title": LOOK_PREVIEWS[tab][id], "tab": tab, "preview": true,
				"icon": load("res://wardrobe/icons/%s.png" % id)}
	return items


static func available(id: String, gifts: Array) -> bool:
	return not ITEMS[id].get("gift", false) or id in gifts


static func equip(current: Array, id: String) -> Array:
	if ITEMS[id].get("preview", false):
		return current.duplicate()
	if ITEMS[id].tab in [2, 3, 4] and id in current:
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
