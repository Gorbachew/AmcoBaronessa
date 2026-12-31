extends RefCounted

const ScriptData := preload("campaign_draft.gd")
const Episodes := preload("episodes.gd").DATA
const LAST := 15
const TARGET := 1120


static func key(n: int) -> String:
	return "date_%02d" % n


static func current(profile: Dictionary) -> int:
	for n in range(2, LAST + 1):
		if key(n) not in profile.get("unlocked", []):
			return n - 1
	return LAST


static func total(profile: Dictionary) -> int:
	var points := 0
	for n in range(1, LAST):
		points += int(profile.get("best", {}).get(key(n), 0))
	return points


static func ending(score: int, threshold: int, points: int) -> String:
	if score < threshold:
		return "hurt"
	return "wedding" if score == 100 and points >= TARGET else "again"


static func portrait(n: int) -> Texture2D:
	match n:
		1: return preload("sergey.png")
		2: return Episodes.bag.portrait
		9: return Episodes.mic.portrait
		_: return load("res://story/person_%d.png" % n)


static func story(n: int) -> Dictionary:
	if n == 1:
		return preload("sergey.gd").DATA
	var row: Dictionary = ScriptData.DATES[n]
	var episode: Dictionary = Episodes.bag if n == 2 else Episodes.mic if n == 9 else {}
	var primary: Array = row.styles.slice(0, 1)
	if n == 9:
		primary.append("slavic")
	var facts := {"style": row.hint, "social": preload("social.gd").PUBLIC[n][1]}
	if n == 2:
		facts.erase("style")
		facts["no_bag"] = "Не любит женщин без сумочек."
		facts["black"] = "Любит чёрный цвет."
		facts["bag_scarf"] = "Любит сумочки с шёлковым платком на ручках."
	elif n == 3:
		facts["difficulty"] = "Любит играть на высокой сложности."
	var questions := []
	if episode:
		questions.append(episode.questions[0])
	if n == 3:
		questions.append(row.difficulty)
	var answers := []
	if n != 5:
		answers = [[row.good[0], 1, row.good[1], ""], [row.bad[0], 0, row.bad[1], ""]]
	if n != 2 and n % 2 == 0:
		answers.reverse()
	if n == 5:
		questions.assign(preload("yura.gd").QUESTIONS)
		facts["book"] = "Проклинать всех."
	else:
		questions.append({"text": row.question, "answers": answers})
	if n == 3:
		answers.insert(1, [row.other[0], 0, row.other[1], ""])
		answers.reverse()
		questions.back()["thought"] = row.thought
		questions.append(Episodes.stream.questions[0])
	var data := {
		"id": key(n), "person": "person_%02d" % n, "name": row.name,
		"next": key(n + 1) if n < LAST else "", "threshold": 50, "gift_score": 100,
		"background": episode.background if episode else load("res://story/%d.png" % n),
		"portrait": portrait(n),
		"gift": "",
		"criteria": [{"weight": 3, "styles": primary}],
		"hint": row.hint, "facts": facts, "welcome": ScriptData.WELCOME,
		"questions": questions, "success": ScriptData.SUCCESS.get(n, ""), "failure": ScriptData.FAILURE
	}
	if n == 3:
		data["gift_pool"] = ["gamer-shirt", "gamer-stockings"]
	elif n == 4:
		data["gift_pool"] = ["chocolate-top", "chocolate-skirt", "chocolate-pumps"]
	if row.styles.is_empty():
		data.criteria = []
		data.erase("welcome")
		data.erase("hint")
		facts.erase("style")
	elif row.styles.size() > 1:
		data.criteria.append({"weight": 2, "styles": [row.styles[1]]})
		if n == 4:
			data.criteria[1].styles.append("brown_bag")
			data.erase("hint")
			facts["supper"] = "К перевороту готовится с фасолью и кефиром."
			data.welcome = "Родной, в таком виде хоть сейчас на престол Коричневой страны!"
			questions.append_array(preload("vih.gd").conversations())
			questions.append(preload("vih.gd").CHALLENGE)
	if n == 5:
		data["gift_pool"] = ["orange-season-top", "orange-season-pants", "eyes15"]
		data.welcome = "Привет, Синяк! Ух ты, жемчуг! Красотка! Я бы за таким и на дно нырнул."
		data.hint = "Привет, Синяк! Что-то мне твой прикид не очень…"
	if n == 6:
		questions.append(preload("chin.gd").CHALLENGE)
	if n == 7:
		questions.append(preload("rhyme.gd").CHALLENGE)
	if n == 8:
		questions.append(preload("defend.gd").CHALLENGE)
	if n == 10:
		questions.append(preload("can.gd").CHALLENGE)
	if n == 11:
		questions.append(preload("hearts.gd").CHALLENGE)
	if n == 12:
		questions.append(preload("pizza.gd").CHALLENGE)
	if n == 13:
		questions.append(preload("fashion.gd").CHALLENGE)
	if n == 14:
		questions.append(preload("resonance.gd").CHALLENGE)
	if n == 15:
		questions.append(preload("pulse.gd").CHALLENGE)
	if n == 2:
		data.erase("hint")
		data.erase("welcome")
		data["event_gift"] = "lost-pink"
		data["gift_pool"] = ["bag09", "countess-horse", "countess-boots"]
		data["criteria"] = [{"weight": 1, "styles": ["scarf_bag"]},
			{"weight": 1, "styles": ["black"]}]
		data.name = row.contact
		var theft: Dictionary = questions.pop_front().duplicate(true)
		theft["reaction_speaker"] = "Грабитель"
		theft.speaker = "Игорь (про себя)"
		theft.text = "Стоп… А откуда у него эта розовая сумочка? У меня как раз такая пропала!\n\nНу-ка, иди к мамочке…"
		questions.push_front({"text": "А ты вообще любишь рисковать?", "answers": [
			["Я же пришёл на свидание с тобой.", 1, "", ""],
			["Только когда покупаю шаурму.", 0, "", ""]
		]})
		questions.append(theft)
	return data
