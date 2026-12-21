extends SceneTree
func _initialize():
    call_deferred("run")
func run():
    var scene=load("res://boss_duel.tscn")
    var all={}
    for world in 2:
        for i in 7:
            set_meta("wave_selection",[world,5*i+4,"battle",true])
            var w=scene.instantiate()
            root.add_child(w)
            w.set_physics_process(false)
            assert(w.swarm.size()==1 and w.combat.plan.is_empty())
            var m=w.swarm.front()
            var seen={}
            var phases={}
            for frame in 5400:
                if w.screen!="battle": break
                w._physics_process(1.0/60)
                if m.phase=="attack":
                    seen[m.attack[0]]=true
                    phases[m.tier]=true
                    all[m.attack[0]]=true
                assert(m.pos.is_finite())
            print([i+1,w.screen,seen.size(),m.moves,w.hp,m.breaks,roundi(w.seconds)])
            assert(w.screen=="win" and seen.size()==9 and phases.size()==3)
            for j in 3: assert(w.combat.contacts[j]>=w.combat.volley[j])
            w.free()
    assert(all.size()==63)
    print("14 duels · 63 attacks PASS")
    quit()
