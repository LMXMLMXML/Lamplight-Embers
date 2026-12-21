extends RefCounted
# label, movement, attack, behavior, hp, impact, radius, scale, approach speed
const Moves=preload("res://attacks.gd")
const Brain=preload("res://brain.gd")
const Lizard=preload("res://lizard.gd")
const Visitors=preload("res://visitors.gd")
const BASE_TYPES = {
    "devourer":["泰拉瑞亚 · 噬魂怪","travel","cast","strafe",65,90,14,.54,76],
    "crimera":["泰拉瑞亚 · 猩红飞怪","travel","cast","strafe",72,96,15,.56,70],
    "froggit":["传说之下 · 蛙吉特","travel","cast","frog",75,33,15,.32,62],
    "whimsun":["传说之下 · 虫虫","travel","cast","pair",35,18,12,.32,52],
    "duke":["以撒 · 苍蝇公爵","travel","cast","duke",220,32,24,.78,38],
    "buzz":["以撒 · 苍蝇","travel","cast","swarm",22,15,10,1.36,72],
    "macfly":["死亡细胞 · 飞虫","travel","cast","dash",70,50,17,.92,88],
    "lizard":["雨世界 · 伏击蜥蜴","travel","cast","bite",148,57,14,.104,61],
    "seeker":["蔚蓝 · 追踪者","travel","cast","seek",82,65,16,1.43,85],
    "harpy":["泰拉瑞亚 · 鹰身女妖","travel","cast","feathers",65,14,15,.52,68],
    "fishron":["泰拉瑞亚 · 猪鲨","travel","cast","tide",295,54,26,.43,89],
    "pigron":["泰拉瑞亚 · 猪龙","travel","cast","phantom",120,45,20,.57,66],
    "eye_lord":["泰拉瑞亚 · 克苏鲁之眼","travel","cast","fury",330,62,26,.45,59],
    "yeti":["泰拉瑞亚 · 雪怪","travel","cast","pounce",180,48,18,.46,44],
    "face":["泰拉瑞亚 · 血腥怪","travel","cast","rush",110,35,15,.60,68],
    "vulture":["泰拉瑞亚 · 秃鹰","travel","cast","swoop",55,28,14,.78,74],
    "pooter":["以撒 · 吐弹蝇","travel","cast","spit",48,25,12,1.22,58],
    "spider":["以撒 · 蜘蛛","travel","cast","skitter",34,20,10,1.25,92],
    "host":["以撒 · 寄主","travel","cast","lid",86,20,15,1.0,60],
    "dance":["传说之下 · 舞虫","travel","cast","rhythm",70,16,14,1.13,72],
    "petal":["传说之下 · 花蝇","travel","cast","burst",32,20,11,.65,84],
    "gaze":["传说之下 · 独眼怪","travel","cast","rings",115,19,18,.86,58]
}
static var TYPES=BASE_TYPES.merged(Visitors.TYPES)
const GROUND = ["guard","drill","mortar","sprout","frog","bite","pounce","rush","skitter","lid","rhythm"]
static var TINY = Visitors.RANKS[0]+["buzz","spider","petal","whimsun","pooter"]
static var ELITE = Visitors.RANKS[2]+["duke","yeti","fishron","eye_lord"]
const REGULAR = ["froggit","macfly","harpy","vulture","lizard","host","dance","gaze","seeker"]
const NIGHT_LEAD = ["yeti","duke","yeti","fishron","eye_lord","duke","fishron"]
const LABEL = ["小小怪","小怪","精英怪"]
const SIZE = [.77,1.0,1.24]

static func rank(kind):
    return 0 if kind in TINY else (2 if kind in ELITE else 1)

const MOVE_RATE=.82
const CHARGE_TIME=2.4
static func health(kind,day):
    return roundi(.9*base_health(kind,day))

static func base_health(kind,day):
    var base=TYPES[kind][4]
    match rank(kind):
        0: return clampi(roundi(base*.48)+day-1,12,28)
        2: return base+80+20*(day-1)
        _: return clampi(base+4*(day-1),60,160)

const HUB = Vector2(324,142)

static func setup(m):
    var t = TYPES[m.kind]
    m.role=t[3]
    if m.side==0: m.side=1
    m.offset_phase=fposmod(absf(m.origin.y*1.7)+m.origin.x*.066,TAU)
    m.trail=[]
    m.ground=m.role in GROUND
    m.phase="approach"
    m.state="travel"
    m.cycle=0
    m.base_y=143-t[6]*.86
    m.facing=-m.side
    m.anim_time=0.0
    m.enraged=false
    m.heading=0.0
    m.lane_offset=0.0
    if m.ground:
        m.pos.y=m.base_y
    if m.kind=="lizard":
        Lizard.init(m)
    if m.role=="brain": Brain.setup(m)
    if m.role=="guard": m.armor=true
    if m.role=="lid":
        m.pos.x=HUB.x+m.side*195
        m.armor=true
    if m.role=="strafe":
        m.lane=70.0+fposmod(m.pos.y,32.0)
        m.pos.y=m.lane
        if absf(m.pos.x-HUB.x)<170:
            m.pos.x=HUB.x+m.side*194

static func stage(m,phase,anim):
    m.phase=phase
    if phase=="warn" and m.role not in Moves.SPECIAL: Moves.select(m)
    if m.state!=anim and m.kind!="pigron":
        m.anim_time=0.0
    m.state=anim
    m.time=0.0

static func shoot(c,w,m,spread=0.0,style="orb"):
    c.add(w,"bolt",m.pos,6)
    var b=w.swarm.back()
    b.impact=m.impact
    b.style=style
    b.spread=spread
    b.flight=m.pos.distance_to(HUB)/(175.0 if style=="feather" else 124.0)
    b.axis=HUB.direction_to(b.pos).orthogonal()

static func projectile(c,w,b):
    if b.has("track"):
        Moves.Shot.fly(c,w,b)
        return
    var u=clampf(b.time/b.flight,0,1)
    if b.style in ["acid","stone","bubble","rain"]:
        var old_pos=b.pos
        var destination=HUB+Vector2(b.side*65,-67)
        if b.style=="rain":
            destination=Vector2(b.origin.x,HUB.y)
        b.pos=b.origin.lerp(destination,u)
        if b.style=="acid":
            b.pos.y-=sin(PI*u)*48
        if b.style=="stone":
            b.pos.y-=sin(PI*u)*88
        if b.style=="bubble":
            b.pos.x+=b.spread*sin(PI*u)
            b.pos.y+=9*sin(TAU*u)
        b.dir=old_pos.direction_to(b.pos)
        if b.pos.distance_to(HUB)<=97 or u>=1:
            c.damage(w,b)
            b.health=0
        return
    var offset=b.spread*sin(PI*u)
    if b.style=="wave":
        offset=b.spread*sin(u*TAU*2)
    var old=b.pos
    b.pos=b.origin.lerp(HUB,u)+b.axis*offset
    b.dir=old.direction_to(b.pos)
    if b.pos.distance_to(HUB)<96:
        c.damage(w,b)
        b.health=0

static func update(c,w,m,dt):
    var t=TYPES[m.kind]
    var role=m.role
    m.anim_time+=dt*(1.0+.09*sin(m.offset_phase))
    if m.phase=="attack" and m.role in ["spin","brain","zig","swoop","dash","seek","strafe","tide","phantom"]:
        if not m.trail.size() or m.trail.back().distance_to(m.pos)>3:
            m.trail.append(m.pos)
            if m.trail.size()>7: m.trail.pop_front()
    elif m.trail.size(): m.trail.pop_front()
    if role=="brain":
        Brain.update(c,w,m,dt)
        return
    if role=="bite":
        Lizard.update(c,w,m,dt)
        return
    if role=="tide":
        tidal_charge(c,w,m,dt)
        return
    if role=="strafe":
        horizontal_flight(c,w,m,dt,t)
        return
    if role=="fury" and not m.enraged and m.health<=m.max_hp*.5:
        m.enraged=true
        w.burst(m.pos,"ff5747")
        stage(m,"warn","cast")
    var ground_x=195 if role in ["lid","rhythm"] else 158
    var goal=HUB+Vector2(m.side*ground_x,m.base_y-HUB.y)
    if not m.ground:
        goal=HUB+Vector2(m.side*163,-148)
        if role in ["swoop","feathers","fury"]:
            goal=HUB+Vector2(m.side*114,-194)
        if role in ["swarm","burst"]:
            goal=HUB+Vector2(m.side*116,-86)
    if m.kind=="oshiro": goal=HUB+Vector2(m.side*220,-47)
    if m.kind=="hammer_fly": goal=HUB+Vector2(m.side*123,-157)
    if not m.ground:
        goal.y=clampf(goal.y+m.lane_offset*.56,-79,109)
    elif m.lane_offset: goal.x+=m.side*absf(m.lane_offset)*.43
    if m.has("pack_index"):
        var index=m.pack_index
        goal.x+=m.side*(index%5)*13
        if not m.ground: goal.y+=((index%7)-3)*10
    match m.phase:
        "approach":
            if role=="dash" and absf(m.pos.x-goal.x)>25:
                m.pos.y+=dt*68*sin(m.age*10)
            var pace=t[8]
            if role=="guard": m.armor=true
            if role=="zig" and absf(m.pos.x-goal.x)>32: m.pos.y+=dt*115*cos(m.time*6.5)
            if role=="skitter":
                pace*=1.0+sin(m.time*13)*.94
            if m.ground:
                m.pos.x=move_toward(m.pos.x,goal.x,dt*pace)
                m.pos.y=m.base_y
                if role=="frog":
                    m.pos.y-=absf(sin(m.age*4))*minf(33,absf(m.pos.x-goal.x))
                if role=="drill": m.pos.y+=6*sin(m.time*9)
            else:
                m.pos=m.pos.move_toward(goal,dt*pace)
            if absf(m.pos.x-goal.x)<1 and (m.ground or m.pos.distance_to(goal)<2):
                m.pos=goal
                m.hide=false
                stage(m,"warn","cast" if role=="seek" or m.enraged else "travel")
        "warn":
            var delay=m.wind
            if role=="guard" and m.time>.34: m.armor=false
            if role=="lid" and m.time>.38:
                m.armor=false
                m.state="cast"
            if m.time>=delay:
                m.origin=m.pos
                m.shots=0
                stage(m,"attack","travel" if role=="fury" and not m.enraged else "cast")
        "attack":
            Moves.attack(c,w,m)
        "recover":
            var u=clampf(m.time/(.43 if m.enraged else .84),0,1)
            m.pos=m.origin.lerp(goal,smoothstep(0,1,u))
            if role=="swoop":
                m.pos.y-=sin(u*PI)*44
            if m.kind=="oshiro":
                m.hide=u>.38 and u<.85
                if u>=.6: m.pos.x=2*HUB.x-m.pos.x
            if u>=1:
                if m.kind=="oshiro": m.side*=-1
                stage(m,"approach","cast" if m.enraged else "travel")


static func recover(m):
    m.cycle+=1
    m.origin=m.pos
    m.armor=m.role=="lid"
    stage(m,"recover","cast" if m.enraged else "travel")

static func tidal_charge(c,w,m,dt):
    var perch=HUB+Vector2(m.side*184,-174+36*(m.cycle%2))
    match m.phase:
        "approach":
            m.pos=m.pos.move_toward(perch,dt*89)
            if m.pos.distance_to(perch)<1:
                stage(m,"warn","travel")
        "warn":
            m.pos=perch+Vector2(m.side*12,-4)*smoothstep(0,.65,m.time)
            if m.time>=.65:
                m.origin=m.pos
                m.shots=0
                stage(m,"attack","cast")
        "attack":
            if m.cycle%2==1:
                if m.shots<3 and m.time>.20*m.shots:
                    shoot(c,w,m,(m.shots-1)*57,"bubble")
                    var bubble=w.swarm.back()
                    bubble.flight=1.9
                    bubble.radius=9
                    bubble.impact=18
                    m.shots+=1
                if m.time>.72:
                    recover(m)
                return
            var u=clampf(m.time/.5,0,1)
            m.pos=m.origin.lerp(HUB+HUB.direction_to(m.origin)*121,smoothstep(0,1,u))
            if u>=1:
                c.damage(w,m)
                w.burst(m.pos,"79efdd")
                recover(m)
        "recover":
            var u=clampf(m.time/.9,0,1)
            m.pos=m.origin.lerp(perch,smoothstep(0,1,u))-Vector2(0,sin(PI*u)*39)
            if u>=1:
                stage(m,"warn","travel")

# Keep the lane fixed so the warning and the actual collision agree.
static func horizontal_flight(c,w,m,dt,t):
    var approach_x = HUB.x+m.side*192
    var contact_x = HUB.x+m.side*(sqrt(93.0*93.0-pow(HUB.y-m.lane,2))+15)
    m.pos.y = m.lane
    match m.phase:
        "approach":
            m.facing = -m.side
            m.pos.x = move_toward(m.pos.x,approach_x,dt*t[8])
            if is_equal_approx(m.pos.x,approach_x):
                stage(m,"warn","travel")
        "warn":
            var progress=clampf(m.time/CHARGE_TIME,0,1)
            m.pos.x=approach_x+m.side*(16*smoothstep(0,1,progress)+sin(progress*TAU*10)*progress)
            if progress>=1:
                m.origin=m.pos
                stage(m,"attack","cast")
        "attack":
            m.pos.x=move_toward(m.pos.x,contact_x,dt*410)
            if is_equal_approx(m.pos.x,contact_x):
                c.damage(w,m)
                m.detonated=true
                m.health=0
                w.burst(m.pos,"ff6254" if m.kind=="crimera" else "bb85ff")

static func cue(w,m):
    if m.health<=0:
        return
    var p = m.pos
    for j in range(1,m.trail.size()):
        w.draw_line(m.trail[j-1],m.trail[j],Color("ffad82" if w.crimson else "af98ff",.052*j),1+j)
    if m.role not in Moves.SPECIAL: Moves.cue(w,m)
    if m.role=="brain":
        Brain.cue(w,m)
        if m.hide: return
    if m.hide:
        w.draw_dashed_line(p-Vector2(15,0),p+Vector2(15,0),Color("ffb57a"),2,3)
        return
    var to = HUB+HUB.direction_to(p)*93
    if m.role=="strafe":
        if m.phase=="warn":
            var edge = HUB.x+m.side*sqrt(93.0*93.0-pow(HUB.y-m.lane,2))
            var progress=clampf(m.time/CHARGE_TIME,0,1)
            var tint=Color("ff725b" if m.kind=="crimera" else "c398ff").lerp(Color("fff6c0"),progress)
            w.draw_dashed_line(p,Vector2(edge,p.y),tint,2 if progress>.8 else 1,5)
            w.draw_arc(p,23,-PI/2,-PI/2+TAU*progress,48,tint,2)
            w.draw_circle(Vector2(edge,p.y),4+2*sin(progress*40),tint,false,1.5)
            for j in 6:
                var axis=Vector2.from_angle(j*TAU/6+progress*PI)
                var r=25+18*(1-fposmod(progress*4+j*.33,1))
                if m.kind=="devourer":
                    w.draw_arc(p,r,j*TAU/6-progress*5,j*TAU/6-progress*5+.52,9,tint,1.5)
                else:
                    w.draw_line(p+axis*r,p+axis*(r+5),tint,1.5)
        if m.phase=="attack":
            for i in [-1,1]:
                w.draw_line(p+Vector2(m.side*12,i*3),p+Vector2(m.side*40,i*3),Color("ffd2927b"),1)

    if m.role=="tide" and m.cycle%2==1:
        if m.phase=="warn":
            for i in 3:
                w.draw_arc(p+Vector2((i-1)*14,-32),5,0,TAU,16,Color("81f3fc"),1)
    elif m.role=="tide":
        if m.phase=="warn":
            w.draw_dashed_line(p,to,Color("80eede"),2,5)
        if m.phase=="attack":
            w.draw_line(m.origin,p,Color("76e6df66"),6)
    if m.kind=="lizard":
        Lizard.draw_body(w,m,w.crimson)
        if m.phase=="warn" and m.spit:
            for i in range(1,13):
                var u=i/13.0
                var point=(p+Vector2(-m.side*14,-4)).lerp(HUB+Vector2(m.side*65,-67),u)
                w.draw_circle(point-Vector2(0,sin(PI*u)*48),1,Color("adf477"))
    if m.kind=="seeker" and m.phase=="recover":
        w.draw_arc(p,20,0,TAU*minf(m.time,1),28,Color("86efff"),2)

    if m.armor:
        w.draw_arc(p,m.radius+5,0,TAU,32,Color("7de9fc"),2)
    if m.phase=="warn" and m.role=="bite" and not m.spit:
        w.draw_dashed_line(p,to,Color("ff855c"),1,4)
    if m.rank==2:
        if m.role=="brain" and (w.practice_index>=0 or m.lane==1 and m.enraged): return
        var top=p.y-m.radius-10
        w.rect(p.x-22,top,44,5,"1b1631")
        w.rect(p.x-21,top+1,42*m.health/m.max_hp,3,"ffd467")
        for side in [-1,1]:
            w.rect(p.x+side*25-1,top+1,3,3,"ffd467")
    elif m.health<m.max_hp and m.rank==1:
        w.rect(p.x-13,p.y-m.radius-8,26,2,"171530")
        w.rect(p.x-13,p.y-m.radius-8,26*m.health/m.max_hp,2,"ffbb76")


