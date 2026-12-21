extends RefCounted
const NAMES=["护盾","驱逐器","果园","矿物探针","传送门","升降机","爆破采矿","冷凝器","转换器","自动炮","眩晕激光","防空尖塔","火箭发射器","共振钻头","异界灯芯","余辉电容"]
const ICONS=["shield","repellent","orchard","probe","teleporter","lift","blastmining","condenser","converter","autocannon","stunlaser","spire","rocketlauncher"]
const INFO=[
    "每波补满护盾，优先抵挡伤害。容量 40 / 70 / 100 / 140",
    "延缓敌人抵达。每轮采集时间增加 25 / 32 / 40 / 50%",
    "采集前段提升飞行速度与钻力。持续时间从 30% 提升至 95%",
    "F 扫描周围矿脉及遗物，每轮 1 次。改良后范围 9 → 13 格，次数 +1",
    "T 留下锚点返回塔底，再按传回。改良后可带货，冷却 6 → 3 秒",
    "中央竖井自动回收散矿，一次 3 件。改良后每次 6 件，速度翻倍",
    "B 爆破周围普通岩石与矿石，保留遗物。每轮 1 次，半径 2.7 → 4 格",
    "每 1.8 个采集周期凝出 1 水，改良后缩短至 1.2 个周期",
    "塔底按 C 投入 1 水，耗时 0.8 个周期产出 3 {gold}。改良后产出 5 {gold}",
    "自动锁定最近的敌人，每 2 秒连射 3 发，每发 4 → 8 伤害",
    "自动持续压制一个目标 3 秒，冷却 4 → 2 秒",
    "自动击落靠近穹顶的弹丸，充能间隔 5 → 2.5 秒",
    "战斗按 R 锁定高血量敌人，造成 50 点伤害。每波 1 → 2 枚",
    "每钻 5 → 3 次，冲击相邻四格，打碎的矿物落在原地",
    "击杀时猩红世界修复 3 → 6 耐久，腐化世界缩短震荡冷却 0.3 → 0.6 秒",
    "提前按空格迎战，每剩 1 秒为激光增伤 5%，持续 4 → 8 秒，最高 +100%"
]
var primary=0
var lv=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var cores=1
var panel=false
var cursor=0
var icons=[]
var shield=0
var fruit=0.0
var scans=0
var bombs=0
var portal=null
var cooling=0.0
var lift=[]
var hits=0
var condensation=0.0
var conversion=0.0
var output=0
var rockets=0
var bonus=0.0
var glow=0.0
var timers=[0.0,0.0,0.0]
var shots=0
var locked=null
var effects=[]
var missiles=[]
const MOUNTS=[Vector2(259,106),Vector2(389,106),Vector2(297,76),Vector2(351,76)]
const TINT=["ffcd70","b9a7ff","78ecff","ff814b"]
var aim=[Vector2(-.7,-.7),Vector2(.7,-.7),Vector2.UP,Vector2.UP]

func setup():
    for name_id in ICONS:
        var path="res://art/gadgets/"+name_id+".png"
        icons.append(load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path)))

func span(seconds):
    return seconds*(1+[0,.25,.32,.4,.5][lv[1]]+.1*int(has(1,5)))

func harvest(w):
    scans=lv[3]+int(has(3,2))+int(has(3,4))
    bombs=int(lv[6]>0)+int(has(6,2))+int(has(6,5))
    fruit=w.prep_span()*(1.0 if has(2,5) else [0,.3,.45,.65,.95][lv[2]])
    bonus=0
    locked=null
    effects.clear()
    missiles.clear()

func victory(w,night):
    if night:
        cores+=1
    harvest(w)

func capacity():
    return [0,40,70,100,140][lv[0]]+35*int(has(0,1))+25*int(has(2,2))+25*int(has(2,5))

func begin():
    elapsed=0.0
    backup=has(0,5)
    extension=0.0
    if has(15,5): bonus=maxf(.3,bonus)
    shield=capacity()
    rockets=lv[12]+int(has(12,2))
    glow=4.0*lv[15]+3*int(has(15,1))
    timers=[0.0,0.0,0.0]
    shots=0
    effects.clear()
    missiles.clear()

func id(pos):
    return primary if pos==0 else pos+2

func cost(i):
    if i<3:
        return ([4,6,10] if i==0 else [4,8,15])[lv[i]-1]
    return 6

func price(i):
    if lv[i]==0:
        return "核心 1"
    if lv[i]>=(4 if i<3 else 2):
        return "已满级"
    return "{gold} %d  水 %d"%[cost(i),lv[i]+1 if i<3 else 1]

const GROUPS=[[0,1,2],[3,6,13],[9,10,12],[4,5],[7,8],[11,14,15]]
const TYPES=["起始","采矿","攻击","运输","生产","支援"]
const KEYS=["自动","自动","自动","F","T","Q","B","自动","C","自动","自动","自动","R","连续钻探","击杀","空格"]
const HOW=[
    "每波重置，先抵消伤害。看右上角的剩余护盾。",
    "自动延长采集倒计时。多挖一段，记得预留返程时间。",
    "采集初期加速飞行和钻探，趁果实生效时开路。",
    "在矿井按 F 扫描周围矿物与遗物，再按 N 看位置。",
    "井下按 T 回塔，冷却后再按返回锚点。初级需先卸货。",
    "在塔心竖井按 Q 放下矿石，升降机会自动送回塔底。",
    "下到地表以下按 B 炸开周边岩石。按 E 带走碎矿。",
    "自动积累水，满一个生产周期就入库。水能改良配件。",
    "在塔底按 C 投入一份水，等转换结束收取{gold}。",
    "自动连射最近的敌人，主炮可以转向另一边。",
    "自动锁住最近的敌人。趁它停住，用主炮补伤害。",
    "自动击落近处的弹丸。拦截冷却时优先消灭远程敌人。",
    "迎战时按 R 发射，火箭会追踪当前血量最高的目标。",
    "连续钻击积累共振，触发时一起破坏相邻岩块。",
    "击杀触发。猩红修复穹顶，腐化缩短震荡冷却。",
    "在塔底按空格提前迎战，剩余采集时间转成短时增伤。"]

func options(group,skip=-1):
    var names=PackedStringArray()
    for i in GROUPS[group]:
        if i!=skip: names.append(NAMES[i])
    return "、".join(names)
func category(i):
    for g in GROUPS.size():
        if i in GROUPS[g]: return g
    return -1

func conflict(i):
    for other in GROUPS[category(i)]:
        if other!=i and lv[other]: return other
    return -1

func install(w):
    var i=id(cursor)
    var other=conflict(i)
    if other>=0:
        w.tell(TYPES[category(i)]+"已选"+NAMES[other]+"，本局无法更换")
        return
    if not lv[i]:
        if cores<=0:
            w.tell("核心不足，挖掘地下补给箱或守住第五波")
            return
        cores-=1
    else:
        if lv[i]>=(4 if i<3 else 2):
            w.tell("配件已满级")
            return
        var water=lv[i]+1 if i<3 else 1
        if w.water<water or w.charge<cost(i):
            w.tell("资源不足")
            return
        w.water-=water
        w.charge-=cost(i)
    var old=w.prep_span()
    lv[i]+=1
    if i==1:
        w.clock+=w.prep_span()-old
    if i==2:
        fruit+=w.prep_span()*[0,0,.15,.2,.3][lv[i]]
    if i==3:
        scans+=1
    if i==6 and lv[i]==1:
        bombs=1
    w.sound.fx("TechUpgrade")
    if lv[i]>1: w.radio.upgraded=true
    w.tell(NAMES[i]+" 已生效")

var tree=preload("res://gear_tree.gd").new()
var elapsed=0.0
var backup=false
var extension=0.0
var batches=0

func has(i,n):
    return tree.has(i,n)

func menu(w,e):
    tree.input(w,self,e)

func area(w,pos,radius,damage,stun=0.0,skip=null):
    for m in w.swarm:
        if m!=skip and m.health>0 and not m.hide and m.kind!="bolt" and pos.distance_to(m.pos)<=radius:
            m.health-=damage
            m.stun=maxf(m.stun,stun)
            m.glow=.08

func broken(w):
    if has(0,2):
        area(w,w.combat.HUB,240 if has(0,4) else 160,12,int(has(0,4)))
    if has(2,4): area(w,w.combat.HUB,160,20)
    if backup:
        shield=45
        backup=false

func scan(w,cell,radius):
    for p in w.rock:
        if w.rock[p][1] not in [0,9] and cell.distance_to(p)<=radius:
            w.seen[p]=true

func fracture(w,p,amount):
    if not w.rock.has(p) or w.rock[p][1] not in [0,1,4,5]:
        return
    var b=w.rock[p]
    b[0]-=amount
    if b[0]<=0:
        var pos=Vector2(p)*24+Vector2(12,12)
        if b[1]:
            w.ore.drop(w,pos,b[1])
        w.rock.erase(p)
        w.burst(pos,"ffbb65")

func strike(w,p):
    if lv[13]:
        hits+=1
        if hits>=(5 if lv[13]==1 else 3)-int(has(13,1)):
            hits=0
            var offsets=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
            if has(13,3): offsets.append_array([Vector2i(-1,1),Vector2i(1,1),Vector2i(-1,-1),Vector2i(1,-1)])
            if has(13,4): offsets.append(Vector2i(0,2))
            for v in offsets:
                fracture(w,p+v,w.tech.DRILL[w.drill-1]*(1.5 if has(13,2) else 1))
            if has(13,5): scan(w,p,5)

func use(w,key):
    var cell=Vector2i((w.pilot/24).floor())
    if w.returning() and key==KEY_T:
        teleport(w)
        return
    if w.mode=="siege":
        if key==KEY_R and rockets and w.pilot.distance_to(w.BASE)<1:
            var m=target(w,true)
            if m!=null:
                rockets-=1
                missiles.append({"pos":MOUNTS[3],"dir":Vector2.UP,"enemy":m,"age":0.0})
        return
    if w.mode!="mine":
        return
    if key==KEY_G and w.docked():
        panel=true
        tree.node=0
        w.notice_time=0
    if key==KEY_SPACE and w.docked() and lv[15]:
        bonus=clampf(w.clock*(.07 if has(15,2) else .05),0,1.5 if has(15,4) else 1)
    if key==KEY_C and lv[8] and w.docked():
        if conversion>0:
            w.tell("正在转换   剩余 %d 秒"%ceili(conversion))
        elif w.water:
            w.water-=1
            conversion=(.4 if has(8,3) else (.6 if has(8,1) else .8))*w.balance.interval(w.waves_cleared)
            output=1+lv[8]*2+2*int(has(8,2))
            w.tell("转换开始   %d 秒后产出 %d {gold}"%[ceili(conversion),output])
        else:
            w.tell("转换需要 1 水")
    if key==KEY_F and scans:
        w.sound.fx("Sonar_01")
        scans-=1
        var radius=5+lv[3]*4+3*int(has(3,1))
        for p in w.rock:
            if w.rock[p][1] not in [0,9] and (cell.distance_to(p)<=radius or (has(3,3) and p.y>cell.y and cell.distance_to(p)<=radius+6) or (has(3,5) and w.rock[p][1] in [4,5] and w.Mine.band(p.y)==w.Mine.band(cell.y))):
                w.seen[p]=true
        w.tell("已标记范围内的矿物与遗物")
        w.burst(w.pilot,"71f1ea")
    if key==KEY_B and bombs and cell.y>=6:
        w.sound.fx("rock_explode_01")
        bombs-=1
        for p in w.rock.keys():
            if cell.distance_to(p)<=(2.7 if lv[6]==1 else 4.0)+.6*int(has(6,1))+.7*int(has(6,3)):
                fracture(w,p,100)
        if has(6,4): scan(w,cell,10)
    if key==KEY_T:
        teleport(w)

func teleport(w):
    if lv[4] and cooling<=0:
        if w.docked() and portal==null:
            w.tell("在矿洞按 T 放置传送锚点")
            return
        var cargo=not w.train.is_empty()
        var outbound=w.docked()
        if cargo and lv[4]==1 and not has(4,2):
            w.tell("按 Q 卸下货物，改良后可带货传送")
            return
        if w.docked():
            w.pilot=portal
        else:
            portal=w.pilot
            w.pilot=w.BASE
            w.deliver()
        w.velocity=Vector2.ZERO
        w.camera_x=clampf(w.pilot.x-320,-144,176)
        w.camera_y=clampf(w.pilot.y-175,0,780)
        w.sound.fx("TeleportTouch")
        cooling=6.0/lv[4]
        if has(4,1): cooling*=.7
        if cargo and has(4,2): cooling*=.85
        if outbound and has(4,3): cooling*=.5
        if cargo and not outbound and has(4,4): w.hp=mini(w.max_hp,w.hp+5)
        if outbound and has(4,5): scan(w,Vector2i((w.pilot/24).floor()),8)

func production(w,dt):
    if conversion>0:
        conversion=maxf(0,conversion-dt)
        if conversion<=0:
            batches+=1
            w.credit(output,int(has(8,5) and batches%2==0))
            if has(8,4): w.hp=mini(w.max_hp,w.hp+20)
            w.tell("转换完成   {gold} +%d"%output)
    if lv[7]:
        var rate=1.25 if has(7,1) else 1.0
        if has(7,5) and w.pilot.y>=24*24: rate*=2
        condensation+=rate*dt/(w.balance.interval(w.waves_cleared)*(1.8 if lv[7]==1 else 1.2))
        if condensation>=1:
            condensation-=1
            var amount=1+int(has(7,3))
            w.credit(int(has(7,2)),amount)
            if has(7,4): w.hp=mini(w.max_hp,w.hp+15)
            w.tell("冷凝器   水 +%d"%amount)

func mine_tick(w,dt):
    fruit=maxf(0,fruit-dt)
    cooling=maxf(0,cooling-dt)
    if not lv[5]:
        return
    var stop=6
    while stop<46 and not w.rock.has(Vector2i(13,stop)):
        stop+=1
    for s in w.shards.duplicate():
        if lift.size()<3*lv[5]+2*int(has(5,1))+3*int(has(5,3)) and absf(s.pos.x-324)<(36 if has(5,4) else 12) and s.pos.y<stop*24:
            if has(5,4) and not w.ore.clear_line(w,s.pos,w.BASE): continue
            w.shards.erase(s)
            lift.append(s)
    for s in lift.duplicate():
        s.pos=s.pos.move_toward(w.BASE,dt*(140 if has(5,2) else 100)*lv[5])
        if s.pos==w.BASE:
            lift.erase(s)
            if has(5,5): w.hp=mini(w.max_hp,w.hp+3)
            match s.kind:
                1:w.credit(1)
                4:w.credit(0,1)
                5:
                    w.credit(0,0,1)
                    if w.vault.has(16): w.hp=mini(w.max_hp,w.hp+85)

func target(w,strong=false,bolt=false):
    var chosen=null
    var best=INF
    for m in w.swarm:
        if m.health<=0 or m.hide or (m.kind=="bolt")!=bolt:
            continue
        var dist=-m.health if strong else m.pos.distance_to(w.combat.HUB)
        if dist<best:
            chosen=m
            best=dist
    return chosen

func shoot(m,damage,index):
    m.health-=damage
    m.glow=.08
    aim[index]=MOUNTS[index].direction_to(m.pos)
    effects.append([m.pos,index,.12])

func guide(w,dt):
    for r in missiles.duplicate():
        var m=r.enemy
        if m.health<=0 or m.hide or not w.swarm.has(m):
            m=target(w,true)
            if m==null:
                missiles.erase(r)
                continue
            r.enemy=m
        r.age+=dt
        if r.age>.09:
            r.dir=r.pos.direction_to(m.pos)
        var step=dt*(705 if has(12,4) else 470)
        if r.pos.distance_to(m.pos)<=m.radius+step:
            m.health-=50+25*int(has(12,1))
            if has(12,3): area(w,m.pos,65,20,0,m)
            if has(12,5): area(w,m.pos,90,0,2)
            m.glow=.12
            w.burst(m.pos,"ff814b")
            missiles.erase(r)
        else:
            r.pos+=r.dir*step

func fight(w,dt):
    elapsed+=dt
    guide(w,dt)
    glow=maxf(0,glow-dt)
    for fx in effects.duplicate():
        fx[2]-=dt
        if fx[2]<=0:
            effects.erase(fx)
    for i in 3:
        timers[i]=maxf(0,timers[i]-dt)
    if lv[9] and timers[0]<=0:
        var m=target(w)
        if m!=null:
            shoot(m,4*lv[9]+2*int(has(9,2)),0)
            if has(9,4): area(w,m.pos,35,2,0,m)
            shots=(shots+1)%(3+int(has(9,1))+2*int(has(9,5)))
            timers[0]=(.06 if has(9,5) else .12) if shots else (1.1 if has(9,3) else 1.76)
    if lv[10]:
        if locked!=null and (timers[1]<=0 or locked.health<=0 or locked.hide or not w.swarm.has(locked)):
            locked=null
            timers[1]=(2.6 if has(10,3) else 4.0)/lv[10]
        if timers[1]<=0:
            locked=target(w)
            timers[1]=(4.0 if has(10,1) else 3.0) if locked!=null else 0.0
        if locked!=null:
            aim[1]=MOUNTS[1].direction_to(locked.pos)
            locked.stun=maxf(locked.stun,maxf(.08,dt*2))
            if has(10,2): locked.health-=dt*(9 if has(10,5) else 3)
            if has(10,4): area(w,locked.pos,45,0,maxf(.08,dt*2),locked)
    if lv[11] and timers[2]<=0:
        for j in (2 if has(11,5) else 1):
            var m=target(w,false,true)
            if m==null or m.pos.distance_to(w.combat.HUB)>=(270 if has(11,1) else 205): break
            shoot(m,m.health,2)
            if has(11,2): w.hp=mini(w.max_hp,w.hp+4)
            if has(11,4): area(w,m.pos,65,10)
            timers[2]=(3.25 if has(11,3) else 5.0)/lv[11]

func kill(w):
    if has(0,3): shield=mini(capacity(),shield+2)
    if has(15,3) and glow>0 and extension<5:
        glow+=minf(.4,5-extension)
        extension+=.4
    if has(14,4):
        if lv[9]: timers[0]=maxf(0,timers[0]-.2)
        else: w.pulse=maxf(0,w.pulse-.2)
    var heal=3*lv[14] if w.crimson or has(14,5) else 0
    if has(14,1): heal+=1
    if has(14,3) and w.hp<w.max_hp*.5: heal+=3
    w.hp=mini(w.max_hp,w.hp+heal)
    var reduction=.3*lv[14] if not w.crimson or has(14,5) else 0.0
    w.pulse=maxf(0,w.pulse-reduction-.15*int(has(14,2)))

func paint(w):
    if w.mode=="siege":
        if shield:
            w.draw_arc(w.combat.HUB,99,-PI,0,52,Color("7fffee"),2)
        for i in 4:
            if not lv[i+9]:
                continue
            var p=MOUNTS[i]
            var d=aim[i]
            var tint=Color(TINT[i])
            w.draw_line(p,Vector2(324,p.y),Color("252239"),4)
            w.rect(p.x-7,p.y-5,14,12,"181832")
            w.rect(p.x-5,p.y-3,10,8,"675161")
            w.draw_line(p,p+d*12,Color("17182c"),7)
            w.draw_line(p,p+d*12,tint,3)
            w.draw_circle(p,3,tint)
        if locked!=null:
            w.draw_line(MOUNTS[1],locked.pos,Color("8466ff66"),5)
            w.draw_line(MOUNTS[1],locked.pos,Color("d5caff"),1)
        for fx in effects:
            var tint=Color(TINT[fx[1]])
            w.draw_line(MOUNTS[fx[1]],fx[0],tint,2)
            w.draw_circle(fx[0],fx[2]*36,tint)
        for r in missiles:
            w.draw_line(r.pos-r.dir*22,r.pos,Color("ff632b88"),4)
            w.draw_line(r.pos-r.dir*14,r.pos,Color("ffe383"),2)
            w.draw_line(r.pos-r.dir*7,r.pos,Color("fff3d4"),5)
            w.draw_circle(r.pos,3,Color("ff6c49"))
        return
    if lv[5]:
        for y in range(6,46):
            if w.rock.has(Vector2i(13,y)):
                break
            for x in [314,333]:
                w.rect(x,y*24,2,23,"529490")
                w.rect(x,y*24+5,2,4,"abffdb")
        for s in lift:
            w.draw_circle(s.pos,7,Color("84f9db"))
            w.draw_circle(s.pos,4,Color({1:"ffaf5c",4:"67deff",5:"ff63a1"}[s.kind]))
    if portal!=null:
        w.draw_arc(portal,14,0,TAU,16,Color("94aaff"),3)
        w.draw_arc(portal,10,w.elapsed,w.elapsed+PI,12,Color("fff9bf"),2)

func hud(w):
    var hints=PackedStringArray()
    if w.mode=="mine":
        if scans: hints.append("F 探针%d"%scans)
        if bombs: hints.append("B 爆破")
        if lv[4]: hints.append("T 传送"+(str(ceili(cooling)) if cooling>0 else ""))
        if lv[8] and w.docked(): hints.append("转{gold} %ds"%ceili(conversion) if conversion>0 else "C 水换{gold}")
        if fruit>0: hints.append("果实 %ds"%ceili(fruit))
        if w.docked(): hints.append("G 配件 %d"%cores)
    elif w.mode=="siege":
        if shield: hints.append("护盾 %d"%shield)
        if rockets: hints.append("R 火箭 %d"%rockets)
        if glow>0 and bonus>0: hints.append("增伤 %d%%"%roundi(bonus*100))
    if hints.size():
        var line=w.mineral_names("   ".join(hints))
        var width=w.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
        var y=97 if width>290 and w.mode=="mine" else 66
        w.rect(619-width-12,y,width+12,21,"101322db")
        w.words(613-width,y+15,line,12)

func draw(w):
    tree.draw(w,self)
