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
	var primary := [row.styles[0]]
	if n == 9:
		primary.append("slavic")
	var facts := {"style": row.hint, "social": preload("social.gd").PUBLIC[n][1]}
	if n == 2:
		facts.erase("style")
		facts["no_bag"] = "Не любит женщин без сумочек."
		facts["black"] = "Любит чёрный цвет."
		facts["bag_scarf"] = "Любит сумочки с шёлковым платком на ручках."
	var questions := []
	if episode:
		questions.append(episode.questions[0])
	var answers := [[row.good[0], 1, row.good[1], ""], [row.bad[0], 0, row.bad[1], ""]]
	if n != 2 and n % 2 == 0:
		answers.reverse()
	questions.append({"text": row.question, "answers": answers})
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
	if row.styles.size() > 1:
		data.criteria.append({"weight": 2, "styles": [row.styles[1]]})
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
