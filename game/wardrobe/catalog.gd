extends RefCounted

const TABS := ["Одежда", "Причёски", "Макияж", "Сумочки", "Украшения", "Обувь"]
# Keys are stable profile IDs. A dress occupies both clothing slots.
const BEAUTY := {"tone": "Тон", "brows": "Брови", "eyes": "Тени", "eyeliner": "Стрелки", "lashes": "Ресницы", "lips": "Помада", "special": "Грим"}
const SHADES := {
	"tone": ["Фарфоровая полумаска", "Тающий тон", "Театральное сердце", "Активный контуринг", "Матовая вуаль", "Веснушки", "Поцелуй солнца", "С мороза", "Лунное свечение", ""],
	"brows": ["Натуральные", "Соболиные", "Ниточки", "Ламинирование", "Стерва", "Кукольные", "Обесцвеченные", "Графичные", "Брежневские", "Без бровей"],
	"eyes": ["Манго и лайм", "Северное сияние", "Закат на Бали", "Радужная призма", "Дымчатый бархат", "Розовая искра", "Чёрное золото", "Взгляд пантеры", "Ледяная лагуна", "Розовое шампанское", "Затмение", "Карамель", "", "Гранат", "Оранжевый — хит сезона", "Клякса", "Солнечные крылья", "Изумрудный смоки"],
	"eyeliner": ["Кобальт", "Красная дорожка", "Изумруд", "Аметист", "Барби", "Жидкое золото", "Лунное серебро", "Классика", "Первый снег"],
	"lips": ["Малиновый шёлк", "Чёрный лак", "Терракота", "Коралловый поцелуй", "Пыльная роза", "Абрикосовый мусс", "Вишнёвое вино", "Розовая глазурь", "Алый бархат", "Сливовый блеск", "Красная дорожка", "Звёздная пыль", "Какао с молоком", "Зацелованные губы", "Затмение", "Карамель", "Шипы", "Гранат", "Мандарин", "Клякса", "Сердечко", "Электрик"],
	"special": ["Сусальное золото", "Лунное серебро", "Самоцветы", "Звёздная пыль", "Гербарий", "Жемчужная россыпь", "Хрустальные стрелки", "Он не перезвонил", "После свидания", "Баронесса де Синяк", "Валентинка", "", "Ледяное кружево", "Рубины", "Шипы"],
	"lashes": ["Лисий эффект", "Лучики", "Натуральные", "Кукольные", "Белоснежные", "Лаймовые"],
}
const ACCESSORY_SLOTS := {
	"earrings": [
		"jewel02", "jewel06", "jewel23", "jewel28",
		"jewel29", "jewel30", "jewel31", "jewel32",
		"jewel34", "painted-crystal-studs", "painted-tassels", "backstage-horseshoes",
		"brunch-flowers", "brunch-ruby-drops", "collection-cross", "dinner-drops",
		"resort-crystals", "resort-studs", "stage-earrings", "look-flowers",
		"look-hoops", "look-onyx", "look-tassels",
	],
	"eyewear": [
		"jewel03", "jewel27", "jewel42", "jewel43",
		"jewel44", "jewel45", "jewel46", "jewel47",
		"jewel48", "jewel49", "painted-lagoon-mask", "collection-clear",
		"collection-visor", "resort-amber", "resort-brown", "look-rectangle-shades",
		"look-shield-shades",
	],
	"headwear": [
		"jewel24", "jewel25", "jewel26", "painted-earmuffs",
		"look-backward-cap", "look-bandana", "look-headband", "pilotka", "nurse-cap",
	],
	"clips": [
		"painted-enamel-clips", "backstage-clip", "brunch-bows", "stage-clips",
	],
	"ring": [
		"jewel33", "jewel37", "jewel38", "jewel39",
		"look-braid",
	],
	"bracelet": [
		"jewel10", "jewel11", "jewel12", "jewel13",
		"jewel14", "jewel36", "jewel40", "jewel41",
		"collection-tennis", "dinner-bow", "resort-clover", "riviera-watch",
		"look-clover",
	],
	"belt": [
		"look-silver-buckle",
	],
	"gloves": [
		"look-gloves", "look-mitts", "collection-gloves",
	],
}

const JEWELRY_TITLES := [
	"Витая цепь", "Серьги с ониксом", "Кошачий глаз", "Золотая монета",
	"Рубиновый бант", "Серьги-доллары", "Золотой медальон", "Кристальный сад",
	"Изумрудное колье", "Коралловый браслет", "Солнечные подвески", "Красный коралл",
	"Двойной браслет", "Морские подвески", "Жемчужная нить", "Малахитовый жемчуг",
	"Гранатовый жемчуг", "Белый жемчуг", "Алый жемчуг", "Чёрные капли",
	"Цепь с кольцом", "Сапфировое колье", "Сапфировые серьги",
	"Цветочный кокошник", "Кокошник с подвесками", "Жемчужный кокошник", "Овальные очки",
	"Золотые диски", "Серьги-шандельеры", "Мятое серебро", "Золотые кольца",
	"Серебряные капли", "Серебряный перстень", "Персиковые капли", "Розовый риф",
	"Жемчуг с рубинами", "Набор из пяти золотых колец", "Набор из шести серебряных колец",
	"Зелёный агат", "Бордовый клевер", "Шесть золотых браслетов",
	"Чёрный глянец", "Розовые авиаторы", "Дымка в золоте", "Небо в гранях",
	"Янтарная кошка", "Круглые очки «Эспрессо»", "Розовая пантера", "Неоновый визор",
]
const BAG_TITLES := [
	"Розовое сердце", "Чёрная с платком", "Карамельная замша", "Слоновая кость",
	"Плетёная с медальоном", "Фуксия", "Лазурь", "Тауп",
	"Достояние графини Эрмесовки", "Белая мини", "Алый клатч", "Сиреневая",
	"Фисташка", "Апельсин", "Изумруд", "Черника со сливками", "Клатч с самоцветами",
	"Лавандовый мех", "Курочка", "Жемчужная", "Шоппер с Кридом",
	"Апельсиновый лёд", "Серебряный атлас", "Золотая сетка",
	"Золотой узел", "Шампань", "Бирюзовый бархат",
	"Белые перья", "Вязаная слива", "Ромашковый луг",
]
# First row below the ankle or calf overlap on each painted layer.
const SHOE_HEIGHTS := {
	"chocolate-pumps": 1601,
	"countess-boots": 1420,
	"gamer-stockings": 1370,
	"painted-champagne-ribbons": 1205,
	"shoes16": 1344, "shoes19": 1074, "shoes20": 1074,
	"milan-western-boots": 1294, "resort-boots": 1344,
}
const HIGH_HEELS := [
	"chocolate-pumps",
	"shoes01", "shoes02", "shoes03", "shoes04", "shoes05", "shoes06",
	"shoes11", "shoes12", "shoes13", "cinderella", "shoes19", "shoes20",
	"shoes22", "shoes25", "shoes26", "shoes27", "painted-champagne-ribbons",
]
const SHOES := {
	"countess-boots": "Достояние графини Эрмесовки",
	"chocolate-pumps": "Шоколадная атмосфера",
	"gamer-stockings": "Милая геймерша",
	"shoes01": "Алые лодочки", "shoes02": "Бежевые с ремешком",
	"shoes03": "Белая платформа", "shoes04": "Бежевые лодочки",
	"shoes05": "Синие с лентами", "shoes06": "Апельсиновые босоножки",
	"shoes07": "Коричневые туфли", "shoes08": "Балетки «Зебра»",
	"shoes10": "Крокодилы", "shoes11": "Чёрные шпильки",
	"shoes12": "Золотые босоножки", "shoes13": "Лунное свечение",
	"cinderella": "Туфли Золушки",
	"shoes16": "Чёрные берцы", "shoes17": "Белые кроссовки",
	"shoes18": "Кроссовки в полоску", "shoes19": "Шоколадные ботфорты",
	"shoes20": "Рыжие ботфорты", "shoes21": "Туфли с ремешками",
	"shoes22": "Змеиный принт", "shoes23": "Пудровая танкетка",
	"shoes24": "Лаймовые мюли", "shoes25": "Изумрудные слингбэки",
	"shoes26": "Розовая платформа", "shoes27": "Банты и жемчуг",
	"shoes28": "Леопардовые лодочки",
	"backstage-red-platform": "Красная платформа",
	"collection-clear-mules": "Прозрачные мюли",
	"collection-gold-mules": "Золотые мюли",
	"collection-loafers": "Лоферы",
	"milan-green-sneakers": "Зелёные кеды",
	"milan-sun-sneakers": "Кеды с солнцем",
	"milan-western-boots": "Ковбойские сапоги",
	"resort-boots": "Угги",
	"painted-champagne-ribbons": "Атласные ленты",
}
const CLOTHING := {
	"orange-season-top": "Оранжевый — хит сезона",
	"orange-season-pants": "Оранжевый — хит сезона",
	"moon-glow-top": "Лунное свечение",
	"chocolate-top": "Шоколадная атмосфера",
	"chocolate-skirt": "Шоколадная атмосфера",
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
	"uniform-suit": "Военный китель",
	"uniform-skirt": "Военная юбка",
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
	"gamer-shirt": "Милая геймерша",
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
	"backstage-bikini-bottom": "Плавки «Бронза»",
	"backstage-bikini-top": "Лиф «Бронза»",
	"backstage-black-shirt": "Чёрная рубашка",
	"backstage-pearls": "Жемчужный корсет",
	"backstage-romance": "Футболка Bad Trip",
	"collection-heart": "Майка с сердцем",
	"collection-mermaid": "Платье со шлейфом",
	"collection-python": "Платье «Питон»",
	"collection-red-tee": "Красная футболка с узлом",
	"collection-shirt": "Белая рубашка",
	"collection-shorts": "Чёрные спортивные шорты",
	"collection-train": "Чёрное платье с воланами",
	"collection-trousers": "Белые брюки",
	"dinner-floral-lace": "Кружевной топ",
	"dinner-lace-up": "Топ на шнуровке",
	"dinner-sky-shirt": "Голубая рубашка",
	"dinner-zip-polo": "Поло на молнии",
	"milan-baseball-jersey": "Бейсбольная футболка",
	"milan-charcoal-tee": "Графитовая футболка",
	"milan-cocoa-crop": "Шоколадный кроп-топ",
	"milan-denim-shorts": "Джинсовые шорты",
	"milan-eagle-tee": "Футболка с орлом",
	"milan-pink-leopard": "Розовая блузка",
	"milan-plaid-skirt": "Юбка в клетку",
	"milan-rhinestone-top": "Топ со стразами",
	"milan-track-shirt": "Спортивная куртка",
	"outerwear-biker-jacket": "Косуха",
	"outerwear-black-hoodie": "Чёрная толстовка",
	"outerwear-blazer": "Чёрный пиджак",
	"outerwear-bomber": "Бомбер",
	"outerwear-crochet": "Ажурная накидка",
	"outerwear-fur": "Зелёная шуба",
	"outerwear-hoodie": "Худи",
	"outerwear-spa-robe": "Банный халат",
	"outerwear-strawberry": "Кардиган с клубникой",
	"resort-bronze": "Бронзовая водолазка",
	"resort-olive": "Оливковая рубашка",
	"resort-stripes": "Рубашка в полоску",
	"resort-swim": "Чёрный купальник",
	"evening-blue": "Синее бархатное платье",
	"evening-cape": "Чёрная мантия",
	"evening-jacket": "Жакет с золотыми пуговицами",
	"evening-skirt": "Чёрная юбка из фатина",
	"stage-blouse": "Блузка с белым воротником",
	"stage-mint": "Мятное платье",
	"stage-net": "Зелёная накидка",
	"stage-raspberry": "Малиновое мини",
	"stage-bib": "Кружевная манишка",
	"painted-folk-embroidery": "Белое платье с вышивкой",
	"painted-khokhloma": "Хохлома",
	"painted-leather-skinny": "Кожаные брюки",
	"painted-indigo-wide": "Широкие джинсы",
	"painted-cabaret": "Кружевное кабаре",
	"painted-camellia": "Камелия",
	"painted-graphite-fur": "Графитовая шубка",
	"painted-noir-pleats": "Чёрная юбка плиссе",
	"painted-washed-wrap": "Джинсовая юбка с запахом",
	"brunch-linen-tie": "Льняная блузка",
	"brunch-ring-bandeau": "Бандо с кольцом",
	"brunch-wrap": "Атласное мини",
	"outerwear-ice-denim": "Джинсовая куртка",
	"riviera-blue-rose": "Голубая роза",
	"look-garnet-ruffles": "Гранатовые воланы",
	"look-gingham": "Блузка в мелкую клетку",
	"look-porcelain": "Голубой атлас с кружевом",
	"look-truffle-polo": "Поло «Трюфель»",
	"look-a41d": "Кружевное бюстье",
	"look-black-top": "Чёрный лонгслив",
	"look-bloom": "Худи с вышивкой",
	"look-cable": "Свитер с косами",
	"look-mint": "Мятная блузка",
	"look-mona": "Мона Лиза",
	"look-rock": "Рок-худи",
	"look-stripes": "Голубая полоска",
	"look-white-tee": "Белая футболка",
	"look-zip-knit": "Шоколадное поло",
	"look-shorts": "Спортивные шорты",
	"look-tutu": "Пачка с цепочками",
	"look-corset": "Корсетное мини",
	"look-beach": "Пляжная накидка",
	"look-cardigan": "Кремовый кардиган",
	"look-leather": "Кожаная куртка",
	"look-shearling": "Куртка-авиатор",
}
const FITTED_SLOTS := {
	"orange-season-top": ["top"],
	"orange-season-pants": ["bottom"],
	"chocolate-top": ["top"],
	"chocolate-skirt": ["bottom"],
	"pink-dress": ["top", "bottom"],
	"black-blazer-white-top": ["top"],
	"black-mini": ["bottom"],
	"black-velvet": ["top", "bottom"],
	"silver-disco": ["top", "bottom"],
	"emerald-dress": ["top", "bottom"],
	"tangerine-dress": ["top", "bottom"],
	"coral-tulle-skirt": ["bottom"],
	"white-tank": ["top"],
	"orange-knit-top": ["top"],
	"moon-glow-top": ["top"],
	"terracotta-lace": ["top"],
	"lolita-heart": ["top", "bottom"],
	"striped-denim": ["top"],
	"champagne-shirt": ["top"],
	"leopard-tee": ["top"],
	"teal-kaftan": ["top", "bottom"],
	"velvet-slit": ["top", "bottom"],
	"gamer-shirt": ["top"],
	"check-tweed": ["outerwear"],
	"olive-sundress": ["top", "bottom"],
	"fuchsia-gown": ["top", "bottom"],
	"sand-beach": ["top", "bottom"],
	"peach-robe": ["top", "bottom"],
	"beige-knot": ["top"],
	"denim-pleats": ["bottom"],
	"sand-bows": ["top"],
	"denim-cami": ["top"],
	"cross-sleeves": ["top"],
	"pink-cami": ["top"],
	"plaid-shirt": ["top"],
	"ivory-pearls": ["top"],
	"silver-shoulder": ["top"],
	"gold-halter": ["top"],
	"backstage-bikini-bottom": ["bottom"],
	"backstage-bikini-top": ["top"],
	"backstage-black-shirt": ["top"],
	"backstage-pearls": ["top"],
	"backstage-romance": ["top"],
	"collection-heart": ["top"],
	"collection-mermaid": ["top", "bottom"],
	"collection-python": ["top", "bottom"],
	"collection-red-tee": ["top"],
	"collection-shirt": ["top"],
	"collection-shorts": ["bottom"],
	"collection-train": ["top", "bottom"],
	"collection-trousers": ["bottom"],
	"dinner-floral-lace": ["top"],
	"dinner-lace-up": ["top"],
	"dinner-sky-shirt": ["top"],
	"dinner-zip-polo": ["top"],
	"milan-baseball-jersey": ["top"],
	"milan-charcoal-tee": ["top"],
	"milan-cocoa-crop": ["top"],
	"milan-denim-shorts": ["bottom"],
	"milan-eagle-tee": ["top"],
	"milan-pink-leopard": ["top"],
	"milan-plaid-skirt": ["bottom"],
	"milan-rhinestone-top": ["top"],
	"milan-track-shirt": ["top"],
	"outerwear-biker-jacket": ["outerwear"],
	"outerwear-black-hoodie": ["outerwear"],
	"outerwear-blazer": ["outerwear"],
	"outerwear-bomber": ["outerwear"],
	"outerwear-crochet": ["outerwear"],
	"outerwear-fur": ["outerwear"],
	"outerwear-hoodie": ["outerwear"],
	"outerwear-spa-robe": ["top", "bottom"],
	"outerwear-strawberry": ["outerwear"],
	"resort-bronze": ["top"],
	"resort-olive": ["top"],
	"resort-stripes": ["top"],
	"resort-swim": ["top", "bottom"],
	"black-satin-top": ["top"],
	"black-satin-skirt": ["bottom"],
	"cocoa-sweatshirt": ["top"],
	"cocoa-joggers": ["bottom"],
	"ivory-dress": ["top", "bottom"],
	"medical-coat": ["top", "bottom"],
	"pearl-suit-blazer": ["top"],
	"pearl-suit-trousers": ["bottom"],
	"taupe-dress": ["top", "bottom"],
	"uniform-suit": ["top"],
	"uniform-skirt": ["bottom"],
	"white-empire-dress": ["top", "bottom"],
	"evening-blue": ["top", "bottom"],
	"evening-cape": ["top", "bottom"],
	"evening-jacket": ["top"],
	"evening-skirt": ["bottom"],
	"stage-blouse": ["top"],
	"stage-mint": ["top", "bottom"],
	"stage-net": ["top"],
	"stage-raspberry": ["top", "bottom"],
	"stage-bib": ["jewelry"],
	"painted-folk-embroidery": ["top", "bottom"],
	"painted-khokhloma": ["top", "bottom"],
	"painted-leather-skinny": ["bottom"],
	"painted-indigo-wide": ["bottom"],
	"painted-cabaret": ["top", "bottom"],
	"painted-camellia": ["top", "bottom"],
	"painted-graphite-fur": ["outerwear"],
	"painted-noir-pleats": ["bottom"],
	"painted-washed-wrap": ["bottom"],
	"brunch-linen-tie": ["top"],
	"brunch-ring-bandeau": ["top"],
	"brunch-wrap": ["top", "bottom"],
	"outerwear-ice-denim": ["outerwear"],
	"riviera-blue-rose": ["top", "bottom"],
	"look-garnet-ruffles": ["top"],
	"look-gingham": ["top"],
	"look-porcelain": ["top"],
	"look-truffle-polo": ["top"],
	"look-a41d": ["top"],
	"look-black-top": ["top"],
	"look-bloom": ["top"],
	"look-cable": ["top"],
	"look-mint": ["top"],
	"look-mona": ["top"],
	"look-rock": ["top"],
	"look-stripes": ["top"],
	"look-white-tee": ["top"],
	"look-zip-knit": ["top"],
	"look-shorts": ["bottom"],
	"look-tutu": ["bottom"],
	"look-corset": ["top", "bottom"],
	"look-beach": ["top", "bottom"],
	"look-cardigan": ["top"],
	"look-leather": ["outerwear"],
	"look-shearling": ["outerwear"],
}
const LAYER_CROPS := {
	"orange-season-top": Rect2(110, 240, 690, 590),
	"orange-season-pants": Rect2(170, 635, 590, 935),
	"moon-glow-top": Rect2(255, 282, 421, 308),
	"uniform-suit": Rect2(65, 231, 739, 589),
	"uniform-skirt": Rect2(164, 558, 568, 663),
	"lolita-heart": Rect2(12, 263, 873, 889),
	"striped-denim": Rect2(62, 254, 743, 577),
	"champagne-shirt": Rect2(62, 254, 748, 580),
	"leopard-tee": Rect2(58, 265, 771, 532),
	"teal-kaftan": Rect2(12, 250, 914, 1345),
}
const BASIC := {
	"clutch": {"title": "Пудровый клатч", "tab": 3, "slots": ["bag"], "tags": ["bag"],
		"icon": preload("powder-clutch.png"), "layer": preload("powder-clutch.png")},
	"onyx": {"title": "Колье с ониксом", "tab": 4, "slots": ["jewelry"], "tags": ["black"],
		"icon": preload("onyx.png"), "region": Rect2(330, 230, 255, 145), "layer": preload("onyx.png")},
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
const HEAD_WRAPS := ["resort-silk", "resort-towel"]
const HAIR_TITLES := [
	"Золотые спирали", "Ретро-боб", "Андеркат", "Пляжные волны", "Чёрный шёлк",
	"Медовый блонд", "Шоколадные волны", "Прямое омбре", "Вишнёвые локоны", "Рваное каре",
	"Короткие кудри", "Косички с бантами", "Холодная волна", "Золотая волна", "Мальвинка",
	"Иссиня-чёрное каре", "Облако кудрей", "Мокрые пряди", "Медный каскад", "Жемчужные волны",
	"Пшеничное омбре",
]

const OTHER_CLOTHING := ACCESSORY_SLOTS.headwear + ACCESSORY_SLOTS.gloves + HEAD_WRAPS + ["gamer-stockings"]
const EXTRA_HAIR := {
	"painted-blue-ombre": "Синее омбре",
	"painted-caramel": "Карамельный каскад",
	"painted-double-braid": "Объёмные косы",
	"painted-lilac": "Лавандовые волны",
	"painted-mullet": "Каштановый маллет",
	"painted-side-curls": "Локоны набок",
	"painted-watermelon": "Арбузное каре",
	"backstage-braids": "Брейды",
	"brunch-waves": "Медовые волны",
	"collection-pony": "Высокий хвост",
	"resort-ombre": "Каре омбре",
	"resort-silk": "Шёлковый платок",
	"resort-towel": "Банный тюрбан",
	"look-3b84": "Влажные волны",
	"look-chestnut-clips": "Каштан с заколками",
	"look-curl": "Медовые локоны",
	"look-emo": "Алые пряди",
	"look-lob": "Каре с омбре",
	"look-volume": "Пышное омбре",
	"look-waves": "Хвост набок",
}
const LOOK_ACCESSORIES := {
	3: {
		"painted-teddy-bag": "Меховой клапан",
		"backstage-checker": "Жёлтая клетка",
		"backstage-duffel": "Красный саквояж",
		"evening-chain": "Сумка на цепочке",
		"evening-clutch": "Чёрный клатч",
		"look-bag": "Сумка-багет",
		"look-bear": "Сумка «Розовый мишка»",
		"look-cognac-scarf-bag": "Коньячная с платком",
		"look-monogram-bag": "Мини-саквояж",
		"look-orange-scarf-bag": "Апельсин с платком",
		"look-quilted-bag": "Стёганая на цепочке",
		"look-raffia": "Шоппер с бахромой",
	},
	4: {
		"painted-crystal-studs": "Хрустальные кольца",
		"painted-earmuffs": "Меховые наушники",
		"painted-enamel-clips": "Эмалевые заколки",
		"painted-lagoon-mask": "Маска «Лагуна»",
		"painted-tassels": "Золотые кисточки",
		"backstage-clip": "Чёрная заколка",
		"backstage-horseshoes": "Серьги-подковы",
		"brunch-bows": "Бантики",
		"brunch-flowers": "Золотые цветы",
		"brunch-ruby-drops": "Рубиновые капли",
		"collection-clear": "Прозрачные очки",
		"collection-cross": "Серьги-кресты",
		"collection-silver-y": "Серебряный сотуар",
		"collection-tag": "Серебряный жетон",
		"collection-tennis": "Бриллиантовая дорожка",
		"collection-visor": "Зеркальный визор",
		"dinner-bow": "Браслет с бантом",
		"dinner-drops": "Хрустальные подвески",
		"evening-necklace": "Цветочное колье",
		"resort-amber": "Янтарные очки",
		"resort-brown": "Кофейные очки",
		"resort-clover": "Браслет с клевером",
		"resort-coins": "Золотые монеты",
		"resort-crystals": "Серьги с кристаллами",
		"resort-studs": "Серьги-клевер",
		"riviera-cross": "Крестик на шнурке",
		"riviera-watch": "Золотые часы",
		"stage-chains": "Тонкие цепочки",
		"stage-clips": "Заколки с камнями",
		"stage-earrings": "Длинные серьги",
		"look-backward-cap": "Кепка назад",
		"pilotka": "Пилотка",
		"nurse-cap": "Медицинская шапочка",
		"stethoscope": "Стетоскоп",
		"look-bandana": "Голубая бандана",
		"look-braid": "Кольцо-коса",
		"look-cascade": "Золотой каскад",
		"look-clover": "Браслет с клевером",
		"look-dog-tag": "Двойная цепь с жетоном",
		"look-flowers": "Серьги-цветы",
		"look-gloves": "Кожаные перчатки",
		"collection-gloves": "Высокие перчатки",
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
		"painted-chestnut-boots": "Замшевые угги",
		"painted-ivory-pumps": "Молочные лодочки",
		"riviera-satin-bows": "Атласные банты",
		"look-boots": "Замшевые угги",
	},
}

static var ITEMS: Dictionary = _build_items()


static func _accessory_item(id: String, title: String) -> Dictionary:
	var slot := "jewelry"
	for kind in ACCESSORY_SLOTS:
		if id in ACCESSORY_SLOTS[kind]:
			slot = kind
			break
	var folder := "clothing" if slot == "gloves" else "jewelry"
	return {"title": title, "tab": 0 if id in OTHER_CLOTHING else 4, "slots": [slot], "tags": [],
		"layer_path": "res://wardrobe/%s/%s.png" % [folder, id],
		"icon": load("res://wardrobe/icons/%s.png" % id)}


static func _bag_item(id: String, title: String) -> Dictionary:
	var icon: Texture2D = load("res://wardrobe/icons/%s.png" % id)
	var pixels := icon.get_image()
	if pixels.is_compressed():
		pixels.decompress()
	# Ignore faint alpha noise in the card margins when locating the handle.
	var mask := pixels.duplicate() as Image
	mask.convert(Image.FORMAT_RGBA4444)
	var bounds := mask.get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO, pixels.get_size()))
	var layer := pixels.get_region(bounds)
	var width := 210
	if id in ["bag01", "bag10", "bag20", "look-bear"]:
		width = 166
	elif id in ["bag21", "bag30", "look-raffia", "backstage-duffel"]:
		width = 250
	var scale_factor := minf(float(width) / bounds.size.x, 290.0 / bounds.size.y)
	var scarf := id in ["bag02", "look-cognac-scarf-bag", "look-orange-scarf-bag"]
	if scarf:
		scale_factor *= 1.35
	var target := (Vector2(bounds.size) * scale_factor).round()
	layer.resize(int(target.x), int(target.y), Image.INTERPOLATE_LANCZOS)
	var tags := ["bag", "scarf_bag"] if scarf else ["bag"]
	if id in ["bag03", "painted-teddy-bag", "look-bag", "look-cognac-scarf-bag", "look-monogram-bag"]:
		tags.append("brown_bag")
	return {"title": title, "tab": 3, "slots": ["bag"], "tags": tags,
		"icon": icon, "layer": ImageTexture.create_from_image(layer)}


const SILK_CURLS := preload("icons/hair13.png")

static func _towel_with_wisps(fabric: Image) -> Texture2D:
	var towel := Image.create_empty(fabric.get_width(), fabric.get_height(), false, Image.FORMAT_RGBA8)
	# Cubic curves start under the inner fold and taper toward the face.
	var strands: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(154,203), Vector2(170,222), Vector2(155,234), Vector2(156,249)]),
		PackedVector2Array([Vector2(104,232), Vector2(99,242), Vector2(98,251), Vector2(102,262)]),
		PackedVector2Array([Vector2(66,278), Vector2(56,295), Vector2(73,309), Vector2(73,323)]),
		PackedVector2Array([Vector2(237,259), Vector2(251,285), Vector2(230,299), Vector2(232,319)])
	]
	for strand in strands:
		var length := int(strand[3].y - strand[0].y)
		for row in range(length):
			var t := float(row) / length
			var center := strand[0].bezier_interpolate(strand[1], strand[2], strand[3], t).x
			var radius := 3.2 * (1.0 - t * t) + 0.12
			for x in range(int(center) - 4, int(center) + 6):
				var dx := x - center
				var alpha := 1.0 - smoothstep(radius - 0.75, radius + 0.75, absf(dx))
				var shade := Color("38201b").lerp(Color("764431"), 1.0 - smoothstep(0.0, 0.8, absf(dx / radius + 0.35)))
				shade.a = alpha
				towel.set_pixel(x, int(strand[0].y) + row, shade)
	towel.blend_rect(fabric, Rect2i(Vector2i.ZERO, fabric.get_size()), Vector2i.ZERO)
	return ImageTexture.create_from_image(towel)

static func _wrap_icon(wrap: Texture2D, towel: bool) -> Texture2D:
	var fabric := wrap.get_image()
	if fabric.is_compressed():
		fabric.decompress()
	fabric.convert(Image.FORMAT_RGBA8)
	if not towel:
		var curls := SILK_CURLS.get_image()
		if curls.is_compressed():
			curls.decompress()
		curls.convert(Image.FORMAT_RGBA8)
		# Keep the original scarf canvas so the fringe follows its fitted mesh.
		curls.resize(352, 369, Image.INTERPOLATE_LANCZOS)
		var silk := Image.create_empty(258, 450, false, Image.FORMAT_RGBA8)
		var fringe := PackedVector2Array([
			Vector2(40, 116), Vector2(58, 60), Vector2(111, 21), Vector2(148, 21),
			Vector2(202, 62), Vector2(215, 117), Vector2(205, 112), Vector2(177, 108),
			Vector2(83, 93), Vector2(50, 111)])
		for y in range(21, 125):
			for x in range(33, 224):
				if Geometry2D.is_point_in_polygon(Vector2(x, y), fringe):
					silk.set_pixel(x, y, curls.get_pixel(x + 47, y + 29))
		# Taper the two temple wisps to a fine tip inside the scarf.
		for side in [-1, 1]:
			for row in range(69):
				var t := row / 68.0
				var center := 127.0 + float(side) * (76.0 + 5.0 * sin(t * TAU) + 2.0 * t)
				var radius := 3.6 * (1.0 - t) + 0.2
				for x in range(int(center) - 5, int(center) + 6):
					var alpha := 1.0 - smoothstep(radius - 0.7, radius + 0.7, absf(x - center))
					var point := Vector2i(x, 105 + row)
					silk.set_pixelv(point, silk.get_pixelv(point).blend(Color(0.25, 0.13, 0.09, alpha)))
		silk.blend_rect(fabric, Rect2i(Vector2i.ZERO, fabric.get_size()), Vector2i.ZERO)
		return ImageTexture.create_from_image(silk)
	return _towel_with_wisps(fabric)

static func _hair21_icon() -> Texture2D:
	# The crown and back hair are part of the body sprite.
	var base := preload("01-base-no-lashes.png").get_image()
	var locks := preload("06-locks.png").get_image()
	for layer in [base, locks]:
		if layer.is_compressed():
			layer.decompress()
		layer.convert(Image.FORMAT_RGBA8)
	var crown := base.get_region(Rect2i(280, 0, 350, 278))
	# Inner edge follows the temples, ears and neck down to the front locks.
	var opening := PackedVector2Array([
		Vector2(65,278), Vector2(87,270), Vector2(103,245), Vector2(104,222),
		Vector2(97,200), Vector2(87,168), Vector2(83,144), Vector2(85,129),
		Vector2(96,105), Vector2(104,90), Vector2(119,69), Vector2(139,60),
		Vector2(165,62), Vector2(184,58), Vector2(205,64), Vector2(232,86),
		Vector2(254,110), Vector2(264,126), Vector2(261,171), Vector2(254,197),
		Vector2(252,224), Vector2(257,247), Vector2(270,270), Vector2(291,278)])
	for y in range(58, 278):
		for x in range(65, 292):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), opening):
				crown.set_pixel(x, y, Color.TRANSPARENT)
	var icon := Image.create_empty(locks.get_width(), locks.get_height(), false, Image.FORMAT_RGBA8)
	icon.blit_rect(crown, Rect2i(Vector2i.ZERO, crown.get_size()), Vector2i(280, 0))
	var bounds := locks.get_used_rect()
	icon.blend_rect(locks, bounds, bounds.position)
	return ImageTexture.create_from_image(icon.get_region(icon.get_used_rect()))

static func _build_items() -> Dictionary:
	var items := BASIC.duplicate()
	for id in CLOTHING:
		var item := {"title": CLOTHING[id], "tab": 4 if id == "stage-bib" else 0}
		item.slots = FITTED_SLOTS[id]
		item.tags = []
		if id in ["chocolate-top", "chocolate-skirt", "look-zip-knit", "cocoa-sweatshirt", "cocoa-joggers",
				"uniform-skirt", "uniform-suit", "look-shearling"]:
			item.tags.append("brown_clothing")
		item.layer_path = "res://wardrobe/clothing/%s.png" % id
		if id in ["taupe-dress", "white-empire-dress"]:
			item.hands = load("res://wardrobe/clothing/%s-hands.png" % id)
		if LAYER_CROPS.has(id):
			item.icon = load(item.layer_path)
			item.region = LAYER_CROPS[id]
		else:
			item.icon = load("res://wardrobe/icons/%s.png" % id)
		items[id] = item
	for id in SHOES:
		var shoe := {"title": SHOES[id], "tab": 0 if id in OTHER_CLOTHING else 5,
			"icon": load("res://wardrobe/icons/%s.png" % id)}
		shoe.slots = ["feet"]
		if id in ["shoes13", "countess-boots"]:
			shoe.gift = true
		shoe.tags = ["classic"] if id == "shoes07" else []
		if id in ["shoes07", "shoes19", "chocolate-pumps"]:
			shoe.tags.append("brown_shoes")
		if id in HIGH_HEELS:
			shoe.tags.append("high_heels")
		shoe.layer_path = "res://wardrobe/shoes/%s.png" % id
		shoe.base_height = SHOE_HEIGHTS.get(id, 1430)
		items[id] = shoe
	for i in JEWELRY_TITLES.size():
		var id := "jewel%02d" % (i + 1)
		items[id] = _accessory_item(id, JEWELRY_TITLES[i])
		if id in ["jewel15", "jewel16", "jewel17", "jewel18", "jewel19", "jewel36"]:
			items[id].tags.append("pearls")
	var pearl_titles := {
		"pearl-white": "Белая жемчужная нить",
		"pearl-blue": "Голубая жемчужная нить",
		"pearl-blood": "Кровавая жемчужная нить",
	}
	for id in pearl_titles:
		items[id] = _accessory_item(id, pearl_titles[id])
		items[id].tags.append("pearls")
	items["scarlet-beads"] = _accessory_item("scarlet-beads", "Алые бусы")
	for i in BAG_TITLES.size():
		var id := "bag%02d" % (i + 1)
		items[id] = _bag_item(id, BAG_TITLES[i])
	items["bag09"].gift = true
	items["lost-pink"] = _bag_item("lost-pink", "Потеряшка!")
	items["lost-pink"].gift = true
	items["countess-horse"] = _accessory_item("countess-horse", "Достояние графини Эрмесовки")
	items["countess-horse"].gift = true
	for number in range(1, 21):
		var id := "hair%02d" % number
		items[id] = {"title": HAIR_TITLES[number - 1], "tab": 1, "slots": ["hair"], "tags": [],
			"layer_path": "res://wardrobe/hair/%02d.png" % number,
			"icon": load("res://wardrobe/icons/%s.png" % id)}
	items["hair21"] = {"title": HAIR_TITLES[20], "tab": 1, "slots": ["hair"], "tags": [],
		"layer": preload("06-locks.png"), "icon": _hair21_icon()}
	for id in EXTRA_HAIR:
		var hair: Texture2D = load("res://wardrobe/icons/%s.png" % id)
		if id in HEAD_WRAPS:
			hair = _wrap_icon(hair, id == "resort-towel")
		var layer_path := "res://wardrobe/hair/%s.png" % id
		items[id] = {"title": EXTRA_HAIR[id], "tab": 0 if id in HEAD_WRAPS else 1, "slots": ["hair"], "tags": [],
			"icon": hair, "layer": load(layer_path) if ResourceLoader.exists(layer_path) else hair}
	for slot in SHADES:
		for i in SHADES[slot].size():
			# Сохраняем номера остальных предметов в сохранениях.
			if SHADES[slot][i] == "":
				continue
			var id := "%s%02d" % [slot, i + 1]
			var path := "res://wardrobe/beauty/" + id
			# The original tone05 assets still serve as the base for freckles and frost.
			if id in ["tone05", "lips17", "lips20"]:
				path = "res://wardrobe/beauty/portrait/" + id
			var icon: Texture2D = load("res://wardrobe/beauty/" + id + "-card.png")
			items[id] = {"title": SHADES[slot][i], "tab": 2, "slots": [slot], "tags": [],
				"category": slot,
				"face_paint": slot == "lashes" or id in ["special04", "special14", "special15", "lips12", "lips17", "lips20"],
				"icon": icon,
				"layer": load(path + ".png")}
	for id in ["orange-season-top", "orange-season-pants", "eyes15"]:
		items[id].gift = true
	items["moon-glow-top"].gift = true
	for id in ["chocolate-top", "chocolate-skirt", "chocolate-pumps"]:
		items[id].gift = true
	for id in ["gamer-shirt", "gamer-stockings"]:
		items[id].gift = true
	for id in ["gamer-shirt", "gamer-stockings"]:
		items[id].tags.append("black")
	items["noble-silver-bag"] = _bag_item("noble-silver-bag", "Лунное свечение")
	items["noble-silver-bag"].gift = true
	for id in ["eyeliner06", "eyeliner07"]:
		var color := Color("cb921b") if id == "eyeliner06" else Color("a3afbf")
		_matte_liner(items[id], items.eyeliner08, items.eyeliner09, color)
	for tab in LOOK_ACCESSORIES:
		for id in LOOK_ACCESSORIES[tab]:
			if tab == 4:
				items[id] = _accessory_item(id, LOOK_ACCESSORIES[tab][id])
				continue
			if tab == 3:
				items[id] = _bag_item(id, LOOK_ACCESSORIES[tab][id])
				continue
			items[id] = {"title": LOOK_ACCESSORIES[tab][id], "tab": tab, "preview": true,
				"icon": load("res://wardrobe/icons/%s.png" % id)}
	for id in [
		"black-satin-top", "black-satin-skirt", "pearl-suit-trousers", "black-blazer-white-top",
		"black-mini", "black-velvet", "striped-denim", "plaid-shirt", "backstage-black-shirt",
		"collection-shorts", "collection-train", "outerwear-black-hoodie", "outerwear-blazer",
		"resort-swim", "evening-cape", "evening-skirt", "painted-leather-skinny",
		"painted-noir-pleats", "look-black-top", "look-leather", "shoes11", "shoes16",
		"shoes21", "countess-boots", "bag02", "bag09", "evening-clutch", "backstage-clip",
		"jewel20", "jewel42", "look-onyx", "look-shield-shades",
	]:
		items[id].tags.append("black")
	return items


static func _matte_liner(item: Dictionary, dark: Dictionary, white: Dictionary, color: Color) -> void:
	var layer: Image = dark.layer.get_image()
	var card: Image = item.icon.get_image()
	var black_card: Image = dark.icon.get_image()
	var white_card: Image = white.icon.get_image()
	for image in [layer, card, black_card, white_card]:
		if image.is_compressed():
			image.decompress()
	var bounds := layer.get_used_rect()
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			layer.set_pixel(x, y, Color(color, layer.get_pixel(x, y).a))
	# Interpolate matching swatches above the label, preserving antialiased edges.
	var weight := (color - Color("100d14")) / (Color.WHITE - Color("100d14") + Color(0, 0, 0, 1))
	for y in range(50, 180):
		for x in range(42, 412):
			var base := black_card.get_pixel(x, y)
			card.set_pixel(x, y, base + (white_card.get_pixel(x, y) - base) * weight)
	item.layer = ImageTexture.create_from_image(layer)
	item.icon = ImageTexture.create_from_image(card)


static func available(id: String, gifts: Array) -> bool:
	return OS.has_feature("editor") or not ITEMS[id].get("gift", false) or id in gifts


static func _occupied_slots(id: String) -> Array:
	# Wraps render once in the hair layer and also exclude hats.
	if id in HEAD_WRAPS:
		return ["hair", "headwear"]
	return ITEMS[id].slots


static func equip(current: Array, id: String) -> Array:
	if ITEMS[id].get("preview", false):
		return current.duplicate()
	if id in current:
		var removed := current.duplicate()
		removed.erase(id)
		return removed
	var result := [id]
	var occupied := _occupied_slots(id).duplicate()
	for candidate in current:
		if not ITEMS.has(candidate):
			continue
		var slots := _occupied_slots(candidate)
		if slots.any(func(slot): return slot in occupied):
			continue
		result.append(candidate)
		occupied.append_array(slots)
	return result


static func restore(saved: Variant) -> Array:
	if not saved is Array:
		return HOME.duplicate()
	var result := []
	for id in saved:
		if id is String and ITEMS.has(id) and id not in result:
			result = equip(result, id)
	return result
