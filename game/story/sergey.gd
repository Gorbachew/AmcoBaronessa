extends RefCounted

# Для этой встречи добавляем только реплики из сценария Насти.
const Draft := preload("draft.gd")
const DATA := {
	"id": Draft.MEETING, "person": Draft.PERSON, "next": "date_02",
	"name": "Сергей", "background": preload("patisserie.png"),
	"portrait": preload("sergey.png"), "threshold": 50, "gift_score": 100,
	"gift_pool": ["shoes13", "noble-silver-bag", "moon-glow-top"],
	"welcome": "Вау, красотка! Что за туфли?",
	"welcome_fact": "style",
	"hint": "А я-то думал, мы сегодня будем одного роста.",
	"success": "Ты мне нравишься. Спишемся ещё, сладкий?",
	"criteria": [
		{"weight": 1, "styles": ["high_heels"]},
	],
	"facts": {
		"lemon_tart": "Любит тарталетки с черникой.",
		"style": "Любит обувь на высоких каблуках.",
		"share": "Любит делиться десертом.",
		"greed": "Не любит жадных.",
		"sunset": "Любит закаты.",
		"tact": "Не любит бестактность."
	},
	"questions": [
		{"speaker": "Официант", "text": "Дамы, что заказываем?",
		"menu": [preload("blueberry-tart.png"), preload("lemon-pie.png"), preload("chocolate-pudding.png")],
		"answers": [
			["Черничная тарталетка", 25, "Это мои любимые! Откуда ты знаешь?", "lemon_tart"],
			["Лимонный пирог", 0, "Мне больше по вкусу черничные тарталетки.", "lemon_tart"],
			["Шоколадный пудинг", 0, "Мне больше по вкусу черничные тарталетки.", "lemon_tart"]
		]},
		{"speaker": "Официант", "text": "К сожалению, десерт остался один…",
		"answers": [
			["Не делиться", 0, "Даже не угостишь меня? Что ж…", "greed"],
			["Поделиться", 25, "Люблю щедрых мужчин.", "share"]
		]},
		{"speaker": "Игорь (про себя)", "text": "Что же ещё ему сказать?",
		"answers": [
			["Сегодня был чудесный закат.", 25, "Ты тоже заметил? Я даже на минуту остановился посмотреть.", ""],
			["Фу, чем это воняет?", 0, "Надеюсь, ты не о моих новых духах?", "tact"],
			["Кто оплачивает счёт?", 0, "Кхм.", "tact"]
		]}
	]
}
