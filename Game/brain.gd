extends RefCounted

# The three sentries are interceptable shots. Only the brain occupies a wave slot.
const HUB=Vector2(324,142)
const MIRROR=[-PI+.7,-PI/2,-.7]
const CONTACT=107.0
const RANGE=183.0
const CHARGE=.57
const QUICK=.39

static func setup(m):
    m.armor=true
    m.guards=3
    m.formed=false
    m.orbit_phase=0.0
    m.chain=false
    m.strike=0
    m.lane=2 if m.side>0 else 0
    m.rotation=1 if m.side<0 else -1
    m.impact_base=m.impact

static func stage(m,phase):
    m.phase=phase
    m.time=0.0
    m.origin=m.pos
    m.hide=phase=="warp"
    m.trail.clear()

static func orbit(m,i):
    var a=m.orbit_phase+i*TAU/3.0
    return m.pos+Vector2(cos(a)*43,sin(a)*32-3)

static func deploy(w,c,m):
    m.formed=true
    for i in 3:
        c.add(w,"bolt",orbit(m,i),1)
        var b=w.swarm.back()
        b.style="nerve"
        b.shape="sentry"
        b.brain=m
        b.slot=i
        b.radius=8
        b.impact=12
        b.launched=false
        b.dir=Vector2.ZERO

static func eye_path(start,slot,u):
    var radial=HUB.direction_to(start)
    var goal=HUB+radial.rotated((slot-1)*.34)*99
    return start.lerp(goal,u)+radial.orthogonal()*(slot-1)*sin(PI*u)*22

static func eye(w,c,b):
    var m=b.brain
    if m.health<=0:
        b.health=0
        return
    if not b.launched:
        if m.enraged:
            b.health=0
            return
        b.pos=orbit(m,b.slot)
        if m.phase!="attack" or m.time<.29*b.slot: return
        b.launched=true
        b.time=0.0
        b.origin=b.pos
        w.sound.fx("FastShot_03",-17,.1,.1)
    var u=clampf(b.time/1.05,0,1)
    var old=b.pos
    b.pos=eye_path(b.origin,b.slot,u)
    b.dir=old.direction_to(b.pos)
    if b.pos.distance_to(HUB)<=100:
        c.damage(w,b)
        b.health=0

static func open(w,m):
    m.enraged=true
    m.armor=false
    m.guards=0
    m.anim_time=0
    m.state="cast"
    stage(m,"open")
    w.burst(m.pos,"ffbc86")
    w.sound.fx("transformSound",-13)

static func relocate(w,m):
    # Rotate the real attack lane. Decoys never enter the target or damage lists.
    if m.cycle==0 and m.lane_offset<0: m.rotation=-m.rotation
    m.lane=posmod(m.lane+m.rotation,3)
    stage(m,"warp")
    w.sound.fx("phaser_vanish",-14)

static func point(lane,r):
    return HUB+Vector2.from_angle(MIRROR[lane])*r

static func delay(m):
    return .98 if m.strike else (1.0 if m.chain else 1.16)

static func dash_time(m):
    return QUICK if m.chain else CHARGE

static func interrupt(w,m):
    if not m.enraged or m.phase not in ["warn","attack"]: return
    m.cycle+=1
    m.strike=0
    m.chain=false
    stage(m,"break")
    w.burst(m.pos,"98edff")
    w.sound.fx("inshield",-14)

static func update(c,w,m,dt):
    if not m.formed: deploy(w,c,m)
    if not m.enraged:
        if m.phase=="approach": m.orbit_phase+=dt*2.55
        elif m.phase=="warn": m.orbit_phase+=dt*2.55*(1-smoothstep(0,.2,m.time))
        m.guards=0
        for b in w.swarm:
            if b.get("style","")=="nerve" and is_same(b.brain,m) and not b.launched and b.health>0:
                m.guards+=1
        if m.guards==0 or m.health<=m.max_hp*.5:
            open(w,m)
            return
        match m.phase:
            "approach":
                var goal=HUB+Vector2(m.side*168,-144+clampf(m.lane_offset*.55,-24,24))
                m.pos=m.pos.move_toward(goal,dt*88)
                if m.pos==goal: stage(m,"warn")
            "warn":
                m.pos=m.origin+Vector2(m.side*9,-4)*smoothstep(0,.72,m.time)
                if m.time>=.72: stage(m,"attack")
        return
    match m.phase:
        "open":
            if m.time>=.52: relocate(w,m)
        "warp":
            if m.time>=.24:
                m.pos=point(m.lane,RANGE)
                m.side=1 if m.lane==2 else -1
                stage(m,"warn")
        "warn":
            var u=clampf(m.time/delay(m),0,1)
            m.pos=point(m.lane,RANGE+9*smoothstep(0,1,u))
            if u>=1: stage(m,"attack")
        "attack":
            var u=clampf(m.time/dash_time(m),0,1)
            m.pos=point(m.lane,lerpf(RANGE+9,CONTACT,u*u))
            if u>=1:
                m.impact=m.impact_base/2.0 if m.chain else m.impact_base
                c.damage(w,m)
                m.impact=m.impact_base
                w.burst(m.pos,"ff797f")
                if m.chain and m.strike==0:
                    m.strike=1
                    stage(m,"rebound")
                else:
                    m.cycle+=1
                    m.chain=not m.chain
                    m.strike=0
                    stage(m,"recover")
        "recover","rebound","break":
            var length={"recover":.86,"rebound":.28,"break":1.12}[m.phase]
            var u=clampf(m.time/length,0,1)
            var back=HUB+HUB.direction_to(m.origin)*178
            m.pos=m.origin.lerp(back,1-pow(1-u,3))
            if u>=1: relocate(w,m)

static func hint(m):
    if not m.enraged: return "击落护眼，破除护甲"
    match m.phase:
        "break": return "冲锋打断！集中攻击"
        "rebound": return "二连击，准备转向"
        "recover","open": return "核心暴露，集中攻击"
        _: return "盯住金环，蓄力打断" if not m.chain else "二连击，瞄准金环"

static func cue(w,m):
    var p=m.pos
    var tint=Color("ff7994" if w.crimson else "cf94ff")
    var gold=Color("ffdf83")
    if not m.enraged:
        if m.formed:
            for b in w.swarm:
                if b.get("style","")!="nerve" or not is_same(b.brain,m) or b.launched or b.health<=0: continue
                w.draw_line(p,b.pos,Color(tint,.63),1.4)
                if m.phase=="warn" or m.phase=="attack":
                    w.draw_arc(b.pos,10,0,TAU,24,gold,1)
                    for n in range(0,16,2):
                        w.draw_line(eye_path(b.pos,b.slot,n/16.0),eye_path(b.pos,b.slot,(n+1)/16.0),Color(tint,.67),1)
        return
    if m.phase=="rebound" or (m.hide and m.strike):
        var lane=posmod(m.lane+m.rotation,3) if not m.hide else m.lane
        var next=point(lane,RANGE)
        w.draw_arc(next,22,0,TAU,32,gold,2)
        w.draw_dashed_line(next,point(lane,93),gold,1,6)
    if m.hide:
        for i in 3:
            var center=point(i,RANGE)
            w.draw_arc(center,30*(1-m.time/.25)+3,0,TAU,32,tint,1.5)
        return
    if m.phase in ["warn","attack"]:
        var u=clampf(m.time/delay(m),0,1) if m.phase=="warn" else 1.0
        var contact=point(m.lane,93)
        w.draw_dashed_line(p,contact,gold,1.5,5)
        w.draw_arc(p,32,-PI*.5,-PI*.5+TAU*u,48,gold,2)
        w.draw_arc(contact,9-4*u,0,TAU,24,gold,1.6)
        for side in [-1,1]:
            var tip=p+Vector2(side*33,0)
            w.draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(side*6,4),tip+Vector2(side*6,-4)]),gold)
    elif m.phase=="break":
        w.draw_arc(p,33,0,TAU,32,Color("89fafa"),1.4)
