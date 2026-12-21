extends SceneTree
func _initialize():
    call_deferred("run")
func run():
    var scene=load("res://waves.tscn")
    var wins=0
    for world in 2:
        for i in 35:
            set_meta("wave_selection",[world,i,"battle",true])
            var w=scene.instantiate()
            root.add_child(w)
            w.set_physics_process(false)
            assert(w.crimson==(world==0))
            assert(w.combat.plan.size()==w.balance.preview.size())
            assert(w.power==w.tech.lv[0]+1 and w.hp==w.max_hp)
            var count=w.combat.plan.size()
            for tick in 5400:
                w._physics_process(1.0/60)
                if w.screen!="battle": break
            assert(w.screen in ["win","loss"])
            for j in 3: assert(w.combat.contacts[j]>=w.combat.volley[j])
            if w.screen=="win": wins+=1
            if i in [0,4,9,14,19,24,29,34] or w.screen=="loss":
                print([world,i+1,count,w.power,w.gear.lv[9],w.gear.tree.count_nodes(9),w.max_hp,w.screen,w.seconds])
            w.free()
    print("70 battles complete, wins ",wins)
    quit()
