extends RefCounted

const Catalog := preload("../wardrobe/catalog.gd")
var story: Dictionary
var score: int
var index := 0
var menu_choice := -1
var outcomes := {}
var awarded_gift := ""
var gifts_exhausted := false


func resolve(step: int, won: bool) -> Dictionary:
	if step != index or outcomes.has(step):
		return {}
	var question: Dictionary = story.questions[step]
	var reaction: Dictionary = question.win if won else question.loss
	outcomes[step] = won
	score += reaction.points
	index += 1
	return reaction


func _init(data: Dictionary, outfit: Array) -> void:
	story = data
	var tags := []
	for id in outfit:
		tags.append_array(Catalog.ITEMS[id].tags)
	var total := 0
	var matched := 0
	for criterion in story.criteria:
		total += criterion.weight
		for style in criterion.styles:
			if style in tags:
				matched += criterion.weight
				break
	score = roundi(float(story.get("outfit_points", 50)) * matched / total)


func answer(choice: int) -> Array:
	var reply: Array = story.questions[index].answers[choice]
	if story.questions[index].has("menu"):
		menu_choice = choice
	score += reply[1]
	index += 1
	return reply


func finish(profile: Dictionary) -> Dictionary:
	awarded_gift = ""
	gifts_exhausted = false
	score = clampi(score, 0, 100)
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
