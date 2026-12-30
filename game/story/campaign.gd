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
		facts["bag_scarf"] = "Любит сумочки с шёлковым платком на ручках."
	var questions := []
	if episode:
		questions.append(episode.questions[0])
	var value := 25 if n == 2 else (40 if episode else 50)
	var answers := [[row.good[0], value, row.good[1], ""], [row.bad[0], 0 if n == 2 else -value, row.bad[1], ""]]
	if n != 2 and n % 2 == 0:
		answers.reverse()
	questions.append({"text": row.question, "answers": answers})
	var data := {
		"id": key(n), "person": "person_%02d" % n, "name": row.name,
		"next": key(n + 1) if n < LAST else "", "threshold": row.threshold,
		"background": episode.background if episode else load("res://story/%d.png" % n),
		"portrait": portrait(n),
		"gift": "",
		"criteria": [{"weight": 3, "styles": primary}, {"weight": 2, "styles": [row.styles[1]]}],
		"hint": row.hint, "facts": facts, "welcome": ScriptData.WELCOME,
		"questions": questions, "success": ScriptData.SUCCESS.get(n, ""), "failure": ScriptData.FAILURE
	}
	if n == 2:
		data.erase("hint")
		data["event_gift"] = "bag09"
		data["event_gifts"] = ["bag09", "countess-horse", "countess-boots"]
		data["criteria"] = [{"weight": 1, "styles": ["scarf_bag"]},
			{"weight": 1, "styles": row.styles}]
		questions[0] = questions[0].duplicate(true)
		questions[0].win.points = 25
		questions[0].loss.points = 0
		data["results"] = {
			25: ["Не сложилось", "Давай, пока. Я перезвоню, наверное."],
			50: ["Свидание прошло нормально", "Спасибо за встречу! Напиши, когда доберёшься."]
		}
	return data
