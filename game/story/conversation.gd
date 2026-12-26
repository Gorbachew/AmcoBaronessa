extends RefCounted

const ScriptData := preload("draft.gd")
var meeting := ScriptData.MEETING
var person := ScriptData.PERSON
var lines := {}
var contact := ""
var dialogue: Dictionary = {}
var number := 1
var history: Array = []
var times := {}
var steps: Array = []


func select(n: int, story: Dictionary, data: Dictionary) -> void:
	number = n
	meeting = story.id
	person = story.person
	dialogue = ScriptData.CHATS[n]
	contact = dialogue.contact
	lines = {}
	var pairs: Array = dialogue.pairs
	for i in pairs.size():
		var incoming := ScriptData.FIRST if i == 0 else "message_%d" % i
		var reply := "reply_%d" % i
		lines[incoming] = {"text": pairs[i][0], "answers": [reply]}
		lines[reply] = {"text": pairs[i][1], "mine": true}
		if i + 1 < pairs.size():
			lines[reply]["reaction"] = "message_%d" % (i + 1)
		elif n > 1:
			lines[reply]["fact"] = "style"
	restore(data)


func restore(data: Dictionary) -> void:
	history = []
	steps = []
	times = data.get("message_times", {}).get(meeting, {}).duplicate()
	var saved = data.get("chats", {}).get(meeting, [])
	if saved is Array:
		# В старых сохранениях переписка завершалась после time или reply.
		if saved == ["invite", "reply"] or saved == ["invite", "dessert", "time"] or saved == ["invite", "outfit", "time"]:
			while not options().is_empty():
				advance(options()[0], false)
			return
		for id in saved:
			if not id is String or id not in options():
				break
			advance(id, false)


func options() -> Array:
	if history.is_empty():
		return [ScriptData.FIRST]
	var line: Dictionary = lines[history.back()]
	return line.get("answers", [])


func advance(id: String, record_time := true) -> void:
	if id not in options():
		return
	steps.append(id)
	history.append(id)
	if record_time:
		times[id] = Time.get_time_string_from_system().left(5)
	var line: Dictionary = lines[id]
	if line.has("reaction"):
		history.append(line.reaction)
		if record_time:
			times[line.reaction] = times[id]


func snapshot(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	var chats: Dictionary = result.get_or_add("chats", {})
	chats[meeting] = steps.duplicate()
	result.get_or_add("message_times", {})[meeting] = times.duplicate()
	for id in history:
		var line: Dictionary = lines[id]
		if line.has("fact"):
			var facts: Dictionary = result.get_or_add("facts", {})
			var known: Array = facts.get_or_add(person, [])
			if line.fact not in known:
				known.append(line.fact)
	return result
