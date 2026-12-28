extends SceneTree
func _initialize():
    run.call_deferred()
func run():
    var panel=SubViewport.new()
    panel.size=Vector2i(939,1675)
    panel.transparent_bg=true
    root.add_child(panel)
    var main=load("res://main.tscn").instantiate()
    root.add_child(main)
    var person=main.get_node("Igor")
    person.show()
    main.get_node("Wardrobe").show()
    var key=InputEventKey.new()
    key.keycode=KEY_F7
    key.pressed=true
    person._unhandled_key_input(key)
    print("trial ",person.page6_preview)
    main.remove_child(person)
    main.hide()
    person.position=Vector2.ZERO
    panel.add_child(person)
    person.size=panel.size
    var folder=get_script().resource_path.get_base_dir()
    var sheet=Image.create_empty(2817,3350,false,Image.FORMAT_RGBA8)
    sheet.fill(Color("d8d2e0"))
    var index=0
    for id in ["velvet-slit","check-tweed","olive-sundress","fuchsia-gown","sand-beach","peach-robe"]:
        person.wear(["top","shorts",id] if index==1 else [id])
        print(id," ",person.clothing_layers[id].get_class())
        if person.change: person.change.kill()
        person.blend=1
        person.queue_redraw()
        panel.render_target_update_mode=SubViewport.UPDATE_ONCE
        await RenderingServer.frame_post_draw
        var pic=panel.get_texture().get_image()
        pic.convert(Image.FORMAT_RGBA8)
        sheet.blend_rect(pic,Rect2i(0,0,939,1675),Vector2i(index%3*939,index/3*1675))
        index+=1
    sheet.save_png(folder+"/game-fit.png")
    sheet.resize(846,1006,Image.INTERPOLATE_LANCZOS)
    sheet.save_png(folder+"/game-small.png")
    quit()
