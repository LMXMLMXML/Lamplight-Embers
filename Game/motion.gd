extends SceneTree
func _initialize():
    call_deferred("run")
func run():
    var w=load("res://outpost.tscn").instantiate()
    root.add_child(w)
    w.set_physics_process(false)
    var img=Image.create(640,384,false,Image.FORMAT_RGBA8)
    var j=0
    for i in 360:
        w.clock-=1.0/60
        w.defend(1.0/60,Vector2.UP,false)
        if i in [34,44,131,163,243,253,260,269]:
            w.queue_redraw()
            w.actors.queue_redraw()
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGBA8)
            img.blit_rect(shot,Rect2i(320,198,320,96),Vector2i((j%2)*320,(j/2)*96))
            print(i,w.swarm[0].pos,w.swarm[0].phase)
            j+=1
    img.resize(1280,768,Image.INTERPOLATE_NEAREST)
    img.save_png("res://../LizardMotion.png")
    quit()
