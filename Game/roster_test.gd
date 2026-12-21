extends SceneTree
func _initialize():
    call_deferred("run")
func run():
    var w = load("res://outpost.tscn").instantiate()
    root.add_child(w)
    w.set_physics_process(false)
    w.practice_index=-1
    var failures = []
    for k in w.practice_keys():
        w.select_practice(1)
        assert(w.swarm[0].kind==k)
        for tick in 1440:
            w.combat.tick(w,1.0/60,w.combat.HUB,false)
            if w.hp<w.max_hp:
                break
        if w.hp==w.max_hp:
            failures.append([k,"no attack"])
        w.select_practice(0)
        for tick in 1200:
            if w.swarm.is_empty():
                break
            var target=w.swarm[0].pos
            w.combat.tick(w,1.0/60,target,absf(w.combat.angle-(target-w.combat.HUB).angle())<.10)
        if w.swarm.size():
            failures.append([k,"survived"])
    print(w.practice_keys().size()," cases; failures: ",failures)
    quit(0 if failures.is_empty() else 1)
