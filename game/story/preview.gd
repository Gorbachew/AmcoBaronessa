extends Control

@export_enum("bag", "mic", "stream") var episode := "bag"
@onready var meeting := $Meeting


func _ready() -> void:
	resized.connect(_arrange)
	_arrange()
	meeting.finished.connect(_repeat)
	_start()


func _arrange() -> void:
	meeting.arrange(Rect2(Vector2.ZERO, size))


func _start() -> void:
	meeting.start(preload("episodes.gd").DATA[episode], preload("../wardrobe/catalog.gd").HOME)


func _repeat() -> void:
	meeting._page(meeting.attempt.story.name, "Итог эпизода   %d" % meeting.attempt.score)
	meeting._button("Повторить", _start)
