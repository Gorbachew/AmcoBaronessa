extends RefCounted

const PATH := "user://profile.json"
const VERSION := 1
var data := {}
var temporary := false


func load_or_create() -> bool:
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		if FileAccess.get_open_error() != ERR_FILE_NOT_FOUND or FileAccess.file_exists(PATH):
			return false
		return save({"version": VERSION, "count": 0})

	var raw := file.get_as_text()
	if file.get_error() != OK:
		return false
	var parsed = JSON.parse_string(raw)
	if not parsed is Dictionary or parsed.get("version") != VERSION:
		return false
	var count = parsed.get("count")
	if typeof(count) not in [TYPE_INT, TYPE_FLOAT] or count < 0 or count != floor(count):
		return false
	data = parsed
	data.count = int(count)
	return true


func increment() -> bool:
	var next := data.duplicate()
	next.count += 1
	return save(next)


func save(next: Dictionary) -> bool:
	if OS.is_debug_build() and temporary:
		data = next
		return true
	var temp := PATH + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(next)):
		return false
	file.flush()
	if file.get_error() != OK:
		return false
	file.close()
	var dir := DirAccess.open("user://")
	if dir == null or dir.rename(temp, PATH) != OK:
		return false
	data = next
	return true
