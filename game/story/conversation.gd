extends RefCounted

const ScriptData := preload("draft.gd")
var meeting := ScriptData.MEETING
var person := ScriptData.PERSON
var lines := ScriptData.LINES
var contact := ScriptData.CONTACT
var number := 1
var history: Array = []
var steps: Array = []


func select(n: int, story: Dictionary, data: Dictionary) -> void:
	number = n
	meeting = story.id
	person = story.person
	lines = ScriptData.LINES
	contact = ScriptData.CONTACT
	if n > 1:
		var script_data := preload("campaign_draft.gd")
		var row: Dictionary = script_data.DATES[n]
		contact = row.contact
		lines = {
			"invite": {"text": row.invite, "answers": ["reply"]},
			"reply": {"text": script_data.REPLY, "reaction": "style"},
			"style": {"text": row.hint, "fact": "style"}
		}
	restore(data)
	if n > 1 and history.is_empty():
		advance(ScriptData.FIRST)


func restore(data: Dictionary) -> void:
	history = []
	steps = []
	var saved = data.get("chats", {}).get(meeting, [])
	if saved is Array:
		for id in saved:
			if not id is String or id not in options():
				break
			advance(id)


func options() -> Array:
	if history.is_empty():
		return [ScriptData.FIRST]
	var line: Dictionary = lines[history.back()]
	if line.has("next"):
		return [line.next]
	return line.get("answers", [])


func advance(id: String) -> void:
	if id not in options():
		return
	steps.append(id)
	history.append(id)
	var line: Dictionary = lines[id]
	if line.has("reaction"):
		history.append(line.reaction)


func snapshot(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	var chats: Dictionary = result.get_or_add("chats", {})
	chats[meeting] = steps.duplicate()
	for id in history:
		var line: Dictionary = lines[id]
		if line.has("fact"):
			var facts: Dictionary = result.get_or_add("facts", {})
			var known: Array = facts.get_or_add(person, [])
			if line.fact not in known:
				known.append(line.fact)
	return result
