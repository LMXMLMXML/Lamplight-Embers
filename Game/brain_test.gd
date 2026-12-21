extends SceneTree
func _initialize(): call_deferred("run")

func prepare(w,side):
    w.swarm.clear()
    w.combat.deaths.clear()
    w.hp=w.max_hp
    w.combat.add(w,"crimson_brain",Vector2(324+side*290,-46))
    return w.swarm[0]

func run():
    var w=load("res://outpost.tscn").instantiate()
    root.add_child(w)
    w.set_physics_process(false)
    var c=w.combat
    var r=c.Roster
    w.practice_index=w.practice_keys().find("crimson_brain")
    w.select_practice(0)
    assert(w.clock==23 and c.clips.crimson_brain.travel[1].size()==4)
    for side in [-1,1]:
        for fps in [30,60,144]:
            var m=prepare(w,side)
            var damage=[]
            var lanes={}
            var frames=0
            for i in (fps*20):
                var hp=w.hp
                c.tick(w,1.0/fps,c.HUB,false)
                if w.hp<hp: damage.append(hp-w.hp)
                if m.enraged and m.phase=="warn": lanes[m.lane]=true
                if m.hide:
                    frames+=1
                    assert(m.phase=="warp" and not c.in_lance(m,c.HUB.direction_to(m.pos)))
                assert(w.balance.heads(w)==1.0)
                if m.cycle==2: break
            print(side," @ ",fps," hits ",damage," lanes ",lanes.keys())
            assert(damage==[12,12,12,48,24,24] and lanes.size()==3 and frames>0)
        var m=prepare(w,side)
        c.tick(w,.02,c.HUB,false)
        assert(w.swarm.size()==4 and m.armor)
        var nearest=w.swarm[1]
        for b in w.swarm.slice(1):
            if b.pos.distance_to(c.HUB)<nearest.pos.distance_to(c.HUB): nearest=b
        c.angle=(nearest.pos-c.HUB).angle()
        c.speed=0
        c.ignition=2
        c.cannon(w,.001,nearest.pos,true)
        assert(nearest.health==0)
        for b in w.swarm.slice(1): b.health=0
        c.tick(w,.02,c.HUB,false)
        assert(m.enraged and not m.armor and w.swarm.size()==1)
        for k in 220:
            c.tick(w,.016,c.HUB,false)
            if m.phase=="attack": break
        assert(m.phase=="attack")
        c.focus=1
        c.angle=(m.pos-c.HUB).angle()
        c.pierce(w,.016,false)
        assert(m.phase=="break" and m.stun>0)
        for k in 220:
            c.tick(w,.016,c.HUB,false)
            if m.phase=="attack" and c.in_blast(m): break
        c.blast(w)
        assert(m.phase=="break" and w.hp==w.max_hp)
        m=prepare(w,side)
        c.tick(w,.016,c.HUB,false)
        m.health=0
        c.tick(w,.016,c.HUB,false)
        assert(w.swarm.is_empty() and c.deaths.size()==1)
    var first=prepare(w,-1)
    c.add(w,"crimson_brain",Vector2(610,-30))
    var second=w.swarm[1]
    c.tick(w,.02,c.HUB,false)
    first.health=0
    c.tick(w,.02,c.HUB,false)
    assert(w.swarm.size()==4 and second.guards==3)
    print("BRAIN PASS")
    quit()
