extends RefCounted

# Для этой встречи добавляем только реплики из сценария Насти.
const Draft := preload("draft.gd")
const DATA := {
	"id": Draft.MEETING, "person": Draft.PERSON, "next": "date_02",
	"name": "Сергей", "background": preload("patisserie.png"),
	"portrait": preload("sergey.png"), "threshold": 50, "gift_score": 100,
	"gift_pool": ["shoes13", "noble-silver-bag", "moon-glow-top"],
	"hint": "А я-то думал, мы сегодня будем одного роста.",
	"outfit_points": 25,
	"results": {
		50: ["Свидание прошло нормально", "Я тебе перезвоню."],
		75: ["Свидание удалось!", "Ты мне понравился даже больше, чем тарталетка с черникой. Спасибо за вечер!"],
		100: ["Свидание удалось!", ""],
	},
	"criteria": [
		{"weight": 1, "styles": ["high_heels"]},
	],
	"facts": {
		"lemon_tart": "Любит тарталетки с черникой.",
		"style": "Любит обувь на высоких каблуках.",
		"share": "Любит делиться десертом.",
		"sunset": "Любит закаты.",
		"tact": "Не любит бестактность."
	},
	"questions": [
		{"speaker": "Официант", "text": "Дамы, что заказываем?",
		"menu": [preload("blueberry-tart.png"), preload("lemon-pie.png"), preload("chocolate-pudding.png")],
		"answers": [
			["Черничная тарталетка", 25, "", "lemon_tart"],
			["Лимонный пирог", 0, "", "lemon_tart"],
			["Шоколадный пудинг", 0, "", "lemon_tart"]
		]},
		{"speaker": "", "text": "",
		"answers": [
			["Не делиться", 0, "", "share"],
			["Поделиться тарталеткой", 25, "", "share"]
		]},
		{"speaker": "Игорь (про себя)", "text": "Что же ещё ему сказать?",
		"answers": [
			["Сегодня был чудесный закат.", 25, "", ""],
			["Фу, чем это воняет?", 0, "", "tact"],
			["Кто оплачивает счёт?", 0, "", "tact"]
		]}
	]
}
