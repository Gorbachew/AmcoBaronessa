extends SceneTree
const C = preload("res://wardrobe/catalog.gd")
const Igor = preload("res://wardrobe/igor.gd")
func _initialize():
 var ids = []
 for k in C.ITEMS:
  if C.ITEMS[k].tab == 0 and C.available(k, []):
   ids.append(k)
 assert(ids.size()==130 and ids[95]=="painted-folk-embroidery" and ids[129]=="look-shearling")
 for k in ids.slice(95):
  var tex = load(C.ITEMS[k].layer_path)
  assert(tex.get_size()==Vector2(939,1675) and C.ITEMS[k].icon != null and C.equip([],k)==[k] and k in Igor.DIRECT_LAYERS)
 print("OK 130 items, 35 layers")
 quit()
