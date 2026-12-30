extends RefCounted

const Catalog := preload("../wardrobe/catalog.gd")
var story: Dictionary
var outfit_fraction: float
var dialogue_count := 0
var challenge_count := 0
var correct := 0
var score: int:
	get:
		var points := outfit_fraction * (30 if challenge_count else 45)
		var dialogue_weight := 40 if challenge_count else 55
		if story.criteria.is_empty():
			dialogue_weight = 70 if challenge_count else 100
		points += float(correct) / maxi(dialogue_count, 1) * dialogue_weight
		if challenge_count:
			points += 30.0 * outcomes.values().count(true) / challenge_count
		return roundi(points)
var index := 0
var menu_choice := -1
var outcomes := {}
var awarded_gift := ""
var gifts_exhausted := false
var missing_bag := false


func resolve(step: int, won: bool) -> Dictionary:
	if step != index or outcomes.has(step):
		return {}
	var question: Dictionary = story.questions[step]
	var reaction: Dictionary = question.win if won else question.loss
	outcomes[step] = won
	index += 1
	return reaction


func _init(data: Dictionary, outfit: Array) -> void:
	var robber: bool = data.get("person", "") == "person_02" and data.questions.size() > 1
	story = data.duplicate(true) if robber else data
	var tags := []
	for id in outfit:
		var item: Dictionary = Catalog.ITEMS[id]
		for tag in item.tags:
			if robber and tag == "black" and item.tab != 0:
				continue
			tags.append(tag)
	var total := 0
	var matched := 0
	for criterion in story.criteria:
		total += criterion.weight
		for style in criterion.styles:
			if style in tags:
				matched += criterion.weight
				break
	outfit_fraction = float(matched) / total if total else 0.0
	if robber:
		var greeting := "Какая ты сегодня обворожительная…"
		if "black" not in tags or ("bag" in tags and "scarf_bag" not in tags):
			greeting = "На фотографиях ты выглядишь лучше."
		missing_bag = "bag" not in tags
		if missing_bag:
			outfit_fraction -= 0.5
			greeting = ("На фотографиях ты выглядишь лучше. " if "black" not in tags else "") + "Как дама может выйти на улицу без сумочки?"
			story.questions[1].text = "Сколько стоит твоя сумочка с фотографии?"
		story.questions[0].text = greeting + "\n" + story.questions[0].text
	for question in story.questions:
		if question.has("challenge"):
			challenge_count += 1
		else:
			dialogue_count += 1


func answer(choice: int) -> Array:
	var reply: Array = story.questions[index].answers[choice]
	if story.questions[index].has("menu"):
		menu_choice = choice
	if reply[1] > 0:
		correct += 1
	index += 1
	return reply


func finish(profile: Dictionary) -> Dictionary:
	awarded_gift = ""
	gifts_exhausted = false
	var result := profile.duplicate(true)
	var best: Dictionary = result.get_or_add("best", {})
	best[story.id] = maxi(score, int(best.get(story.id, 0)))
	if score >= story.threshold:
		if score >= story.get("gift_score", story.threshold):
			var pool: Array = story.get("gift_pool", [story.get("gift", "")])
			pool = pool.filter(func(id): return id != "")
			var remaining := pool.filter(func(id): return id not in result.get("gifts", []))
			gifts_exhausted = not pool.is_empty() and remaining.is_empty()
			if not remaining.is_empty():
				awarded_gift = remaining.pick_random()
		for pair in [["completed", story.id], ["unlocked", story.next], ["gifts", awarded_gift]]:
			var ids: Array = result.get_or_add(pair[0], [])
			if pair[1] and pair[1] not in ids:
				ids.append(pair[1])
	return result
