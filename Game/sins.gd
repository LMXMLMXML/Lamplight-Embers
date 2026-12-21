extends RefCounted
const HUB=Vector2(324,142)
const PALETTE=["97ec67","50e6fb","ffda58","cd84ff","ff493c","ff9945","739bff"]
const SIGILS=["GLUTTONY","GLOOM","SLOTH","ENVY","WRATH","LUST","PRIDE"]
const FORMS=[[8005,8160,8160],[8016,8152,1081],[8006,8159,1080],[0,0,0],[8007,8151,8161],[0,0,0],[8018,8374,8374]]
const LIFE=[540,720,930,1140,1410,1740,2010]
const PHASES=[["萌芽","绽放","饕餮"],["索取","囚潮","沉船"],["岩壳","解体","地鸣"],["模仿","错位","取代"],["火种","焦土","焚天"],["诱引","沉溺","永梦"],["加冕","审判","天坠"]]
# Attack name, movement score, timed beats. Each beat resolves independently.
const BOOK=[
[
["吐籽","sway","seed seed"],
["捕食根","low","vine bite"],
["饥饿扑击","rush","bite seed"],
["孢子冠","high","fan mine"],
["地底宴席","low","vine vine spore"],
["噬光花","rush","suck bite suck"],
["棘笼","arc","bramble spore bramble"],
["寄生繁殖","sway","mine seed fan"],
["万口同食","rush","bramble suck feast"]],
[
["收税","sway","tax"],
["潮汐债","arc","wave wave"],
["锁链","high","chain tax"],
["倒流","orbit","ebb drain"],
["浮沉","low","bubble wave bubble"],
["夺灯","rush","chain drain tax"],
["深渊漩涡","orbit","spiral ebb spiral"],
["沉没的宝库","high","bubble deluge drain"],
["无底之海","arc","deluge chain tide"]],
[
["坠石","low","stone"],
["岩轮","roll","slam rubble"],
["断层","low","fault fault"],
["碎甲","brace","guard rubble fan"],
["震源","jump","quake slam"],
["浮岩阵","high","mine stone mine"],
["地脉反转","arc","fault rockfall quake"],
["天柱","brace","guard pillar pillar"],
["大陆沉降","jump","rockfall slam collapse"]],
[
["复写光束","mirror","copy beam"],
["钻头突刺","rush","drill"],
["反相震荡","sway","pulse copy"],
["镜像夹击","blink","twin beam"],
["盗用火箭","high","missile twin missile"],
["残像折返","zig","drill copy drill"],
["三重人格","mirror","clones twin pulse"],
["伪造过载","orbit","copy lance twin"],
["另一个我","blink","clones drill cross"]],
[
["灼痕","low","slash ember"],
["赤焰冲角","rush","ram"],
["火星迸裂","jump","ember flare"],
["回火","zig","slash ram slash"],
["燃烧之路","low","trail flare"],
["熔岩飞扑","jump","meteor ram"],
["血月狂舞","zig","ram slash ram"],
["焚城","high","meteor trail meteor"],
["怒日坠落","rush","flare ram inferno"]],
[
["引梦","sway","petal"],
["绕指","orbit","ribbon petal"],
["追逐","rush","kiss"],
["魅影","blink","twin heart"],
["交缠","arc","ribbon knot ribbon"],
["拥吻","low","lure kiss petal"],
["花房","orbit","heart garden heart"],
["沉梦","sway","lure knot dream"],
["永不醒来","blink","garden twin embrace"]],
[
["王刃","orbit","blade blade"],
["授冠","high","crown beam"],
["断罪轮","roll","saw blade"],
["天秤","arc","scales crown scales"],
["敕令","brace","guard ray lance"],
["列阵","orbit","swords blade swords"],
["天罚","high","swords cross judgement"],
["破碎王座","zig","saw ray saw"],
["末日加冕","orbit","crown judgement eclipse"]]]
const MOTION={
"sway":[.86,.74,.5],"rush":[.92,.69,.55],"low":[.76,.83,.45],
"high":[.85,.94,.55],"arc":[.73,.96,.43],"orbit":[.83,1.08,.38],
"jump":[.92,.82,.44],"roll":[.81,.8,.53],"brace":[.94,1.0,.52],
"mirror":[.74,.86,.48],"blink":[.83,.94,.37],"zig":[.75,1.06,.47]}
const ART=preload("res://sin_art.gd")
var art=ART.new()

func spawn(w,m):
    w.pulse=0
    m.sin=w.day
    m.thought_start=m.age
    m.thought_side=m.side
    if m.sin==6: art.forms_rig.prepare()
    m.role="sin"
    m.ground=false
    m.hide=false
    m.armor=false
    m.radius=29 if m.sin!=4 else 21
    m.max_hp=LIFE[m.sin-1]
    m.health=float(m.max_hp)
    m.threshold=2.0
    m.tier=0
    m.step=0
    m.moves=0
    m.in_phase=0
    m.breaks=0
    m.fx=[]
    m.trail=[]
    m.color=Color(PALETTE[m.sin-1])
    m.dir=m.side
    m.pos=HUB+Vector2(m.side*215,-145)
    m.rest=m.pos
    m.origin=m.pos
    m.time=0.0
    m.phase="intro"
    m.attack=BOOK[m.sin-1][0]
    m.flash=0.0
    m.interrupted=false
    m.charged=0.0
    m.last_life=m.health
    m.turn=0
    art.prepare(FORMS[m.sin-1],SIGILS[m.sin-1])
    w.sound.fx("transformSound",-9)

func phase(m,key):
    m.phase=key
    m.time=0.0
    m.origin=m.pos

func windup(w,m):
    m.attack=BOOK[m.sin-1][m.tier*3+m.step]
    m.beats=m.attack[2].split(" ")
    m.fired=0
    m.interrupted=false
    m.charged=0.0
    m.duration=MOTION[m.attack[1]].duplicate()
    if m.step==2: m.duration[0]+=.22
    m.rest=m.pos
    var dist=184.0+18*sin(m.moves*2.4)
    var height=153.0
    match m.attack[1]:
        "low","roll": height=58
        "jump","high": dist=92; height=199
        "brace": height=104
        "mirror":
            m.rest=HUB+Vector2.from_angle(clampf(-PI-w.combat.angle,-2.84,-.3))*213
        "orbit","arc": dist=145; height=163
    if m.attack[1]!="mirror": m.rest=HUB+Vector2(dist*m.dir,-height)
    m.mark=HUB+HUB.direction_to(m.rest)*93
    m.armor=m.attack[1]=="brace"
    m.state="travel"
    phase(m,"warn")
    w.sound.fx("SHIFTERCHARGE",-15)

# Health gates prevent a piercing burst skipping the transformation.
func guard(m):
    var floor_hp=m.max_hp*(2-m.tier)/3.0
    if m.phase in ["intro","change"]:
        m.health=m.max_hp*(3-m.tier)/3.0
    elif m.health<=floor_hp and (m.tier<2 or m.tier==2 and (m.in_phase<3 or (m.phase=="attack" and m.step==2 and m.fired<m.beats.size()))):
        m.health=maxf(1,floor_hp)
    if m.phase=="warn":
        m.charged+=maxf(0,m.last_life-m.health)
    m.last_life=m.health

func update(w,c,m,dt):
    m.age+=dt
    m.anim_time+=dt
    m.glow=maxf(0,m.glow-dt)
    m.flash=maxf(0,m.flash-dt)
    for f in m.fx.duplicate():
        f.life-=dt
        if f.life<=0: m.fx.erase(f)
    if m.stun>0:
        m.stun=maxf(0,m.stun-dt)
        dt*=.72
    # After depletion the exposed seal can still be interrupted by sustained fire.
    if m.phase=="warn" and m.health<=maxf(1,m.max_hp*(2-m.tier)/3.0) and m.glow>0:
        m.charged+=dt*m.max_hp*.19
    m.time+=dt
    if m.trail.is_empty() or m.trail.back().distance_to(m.pos)>4:
        m.trail.append(m.pos)
        if m.trail.size()>12: m.trail.pop_front()
    var t=m.time
    match m.phase:
        "intro","change":
            var u=smoothstep(0,1,t/1.18)
            m.pos=m.origin.lerp(HUB+Vector2(161*m.dir,-164),u)-Vector2(0,19*sin(PI*u))
            if t>=1.18: windup(w,m)
        "warn":
            var u=clampf(t/m.duration[0],0,1)
            m.pos=m.origin.lerp(m.rest,smoothstep(0,1,u))+Vector2(0,-sin(PI*u)*16)
            if m.charged>=m.max_hp*.12 and not m.interrupted:
                m.interrupted=true
                m.breaks+=1
                w.burst(m.pos,"ffe7a1")
                w.sound.fx("hit_harder_02",-10)
            if u>=1:
                phase(m,"attack")
                m.state="cast"
                m.moves+=1
                m.in_phase+=1
                m.armor=false
                w.sound.fx(["Worm_Spit","MassShootSound_short","breederLand","sfx_laser","SHIFTERSHOT_01","SplitSound","Shockwave_init"][m.sin-1],-10)
        "attack":
            var u=clampf(t/m.duration[1],0,1)
            perform(m,u)
            while m.fired<m.beats.size() and u>=(m.fired+1.0)/(m.beats.size()+1):
                var beat=m.beats[m.fired]
                m.fired+=1
                if not m.interrupted or m.fired<m.beats.size():
                    strike(w,c,m,beat)
                else:
                    effect(m,"break",m.pos,m.pos,.38)
            if u>=1:
                m.armor=false
                if m.attack[1] in ["blink","arc","orbit","zig"]: m.dir*=-1
                phase(m,"recover")
        "recover":
            var u=smoothstep(0,1,t/m.duration[2])
            m.pos=m.origin.lerp(HUB+Vector2(172*m.dir,-132),u)
            if u>=1:
                m.step=(m.step+1)%3
                if m.tier<2 and m.in_phase>=3 and m.health<=m.max_hp*(2-m.tier)/3.0+.01:
                    m.tier+=1
                    m.thought_start=m.age
                    m.thought_side=m.dir
                    m.in_phase=0
                    m.step=0
                    m.radius+=3
                    phase(m,"change")
                    w.sound.fx("transformSound",-8)
                    w.burst(m.pos,PALETTE[m.sin-1])
                else: windup(w,m)

func perform(m,u):
    var s=sin(PI*u)
    var goal=HUB+HUB.direction_to(m.rest)*114
    match m.attack[1]:
        "rush": m.pos=m.origin.lerp(goal,s*s)
        "jump": m.pos=m.origin.lerp(HUB+Vector2(0,-112),s*s)-Vector2(0,32*sin(TAU*u))
        "roll": m.pos=m.origin.lerp(HUB+Vector2(m.dir*107,-42),s)
        "low": m.pos=m.origin+Vector2(-m.dir*44*s,-15*sin(u*TAU))
        "high": m.pos=m.origin+Vector2(-m.dir*82*s,-8*sin(TAU*u))
        "mirror": m.pos=m.origin.lerp(HUB+Vector2.from_angle(clampf(-PI*1.0-m.turn,-2.84,-.3))*205,s)
        "orbit","arc":
            var a=lerpf(.84,PI-.84,smoothstep(0,1,u))
            m.pos=HUB+Vector2(m.dir*cos(a),-sin(a))*(214-26*s)
        "blink": m.pos=m.origin.lerp(Vector2(648-m.origin.x,m.origin.y),smoothstep(.38,.62,u))-Vector2(0,s*33)
        "zig": m.pos=m.origin.lerp(Vector2(648-m.origin.x,m.origin.y),smoothstep(0,1,u))+Vector2(m.dir*42*sin(TAU*u),-38*sin(PI*u))
        "brace": m.pos=m.origin+Vector2(0,-14*s)
        _: m.pos=m.origin+Vector2(-m.dir*30*s,12*sin(TAU*u))
    m.side=1 if m.pos.x>=324 else -1

func effect(m,type,a,b,life):
    m.fx.append({"type":type,"a":a,"b":b,"life":life,"span":life})

func bolt(w,c,m,start,angle,shape,amount,span,bend=0.0,delay=0.0):
    c.add(w,"bolt",start,5)
    var b=w.swarm.back()
    b.style="sin"
    b.source_sin=m.sin
    b.shape=shape
    b.color=m.color
    b.goal=HUB+Vector2.from_angle(angle)*93
    b.bend=bend
    if m.sin==3 and shape in ["rock","rubble","mine","fan"]:
        amount=roundi(amount*.73)
        span+=.18
    if m.sin==7 and shape in ["blade","crown"]:
        span*=1.34
        amount=roundi(amount*.65)
        delay*=1.5
    b.flight=span
    b.time=-delay
    b.impact=amount
    b.radius=6
    b.dir=start.direction_to(b.goal)

func fly(w,c,b):
    var u=clampf(b.time/b.flight,0,1)
    var old=b.pos
    var a=b.origin.direction_to(b.goal).orthogonal()
    var v=u
    if b.shape in ["rock","meteor","blade","missile"]: v=u*u
    if b.shape in ["mine","flower"]: v=smoothstep(.48,1,u)
    b.pos=b.origin.lerp(b.goal,v)
    match b.shape:
        "wave","ribbon": b.pos+=a*sin(TAU*u)*b.bend
        "spiral","heart": b.pos+=Vector2.from_angle(u*TAU*1.5)*b.bend*sin(PI*u)
        "rock","meteor": b.pos.y-=sin(PI*u)*b.bend
        _: b.pos+=a*b.bend*sin(PI*u)
    if old!=b.pos: b.dir=old.direction_to(b.pos)
    if u>=1:
        c.damage(w,b)
        b.health=0

func strike(w,c,m,beat):
    var p=m.pos
    var a=clampf((p-HUB).angle(),-3.0,-.14)
    var dmg=9+m.sin+m.tier*2
    var edge=HUB+Vector2.from_angle(a)*93
    var mirror=Vector2(648-p.x,p.y)
    var sign_side=1 if m.fired%2 else -1
    m.flash=.16
    match beat:
        "seed","spore","fan","ember","flare","petal","heart","blade","crown","rubble":
            var n={"seed":1,"spore":3,"fan":4,"ember":2,"flare":4,"petal":3,"heart":2,"blade":1,"crown":5,"rubble":3}[beat]
            for j in n:
                var d=j-(n-1)*.5
                bolt(w,c,m,p,clampf(a+d*.32,-3,-.14),beat,dmg,.86+.07*j,d*31+sign_side*12,j*.05)
        "stone","rockfall","meteor","deluge","swords","garden","judgement","pillar":
            var n={"stone":1,"rockfall":4,"meteor":3,"deluge":5,"swords":4,"garden":5,"judgement":6,"pillar":2}[beat]
            for j in n:
                var x=clampf((j+1.0)/(n+1)+(m.fired-2)*.05,.05,.95)
                var start=Vector2(190+268*x,-93)
                var shape="rock" if beat in ["stone","rockfall","pillar"] else ("flower" if beat=="garden" else ("blade" if beat in ["swords","judgement"] else beat))
                if beat=="pillar": start=Vector2(324+(1 if j else -1)*190,117)
                bolt(w,c,m,start,lerpf(-2.85,-.29,x),shape,dmg,1.05,18,j*.105)
        "mine","bubble","spiral","clones","scales":
            var n=2 if beat in ["mine","scales"] else 3
            for j in n:
                var angle=-PI*(j+1)/(n+1)
                var start=HUB+Vector2.from_angle(angle)*195
                if beat=="clones": effect(m,"clone",start,start,.64)
                bolt(w,c,m,start,angle,"mine" if beat=="mine" else "spiral",dmg,1.4,26*sign_side,j*.12)
        "wave","ebb","ribbon","knot","trail","missile","twin":
            for j in 2:
                var start=p if not j else mirror
                if j and beat in ["twin","missile"]: effect(m,"clone",start,p,.48)
                if beat=="trail": start=m.trail[0] if not j else p
                if beat=="ebb": start=Vector2(100+448*j,86)
                bolt(w,c,m,start,-2.56+j*1.98,beat if beat in ["wave","ribbon","missile"] else "heart",dmg,.98,(-1 if j else 1)*(49 if beat=="knot" else 26),j*.12)
        "guard":
            m.armor=true
            effect(m,"guard",p,p,.65)
        "chain","lure":
            w.pulse=minf(9,w.pulse+1.6)
            effect(m,"chain",p,edge,.58)
        "suck","tax","drain":
            var stolen=mini(w.gear.shield,12 if beat=="tax" else 20)
            w.gear.shield-=stolen
            if stolen and w.gear.shield==0: w.gear.broken(w)
            if not stolen: hit(w,c,m,dmg)
            if beat=="suck" and m.health>m.max_hp*(2-m.tier)/3.0:
                m.health=minf(m.max_hp*(3-m.tier)/3.0,m.health+10)
            effect(m,"drain",edge,p,.55)
        "vine","bramble","fault","quake","pulse","dream":
            for j in 2:
                var start=Vector2(324+(1 if j else -1)*(156+38*m.fired),135)
                var to=Vector2(324+(1 if j else -1)*93,136)
                effect(m,beat,start,to,.5)
            hit(w,c,m,dmg*2)
        "copy","beam","ray","lance","cross":
            if beat=="copy": edge=HUB+Vector2.from_angle(clampf(-PI*1.0-c.angle,-3,-.14))*93
            effect(m,"ray" if beat!="lance" else "lance",p,edge,.34)
            if beat=="cross":
                effect(m,"ray",mirror,Vector2(648-edge.x,edge.y),.34)
                effect(m,"clone",mirror,mirror,.36)
            hit(w,c,m,dmg*(2 if beat in ["cross","lance"] else 1))
        "feast","tide","collapse","inferno","embrace","eclipse":
            effect(m,beat,p,edge,.76)
            for j in 6:
                var angle=-PI*(j+.5)/6
                var start=HUB+Vector2.from_angle(angle)*203
                bolt(w,c,m,start,angle,{"feast":"spore","tide":"wave","collapse":"rock","inferno":"meteor","embrace":"heart","eclipse":"blade"}[beat],dmg,1.1,22,j*.055)
        _:
            assert(beat in ["bite","slam","drill","slash","ram","kiss","saw"])
            effect(m,beat,p,edge,.4)
            hit(w,c,m,dmg*(1 if beat=="slash" else 2))

func hit(w,c,m,n):
    m.impact=n
    c.damage(w,m)

