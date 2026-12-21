extends RefCounted
var sins=preload("res://sins.gd").new()
const Roster = preload("res://roster.gd")
const HUB = Vector2(324,142)
const R = 93.0
const DATA = {"bolt":[5,15,6,0.0]}
var accel = 0.0
var ignition = 0.0
var angle = -PI/2
var speed = 0.0
var flash = 0.0
var plan = []
var duration=10.0
var lead=2.0
var launched={}
var reached=false
var deaths = []
var impacts=[]
var clips = JSON.parse_string(FileAccess.get_file_as_string("res://art/clips.json"))
func _init():
    clips.merge(JSON.parse_string(FileAccess.get_file_as_string("res://art/visitor_clips.json")))

var focus = 0.0
var recharge = 0.0
var lance_time = 0.0
var lance_dir = Vector2.UP
var guided=false
var volley=[0,0,0]
var contacts=[0,0,0]
var last_contacts=[0,0,0]

func note(w,index,count):
    if guided: assert(count>0)
    volley[index]+=1
    contacts[index]+=count
    last_contacts[index]=count
    if count>0:
        match index:
            0: w.radio.hit=true
            1: w.radio.charged=true
            2: w.radio.repelled=true
    w.radio.feedback(w,index,count)

func in_blast(m):
    return m.kind!="bolt" and not m.hide and m.health>0 and m.pos.distance_to(HUB)<R+88

func in_lance(m,direction):
    var offset=m.pos-HUB
    return m.health>0 and not m.hide and offset.dot(direction)>=R-5 and absf(offset.cross(direction))<=m.radius+7

func lined_up(w):
    var direction=Vector2.from_angle(angle)
    for m in w.swarm:
        if m.kind!="bolt" and in_lance(m,direction): return true
    return false

func start(w):
    focus = 0
    recharge = 0
    lance_time = 0
    angle = -PI/2
    speed = 0
    accel = 0
    ignition = 0
    flash = 0
    deaths.clear()
    impacts.clear()
    plan.clear()
    w.balance.prepare(w)
    lead=2.0
    reached=w.docked()
    launched.clear()
    duration=w.balance.preview.back()[0]+w.balance.spacing
    w.balance.begin()
    for entry in w.balance.preview:
        var timed=entry.duplicate()
        timed[0]=duration-entry[0]
        plan.append(timed)

func add(w,kind,pos,health=0):
    if kind=="wing":
        kind = "crimera" if w.crimson else "devourer"

    var spec = DATA.get(kind)
    if Roster.TYPES.has(kind):
        var t = Roster.TYPES[kind]
        var rank_id=Roster.rank(kind)
        var life_base=Roster.health(kind,w.day if w.practice_index<0 else 1)
        spec = [life_base,t[5],roundi(t[6]*Roster.SIZE[rank_id]),maxf(.3,life_base/105.0)]
    var life = health if health>0 else spec[0]
    var state = "travel"
    w.swarm.append({"kind":kind,"pos":pos,"age":0.0,"health":float(life),"max_hp":life,
        "radius":spec[2],"side":signf(pos.x-HUB.x),"state":state,"time":0.0,
        "stun":0.0,"heat":0.0,"glow":0.0,"shots":0,"origin":pos,"impact":spec[1],"threshold":spec[3],"lob":false,"armor":false,"hide":false})
    if Roster.TYPES.has(kind):
        w.balance.intensity+=10
        w.swarm.back().rank=Roster.rank(kind)
        Roster.setup(w.swarm.back())



func wave(w):
    reached=reached or w.docked()
    if plan.is_empty() or w.clock>plan[0][0]: return
    var count=w.balance.heads(w)
    var blocked=count>w.balance.limit or (count>=2 and not reached and duration-w.clock<lead+10)
    # Once admitted, a pack finishes independently, even when a later slot has to wait.
    var next=-1
    for i in plan.size():
        var candidate=plan[i]
        if w.clock>candidate[0]: break
        # Reserve the sin for a duel after all escort batches, including stragglers.
        if w.wave_index==5 and candidate[6]=="sin" and (plan.size()>1 or count>0): continue
        if candidate[5]==0:
            if blocked: continue
        elif not launched.has(candidate[7]) or w.clock>candidate[0]-launched[candidate[7]]:
            continue
        next=i
        break
    if next<0: return
    var entry=plan.pop_at(next)
    var side=entry[2]
    add(w,entry[1],Vector2(10 if side<0 else 630,randf_range(-75,5)))
    var m=w.swarm.back()
    m.lane_offset=entry[3]
    if entry.size()>8 and entry[8]>0:
        m.health=float(entry[8])
        m.max_hp=m.health
        m.threshold=maxf(.3,m.health/105.0)
    m.champion=entry[6]=="champion"
    if entry[4]>1:
        if entry[5]==0: launched[entry[7]]=entry[0]-w.clock
        m.heads=1.0/entry[4]
        m.pack_index=entry[5]
        m.impact=5+int(w.day*.7)
        m.pack_scale=.8
        m.radius=maxf(4,m.radius*m.pack_scale)
        m.base_y=143-m.radius
        w.balance.intensity-=10*(1-m.heads)
    w.story.encounter(w,m)

func damage(w,m):
    var armor=w.tech.lv[11 if m.kind=="bolt" else 10]
    var dmg = ceili(m.impact*(1.0-.15*armor))
    var before=w.hp
    var shield=w.gear.shield
    w.sound.fx("Shield_01" if shield>0 else ("DomePunch01_01" if m.kind=="bolt" else "DomePunch02_03"),-9,.13,.06)
    var absorbed=0 if w.vault.dodge else mini(dmg,shield)
    w.vault.hurt(w,dmg)
    w.balance.damage+=maxi(0,before-w.hp)-.33*absorbed
    flash = .28
    var contact = HUB+HUB.direction_to(m.pos)*R
    if m.get("role","")=="strafe":
        contact = Vector2(HUB.x+m.side*sqrt(R*R-pow(HUB.y-m.lane,2)),m.lane)
    var pattern=m.get("pattern",m.get("style",""))
    if m.has("track"): pattern=m.track.pattern
    if pattern=="" and Roster.TYPES.has(m.kind):
        pattern=Roster.Moves.BOOK[m.kind][2]
        if m.kind=="lizard": pattern="bite"
    if not w.ui.prefs[4] and not m.has("sin") and pattern!="sin":
        if impacts.size()>=16: impacts.pop_front()
        impacts.append([pattern,contact,0.0])
    w.burst(contact,Roster.Moves.Shot.tint(pattern))

func act(w,m,dt):
    if w.gear.lv[1] and m.has("role") and w.gear.elapsed<(22 if w.gear.has(1,5) else 12):
        if w.gear.has(1,2):
            m.health-=dt*(2 if w.gear.has(1,4) else 1)
            if m.health<=0: return
        if w.gear.has(1,1): dt*=.65 if w.gear.has(1,3) else .8
    if m.has("sin"):
        m.turn=angle
        sins.update(w,self,m,dt)
        return
    if m.get("style","")=="sin":
        m.time+=dt
        sins.fly(w,self,m)
        return
    m.age += dt
    m.glow = maxf(0,m.glow-dt)
    if m.stun>0:
        m.stun -= dt
        return
    if m.has("role") and (m.phase in ["approach","recover"] or (m.phase=="attack" and m.role!="strafe")):
        dt*=Roster.MOVE_RATE
    m.time += dt
    if m.get("style","")=="nerve":
        Roster.Brain.eye(w,self,m)
    elif m.has("role"):
        var previous=m.phase
        Roster.update(self,w,m,dt)
        if previous!=m.phase:
            if m.phase=="warn": w.sound.creature(m,0)
            elif m.phase=="attack": w.sound.creature(m,1)
    elif m.has("style"):
        Roster.projectile(self,w,m)
    else:
        m.pos=m.pos.move_toward(HUB,dt*100)
        if m.pos.distance_to(HUB)<=R+3:
            damage(w,m)
            m.health=0

func blast(w):
    w.sound.fx("Shockwave_init",-7)
    var n=0
    for m in w.swarm:
        if in_blast(m): n+=1
        if m.pos.distance_to(HUB)<R+88:
            m.health -= 58
            m.stun = 2.0 if w.vault.has(8) else .5
            if m.has("sin"): continue
            if m.get("role","")=="brain":
                Roster.Brain.interrupt(w,m)
                continue
            if m.has("role"):
                m.pos.x += m.side*26
                if m.role=="strafe":
                    m.facing = -m.side
                m.hide = false
                Roster.stage(m,"approach",Roster.TYPES[m.kind][1])
            else:
                m.pos += HUB.direction_to(m.pos)*35
    note(w,2,n)

func cannon(w,dt,target,fire):
    var tech=w.tech
    var tier=w.power-1
    var origin=HUB+Vector2.from_angle(angle)*R
    var delta=wrapf((target-origin).angle()-angle,-PI,PI)
    if target.x<origin.x and delta>PI/2:
        delta-=TAU
    elif target.x>origin.x and delta< -PI/2:
        delta+=TAU
    var move=clampf(delta*4,-1,1)
    if Input.is_key_pressed(KEY_LEFT) and w.practice_index<0:
        move=-1
    elif Input.is_key_pressed(KEY_RIGHT) and w.practice_index<0:
        move=1
    var rate=tech.turn_rate()
    if absf(move)<.01:
        speed=0
        accel=0
    else:
        if move*speed<0:
            speed=0
        accel=clampf(accel+(10-13*rate)*dt,0,1)
        var goal=rate*move*(tech.TRACK[tier] if fire else 1.0)
        speed=lerpf(speed,goal,minf(1,dt*8*accel))
    angle=clampf(angle+PI*speed*dt,-PI,0)
    w.ray=Vector2.ZERO
    ignition=ignition+dt if fire else 0.0
    if not fire or ignition<tech.WARM[tier]:
        return
    origin=HUB+Vector2.from_angle(angle)*R
    var victim=null
    var best=600.0
    var direction=Vector2.from_angle(angle)
    for offset in ([0,-2,2,4,-4,-6,6] if tech.lv[6] else [0]):
        var test_dir=Vector2.from_angle(angle+deg_to_rad(offset))
        for m in w.swarm:
            if m.hide or m.health<=0 or (m.kind=="bolt" and not tech.lv[7] and m.get("shape","") not in ["blade","crown","rock","rubble","sentry"]):
                continue
            var rel=m.pos-origin
            var along=rel.dot(test_dir)
            var side=absf(rel.cross(test_dir))
            var radius=m.radius+1.5
            if along<0 or side>radius:
                continue
            var entry=along-sqrt(maxf(0,radius*radius-side*side))
            if entry<best:
                best=entry
                victim=m
                direction=test_dir
        if victim!=null:
            break
    if guided and victim==null: return
    w.ray=origin+direction*maxf(10,best+5)
    if victim!=null:
        if victim.kind=="bolt":
            victim.health=0
            return
        note(w,0,1)
        w.sound.creature(victim,2)
        victim.health-=(1.6 if w.vault.has(15) and victim.health<victim.max_hp*.5 else 1)*dt*tech.DPS[tier]*(1+w.gear.bonus if w.gear.glow>0 else 1)*(.28 if victim.armor else 1.0)
        victim.glow=.07
        victim.heat+=(2 if w.vault.has(17) else 1)*dt*tech.STUN[tier]
        if victim.heat>=victim.threshold and victim.stun<=0:
            victim.stun=.22
            victim.heat=0.0

func pierce(w,dt,held):
    recharge=maxf(0,recharge-dt)
    lance_time=maxf(0,lance_time-dt)
    if held and recharge<=0:
        focus=minf(1,focus+dt/(.375 if w.vault.has(13) else .75))
        return
    if focus>=.99:
        # The turret can turn or the previous target can die during this same tick.
        if guided and not lined_up(w): return
        var n=0
        w.sound.fx("sfx_laser",-9)
        lance_time=.19
        recharge=1.5 if w.vault.has(13) else 3.0
        lance_dir=Vector2.from_angle(angle)
        for m in w.swarm:
            if not in_lance(m,lance_dir): continue
            if m.kind!="bolt": n+=1
            m.health-=(110+w.power*25)*(2 if w.vault.has(3) else 1)
            if m.get("role","")=="brain": Roster.Brain.interrupt(w,m)
            m.stun=.48
            m.glow=.12
            w.burst(m.pos,"82eeff")
        note(w,1,n)
    focus=0

func tick(w,dt,target,fire,held=false):
    flash = maxf(0,flash-dt)
    for e in impacts: e[2]+=dt
    while impacts.size() and impacts.front()[2]>=.32: impacts.pop_front()
    for corpse in deaths.duplicate():
        corpse.time += dt
        if corpse.time>=.78:
            deaths.erase(corpse)
    cannon(w,dt,target,fire and not held)
    pierce(w,dt,held)
    for m in w.swarm.duplicate():
        if m.has("sin"): sins.guard(m)
        if m.kind!="bolt":
            w.balance.intensity+=maxf(0,m.get("last_hp",m.max_hp)-maxf(0,m.health))
            m.last_hp=m.health
        if m.health>0:
            act(w,m,dt)
        if m.health<=0:
            if m.get("escaped",false):
                w.swarm.erase(m)
                continue
            w.burst(m.pos,"ffc163")
            if m.has("role"):
                if not m.get("detonated",false) and w.vault.has(5):
                    w.vault.flies.append({"p":m.pos})
                w.sound.creature(m,3)
                if not m.get("detonated",false): w.gear.kill(w)
                m.hide = false
                for label in ["die","die_walk","die_run","explode","shrivel"]:
                    if clips[m.kind].has(label):
                        m.state = label
                        break
                m.time = 0
                m.stun = 0
                m.glow = 0
                deaths.append(m)
            w.swarm.erase(m)

func paint(w):
    var d = Vector2.from_angle(angle)
    var tip = HUB+d*R
    var col = Color("ff705b") if flash>0 else Color("83e1ed")
    var polygon = PackedVector2Array()
    for i in 49:
        polygon.append(HUB+Vector2.from_angle(-PI+PI*i/48)*R)
    w.draw_colored_polygon(polygon,Color(col,.10+flash*.45))
    w.draw_arc(HUB,R,-PI,0,64,col,2)
    w.draw_arc(HUB,R-5,-PI,0,64,Color(col,.37),1)
    for i in 13:
        var u = Vector2.from_angle(-PI+PI*i/12)
        w.draw_line(HUB+u*(R-6),HUB+u*R,col,2)
    for s in [-1,1]:
        w.rect(HUB.x+s*R-8,134,16,10,"24263c")
        w.rect(HUB.x+s*R-6,133,12,3,"e89448")
    if w.ray!=Vector2.ZERO:
        w.draw_line(tip,w.ray,Color("ff491c66"),7+w.power*2)
        w.draw_line(tip,w.ray,Color("ff9b36"),3+w.power)
        w.draw_line(tip,w.ray,Color("ffffcd"),2)
        w.draw_circle(w.ray,4,Color("fff8be"))
    elif w.tech.lv[5]:
        w.draw_dashed_line(tip,tip+d*260,Color("ffeab887"),1,4)
    if ignition>0 and ignition<w.tech.WARM[w.power-1]:
        w.draw_arc(tip,11,-PI/2,TAU*ignition/w.tech.WARM[w.power-1]-PI/2,24,Color("ffc472"),2)
    if focus>0:
        w.draw_arc(tip,14,-PI/2,TAU*focus-PI/2,32,Color("85efff"),3)
        if focus>=.99:
            w.draw_line(tip,tip+d*700,Color("92ecff88"),2)
    if lance_time>0:
        var start_pos=HUB+lance_dir*R
        var end_pos=HUB+lance_dir*720
        w.draw_line(start_pos,end_pos,Color("40c5ff88"),20*lance_time/.19)
        w.draw_line(start_pos,end_pos,Color("e4fcff"),7*lance_time/.19)
    paint_turret(w,tip)
    for e in impacts: Roster.Moves.Shot.impact(w,e)
    if w.ray!=Vector2.ZERO:
        var muzzle=tip+d*[9,11,17,18,26][w.power-1]
        w.draw_circle(muzzle,5+w.power,Color("ffa53666"))
        w.draw_circle(muzzle,3,Color("fffcd9"))

var turrets={}
const PALETTE=["16172c","353451","68405a","bc6547","ffae4e","fff5ad"]

func turret_sheet(name_id):
    var path="res://art/laser/"+name_id+"_sheet.png"
    var img=load(path).get_image() if ResourceLoader.exists(path) else Image.load_from_file(path)
    # The supplied sheets encode palette slots in the red channel.
    for y in img.get_height():
        for x in img.get_width():
            var pixel=img.get_pixel(x,y)
            if pixel.a>0:
                var slot=clampi([0,40,48,64,72,80].find(pixel.r8),0,5)
                img.set_pixel(x,y,Color(PALETTE[slot]))
    return ImageTexture.create_from_image(img)

func paint_turret(w,tip):
    var tier=w.power-1
    if not turrets.has(tier):
        var suffix=["_small","_small_mid","","_midbig","_big"][tier]
        turrets[tier]=[turret_sheet("laserbase"+suffix),turret_sheet("lasercannon"+suffix)]
    var firing=w.ray!=Vector2.ZERO
    var base_frame=(24 if firing else 12)+posmod(int(angle*16),3)
    var frame=6+int(w.elapsed*5)%4
    if firing:
        frame=(12 if tier==1 else 24)+int(ignition*5)%(2 if tier<2 else 3)
    elif absf(speed)>.01:
        frame=12+int(w.elapsed*5)%(2 if tier<2 else 3)
    w.draw_set_transform(tip-Vector2(round(w.camera_x),round(w.camera_y)),angle+PI/2,Vector2(2,2))
    for i in 2:
        var tex=turrets[tier][i]
        var size=tex.get_size()/Vector2(6,7)
        var index=base_frame if i==0 else frame
        var offset=Vector2(-size.x*.5,-size.y+2)
        if tier==1 and i==1:
            offset.y+=3
        w.draw_texture_rect_region(tex,Rect2(offset,size),Rect2(Vector2(index%6,floori(index/6.0))*size,size))
    w.draw_set_transform(Vector2(-round(w.camera_x),-round(w.camera_y)))
