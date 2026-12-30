extends Control

const Data = preload("fit_data.gd")
const Igor = preload("igor.gd")
const Catalog = preload("catalog.gd")
const INK := Color("642c49")
const GOLD := Color("ffdca0")
const CYAN := Color("46efeb")
var model := Igor.new()
var background := TextureRect.new()
var overlay := Control.new()
var panel := PanelContainer.new()
var body := VBoxContainer.new()
var status := Label.new()
var title := Label.new()
var icon := TextureRect.new()
var picker := OptionButton.new()
var ids := []
var outfit := []
var current := {}
var saved := {}
var defaults := {}
var past := []
var future := []
var selected := []
var point := -1
var tab_buttons := []
var cut_index := 0
var tab := 0
var side := 0
var editing_hand := false
var zoom := 1.0
var origin := Vector2.ZERO
var drag := ""
var pan_start := Vector2.ZERO
var start := Vector2.ZERO
var snapshot := {}
var free_mode := false
var handle_base := {}
var radius := 0.0
var linked := false

var pivot_pick := false
var dialog: ConfirmationDialog
var preset_menu: OptionButton
var fields := {}
var updating := false

func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme=Theme.new()
	theme.default_font_size=19
	for type in ["Button","OptionButton","CheckButton","Label","CheckBox"]:
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			theme.set_color(key,type,INK)
		for state in ["normal","pressed","hover","hover_pressed","focus"]:
			var style := StyleBoxFlat.new()
			style.bg_color=Color("f3bbca") if state in ["pressed","hover_pressed"] else Color("fff0df") if state=="hover" else Color("ffe1dc")
			style.set_corner_radius_all(10)
			style.set_content_margin_all(7)
			style.border_color=Color("c48381")
			style.set_border_width_all(1)
			if type in ["Button","OptionButton"]:
				theme.set_stylebox(state,type,style)
	background.texture=preload("../room/background.png")
	background.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(background)
	background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var fill := ColorRect.new()
	background.add_child(fill)
	fill.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	fill.color=Color("e8dbe5")
	add_child(model)
	model.size=Igor.CANVAS
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	overlay.draw.connect(_paint)
	overlay.gui_input.connect(_mouse)
	add_child(panel)
	var frame := StyleBoxFlat.new()
	frame.bg_color=Color("f9d1cf")
	frame.set_corner_radius_all(24)
	frame.set_content_margin_all(18)
	frame.set_border_width_all(5)
	frame.border_color=Color("b57771")
	panel.add_theme_stylebox_override("panel",frame)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	stack.add_theme_constant_override("separation",9)
	var header := row(stack)
	header.add_child(icon)
	icon.custom_minimum_size=Vector2(86,92)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var info := VBoxContainer.new()
	header.add_child(info)
	info.size_flags_horizontal=SIZE_EXPAND_FILL
	info.add_child(picker)
	info.add_child(title)
	title.add_theme_font_size_override("font_size",17)
	for id in outfit:
		ids.append(id)
		picker.add_item(Catalog.ITEMS[id].title)
	picker.item_selected.connect(func(i):
		picker.select(ids.find(current.id))
		guard(load_item.bind(ids[i])))
	var tabs := row(stack)
	for i in 4:
		tab_buttons.append(button(tabs,["Положение","Руки","Сетка","Вырезы"][i],switch.bind(i)))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	stack.add_child(scroll)
	scroll.add_child(body)
	body.size_flags_horizontal=SIZE_EXPAND_FILL
	stack.add_child(status)
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.y=52
	var actions := row(stack)
	button(actions,"Отменить",history.bind(false))
	button(actions,"Повторить",history.bind(true))
	button(actions,"Сбросить",func(): guard(reset_all))
	actions=row(stack)
	button(actions,"Сохранить",save)
	button(actions,"Закрыть",func(): guard(queue_free))
	resized.connect(layout)
	layout()
	load_item(ids[0])

func row(parent) -> HBoxContainer:
	var box := HBoxContainer.new()
	parent.add_child(box)
	box.add_theme_constant_override("separation",8)
	return box

func button(parent,text,action) -> Button:
	var b := Button.new()
	b.text=text
	b.focus_mode=FOCUS_NONE
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	parent.add_child(b)
	b.pressed.connect(action)
	return b

func toggle(parent,text,value,action):
	var b := button(parent,text,func(): pass)
	b.toggle_mode=true
	b.button_pressed=value
	b.toggled.connect(action)

func option(parent,items,index,action):
	var b := OptionButton.new()
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	parent.add_child(b)
	for item in items:
		b.add_item(item)
	b.select(index)
	b.item_selected.connect(action)
	return b

func label(parent,text):
	var l := Label.new()
	l.text=text
	parent.add_child(l)
	return l

func layout():
	panel.size=Vector2(570,size.y-32)
	panel.position=Vector2(size.x-panel.size.x-16,16)
	full()

func full():
	focus_at(Data.CENTER,minf(size.y/1675,panel.position.x/939)*0.98*get_screen_transform().get_scale().x)

func focus_at(p: Vector2,z: float):
	zoom=z/get_screen_transform().get_scale().x
	origin=Vector2(panel.position.x,size.y)*0.5-p*zoom
	refresh()

func load_item(id: String):
	picker.select(ids.find(id))
	var item: Dictionary=Catalog.ITEMS[id]
	icon.texture=item.icon
	if item.has("region"):
		var crop := AtlasTexture.new()
		crop.atlas=item.icon
		crop.region=item.region
		icon.texture=crop
	var tex: Texture2D=load(item.layer_path) if item.has("layer_path") else item.layer
	defaults=Data.blank(id,tex)
	var garment: bool = item.tab == 0 and id not in Catalog.OTHER_CLOTHING
	tab_buttons[1].disabled=not garment
	if tab==1 and not garment:
		tab=0
	pivot_pick=false
	if not garment:
		var bounds := Rect2(tex.get_image().get_used_rect())
		if not bounds.has_area():
			bounds=Rect2(Vector2.ZERO,tex.get_size())
		bounds.position+=Igor.layer_offset(item.slots[0], tex)
		if id in Igor.FITS:
			var start := minf(1400,item.get("base_height",1400))-80
			bounds=Rect2(100,start,739,1675-start)
		defaults.rect=bounds.grow(14).intersection(Rect2(Vector2.ZERO,Igor.CANVAS))
		defaults.pivot=defaults.rect.get_center()
	saved=Data.lookup(id)
	if saved.is_empty():
		saved=defaults.duplicate(true)
	current=saved.duplicate(true)
	past.clear()
	future.clear()
	selected.clear()
	point=-1
	status.text="Колесо — вид   •   Ctrl + колесо — размер вещи   •   Средняя кнопка — панорама"
	var path := Data.DIR+id+".tres"
	if FileAccess.file_exists(path) and Data.read(path,id).is_empty():
		status.text="Файл повреждён. Используется копия или исходный вид."
	dress()
	rebuild()

func dress():
	model.wear(outfit)
	if model.change:
		model.change.kill()
	model.blend=1
	refresh()

func refresh():
	model.position=origin
	model.scale=Vector2.ONE*zoom
	if current.is_empty():
		return
	model.draft=current
	model.queue_redraw()
	overlay.queue_redraw()
	var slots := PackedStringArray()
	for slot in Catalog.ITEMS[current.id].slots:
		slots.append({"top":"верх","bottom":"низ","outerwear":"жакет","gloves":"перчатки",
			"hair":"причёска","bag":"сумочка","jewelry":"украшение","feet":"обувь",
			"tone":"тон","brows":"брови","eyes":"тени","eyeliner":"подводка","lips":"губы","special":"особый макияж"}.get(slot,slot))
	title.text=current.id+"   /   "+", ".join(slots)+("   • Изменено" if current!=saved else "")
	if current.source!=defaults.source:
		status.text="Рисунок заменён. Сохраните привязку или сбросьте посадку."
	if tab==1 and not editing_hand and is_instance_valid(preset_menu):
		preset_menu.select(active(side).mode)
	updating=true
	for k in fields:
		for f in fields[k]:
			f.value=value(k)
	updating=false

func guard(action: Callable):
	get_viewport().gui_release_focus()
	if current==saved:
		action.call()
		return
	prompt("Есть несохранённые изменения",func(): save(action),action)

func prompt(message,yes,no=Callable()):
	dialog=ConfirmationDialog.new()
	add_child(dialog)
	dialog.dialog_text=message
	dialog.ok_button_text="Сохранить"
	dialog.cancel_button_text="Остаться"
	dialog.confirmed.connect(yes)
	if no.is_valid():
		dialog.add_button("Не сохранять",true,"discard")
		dialog.custom_action.connect(func(_name): dialog.hide(); no.call())
	dialog.visibility_changed.connect(func():
		if not dialog.visible: dialog.queue_free())
	dialog.popup_centered()

func save(action=Callable(),confirmed:=false):
	get_viewport().gui_release_focus()
	if current.source!=defaults.source and not confirmed:
		prompt("Рисунок заменён. Привязать посадку к новому рисунку?",save.bind(action,true))
		return
	if not legal_mesh():
		status.text="Сетка пересекается. Измените точки или сбросьте сетку."
		return
	var copy := current.duplicate(true)
	copy.source=defaults.source
	var error := Data.save(copy)
	if error:
		status.text=error
		return
	saved=Data.lookup(copy.id)
	current=saved.duplicate(true)
	status.text="Сохранено   •   "+copy.id+".tres"
	refresh()
	if action.is_valid():
		action.call()

func commit(old: Dictionary):
	if old!=current:
		past.append(old)
		if past.size()>120:
			past.pop_front()
		future.clear()
	refresh()

func history(redo: bool):
	var stack := future if redo else past
	if stack.is_empty():
		return
	(past if redo else future).append(current)
	current=stack.pop_back()
	selected.clear()
	point=-1
	rebuild()

func reset_all():
	var old := saved.duplicate(true)
	current=defaults.duplicate(true)
	point=-1
	selected.clear()
	commit(old)
	rebuild()

func switch(i):
	tab=i
	pivot_pick=false
	point=-1
	rebuild()


func arm(which: int,mode:=0) -> Dictionary:
	var cuts := Igor.CUFF_CUTS.get(current.id,[[],[]]) as Array
	var raw: Array=cuts[which]
	var tailored: bool=current.id in ["uniform-suit","black-blazer-white-top","check-tweed","outerwear-blazer"]
	if tailored and mode in [0,5]:
		mode=4
	var a := {"before":PackedVector2Array(),"after":PackedVector2Array(),"line":PackedVector2Array(),
		"offset":Vector2.ZERO,"mode":mode,"arm":0,"hand":0}
	if mode in [0,5] and raw.size()>0:
		var span := Igor.cuff_span(current.id,which,raw)
		var first := span.x
		var last := span.y
		for i in raw.size():
			var key := "before" if i<first else "after" if i>=last else "line"
			a[key].append(Vector2(raw[i][0],raw[i][1]))
	elif which:
		var y: float=[600,400,510,600,805,600][mode]
		if mode in [0,5]:
			y=model._parts(outfit).wrist.get("wrist_start",600)
		for p in [Vector2(708,853),Vector2(710,836),Vector2(707,800),Vector2(700,770),Vector2(680,727),Vector2(661,668),Vector2(650,625),Vector2(638,600),Vector2(633,580),Vector2(638,535),Vector2(658,510),Vector2(674,450)]:
			if p.y>y+3:
				a.before.append(p)
		var x := 674 if y<510 else 655 if y<=510 else 635 if y<=600 else 696
		a.line=PackedVector2Array([Vector2(x,y),Vector2(706,y-5),Vector2(771,y)])
		a.after=PackedVector2Array([Vector2(780,853)])
	else:
		var y: float=[575,405,485,575,640,575][mode]
		a.line=PackedVector2Array([Vector2(72,y),Vector2(140,y+5),Vector2(206,y+12)])
		if mode==4:
			a.line=PackedVector2Array([Vector2(177,673),Vector2(211,640),Vector2(239,610)])
		else:
			if y<520:
				a.line[-1]=Vector2(208,y+12)
				a.after.append(Vector2(190,557))
			a.after.append(Vector2(236,623))
		a.after.append_array(PackedVector2Array([Vector2(265,646),Vector2(265,668),Vector2(235,698),Vector2(72,705)]))
	if tailored and mode==4 and not which:
		a.line=PackedVector2Array([Vector2(190,691),Vector2(218,659),Vector2(249,629)])
	return a

func set_mask(a: Dictionary):
	if editing_hand:
		current.get_or_add("wrists",[{},{}])[side]=a
		if current.wrists==[{},{}]:
			current.erase("wrists")
	else:
		current.arms[side]=a

func active(i: int) -> Dictionary:
	if editing_hand:
		var cut: Dictionary=current.get("wrists",[{},{}])[i]
		if not cut.is_empty():
			return cut
		var line := [Vector2(198,697),Vector2(225,658),Vector2(253,627),Vector2(295,597)]
		var tail := [Vector2(400,555),Vector2(400,733),Vector2(172,733)]
		if i:
			line=[Vector2(683,833),Vector2(713,833),Vector2(748,833),Vector2(785,833)]
			tail=[Vector2(810,1030),Vector2(650,1030)]
		return {"wrist":true,"line":PackedVector2Array(line),"before":PackedVector2Array(),
			"after":PackedVector2Array(tail),"offset":Vector2.ZERO,"mode":5,"arm":0,"hand":0}
	if not current.arms[i].is_empty():
		return current.arms[i]
	var a := arm(i)
	a.mode=0
	return a

func select_mask(hand: bool):
	editing_hand=hand
	point=-1
	rebuild()

func rebuild():
	for i in 4:
		tab_buttons[i].self_modulate=Color("f4b1bf") if tab==i else Color.WHITE
	fields.clear()
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	match tab:
		0:
			field("x","X, px",-939,939)
			field("y","Y, px",-1675,1675)
			field("w","Ширина, %",5,500)
			field("h","Высота, %",5,500)
			field("angle","Угол, °",-180,180)
			var r := row(body)
			toggle(r,"Пропорции",linked,func(v): linked=v)
			button(r,"Выбрать опору",func(): pivot_pick=true; status.text="Укажите опору на ткани")
			button(body,"Сбросить положение",func(): guard(reset_part))
		1:
			var r := row(body)
			for i in 2:
				button(r,("●  " if side==i else "")+["Слева на экране","Справа на экране"][i],choose_side.bind(i))
			r=row(body)
			button(r,("●  " if not editing_hand else "")+"Предплечье",select_mask.bind(false))
			button(r,("●  " if editing_hand else "")+"Кисть",select_mask.bind(true))
			var a := active(side)
			if not editing_hand:
				preset_menu=option(body,["Как в игре","Без рукава","Короткий","До локтя","До запястья","Вручную"],a.mode,preset)
			for key in (["hand"] if editing_hand else ["arm","hand"]):
				r=row(body)
				label(r,"Предплечье" if key=="arm" else "Кисть")
				option(r,["По умолчанию","Поверх ткани","За тканью"],current.arms[side].get(key,0),overlap.bind(key))
			field("softness","Мягкость, px",0,24)
			field("dx","Граница X",-250,250)
			field("dy","Граница Y",-250,250)
			button(body,"Сбросить кисть" if editing_hand else "Сбросить эту руку",func(): guard(reset_part))
			status.text="Двойной щелчок на линии или под её концом — новая точка. Delete — удалить."
		3:
			var cuts: Array=current.get("cuts",[])
			cut_index=clampi(cut_index,0,maxi(0,cuts.size()-1))
			button(body,"Добавить вырез",add_cut)
			if not cuts.is_empty():
				var names := []
				for i in cuts.size():
					names.append("Вырез %d"%(i+1))
				option(body,names,cut_index,choose_cut)
				button(body,"Удалить вырез",remove_cut)
			status.text="Перетащите контур или точку. Двойной щелчок по краю добавляет точку. Delete удаляет точку."
		2:
			toggle(body,"Свободная точка",free_mode,toggle_free)
			field("radius","Радиус, px",0,300)
			if not free_mode:
				var r := row(body)
				button(r,"Закрепить",pins.bind(true))
				button(r,"Открепить",pins.bind(false))
				button(r,"Сбросить точки",pins.bind(null))
			button(body,"Уплотнить сетку   •   %d × %d"%[current.cols,current.cols*1.5],denser)
			button(body,"Сбросить сетку",func(): guard(reset_part))
			if free_mode:
				status.text="Тяните ткань. Колесо — радиус, Ctrl + колесо — масштаб. Delete убирает метку."
			else:
				status.text="Shift + щелчок — несколько точек. Золотые точки закреплены."
	refresh()

func choose_side(i):
	side=i
	point=-1
	rebuild()

func preset(i):
	var old := current.duplicate(true)
	var a := arm(side,i)
	a.softness=active(side).get("softness",Data.DEFAULT_SOFTNESS)
	a.mode=i
	current.arms[side]={} if i==0 else a
	point=-1
	commit(old)
	rebuild()

func overlap(i,key):
	var old := current.duplicate(true)
	var a: Dictionary = arm(side) if current.arms[side].is_empty() else current.arms[side]
	if current.arms[side].is_empty():
		a.mode=0
	a[key]=i
	current.arms[side]=a
	commit(old)

func reset_part():
	var old := saved.duplicate(true)
	current=old.duplicate(true)
	if tab==1:
		set_mask({})
	else:
		if tab==2:
			current.erase("handles")
			point=-1
		for key in (["cols","delta","pins","rect"] if tab==2 else ["pos","scale","pivot","angle"]):
			current[key]=defaults.duplicate(true)[key]
	selected.clear()
	commit(old)
	rebuild()

func pins(mode):
	var old := current.duplicate(true)
	for i in selected:
		if mode==null:
			current.delta.erase(i)
		elif mode and i not in current.pins:
			current.pins.append(i)
		elif not mode:
			current.pins.erase(i)
	if not legal_mesh():
		current=old
	commit(old)

func legal_mesh() -> bool:
	if not Data.valid_grid(current):
		return false
	if current.id in Igor.DIRECT_LAYERS or current.id not in model.outfit_layers:
		return true
	var base := Igor.GarmentFit.original(current.id,model.outfit_layers[current.id],true)
	return not base or model.fitted.prepare(current.id,current,base)!=null

func denser():
	if current.cols>=32:
		status.text="Максимальная плотность"
		return
	var old := current.duplicate(true)
	refine_grid(old)
	selected.clear()
	if not legal_mesh():
		current=old
		status.text="Нельзя уплотнить сетку без пересечений"
	commit(old)
	rebuild()

func refine_grid(old: Dictionary):
	current.cols*=2
	current.delta={}
	current.pins=[]
	var triangular: bool= current.id in Igor.DIRECT_LAYERS or current.id not in model.outfit_layers
	var w: int=current.cols+1
	for i in count():
		var v := preload("fit_mesh.gd").displacement(old,Data.vertex(current,i))
		# Direct layers use the diagonal between opposite corners, not bilinear sampling.
		var y := floori(float(i)/w)
		if triangular and (i%w)%2 and y%2:
			var a := floori(y*0.5)*(int(old.cols)+1)+floori((i%w)*0.5)
			v=(old.delta.get(a,Vector2.ZERO)+old.delta.get(a+old.cols+2,Vector2.ZERO))*0.5
		if v!=Vector2.ZERO:
			current.delta[i]=v
	for i in old.pins:
		current.pins.append(2*(i%(old.cols+1))+2*floori(float(i)/(old.cols+1))*(current.cols+1))

func toggle_free(enabled: bool):
	free_mode=enabled
	point=-1
	selected.clear()
	if enabled and radius==0:
		radius=40
	rebuild()

# Material coordinates stay attached to the fabric as the grid moves.
func binding_at(h: Vector2) -> Dictionary:
	var cell := h*Vector2(current.cols,current.cols*1.5)
	var corner := cell.floor().min(Vector2(current.cols-1,current.cols*1.5-1))
	var f := cell-corner
	var w: int=current.cols+1
	var i := int(corner.x)+int(corner.y)*w
	var middle := i+1 if f.x>=f.y else i+w
	return {i:1.0-maxf(f.x,f.y),middle:absf(f.x-f.y),i+w+1:minf(f.x,f.y)}

func handle_pos(h: Vector2) -> Vector2:
	var binding := binding_at(h)
	var pos := Vector2.ZERO
	for i in binding:
		pos+=Data.vertex(current,i)*binding[i]
	return pos

func material_at(pos: Vector2) -> Vector2:
	var w: int=current.cols+1
	for i in count():
		if i%w==0 or i<w:
			continue
		var a := Data.vertex(current,i-w-1)
		var c := Data.vertex(current,i)
		for j in [i-w,i-1]:
			var b := Data.vertex(current,j)
			var f := Transform2D(b-a,c-a,a).affine_inverse()*pos
			if f.x>=-0.00001 and f.y>=-0.00001 and f.x+f.y<=1.00001:
				var local := Vector2(f.y,f.y)+(Vector2.RIGHT if j==i-w else Vector2.DOWN)*f.x
				var corner := Vector2(i%w-1,floori(float(i)/w)-1)
				return ((corner+local)/Vector2(w-1,current.cols*1.5)).clamp(Vector2.ZERO,Vector2.ONE)
	return Vector2.INF

func pick_handle():
	var t := Data.transform(current)
	var pos := t.affine_inverse()*((start-origin)/zoom)
	point=-1
	var best := 12.0
	for n in current.get("handles",[]).size():
		var dist := t.basis_xform(handle_pos(current.handles[n])-pos).length()*zoom
		if dist<best:
			point=n
			best=dist
	if point<0:
		if material_at(pos)==Vector2.INF:
			status.text="Поставьте точку внутри сетки"
			refresh()
			return
		while current.cols<32 and Data.step(current).length()>maxf(radius,12):
			var old := current.duplicate(true)
			refine_grid(old)
			if not legal_mesh():
				current=old
				break
		var h := material_at(pos)
		if h==Vector2.INF:
			current=snapshot
			refresh()
			return
		if not current.has("handles"):
			current.handles=[]
		point=current.handles.size()
		current.handles.append(h)
	handle_base=current.duplicate(true)
	drag="handle"
	refresh()

func pull_handle(delta: Vector2):
	var binding := binding_at(current.handles[point])
	var center := handle_pos(current.handles[point])
	var weights := {}
	var response := 0.0
	for i in count():
		if i in current.pins:
			continue
		var dist := center.distance_to(Data.vertex(current,i))
		var weight := 1.0-smoothstep(0,radius,dist) if radius>0 else 0.0
		weight=maxf(weight,binding.get(i,0.0))
		if weight>0:
			weights[i]=weight
			response+=weight*binding.get(i,0.0)
	# Match cursor motion at the interpolated point, limiting gain near pins.
	for i in weights:
		current.delta[i]=current.delta.get(i,Vector2.ZERO)+delta*weights[i]/maxf(response,0.25)

func field(key,text,low,high):
	var r := row(body)
	label(r,text).custom_minimum_size.x=125
	var slider := HSlider.new()
	slider.size_flags_horizontal=SIZE_EXPAND_FILL
	var spin := SpinBox.new()
	spin.custom_minimum_size.x=126
	fields[key]=[slider,spin]
	for f in fields[key]:
		r.add_child(f)
		f.min_value=low
		f.max_value=high
		f.step=0.1 if key in ["angle","w","h"] else 1
		f.value=value(key)
		f.value_changed.connect(change.bind(key))
	slider.drag_started.connect(func(): snapshot=current.duplicate(true); drag="slider")
	slider.drag_ended.connect(func(_changed): drag=""; commit(snapshot))

func value(k):
	match k:
		"x": return current.pos.x
		"y": return current.pos.y
		"w": return current.scale.x*100
		"h": return current.scale.y*100
		"angle": return current.angle
		"softness": return active(side).get("softness",Data.DEFAULT_SOFTNESS)
		"dx": return active(side).offset.x
		"dy": return active(side).offset.y
	return radius

func change(v,k):
	if updating:
		return
	var old := current.duplicate(true)
	match k:
		"x": current.pos.x=v
		"y": current.pos.y=v
		"angle": current.angle=v
		"w","h":
			if linked:
				current.scale*=v/value(k)
				if minf(current.scale.x,current.scale.y)<0.05 or maxf(current.scale.x,current.scale.y)>5:
					current=old
			elif k=="w": current.scale.x=v/100
			else: current.scale.y=v/100
		"radius": radius=v
		_:
			var a := active(side).duplicate(true)
			if k=="softness":
				a.softness=v
			else:
				a.offset[0 if k=="dx" else 1]=v
			a.mode=5
			if Data.valid_arm(a) and not Data.visible_area(a,side).is_empty():
				set_mask(a)
	if drag=="slider":
		refresh()
	else:
		commit(old)


func count() -> int:
	return int((current.cols+1)*(current.cols*1.5+1))

func screen(i: int) -> Vector2:
	return origin+zoom*(Data.transform(current)*Data.vertex(current,i))

func choose_cut(i: int):
	cut_index=i
	point=-1
	rebuild()

func add_cut():
	var old := current.duplicate(true)
	var cuts: Array=current.get("cuts",[])
	var center := (Vector2(panel.position.x,size.y)*0.5-origin)/zoom
	var transform_fit := Data.transform(current)
	var visible_rect := (transform_fit*Rect2(current.rect)).intersection(Rect2(-origin/zoom,Vector2(panel.position.x,size.y)/zoom))
	if visible_rect.has_area():
		center=visible_rect.get_center()
	center.x+=(cuts.size()%4)*24.0/zoom
	var inverse := transform_fit.affine_inverse()
	var poly := PackedVector2Array()
	for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		poly.append(inverse*(center+corner*60.0/zoom))
	if not Data.valid_cut(poly):
		status.text="Верните вещь в центр экрана"
		return
	cuts.append(poly)
	current.cuts=cuts
	commit(old)
	choose_cut(cuts.size()-1)

func remove_cut():
	var old := current.duplicate(true)
	current.cuts.remove_at(cut_index)
	if current.cuts.is_empty():
		current.erase("cuts")
	commit(old)
	choose_cut(cut_index)

func cut_screen(poly: PackedVector2Array) -> PackedVector2Array:
	var pts := Data.transform(current)*poly
	for i in pts.size():
		pts[i]=origin+zoom*pts[i]
	return pts

func pick_cut(double_click: bool):
	if not current.has("cuts"):
		return
	var pts := cut_screen(current.cuts[cut_index])
	point=-1
	for i in pts.size():
		if pts[i].distance_to(start)<10:
			point=i
			drag="cut"
			refresh()
			return
	for i in pts.size():
		var hit := Geometry2D.get_closest_point_to_segment(start,pts[i-1],pts[i])
		if hit.distance_to(start)<9:
			if double_click:
				var poly: PackedVector2Array=current.cuts[cut_index].duplicate()
				poly.insert(i,Data.transform(current).affine_inverse()*((hit-origin)/zoom))
				if update_cut(poly):
					point=i
					commit(snapshot)
			else:
				drag="cut"
			return
	for i in current.cuts.size():
		if Geometry2D.is_point_in_polygon(start,cut_screen(current.cuts[i])):
			choose_cut(i)
			drag="cut"
			return
	refresh()

func update_cut(poly: PackedVector2Array) -> bool:
	if not Data.valid_cut(poly):
		status.text="Нужны минимум три точки без пересечения границ"
		return false
	current.cuts[cut_index]=poly
	return true

func _paint():
	if current.is_empty():
		return
	if tab==0:
		var center: Vector2=origin+zoom*(current.pos+current.pivot)
		overlay.draw_arc(center,10,0,TAU,32,GOLD,3,true)
		return
	if tab==3:
		var cuts: Array=current.get("cuts",[])
		for i in cuts.size():
			var pts := cut_screen(cuts[i])
			var color := CYAN if i==cut_index else GOLD
			overlay.draw_polyline(pts+PackedVector2Array([pts[0]]),color,2,true)
			if i==cut_index:
				for j in pts.size():
					dot(pts[j],GOLD if j==point else CYAN)
		return
	for n in 2:
		var a := active(n)
		var pts := PackedVector2Array()
		for p in a.line:
			pts.append(origin+zoom*(p+a.offset))
		var native: bool=current.id in Igor.CUFF_CUTS and not Igor.CUFF_CUTS[current.id][n].is_empty()
		if tab==1 and n==side and a.arm!=2 and (native or a.mode!=0 or a.arm==1):
			var poly := Data.visible_area(a,n)
			var uv := PackedVector2Array()
			for i in poly.size():
				uv.append(poly[i]/Igor.CANVAS)
				poly[i]=origin+zoom*poly[i]
			if not Geometry2D.triangulate_polygon(poly).is_empty():
				overlay.draw_colored_polygon(poly,Color(CYAN,0.25),uv,Igor.HANDS if editing_hand else Igor.BASE)
		overlay.draw_polyline(pts,CYAN if n==side else GOLD,2,true)
		if tab==1:
			for i in pts.size():
				dot(pts[i],GOLD if i==point and side==n else CYAN)
	if tab==2:
		var w: int=current.cols+1
		for i in count():
			var p := screen(i)
			if i%w:
				overlay.draw_line(p,screen(i-1),Color(CYAN,0.65),1.5,true)
			if i>=w:
				overlay.draw_line(p,screen(i-w),Color(CYAN,0.65),1.5,true)
			if not free_mode or i in current.pins:
				dot(p,GOLD if i in current.pins else Color.HOT_PINK if i in selected else CYAN)

		if free_mode:
			for n in current.get("handles",[]).size():
				var pos := origin+zoom*(Data.transform(current)*handle_pos(current.handles[n]))
				if point==n and radius>0:
					overlay.draw_set_transform(pos,deg_to_rad(current.angle),current.scale)
					overlay.draw_arc(Vector2.ZERO,radius*zoom,0,TAU,64,Color(Color.HOT_PINK,0.8),1.5,true)
					overlay.draw_set_transform(Vector2.ZERO)
				dot(pos,Color.HOT_PINK if point==n else Color.WHITE)

func dot(p,color):
	overlay.draw_circle(p,6,INK,true,-1,true)
	overlay.draw_circle(p,4,color,true,-1,true)

func _mouse(e):
	if e is InputEventMouseMotion:
		if drag=="pan":
			origin+=e.relative
			refresh()
		elif drag in ["move","mesh","handle","line","point","cut"]:
			move_by((e.position-start)/zoom)
		return
	if not e is InputEventMouseButton:
		return
	if tab==2 and free_mode and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and (not e.ctrl_pressed or drag=="handle"):
		if e.pressed:
			radius=clampf(radius+(5 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -5),0,300)
			if drag=="handle":
				move_by((e.position-start)/zoom)
			else:
				refresh()
		return
	if not e.pressed:
		if drag=="handle" and e.button_index!=MOUSE_BUTTON_LEFT:
			return
		if drag and drag!="slider":
			if drag!="pan":
				commit(snapshot)
			if drag=="handle" and snapshot.cols!=current.cols:
				rebuild()
			drag=""
		return
	if drag:
		return
	get_viewport().gui_release_focus()
	start=e.position
	if e.button_index==MOUSE_BUTTON_MIDDLE:
		pan_start=origin
		drag="pan"
	elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if e.ctrl_pressed and tab==0:
			var old := current.duplicate(true)
			var factor := 1.05 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.05
			var dims: Vector2=current.scale
			current.scale=dims*clampf(factor,0.05/minf(dims.x,dims.y),5.0/maxf(dims.x,dims.y))
			commit(old)
			return
		var next := clampf(zoom*(1.15 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1/1.15),0.15,10)
		origin=start-(start-origin)*next/zoom
		zoom=next
		refresh()
	elif e.button_index==MOUSE_BUTTON_LEFT:
		snapshot=current.duplicate(true)
		if tab==0:
			if pivot_pick:
				var t := Data.transform(current)
				current.pivot=t.affine_inverse()*((start-origin)/zoom)
				current.pos+=t.origin-Data.transform(current).origin
				pivot_pick=false
				commit(snapshot)
			else:
				drag="move"
		elif tab==2:
			if free_mode:
				pick_handle()
				return
			var best := 14.0
			var hit := -1
			for i in count():
				var dist := screen(i).distance_to(start)
				if dist<best:
					best=dist
					hit=i
			if not e.shift_pressed and hit not in selected:
				selected.clear()
			if hit>=0:
				if e.shift_pressed and hit in selected:
					selected.erase(hit)
				else:
					if hit not in selected:
						selected.append(hit)
					drag="mesh"
			refresh()
		elif tab==3:
			pick_cut(e.double_click)
		else:
			pick_arm(e.double_click)

func pick_arm(double_click: bool):
	var p := (start-origin)/zoom
	for n in 2:
		var a := active(n).duplicate(true)
		var q: Vector2=p-a.offset
		var nearest := 13.0/zoom
		var hit := -1
		for i in a.line.size():
			var dist := q.distance_to(a.line[i])
			if dist<nearest:
				hit=i
				nearest=dist
		if hit>=0 and not double_click:
			choose_side(n)
			point=hit
			drag="point"
			refresh()
			return
		for i in range(1,a.line.size()):
			var c := Geometry2D.get_closest_point_to_segment(q,a.line[i-1],a.line[i])
			if double_click and (c.distance_to(a.line[i-1])<2 or c.distance_to(a.line[i])<2):
				continue
			if q.distance_to(c)*zoom<9:
				choose_side(n)
				if double_click:
					a.line.insert(i,c)
					point=i
					apply_arm(a)
					commit(snapshot)
				else:
					drag="line"
				return

		# Extend either end vertically, even where no editable segment exists.
		if double_click:
			var left: Vector2 = a.line[0]
			var right: Vector2 = a.line[-1]
			var prepend := absf(q.x-left.x)<=absf(q.x-right.x)
			var endpoint := left if prepend else right
			if absf(q.x-endpoint.x)<=55 and q.y>endpoint.y+2 and q.y+a.offset.y<((1010 if n else 720) if editing_hand else (850 if n else 699)):
				choose_side(n)
				point=0 if prepend else a.line.size()
				a.line.insert(point,q)
				apply_arm(a)
				commit(snapshot)
				return

func apply_arm(a: Dictionary):
	a.mode=5
	if Data.valid_arm(a) and not Data.visible_area(a,side).is_empty():
		set_mask(a)
	else:
		current=snapshot.duplicate(true)
		status.text="Граница пересекается или точки слишком близко"

func move_by(v: Vector2):
	if tab==3:
		var poly: PackedVector2Array=snapshot.cuts[cut_index].duplicate()
		var shift := Data.transform(current).affine_inverse().basis_xform(v)
		for i in poly.size():
			if point<0 or point==i:
				poly[i]+=shift
		if update_cut(poly):
			refresh()
		return
	var last := current
	current=(handle_base if drag=="handle" else snapshot).duplicate(true)
	if tab==0:
		current.pos+=v.round()
	elif tab==1:
		var a := active(side)
		if point>=0 and point<a.line.size():
			a.line[point]+=v
		else:
			a.offset+=v
		apply_arm(a)
	else:
		var delta := Data.transform(current).affine_inverse().basis_xform(v)
		if free_mode:
			if point<0 or point>=current.get("handles",[]).size():
				return
			pull_handle(delta)
		else:
			for i in count():
				if i in current.pins:
					continue
				var weight := 1.0 if i in selected else 0.0
				if radius>0:
					for j in selected:
						var dist := Data.vertex(snapshot,i).distance_to(Data.vertex(snapshot,j))
						weight=maxf(weight,1-smoothstep(0,radius,dist))
				if weight>0:
					current.delta[i]=current.delta.get(i,Vector2.ZERO)+delta*weight
		if not legal_mesh():
			current=last
			status.text="Достигнут предел изгиба ячейки"
	refresh()

func _input(e):
	if not e is InputEventKey or not e.pressed or (is_instance_valid(dialog) and dialog.visible):
		return
	if get_viewport().gui_get_focus_owner() is LineEdit and not (e.ctrl_pressed and e.keycode==KEY_S):
		return
	if drag:
		if e.keycode==KEY_ESCAPE:
			if drag=="pan":
				origin=pan_start
			else:
				current=snapshot
				if drag=="handle":
					point=-1
			drag=""
			refresh()
		get_viewport().set_input_as_handled()
		return
	if e.ctrl_pressed and e.keycode in [KEY_Z,KEY_Y,KEY_S]:
		if e.keycode==KEY_S:
			get_viewport().gui_release_focus()
			save()
		else:
			history(e.keycode==KEY_Y)
	elif e.keycode==KEY_ESCAPE:
		guard(queue_free)
	elif e.keycode==KEY_DELETE and tab==2 and free_mode and point>=0:
		var old := current.duplicate(true)
		current.handles.remove_at(point)
		if current.handles.is_empty():
			current.erase("handles")
		point=-1
		commit(old)
	elif e.keycode==KEY_DELETE and tab==3 and point>=0 and current.has("cuts"):
		var old := current.duplicate(true)
		var poly: PackedVector2Array=current.cuts[cut_index].duplicate()
		poly.remove_at(point)
		if update_cut(poly):
			point=-1
			commit(old)
	elif e.keycode==KEY_DELETE and tab==1 and point>=0:
		snapshot=current.duplicate(true)
		var a := active(side)
		if a.line.size()>2 and point<a.line.size():
			a.line.remove_at(point)
			apply_arm(a)
			commit(snapshot)
			point=-1
	elif e.keycode in [KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT]:
		snapshot=current.duplicate(true)
		move_by({KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT}[e.keycode]*(10 if e.shift_pressed else 1))
		commit(snapshot)
	else:
		return
	get_viewport().set_input_as_handled()
