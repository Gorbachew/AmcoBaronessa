extends RefCounted

const DEFAULT_SOFTNESS := 5.0
const DIR := "res://wardrobe/fits/"
const CENTER := Vector2(469.5,837.5)
static var cache := {}

static func enabled() -> bool:
	return OS.has_feature("editor") and OS.has_feature("pc") and not Engine.is_editor_hint()

static func blank(id: String, tex: Texture2D) -> Dictionary:
	var rect := Rect2(tex.get_image().get_used_rect()).grow(14).intersection(Rect2(Vector2.ZERO,CENTER*2))
	return {"version":1,"id":id,"canvas":CENTER*2,"source":FileAccess.get_sha256(tex.resource_path),
		"pos":Vector2.ZERO,"scale":Vector2.ONE,"angle":0.0,"pivot":CENTER,"rect":rect,
		"cols":8,"delta":{},"pins":[],"arms":[{},{}]}

static func transform(d: Dictionary) -> Transform2D:
	var t := Transform2D(deg_to_rad(d.angle),d.scale,0,Vector2.ZERO)
	t.origin = d.pos + d.pivot - t * d.pivot
	return t

static func step(d: Dictionary) -> Vector2:
	return d.rect.size / Vector2(d.cols,d.cols*1.5)

static func vertex(d: Dictionary,i: int) -> Vector2:
	return d.rect.position + Vector2(i%(d.cols+1),floori(float(i)/(d.cols+1))) * step(d) + d.delta.get(i,Vector2.ZERO)

static func valid_grid(d: Dictionary) -> bool:
	var w: int = d.cols+1
	for key in d.delta:
		for i in [key,key-1,key-w,key-w-1]:
			if i < 0 or i%w == d.cols or i >= w*d.cols*1.5:
				continue
			var q := [vertex(d,i),vertex(d,i+1),vertex(d,i+w+1),vertex(d,i+w)]
			for j in 4:
				if (q[j]-q[j-1]).cross(q[(j+1)%4]-q[j]) < 0.5:
					return false
	return true

# Keep the original contour in the file so dragging back up restores it.
# The hidden guide must not double back across a lowered cuff endpoint.
static func polygon(a: Dictionary) -> PackedVector2Array:
	var p: PackedVector2Array = a.before.duplicate()
	if a.get("wrist",false):
		for v in a.line:
			p.append(v+a.offset)
		p.append_array(a.after)
		return p
	var first: Vector2 = a.line[0]+a.offset
	while p.size()>1 and (p[-1].y<=first.y or p[-1].distance_to(first)<2):
		p.resize(p.size()-1)
	for v in a.line:
		p.append(v+a.offset)
	var k := 0
	while k<a.after.size()-1 and (a.after[k].y<=p[-1].y or a.after[k].distance_to(p[-1])<2) and a.after[k].x>=p[-1].x:
		k+=1
	p.append_array(a.after.slice(k))
	return p

# Inner contours follow the two poses on 01-base. The alpha channel clips
# the outer edge. Never reveal the waist or skirt through a displaced cuff.
const LIMITS := [
	[Vector2(45,340),Vector2(253,340),Vector2(248,447),Vector2(221,501),
	Vector2(195,520),Vector2(215,562),Vector2(246,615),Vector2(266,644),
	Vector2(266,668),Vector2(235,699),Vector2(45,709)],
	[Vector2(707,853),Vector2(710,836),Vector2(707,800),Vector2(700,770),
	Vector2(680,727),Vector2(661,668),Vector2(650,625),Vector2(637,600),
	Vector2(633,580),Vector2(638,535),Vector2(658,510),Vector2(674,450),
	Vector2(668,365),Vector2(790,365),Vector2(790,853)]
]

static func visible_area(a: Dictionary,side: int) -> PackedVector2Array:
	var limit := PackedVector2Array(LIMITS[side])
	if a.get("wrist",false):
		var r := Rect2(620,750,210,310) if side else Rect2(130,530,300,225)
		limit=PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
	var pieces := Geometry2D.intersect_polygons(polygon(a),limit)
	if pieces.size()!=1 or Geometry2D.triangulate_polygon(pieces[0]).is_empty():
		return PackedVector2Array()
	var p := pieces[0]
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

static func valid_arm(a: Dictionary) -> bool:
	if a.is_empty():
		return true
	var softness = a.get("softness",DEFAULT_SOFTNESS)
	if typeof(softness) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(softness) or softness<0 or softness>24:
		return false
	for k in ["before","line","after"]:
		if not a.get(k) is PackedVector2Array or a[k].size()>64:
			return false
	if not a.get("offset") is Vector2 or not a.offset.is_finite() or a.line.size()<2 or a.get("mode") not in range(6):
		return false
	if a.get("hand") not in range(3) or a.get("arm") not in range(3):
		return false
	var p := polygon(a)
	for i in p.size():
		if not p[i].is_finite() or p[i].length()>2200 or p[i].distance_to(p[i-1])<2:
			return false
		for j in range(i+2,p.size()):
			if i==0 and j==p.size()-1:
				continue
			if Geometry2D.segment_intersects_segment(p[i-1],p[i],p[j-1],p[j]) != null:
				return false
	return not Geometry2D.is_polygon_clockwise(p) and Geometry2D.triangulate_polygon(p).size()==3*(p.size()-2)

static func valid_cut(poly: PackedVector2Array) -> bool:
	if poly.size()<3:
		return false
	for i in poly.size():
		if not poly[i].is_finite() or poly[i].length()>100000 or poly[i].distance_to(poly[i-1])<0.1:
			return false
		for j in range(i+2,poly.size()):
			if i==0 and j==poly.size()-1:
				continue
			if Geometry2D.segment_intersects_segment(poly[i-1],poly[i],poly[j-1],poly[j])!=null:
				return false
	return Geometry2D.triangulate_polygon(poly).size()==3*(poly.size()-2)

static func valid(d: Dictionary,id: String) -> bool:
	if d.get("version")!=1 or d.get("id")!=id or d.get("canvas")!=CENTER*2 or not d.get("source") is String:
		return false
	if not d.get("rect") is Rect2 or not d.rect.is_finite() or not d.rect.has_area() or not Rect2(Vector2.ZERO,CENTER*2).encloses(d.rect):
		return false
	for k in ["pos","scale","pivot"]:
		if not d.get(k) is Vector2 or not d[k].is_finite() or d[k].length()>10000:
			return false
	if d.scale.x<0.05 or d.scale.y<0.05 or d.scale.x>5 or d.scale.y>5 or not d.get("angle") is float or not is_finite(d.angle):
		return false
	if not d.get("cols") is int or d.get("cols") not in [8,16,32] or not d.get("delta") is Dictionary or not d.get("pins") is Array:
		return false
	for i in d.delta.keys()+d.pins:
		if not i is int or i<0 or i>=(d.cols+1)*(d.cols*1.5+1):
			return false
		var v = d.delta.get(i,Vector2.ZERO)
		if not v is Vector2 or not v.is_finite() or v.length()>2000:
			return false
	if not d.get("handles",[]) is Array:
		return false
	for h in d.get("handles",[]):
		if not h is Vector2 or not h.is_finite() or h!=h.clamp(Vector2.ZERO,Vector2.ONE):
			return false
	if not d.get("cuts",[]) is Array:
		return false
	for cut in d.get("cuts",[]):
		if not cut is PackedVector2Array or not valid_cut(cut):
			return false
	for key in ["arms","wrists"]:
		if key=="wrists" and not d.has(key):
			continue
		if not d.get(key) is Array or d[key].size()!=2:
			return false
		for side in 2:
			var a = d[key][side]
			if not a is Dictionary or not valid_arm(a):
				return false
			if not a.is_empty() and (a.get("wrist",false)!=(key=="wrists") or visible_area(a,side).is_empty()):
				return false
	return valid_grid(d)

static func read(path: String,id: String) -> Dictionary:
	if not ResourceLoader.exists(path):
		return {}
	var r := ResourceLoader.load(path,"",ResourceLoader.CACHE_MODE_IGNORE)
	if r and r.has_meta("fit"):
		var d = r.get_meta("fit")
		if d is Dictionary and valid(d,id):
			return d
	return {}

static func lookup(id: String) -> Dictionary:
	if not cache.has(id):
		var path := DIR+id+".tres"
		cache[id] = read(path,id)
		if cache[id].is_empty() and enabled():
			cache[id] = read(DIR+".backup/"+id+".tres",id)
	return cache[id]

static func save(d: Dictionary) -> String:
	if not enabled() or not valid(d,d.id) or not d.id.is_valid_filename():
		return "Недопустимая посадка или запуск вне редактора"
	var path: String = DIR+d.id+".tres"
	var backup: String = DIR+".backup/"+d.id+".tres"
	var tmp: String = DIR+".backup/"+d.id+".new.tres"
	if DirAccess.make_dir_recursive_absolute(DIR+".backup")!=OK:
		return "Нет доступа к папке fits"
	var r := Resource.new()
	r.set_meta("fit",d)
	if ResourceSaver.save(r,tmp)!=OK or read(tmp,d.id).is_empty():
		return "Не удалось записать или проверить временный файл"
	if FileAccess.file_exists(path):
		if read(path,d.id).is_empty():
			return "Файл повреждён. Перенесите его из fits перед сохранением"
		if DirAccess.copy_absolute(path,backup)!=OK or read(backup,d.id).is_empty():
			return "Не удалось проверить резервную копию"
	if DirAccess.rename_absolute(tmp,path)!=OK or read(path,d.id).is_empty():
		if read(path,d.id).is_empty() and not read(backup,d.id).is_empty():
			DirAccess.copy_absolute(backup,path)
		return "Ошибка замены файла. Проверьте права на запись"
	cache[d.id]=read(path,d.id)
	return ""
