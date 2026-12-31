extends Control

signal completed(won: bool)

const COUNT := 12
const SLOTS := [Vector2(70, 93), Vector2(365, 260), Vector2(155, 427)]
const BOX := Vector2(620, 188)
const POSTS := [
	["О нет, Игорь перепродаёт сумочки Hermès!", "Hermès?! Ссылку в чат"],
	["Игорь, ты хоть мои ключи из сумки вынул?", "А ключи-то нашлись?"],
	["Илья, у Игоря на коленях МОЯ сумка!", "Камеру чуть ниже!"],
	["Игорь, зачем ты срезал бирку с проката?", "Так это прокат?!"],
	["Игорь, ты мне продал пустую коробку!", "Зато коробка красивая"],
	["Игорь, я нашла свою сумку у тебя в продаже!", "Скиньте объявление!"],
	["Игорь, ты мне сдал моё же платье в аренду!", "Платье почём за сутки?"],
	["Игорь, хватит платить за такси поцелуями!", "Что за тариф такой?"],
	["Игорь, верни халат в отель!", "Халат тоже на продажу?"],
	["Игорь, в буфете заметили пропажу сервиза.", "Прячьте чашки!"],
	["Игорь, я вижу свой парик. Сними.", "Так вот чей парик…"],
	["Игорь, ты опять оплатил ужин моей картой!", "Хоть кешбэк пришёл?"],
	["Илья, Игорь уже выставил твой монитор!", "Беру монитор!"],
	["Илья, Игорь продаёт места на вашем свидании!", "А первый ряд свободен?"],
	["Илья, у Игоря ты записан как «Ужин №3».", "Кто был вторым?"],
	["Илья, у него за чехлом фотка Крида!", "Крид, выходи из чата"],
	["Игорь, ты опять назвал Илью Егором в сторис.", "Егор Меддисон ахах"],
	["Илья, он гуглит «как зовут Меддисона».", "Подсказка — Илья!"],
]
const NAMES := ["pelmen", "Ксю", "ice_latte", "Иван", "vhs", "Лёха", "мята", "kot.exe", "Ника", "Дед"]
const CHAT := [
	"Чайник уже кипит", "Игорь, привет!", "Когда хорроры?", "Звук норм?", "ахахаха",
	"Я только зашёл", "А где Илюха?", "Плюс в чат", "Слышно отлично", "О, новый модер",
	"Что за обои?", "Верните камеру", "Кто из Твери?", "Чай с лимоном?", "Запись будет?",
	"Всем добрый вечер", "+++", "Красиво сидим", "Я за печеньем", "Микрофон включён!",
]
const COLORS := ["ff95be", "87e9dc", "ffc879", "b19aff", "88caff"]
var hud := preload("trial_hud.gd").new()
var desktop := Control.new()
var deck := POSTS.duplicate()
var windows: Array[Dictionary] = []
var lines: Array = []
var feed := CHAT.duplicate()
var elapsed := -0.5
var next_post := 0.0
var next_chat := 0.0
var scroll := 0.0
var flashes: Array[Dictionary] = []
var shown := 0
var closed := 0
var ended := false
var hovered := -1
var pointer := Vector2(-1, -1)

func _ready() -> void:
	deck.shuffle()
	deck.push_front(["Игорь, верни мою сумку!", "Чью сумку?!"])
	feed.shuffle()
	for i in 12:
		_chat(feed.pop_back())
	desktop.size = Vector2(1460, 756)
	add_child(desktop)
	desktop.draw.connect(_paint)
	desktop.gui_input.connect(_input_desktop)
	desktop.mouse_exited.connect(func(): pointer = Vector2(-1, -1))
	resized.connect(_layout)
	_layout()
	hud.goal = "Закрывай окна, пока их не прочитали"
	add_child(hud)
	_score()

func _layout() -> void:
	pointer = Vector2(-1, -1)
	desktop.scale = Vector2.ONE * minf(size.x / 1500, (size.y - 100) / 756)
	desktop.position = (size - desktop.size * desktop.scale) / 2 + Vector2(0, 40)

func _score() -> void:
	hud.update_info(closed, COUNT, "%d / %d" % [closed, COUNT])

func _chat(message: String) -> void:
	if lines.size() == 12:
		lines.pop_front()
	var user := randi_range(0, NAMES.size() - 1)
	lines.append([NAMES[user], message, Color(COLORS[user % COLORS.size()])])
	scroll = 26.0
	next_chat = elapsed + randf_range(0.42, 0.78)

func _process(delta: float) -> void:
	elapsed += delta
	scroll = move_toward(scroll, 0, delta * 190)
	while not flashes.is_empty() and elapsed - flashes[0].start > 0.18:
		flashes.pop_front()
	if elapsed >= next_chat:
		if feed.is_empty():
			feed = CHAT.duplicate()
			feed.shuffle()
		_chat(feed.pop_back())
	for w in windows:
		var left: float = w.deadline - elapsed
		if left <= 0:
			windows = [w]
			_chat("Илья, ты это видел?!")
			_finish(false)
			return
		if left < 1.65 and not w.reacted:
			w.reacted = true
			_chat(w.post[1])
	if shown < COUNT and elapsed >= next_post:
		var lifetime := 5.0 if shown == 0 else 3.5
		windows.append({"rect": Rect2(SLOTS[shown % 3], BOX), "post": deck[shown],
			"deadline": elapsed + lifetime, "duration": lifetime, "reacted": false,
			"born": elapsed, "zoom": 1.0})
		next_post = elapsed + (3.0 if shown == 0 else lerpf(2.0, 1.2, (shown - 1) / 10.0))
		shown += 1
	hovered = _hit(pointer)
	desktop.mouse_default_cursor_shape = CURSOR_POINTING_HAND if hovered >= 0 else CURSOR_ARROW
	for i in windows.size():
		var w := windows[i]
		w.zoom = move_toward(w.zoom, 1.025 if i == hovered else 1.0, delta * 0.32)
	desktop.queue_redraw()

func _bounds(w: Dictionary) -> Rect2:
	var rect: Rect2 = w.rect
	var extent: Vector2 = BOX * w.zoom
	return Rect2(rect.get_center() - extent / 2, extent)

func _hit(point: Vector2) -> int:
	for i in range(windows.size() - 1, -1, -1):
		if _bounds(windows[i]).has_point(point):
			return i
	return -1

func _input_desktop(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		pointer = event.position
		return
	if ended or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var index := _hit(event.position)
	if index < 0:
		return
	var w := windows[index]
	if elapsed - w.born < 0.14:
		return
	flashes.append({"rect": _bounds(w), "start": elapsed})
	closed += 1
	_score()
	windows.remove_at(index)
	desktop.queue_redraw()
	if closed == COUNT:
		_chat("Чисто сработано!")
		_finish(true)

func _finish(won: bool) -> void:
	ended = true
	flashes.clear()
	scroll = 0.0
	desktop.mouse_default_cursor_shape = CURSOR_ARROW
	set_process(false)
	hud.goal = "Эфир спасён!" if won else "Илья успел прочитать!"
	_score()
	desktop.queue_redraw()
	await get_tree().create_timer(1.6 if won else 2.5).timeout
	completed.emit(won)

func _panel(rect: Rect2, color: String, radius := 0, shadow := 0) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	style.shadow_size = shadow
	style.shadow_offset = Vector2(0, shadow * 0.55)
	style.shadow_color = Color("10112e55")
	desktop.draw_style_box(style, rect)

func _text(x: float, y: float, message: String, px: int, color := Color.WHITE) -> void:
	desktop.draw_string(ThemeDB.fallback_font, Vector2(x, y), message, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

func _paint() -> void:
	_panel(Rect2(0, 0, 1460, 756), "51465f", 32, 18)
	_panel(Rect2(3, 4, 1454, 748), "19182a", 30)
	_panel(Rect2(23, 23, 1414, 686), "101225", 10)
	desktop.draw_circle(Vector2(1400, 730), 4, Color("74ffca"))
	_text(650, 737, "M A D   •   T V", 19, Color("aaa1b7"))
	_wallpaper()
	_panel(Rect2(52, 48, 155, 40), "ce254d", 9)
	desktop.draw_circle(Vector2(72, 68), 6, Color.WHITE)
	_text(88, 76, "В ЭФИРЕ", 22)
	_panel(Rect2(216, 48, 222, 40), "112454bf", 9)
	_text(232, 76, "maddy   /   12 408", 22)
	_panel(Rect2(31, 651, 987, 49), "1846bb")
	_panel(Rect2(31, 651, 987, 4), "70abff")
	_panel(Rect2(31, 651, 140, 49), "308736", 8)
	_text(68, 685, "Пуск", 26)
	_panel(Rect2(187, 658, 260, 37), "356cda", 5)
	_text(205, 684, "Модерация эфира", 21)
	_text(880, 684, "00:%02d" % int(maxf(0, elapsed)), 22)
	_chat_panel()
	for flash in flashes:
		var age: float = (elapsed - flash.start) / 0.18
		desktop.draw_rect(flash.rect.grow(12 * age), Color(1, 0.94, 0.75, 1 - age), false, 4)
	for w in windows:
		_popup(w)

func _wallpaper() -> void:
	for i in 124:
		desktop.draw_rect(Rect2(31, 31 + i * 5, 987, 5), Color("2865c9").lerp(Color("b8edff"), i / 98.0))
	for cloud in [Vector2(185, 210), Vector2(722, 144), Vector2(493, 323), Vector2(862, 285)]:
		desktop.draw_set_transform(cloud, 0, Vector2(1.0, 0.53))
		for p in [Vector2(-67, 0), Vector2(38, -20), Vector2(78, 4), Vector2(-14, -34)]:
			desktop.draw_circle(p, 54, Color("e2f1ff"))
	desktop.draw_set_transform(Vector2.ZERO)
	for i in 2:
		var points := PackedVector2Array([Vector2(31, 651)])
		var colors := PackedColorArray([Color("286437")])
		for j in 101:
			var x := j / 100.0
			points.append(Vector2(31 + 987 * x, 475 + 68 * i + 72 * cos(x * 3.8 + i * 3)))
			colors.append(Color("91bc50") if i == 0 else Color("b8dc50").lerp(Color("589827"), x))
		points.append(Vector2(1018, 651))
		colors.append(Color("216037"))
		desktop.draw_polygon(points, colors)

func _chat_panel() -> void:
	_panel(Rect2(1028, 31, 401, 669), "201f38", 9)
	_text(1053, 78, "Чат трансляции", 27)
	for i in 3:
		desktop.draw_circle(Vector2(1377 + i * 10, 69), 3, Color("b2a1cf"))
	_panel(Rect2(1045, 101, 367, 2), "403856")
	for i in lines.size():
		var line: Array = lines[i]
		var y := 144 + i * 43 + scroll
		var user: String = line[0] + "  "
		var width := ThemeDB.fallback_font.get_string_size(user, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		_text(1050, y, user, 21, line[2])
		var message: String = line[1]
		var px := 21
		while ThemeDB.fallback_font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 362 - width:
			px -= 1
		_text(1050 + width, y, message, px, Color("f6f2ff"))
	_panel(Rect2(1046, 647, 364, 37), "373451", 9)
	_text(1063, 673, "Только для зрителей", 19, Color("beb5d9"))

func _popup(w: Dictionary) -> void:
	var rect := _bounds(w)
	desktop.draw_set_transform(rect.position, 0, Vector2.ONE * w.zoom)
	if w.zoom > 1:
		_panel(Rect2(-3, -3, 626, 194), "fff7d1", 15)
	_panel(Rect2(Vector2.ZERO, BOX), "173aaa", 12, 12)
	_panel(Rect2(3, 3, 614, 52), "2671e8", 10)
	_panel(Rect2(5, 48, 610, 135), "fffaed")
	_text(20, 34, "Новое сообщение   •   Стрим Меддисона", 22)
	_panel(Rect2(572, 6, 40, 36), "d9442e", 6)
	for s in [-1, 1]:
		desktop.draw_line(Vector2(583, 24 - 9*s), Vector2(601, 24 + 9*s), Color.WHITE, 4, true)
	desktop.draw_multiline_string(ThemeDB.fallback_font, Vector2(24, 91), w.post[0], HORIZONTAL_ALIGNMENT_LEFT, 485, 27, 3, Color("1d2549"))
	var remain := maxf(0, w.deadline - elapsed)
	var center := Vector2(559, 116)
	var ink := Color("ce2847") if remain <= 1.65 else Color("285bcd")
	desktop.draw_circle(center, 35, Color("deddee"), false, 8, true)
	desktop.draw_arc(center, 35, -PI/2, -PI/2 + TAU * remain / w.duration, 80, ink, 8, true)
	_text(550, 126, str(ceili(remain)), 29, ink)
	desktop.draw_set_transform(Vector2.ZERO)
