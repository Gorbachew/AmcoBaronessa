extends SceneTree
func _initialize():
	var actor = preload("res://wardrobe/igor.gd").new()
	var result = Image.create_empty(2160,840,false,Image.FORMAT_RGBA8)
	for i in range(3):
		var parts = actor._parts([["tone01"],["tone03"],["tone01","brows10"]][i])
		var im = actor.BASE.get_image().get_region(Rect2i(365,55,180,210))
		im.resize(720,840,Image.INTERPOLATE_CUBIC)
		im.blend_rect(actor.FACE_DETAIL.get_image(),Rect2i(0,0,720,840),Vector2i.ZERO)
		if i==2:
			var p = parts.clean_brows.layer.get_image().duplicate()
			p.resize(576,124,Image.INTERPOLATE_CUBIC)
			im.blend_rect(p,Rect2i(0,0,576,124),Vector2i(60,196))
		im.blend_rect(parts.tone.layer.get_image(), Rect2i(0,0,720,840),Vector2i.ZERO)
		result.blit_rect(im,Rect2i(0,0,720,840),Vector2i(i*720,0))
	result.resize(1350,525,Image.INTERPOLATE_BILINEAR)
	result.save_png("res://../porcelain-check.png")
	actor.free()
	quit()
