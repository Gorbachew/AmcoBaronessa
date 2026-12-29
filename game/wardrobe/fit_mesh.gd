extends RefCounted

const Data = preload("fit_data.gd")

# Sample a continuous displacement field in already fitted canvas coordinates.
static func displacement(d: Dictionary,p: Vector2) -> Vector2:
	var cell: Vector2 = ((p-d.rect.position)/Data.step(d)).clamp(Vector2.ZERO,Vector2(d.cols,d.cols*1.5))
	var w: int = d.cols+1
	var i := mini(int(cell.x),w-2)
	var j := mini(int(cell.y),int(d.cols*1.5)-1)
	var k := j*w+i
	var a: Vector2 = d.delta.get(k,Vector2.ZERO)
	var b: Vector2 = d.delta.get(k+w,Vector2.ZERO)
	return a.lerp(d.delta.get(k+1,Vector2.ZERO),cell.x-i).lerp(b.lerp(d.delta.get(k+w+1,Vector2.ZERO),cell.x-i),cell.y-j)

static func build(d: Dictionary,base: ArrayMesh,offset:=Vector2.ZERO,extent:=Data.CENTER*2) -> ArrayMesh:
	if base and d.delta.is_empty():
		return base
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var points := PackedVector2Array()
	if base:
		arrays=base.surface_get_arrays(0)
		var src: PackedVector2Array = arrays[Mesh.ARRAY_VERTEX]
		for p in src:
			points.append(p+displacement(d,p))
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0,idx.size(),3):
			var a := idx[i]
			var b := idx[i+1]
			var c := idx[i+2]
			if (src[b]-src[a]).cross(src[c]-src[a])*(points[b]-points[a]).cross(points[c]-points[a])<0:
				return null
	else:
		var uv := PackedVector2Array()
		var idx := PackedInt32Array()
		var w: int = d.cols+1
		for i in w*int(d.cols*1.5+1):
			var p := Data.vertex(d,i)
			points.append(p)
			uv.append((p-d.delta.get(i,Vector2.ZERO)-offset)/extent)
			if i>=w and i%w:
				idx.append_array(PackedInt32Array([i-w-1,i-w,i,i-w-1,i,i-1]))
		arrays[Mesh.ARRAY_TEX_UV]=uv
		arrays[Mesh.ARRAY_INDEX]=idx
	arrays[Mesh.ARRAY_VERTEX]=points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

# Split a convex patch along the three edges of a cut triangle.
# Keep the outside pieces. Only the inside continues to the next edge.
static func subtract_triangle(poly: PackedVector2Array,tri: PackedVector2Array,result: Array,band=null):
	for i in 3:
		var inside := PackedVector2Array()
		var outside := PackedVector2Array()
		var edge := tri[i]-tri[i-1]
		var prev := poly[-1]
		var a := edge.cross(prev-tri[i-1])
		for p in poly:
			var b := edge.cross(p-tri[i-1])
			if a*b<0:
				var hit := prev.lerp(p,a/(a-b))
				inside.append(hit)
				outside.append(hit)
			if b>=0:
				inside.append(p)
			if b<=0:
				outside.append(p)
			prev=p
			a=b
		if outside.size()>=3:
			result.append(outside)
		if inside.size()<3:
			return
		poly=inside
	if band!=null:
		band.append(poly)

const CUT_FADE := 1.6

static func cut_opacity(p: Vector2,cuts: Array) -> float:
	var distance_sq := CUT_FADE*CUT_FADE
	for poly: PackedVector2Array in cuts:
		for i in poly.size():
			var nearest := Geometry2D.get_closest_point_to_segment(p,poly[i-1],poly[i])
			distance_sq=minf(distance_sq,p.distance_squared_to(nearest))
	return sqrt(distance_sq)/CUT_FADE

static func cut_mesh(mesh: ArrayMesh,cuts: Array) -> ArrayMesh:
	var triangles := []
	var bounds: Array[Rect2]=[]
	var contours := cuts.duplicate()
	for cut in cuts:
		contours.append_array(Geometry2D.offset_polygon(cut,CUT_FADE,Geometry2D.JOIN_MITER))
	var solid_count := 0
	for contour_index in contours.size():
		var poly: PackedVector2Array=contours[contour_index]
		var ids := Geometry2D.triangulate_polygon(poly)
		for i in range(0,ids.size(),3):
			var tri := PackedVector2Array([poly[ids[i]],poly[ids[i+1]],poly[ids[i+2]]])
			if (tri[1]-tri[0]).cross(tri[2]-tri[0])<0:
				tri.reverse()
			triangles.append(tri)
			bounds.append(Rect2(tri[0],Vector2.ZERO).expand(tri[1]).expand(tri[2]))
		if contour_index<cuts.size():
			solid_count=triangles.size()
	var arrays := mesh.surface_get_arrays(0)
	var pts: PackedVector2Array=arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var colors := PackedColorArray()
	if arrays[Mesh.ARRAY_COLOR]!=null:
		colors=arrays[Mesh.ARRAY_COLOR]
	else:
		colors.resize(pts.size())
		colors.fill(Color.WHITE)
	var src: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	var idx := PackedInt32Array()
	for i in range(0,src.size(),3):
		var a := src[i]
		var b := src[i+1]
		var c := src[i+2]
		var rect := Rect2(pts[a],Vector2.ZERO).expand(pts[b]).expand(pts[c])
		var patches := [PackedVector2Array([pts[a],pts[b],pts[c]])]
		var touched := false
		# Remove all holes first, then isolate the narrow fade band so that
		# interpolation cannot soften the rest of a large fabric triangle.
		var band := []
		for j in triangles.size():
			if bounds[j].intersects(rect):
				touched=true
				var next := []
				for patch in patches:
					subtract_triangle(patch,triangles[j],next,band if j>=solid_count else null)
				patches=next
		if not touched:
			idx.append_array(src.slice(i,i+3))
			continue
		# Interpolate the original texture and opacity at every new vertex.
		var basis := Transform2D(pts[b]-pts[a],pts[c]-pts[a],pts[a])
		if is_zero_approx(basis.determinant()):
			continue
		var inverse := basis.affine_inverse()
		patches.append_array(band)
		for patch: PackedVector2Array in patches:
			var first := pts.size()
			for p in patch:
				var w := inverse*p
				pts.append(p)
				uv.append(uv[a]*(1-w.x-w.y)+uv[b]*w.x+uv[c]*w.y)
				var color := colors[a]*(1-w.x-w.y)+colors[b]*w.x+colors[c]*w.y
				color.a*=cut_opacity(p,cuts)
				colors.append(color)
			for k in range(2,patch.size()):
				idx.append_array(PackedInt32Array([first,first+k-1,first+k]))
	var result := ArrayMesh.new()
	if not idx.is_empty():
		arrays[Mesh.ARRAY_VERTEX]=pts
		arrays[Mesh.ARRAY_TEX_UV]=uv
		arrays[Mesh.ARRAY_INDEX]=idx
		if not colors.is_empty():
			arrays[Mesh.ARRAY_COLOR]=colors
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result

var last := {}

func prepare(key: String,d: Dictionary,base: ArrayMesh,offset:=Vector2.ZERO,extent:=Data.CENTER*2,piece:=Callable()) -> ArrayMesh:
	var entry: Dictionary = last.get(key,{})
	if entry.get("cuts")!=d.get("cuts",[]) or entry.get("delta")!=d.delta or entry.get("cols")!=d.cols or entry.get("rect")!=d.rect:
		if piece.is_valid():
			base=piece.call()
			if not base:
				return null
		var mesh := build(d,base,offset,extent)
		if not mesh:
			return null
		var cuts: Array=d.get("cuts",[])
		if not cuts.is_empty():
			mesh=cut_mesh(mesh,cuts)
		entry={"cuts":cuts.duplicate(true),"delta":d.delta.duplicate(),"cols":d.cols,"rect":d.rect,"mesh":mesh}
		last[key]=entry
	return entry.mesh

func draw(node: CanvasItem,id: String,tex: Texture2D,tint: Color,d: Dictionary,base: ArrayMesh,extra:=false,offset:=Vector2.ZERO) -> bool:
	var mesh := prepare(id+("#" if extra else ""),d,base,offset,tex.get_size())
	if not mesh:
		return false
	if mesh.get_surface_count():
		node.draw_mesh(mesh,tex,Data.transform(d),tint)
	return true

# Preserve each shoe polygon's mirrored UVs. Sample interior points for grid edits.
static func piece_mesh(points: PackedVector2Array,uv: PackedVector2Array,dense: bool) -> ArrayMesh:
	var indices := Geometry2D.triangulate_polygon(points)
	if indices.is_empty():
		return null
	if dense:
		points=points.duplicate()
		uv=uv.duplicate()
		for level in 4:
			var next := PackedInt32Array()
			for i in range(0,indices.size(),3):
				var a := indices[i]
				var b := indices[i+1]
				var c := indices[i+2]
				var m := points.size()
				for j in 3:
					var u := indices[i+j]
					var v := indices[i+(j+1)%3]
					points.append((points[u]+points[v])*0.5)
					uv.append((uv[u]+uv[v])*0.5)
				next.append_array(PackedInt32Array([a,m,m+2,m,b,m+1,m+2,m+1,c,m,m+1,m+2]))
			indices=next
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func draw_piece(node: CanvasItem,key: String,tex: Texture2D,tint: Color,d: Dictionary,points: PackedVector2Array,uv: PackedVector2Array):
	var factory := func(): return piece_mesh(points,uv,not d.delta.is_empty())
	var mesh := prepare(key,d,null,Vector2.ZERO,tex.get_size(),factory)
	if not mesh:
		node.draw_colored_polygon(points,tint,uv,tex)
	elif mesh.get_surface_count():
		node.draw_mesh(mesh,tex,Data.transform(d),tint)
