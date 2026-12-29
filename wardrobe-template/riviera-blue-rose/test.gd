extends SceneTree
func _initialize():
 go.call_deferred()
func go():
 var main=load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_wardrobe()
 var igor=main.get_node("%Igor")
 igor.wear(["riviera-blue-rose"])
 await create_timer(1.0).timeout
 print(igor.outfit)
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../wardrobe-template/riviera-blue-rose/scene.png"))
 quit()
