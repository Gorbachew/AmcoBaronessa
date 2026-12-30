extends RefCounted

const Catalog := preload("../wardrobe/catalog.gd")
var story: Dictionary
var score: int
var index := 0
var outcomes := {}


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
	score += reply[1]
	index += 1
	return reply


func finish(profile: Dictionary) -> Dictionary:
	score = clampi(score, 0, 100)
	var result := profile.duplicate(true)
	var best: Dictionary = result.get_or_add("best", {})
	best[story.id] = maxi(score, int(best.get(story.id, 0)))
	if score >= story.threshold:
		var gift: String = story.gift if score >= story.get("gift_score", story.threshold) else ""
		for pair in [["completed", story.id], ["unlocked", story.next], ["gifts", gift]]:
			var ids: Array = result.get_or_add(pair[0], [])
			if pair[1] and pair[1] not in ids:
				ids.append(pair[1])
	return result
