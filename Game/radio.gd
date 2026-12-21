extends RefCounted

# Only normal play uses the radio. Replays and practice never write its preference.
const SAVE="user://radio.cfg"
const SWITCH=Rect2(381,246,241,32)
var enabled=false
var available=false
var initial=0
var bought=false
var hit=false
var charged=false
var repelled=false
var lesson_time=0.0
var fight_time=0.0
var step=-1
var opened={}
var topic=""
var until=0.0
var goal=Vector2.ZERO
var last_hint=""
var flash=0.0
var result=[]
var result_left=0.0
var upgraded=false

func feedback(w,index,count):
    if index==0 or not enabled: return
    var name_id="穿透" if index==1 else "震荡"
    if count:
        result=[name_id,"命中 ×%d"%count, "贯穿成功！同一直线上的敌人都会受伤。" if index==1 else "震到了！冷却结束后可以再用。"]
    else:
        result=[name_id,"未命中","等冷却结束，瞄准线穿过目标再松手。" if index==1 else "太远了。等敌人靠近穹顶，再按空格。"]
    result_left=1.6

func setup(w):
    available=true
    initial=w.rock.size()
    var cfg=ConfigFile.new()
    enabled=cfg.load(SAVE)!=OK or cfg.get_value("radio","enabled",true)

func set_enabled(value):
    enabled=value
    var cfg=ConfigFile.new()
    cfg.set_value("radio","enabled",value)
    cfg.save(SAVE)

func first(w):
    return enabled and w.waves_cleared==0 and w.mode=="mine"

func hold(w):
    # Keep practice local to the first shaft. Starting a fight is always allowed.
    return first(w) and not bought and not upgraded and w.clock>0 and initial-w.rock.size()<8 and w.balance.gathered[0]<=4

func tick(w,dt):
    if not enabled: return
    if w.day>1:
        if step>=0:
            step=-1
            set_enabled(false)
        return
    if step!=w.waves_cleared:
        step=w.waves_cleared
        lesson_time=0.0
        topic=""
        until=0
    if w.ui.page=="map": opened["map"]=true
    if w.story.book: opened["journal"]=true
    if w.gear.panel:
        opened["gear"]=true
        if topic=="upgrade": topic=""
    if w.vault.book: opened["vault"]=true
    if w.frozen or w.gear.panel or w.vault.book or w.shop: return
    flash=maxf(0,flash-dt)
    if w.mode=="siege":
        if not w.returning(): fight_time+=dt
        result_left=maxf(0,result_left-dt)
        return
    lesson_time+=dt
    if w.docked() and not upgraded and (bought or step>0) and w.charge>=3 and not opened.has("upgrade") and w.clock>maxi(10,w.ui.prefs[3]):
        offer(w,"upgrade")
    if w.elapsed<until or w.notice_time>0 or w.clock<=maxi(10,w.ui.prefs[3]): return
    topic=""
    if step==0: return
    if w.cobalt and not opened.has("repair") and w.hp<w.max_hp and w.docked():
        offer(w,"repair")
    elif w.layer_index>0:
        offer(w,"deep")

func offer(w,kind):
    if opened.has(kind): return
    opened[kind]=true
    topic=kind
    until=w.elapsed+9

func course(w):
    goal=Vector2.ZERO
    if not enabled or w.day>1 or w.returning(): return []
    if w.mode=="siege":
        if w.wave_index!=1: return []
        if result_left>0: return result
        if w.combat.focus>=.99:
            if w.combat.lined_up(w): return ["穿透","松开右键","已对准！现在松开，光束会穿过敌人。"]
            return ["穿透","继续按住","线还没碰到敌人。保持蓄力，移动鼠标瞄准。"]
        var near=false
        var closest=INF
        for enemy in w.swarm:
            if enemy.hide or enemy.health<=0 or enemy.kind=="bolt": continue
            var dist=enemy.pos.distance_to(w.combat.HUB)
            if dist<closest:
                closest=dist
                goal=enemy.pos
        near=closest<w.combat.R+85
        if near and not repelled and w.pulse<=0:
            return ["震荡","空格","它贴上来了！现在震开，再补一束激光。"]
        if not hit:
            if closest==INF: return ["瞄准","鼠标","看两侧的来袭箭头。先转炮口，开火时转得慢。"]
            return ["扫射","按住左键","先对准标记，按住扫射。转不过去就松开左键。"]
        goal=Vector2.ZERO
        if not charged and w.combat.recharge<=0:
            return ["穿透","按住右键","蓄满蓝圈，瞄准线穿过敌人再松开。"]
        if not repelled and fight_time<22 and w.pulse<=0: return ["近防","空格","等敌人贴近再放震荡波，留意冷却。"]
        return []
    if w.mode!="mine" or (not w.waiting_for_miner() and w.clock<=maxi(10,w.ui.prefs[3])): return []
    if topic=="upgrade" and not upgraded and w.docked() and w.charge>=3:
        return ["配件升级","G","选已装配件，按 → 看第一条分支。花 3 块{gold}就能升级。"]
    if upgraded and w.notice_time>0: return []
    if first(w):
        if not w.docked() and w.pilot.y<135 and (w.charge>=4 or bought or absf(w.pilot.x-324)>15):
            goal=w.BASE
            return ["塔底","WASD","飞到光标里的塔脚，停稳后再操作。"]
        if bought or upgraded:
            if w.docked() and not upgraded and not opened.has("gear") and w.charge<3:
                return ["配件升级","G","再攒到 3 块{gold}就能升配件分支。也可以按空格迎战。"]
            if w.docked(): return ["迎战","空格","准备好了。现在能提前迎战，也可以趁倒计时继续采矿。"]
            if not opened.has("map"): return ["返程","N","看看回塔路线。听见警报要自己飞回塔底。"]
            return []
        var on_rope=0
        for s in w.train:
            if s.kind==1: on_rope+=1
        var total=w.charge+on_rope
        if w.charge>=4 and w.docked():
            return ["工坊","Tab / G","按 Tab 用 4 块{gold}升钻头，或按 G 用 3 块升配件分支。"]
        if total>=4 or (w.train.size()>0 and not hold(w)):
            goal=w.BASE
            if absf(w.pilot.x-324)>15: return ["交付","N","打开地图，沿浅绿路线带着矿石飞回塔底。"]
            return ["交付","W 上升","带回塔底就会自动入库。太重时按 Q 卸下一件。"]
        if not hold(w):
            if w.docked(): return ["整备","Tab","按需升级。空格可提前迎战，敌袭时记得回塔。"]
            return ["返程","N","离开练习区了。看地图上的浅绿路线，倒计时内回塔。"]
        var next=Vector2.ZERO
        for y in range(7,11):
            var cell=Vector2i(13,y)
            if w.rock.has(cell):
                next=Vector2(cell)*24+Vector2(12,12)
                break
        var best=INF
        for s in w.shards:
            if s.kind!=1: continue
            var d=s.pos.distance_to(w.pilot)
            if d<best:
                goal=s.pos
                best=d
        if best<INF and (best<40 or next==Vector2.ZERO or not on_rope):
            return ["牵引 %d/4"%total,"按住 E","靠近发光的碎矿，牵住再走。可以一次带好几块。"]
        goal=next if next!=Vector2.ZERO else w.BASE
        if absf(w.pilot.x-324)>15: return ["井口","A / D","对准塔心的竖井，地表其他地方钻不动。"]
        if total: return ["采矿 %d/4"%total,"S + E","继续向下钻，边挖边牵引。凑够四块{gold}再回来。"]
        return ["钻探","按住 S","听得到吗？沿光标往下钻。先挖四块{gold}，我等你。"]
    if w.notice_time>0: return []
    if w.wave_index==5 and lesson_time<15:
        return ["夜袭","Tab","第五波有大罪。先修塔，再看它蓄力，集中火力打断。"]
    match topic:
        "repair": return ["维修","Tab","穹顶防护里先买耐久监测，再用{metal}修复。"] if w.docked() else []
        "deep": return ["深层","V","每层有一处异界洞穴。绕到侧面进去，靠近按 E。"]
    if lesson_time<16:
        if w.wave_index==2 and not opened.has("map"): return ["导航","N","第一波守住了！打开地图，点亮过的矿道可以做标记。"]
        if w.wave_index==3 and not opened.has("vault"): return ["异界","V","查查洞穴记录。每层有两只补给箱，还有一处特殊洞穴。"]
        if w.wave_index==4 and not opened.has("journal"): return ["敌情","J","查查遇到的敌人。小家伙成群，精英要留穿透。"]
    return []

func paint(w,line):
    if line.is_empty(): return
    var u=w.ui
    var key=line[0]+line[1]
    if last_hint!=key:
        last_hint=key
        flash=.42
    var tint=u.GOLD if w.mode=="siege" else u.BLUE
    if goal!=Vector2.ZERO:
        var pos=(goal-Vector2(w.camera_x,w.camera_y)).round()
        if w.mode=="siege" and pos.y>=259:
            var x=clampf(pos.x,12,628)
            var y=clampf(pos.y-18+2*sin(w.elapsed*5),240,268)
            w.draw_polyline(PackedVector2Array([Vector2(x-6,y),Vector2(x,y+5),Vector2(x+6,y)]),Color(tint),2)
        elif Rect2(16,48,608,221).has_point(pos):
            var r=14+round(2*sin(w.elapsed*5))
            for x in [-1,1]:
                for y in [-1,1]:
                    var p=pos+Vector2(x,y)*r
                    w.draw_polyline(PackedVector2Array([p-Vector2(x*6,0),p,p-Vector2(0,y*6)]),Color(tint),1.6)
    if w.mode=="siege":
        u.panel(w,44,295,552,30,"0c1528f9","504050")
        u.label(w,56,315,"？？",12,"ffc2da")
        u.panel(w,92,300,81,20,"2e2933","725542")
        u.label(w,92,315,line[1],12,tint,81)
        u.label(w,183,315,line[2],13)
        return
    u.panel(w,39,281,562,45,"0c1528f9",tint if flash>0 else "394e66")
    for i in 5:
        var h=3+round(absf(sin(w.elapsed*4+i))*9)
        w.rect(53+i*3,296-h*.5,2,h,"eca6c4")
    u.label(w,76,299,"未知   /   "+line[0],12,"ffc2da")
    u.label(w,415,299,"F1  手册      F3  关闭引导",11,u.DIM,178)
    u.panel(w,178,286,85,17,"213347","385469")
    u.label(w,178,299,line[1],12,tint,85)
    u.label(w,53,319,line[2],13,"fff1d6")

func shop_tip(w):
    if not enabled: return ""
    if not first(w) or bought or w.tech.tab==2:
        var i=w.tech.ROWS[w.tech.tab][w.tech.row]
        return w.tech.TIPS[i]
    if w.charge<4: return "按 Tab 返回，带回 4 块{gold}就能升级钻头。"
    if w.tech.tab!=1: return "？？    用 ← → 切到「采矿装备」，也可以直接点击分类。"
    if w.tech.row!=0: return w.tech.TIPS[w.tech.ROWS[1][w.tech.row]]
    return "？？    按回车升级钻头。破岩强度会从 2 提升到 7。"

const BOOK=[
    ["启程",["七天","每天五波。白天采矿备战，第五波入夜，守住哨站。"],
    ["开局","护盾能挡伤害，驱逐器延长采集，果园在采集初期加速。"],
    ["首日升级","在塔底按 Tab 升钻头，按 G 改良配件。查看底部引导。"],
    ["采集待启","引导中首次升级或挖开八格后计时，空格也能直接开战。"],
    ["Esc  /  F2","暂停或返回  /  调音量、减弱闪光、设置自动翻页。"]],
    ["采矿",["W A S D","飞行。顶住岩层持续钻探，左上短条越多，岩石越硬。"],
    ["按住 E","靠近碎矿牵引。挂的越多飞得越慢，松开也不会掉。"],
    ["Q  卸货","每次卸下一件。回到塔心底部，挂着的矿自动入库。"],
    ["N  地图","浅绿线指向塔底。点击已探索的矿道做标记。"],
    ["返程","敌袭不会自动召回你。倒计时结束仍在地下也要飞回去。"]],
    ["工坊",["塔底 Tab","左右换分类，上下选项目，回车购买。再按 Tab 离开。"],
    ["采矿装备","钻头加快破岩，背包提高速度，牵引减轻负重减速。"],
    ["穹顶防护","解锁耐久监测，用 1 {metal}修塔。修过一次才能加固塔体。"],
    ["装甲基座","装上后可用{gold}和水升级近战、弹道装甲，自动减伤。"],
    ["激光炮","先点辅助瞄准再解锁偏转。强度升两级可学弹幕拦截。"]],
    ["配件",["塔底 G","上下选配件，左右选节点，回车确认。查看连线和前置。"],
    ["核心","挖开补给箱或守过夜晚获得。一枚核心可以装一件配件。"],
    ["取舍","每类只能装一件。安装前查看底部锁定名单，本局不可改选。"],
    ["兑换 X","在配件页用一枚核心换 6 {gold}、4 {metal}或 2 水。"],
    ["升级","起始配件已装好。用 3 块{gold}点亮首个分支，两条路线都能升。"]],
    ["洞穴",["四个地层","每层有两只补给箱和一处异界洞穴，位置随世界变化。"],
    ["封岩","洞顶与底部无法钻穿。沿外壁找左侧或右侧入口。"],
    ["靠近按 E","进洞后靠近发光物拾取，异界配件会自动生效。"],
    ["V  图鉴","查看已探索的洞穴和配件效果。没有进过的洞穴保持未知。"],
    ["地核","深处有两个遗物开关。全部激活，再去最深处找遗物。"]],
    ["防守",["鼠标左键","先瞄准再按住扫射，停火时炮口转得更快。"],
    ["鼠标右键","按住蓄力，蓝圈满了再松手，能打穿一排敌人。"],
    ["空格","塔底提前迎战。战斗中震开近敌，留意下方冷却时间。"],
    ["J  图鉴","左右翻阅遇到的敌人。对付虫群时别漏掉另一侧的飞怪。"],
    ["夜战","每位大罪有三个阶段。蓄力时连续命中，争取打断攻击。"]]
]

func manual(w):
    var u=w.ui
    var page=u.tab
    w.rect(0,0,640,360,"050916d9")
    u.panel(w,33,24,574,310,"0f192d","485970")
    w.rect(52,24,98,3,u.GOLD)
    u.label(w,52,60,"守灯人手册",20)
    u.label(w,415,58,"←  →   翻页       0%d  /  06"%(page+1),13,u.DIM)
    for i in BOOK.size():
        u.button(w,51+90*i,78,87,31,BOOK[i][0],page==i)
    for i in 5:
        var line=BOOK[page][i+1]
        var y=132+i*32
        u.label(w,56,y,line[0],13,u.BLUE)
        u.label(w,168,y,line[1],13)
        w.rect(54,y+10,530,1,"26344a")
    u.button(w,51,285,185,32,"F3  首日引导    "+("开启" if enabled else "关闭"),enabled)
    u.button(w,451,285,136,32,"Esc   返回")


