extends SceneTree
func _initialize(): call_deferred("run")
func run():
    var w=load("res://outpost.tscn").instantiate()
    root.add_child(w)
    w.set_physics_process(false)
    var c=w.combat
    var moves=c.Roster.Moves
    assert(moves.BOOK.size()==67)
    var ids={}
    var checks=0
    var fails=[]
    for k in w.practice_keys():
        var entry=moves.BOOK[k]
        assert(not ids.has(entry[2]),k)
        ids[entry[2]]=true
        assert(w.sound.stream(entry[8]).get_length()>0,entry[8])
        for side in [-1,1]:
            for fps in [30,60,144]:
                for alt in (2 if moves.ALTS.has(k) else 1):
                    w.hp=w.max_hp
                    w.swarm.clear()
                    c.deaths.clear()
                    c.add(w,k,Vector2(324+side*305,-56))
                    var m=w.swarm[0]
                    m.lane_offset=side*26
                    if alt:
                        m.cycle=1
                        if k=="eye_lord": m.health*=.49
                    var warns=0
                    for n in 15*fps:
                        c.tick(w,1.0/fps,c.HUB,false)
                        for obj in w.swarm: assert(obj.pos.is_finite(),k)
                        if m.phase=="warn": warns+=1
                        if w.hp<w.max_hp: break
                    if not warns or w.hp>=w.max_hp: fails.append([k,side,fps,alt])
                    if alt and m.pattern!=moves.ALTS[k][1]: fails.append([k,"alt"])
                    checks+=1
    print(checks," attack checks, failures ",fails)
    assert(not fails.size())
    quit()
