extends RefCounted
# Each row is a pair of paths (1 → 3, 2 → 4), then a shared mastery.
const PATHS=[
["复合镀层","护盾容量增加 35 点","破盾放电","破盾时对附近敌人造成 12 点伤害","回充线圈","每击杀一名敌人恢复 2 点护盾","雷暴","放电半径从 160 提至 240，并眩晕 1 秒","备用屏障","每波首次破盾后立即补充 45 点护盾"],
["缓释雾","每波前 12 秒，敌人行动减慢 20%","腐蚀雾","每波前 12 秒，敌人每秒损失 1 点生命","浓雾","减速效果提升至 35%","酸雨","腐蚀伤害翻倍","长效弥散","雾气延长至 22 秒，采集时间额外增加 10%"],
["轻盈果","果实生效时飞行速度额外增加 30","硬壳果","每波获得 25 点护盾","坚齿","果实生效时钻力再提高 25%","荆棘","硬壳破裂时对周围敌人造成 20 点伤害","四季生长","果实覆盖整个采集期，硬壳再增加 25 点"],
["扩频","扫描半径增加 3 格","备用电池","每轮额外扫描 1 次","深井回声","向下额外探测 6 格深的矿脉","双电芯","每轮再增加 1 次扫描","矿脉透视","扫描时额外揭示全层的水和稀有金属"],
["快速折跃","传送冷却缩短 30%","货运舱","基础传送门也能带货，带货冷却减少 15%","瞬返","从塔底出发的冷却再减半","维修驳船","每次带货回塔修复 5 点耐久","回声锚","传回地下时自动探测附近 8 格矿物"],
["扩容","同时运送量增加 2 件","磁轨","提升速度增加 40%","并行吊舱","同时运送量再增加 3 件","侧向牵引","吸取距离增至 36，无法穿墙","自修复轨道","每件送达的矿物修复 3 点耐久"],
["聚能","爆炸半径增加 0.6 格","弹药袋","每轮多携带 1 枚炸弹","超压","爆炸半径再增加 0.7 格","震波勘探","爆破后标记附近 10 格矿物","连环爆破","每轮再增加 1 枚炸弹"],
["热交换","凝水速率增加 25%","伴生矿","每次凝水同时获得 1 {gold}","双重滤膜","每次凝水额外获得 1 水","冷却液","每次凝水修复穹顶 15 点耐久","深层集水","身处第 24 行及更深处时凝水速率翻倍"],
["热催化","转换耗时减少 25%","精炼","每次额外产出 2 {gold}","快循环","转换耗时降至原来的 50%","余热回收","每次转换完成修复 20 点耐久","再结晶","每两次转换完成返还 1 水"],
["扩充弹匣","每轮连射增加 1 发","重弹","每发伤害增加 2","快速装填","连射后的等待时间缩短至 1.1 秒","碎片弹","每发对周围 35 范围敌人造成 2 点伤害","弹幕","每轮再增加 2 发，射击间隔减半"],
["聚焦","持续压制时间增加 1 秒","灼烧","压制时每秒造成 3 点伤害","短路","激光冷却缩短 35%","电弧","同时压制目标周围 45 范围的敌人","熔穿","灼烧伤害提高至每秒 9 点"],
["远距雷达","拦截距离扩大至 270","回流","每次拦截修复 4 点耐久","加速充能","拦截冷却缩短 35%","反向引爆","拦截时对周围 65 范围敌人造成 10 点伤害","交叉火力","一次最多拦截两枚弹丸"],
["穿甲弹头","直击伤害增加 25 点","备弹架","每波增加 1 枚火箭","高爆","对目标周围 65 范围其他敌人造成 20 点伤害","助推器","火箭飞行速度提升 50%","震撼弹头","命中时眩晕周围 90 范围敌人 2 秒"],
["高频","触发共振所需钻击次数减少 1","重锤","共振伤害提高 50%","斜向波","同时冲击四个对角格","纵深波","额外冲击正下方第二格","回声定位","每次共振标记附近 5 格矿物"],
["温灯","每次击杀额外修复 1 点耐久","冷焰","每次击杀额外缩短震荡冷却 0.15 秒","余温","耐久低于一半时温灯再修复 3 点","引燃","击杀使自动炮冷却减 0.2 秒，未安装则加速震荡","双生火","同时触发猩红与腐化两种基础效果"],
["长明","激光增伤延长 3 秒","聚光","提前迎战每秒增伤从 5% 提至 7%","续燃","增伤期间击杀可延长 0.4 秒，单波最多 5 秒","过载","增伤上限提升至 150%","常亮","即使没有提前迎战也至少获得 30% 增伤"]
]
const BASE=["每波补满护盾，容量 40 / 70 / 100 / 140","采集时间增加 25 / 32 / 40 / 50%","果实强化移动与钻力，覆盖采集期的 30% 至 95%","F 探矿 9 → 13 格，每轮 1 → 2 次","T 往返塔底，冷却 6 → 3 秒，改良后可带货","竖井运矿 3 → 6 件，改良后速度翻倍","B 爆破一次，半径 2.7 → 4 格","每 1.8 → 1.2 个采集周期产出 1 水","塔底 C 消耗 1 水，0.8 周期后获得 3 → 5 {gold}","自动连射 3 发，每发伤害 4 → 8","压制单体 3 秒，冷却 4 → 2 秒","自动拦截弹丸，冷却 5 → 2.5 秒","R 追踪强敌，伤害 50，每波 1 → 2 枚","每钻击 5 → 3 次，冲击相邻四格","击杀修复 3 → 6 耐久（猩红）或减少震荡冷却（腐化）","空格提前迎战，每秒增伤 5%，持续 4 → 8 秒"]
var node=0
var bits=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
func has(i,n):
    return (bits[i] & (1<<n))!=0

func limit(i):
    return 4 if i<3 else 2

func gate(a,i,n):
    var other=a.conflict(i)
    if other>=0: return a.TYPES[a.category(i)]+"已选 · "+a.NAMES[other]
    if n==0:
        return "基础已满级" if a.lv[i]>=limit(i) else ""
    if has(i,n): return "已装配"
    if not a.lv[i]: return "先安装配件"
    if n in [3,4] and not has(i,n-2): return "需要 "+PATHS[i][2*n-6]
    if n==5:
        if a.lv[i]<limit(i): return "需要基础满级"
        if not has(i,3) or not has(i,4): return "需要两条路线完成"
    return ""

const GOLD_COST=[0,3,3,5,5,8]
func cost(a,i,n):
    if n: return [GOLD_COST[n],int(n>=3)]
    if not a.lv[i] or a.lv[i]>=limit(i): return [0,0]
    return [a.cost(i),a.lv[i]+1 if i<3 else 1]

func buy(w,a):
    var i=a.id(a.cursor)
    var reason=gate(a,i,node)
    if reason:
        w.tell(reason)
        return
    if node==0:
        a.install(w)
        return
    var materials=cost(a,i,node)
    var gold=materials[0]
    var water=materials[1]
    if w.charge<gold or w.water<water:
        w.tell("资源不足")
        return
    w.charge-=gold
    w.water-=water
    var old=w.prep_span()
    bits[i]|=1<<node
    if i==1: w.clock+=w.prep_span()-old
    if i==2 and node==5: a.fruit=maxf(a.fruit,w.clock)
    if i==3 and node in [2,4]: a.scans+=1
    if i==6 and node in [2,5]: a.bombs+=1
    w.sound.fx("TechUpgrade")
    w.radio.upgraded=true
    w.tell(PATHS[i][2*node-2]+" 已生效")


const POS=[Vector2(267,132),Vector2(357,103),Vector2(357,161),Vector2(447,103),Vector2(447,161),Vector2(537,132)]
const BUY=Rect2(490,269,123,31)
const BACK=Rect2(526,317,99,26)
# Keep cursor IDs stable for callers while grouping the visible rows.
const ORDER=[0,1,4,11,7,8,10,2,3,5,6,9,12,13]
const FIRST=[0,1,4,7,9,11]
const TINT=["ffc87a","79dec9","ff9791","8bbaff","a6dda1","cbb0ff"]
func slot(j):
    var pos=ORDER.find(j)
    var headers=int(pos>=1)+int(pos>=4) if pos<7 else int(pos>=9)+int(pos>=11)
    return Rect2(15+int(pos/7)*117,72+pos%7*28+headers*18,113,26)

func choice(a,g):
    return "三选一" if a.GROUPS[g].size()==3 else "二选一"

const CANCEL=Rect2(130,226,182,33)
const CONFIRM=Rect2(328,226,182,33)
var pending=-1

func request_buy(w,a):
    var id=a.id(a.cursor)
    if node==0 and not a.lv[id] and a.cores>0 and a.conflict(id)<0:
        pending=id
        return
    buy(w,a)

func confirm_input(w,a,e):
    var k=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
    var p=e.position if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT else Vector2(-1,-1)
    if k in [KEY_ESCAPE,KEY_G] or CANCEL.has_point(p):
        pending=-1
    elif k in [KEY_ENTER,KEY_KP_ENTER] or CONFIRM.has_point(p):
        var id=pending
        pending=-1
        if node==0 and id==a.id(a.cursor) and not a.lv[id]: buy(w,a)

func confirm_panel(w,a):
    var u=w.ui
    var g=a.category(pending)
    w.rect(0,0,640,360,"05091ae2")
    u.panel(w,109,77,422,200,"111c30","5c6981")
    w.rect(129,77,105,3,TINT[g])
    u.label(w,130,108,a.TYPES[g]+"配件  ·  "+choice(a,g),18,TINT[g])
    u.label(w,354,107,"本局不可更换",13,u.RED,154)
    for n in a.GROUPS[g].size():
        var id=a.GROUPS[g][n]
        var x=130+n*130+(65 if a.GROUPS[g].size()==2 else 0)
        var chosen=id==pending
        u.panel(w,x,122,120,68,"18343c" if chosen else "261f31",u.BLUE if chosen else "704453")
        icon(w,a,id,x+48,126)
        u.label(w,x,166,a.NAMES[id],13,"f9eada",120)
        u.label(w,x,183,"即将安装" if chosen else "将锁定",11,u.BLUE if chosen else u.RED,120)
    u.label(w,130,212,"消耗 1 枚核心。已安装的配件仍可升级两条分支。",13,u.DIM,380)
    u.button(w,130,226,182,33,"Esc   重新选择")
    u.button(w,328,226,182,33,"Enter   确认安装",true)

func guide(w,a,i):
    if not a.lv[i]:
        return "↑ ↓ 选配件    回车预览本局锁定名单    G 返回" if a.conflict(i)<0 else "↑ ↓ 切到已安装的配件，再按 ← → 查看升级。"
    if not w.radio.enabled or w.day!=1 or w.radio.upgraded:
        return "↑ ↓ 选配件    ← → 选节点    回车升级    两条分支均可学习"
    if node==0:
        return "按 → 选分支，用 3 块{gold}升级。基础改良需要{gold}和水。"
    var reason=gate(a,i,node)
    if reason: return reason+"。按 ← → 查看其他节点。"
    var price=cost(a,i,node)
    if price[0]>w.charge: return "还差 %d 块{gold}。按 G 返回矿井，运回塔底再升级。"%(price[0]-w.charge)
    if price[1]>w.water: return "还差 %d 份水。按 G 返回矿井采集。"%(price[1]-w.water)
    return "回车升级「"+PATHS[i][2*node-2]+"」。两条分支都能升，无需二选一。"

const EXCHANGE=Rect2(215,15,150,28)
const ORES=["{gold} × 6","{metal} × 4","水 × 2"]
var trading=false
var mineral=1

func exchange(w,a):
    if a.cores<=0:
        w.tell("核心不足")
        return
    a.cores-=1
    w.credit(6*int(mineral==0),2*int(mineral==2),4*int(mineral==1))
    w.sound.fx("TechUpgrade")
    w.tell("已兑换   "+ORES[mineral])
    trading=false

func trade_input(w,a,e):
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
        for k in 3:
            if Rect2(150+116*k,164,108,35).has_point(e.position): mineral=k
        if Rect2(330,216,160,31).has_point(e.position): exchange(w,a)
        if Rect2(150,216,160,31).has_point(e.position): trading=false
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_G,KEY_ESCAPE,KEY_X: trading=false
            KEY_LEFT,KEY_RIGHT: mineral=posmod(mineral+(1 if e.keycode==KEY_RIGHT else -1),3)
            KEY_ENTER,KEY_KP_ENTER: exchange(w,a)

func trade_panel(w,a):
    var u=w.ui
    w.rect(0,0,640,360,"040914cf")
    u.panel(w,134,94,372,170,"15243b","69859e")
    u.label(w,150,122,"核心兑换",17,u.GOLD)
    u.label(w,370,121,"持有核心 × %d"%a.cores,13,u.BLUE,120)
    u.label(w,150,148,"消耗 1 枚核心，任选一项。兑换后无法撤销。",13,u.DIM)
    for k in 3:
        u.button(w,150+116*k,164,108,35,ORES[k],mineral==k)
    u.button(w,150,216,160,31,"Esc   取消")
    u.button(w,330,216,160,31,"Enter   确认兑换" if a.cores else "核心不足",a.cores>0)

func input(w,a,e):
    if pending>=0:
        confirm_input(w,a,e)
        return
    if trading:
        trade_input(w,a,e)
        return
    if (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_X) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and EXCHANGE.has_point(e.position)):
        trading=true
        w.notice_time=0
        return
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
        w.notice_time=0
        for j in 14:
            if slot(j).has_point(e.position):
                a.cursor=j
                node=0
                return
        for n in 6:
            if Rect2(POS[n],Vector2(76,34)).has_point(e.position):
                node=n
                return
        if BUY.has_point(e.position): request_buy(w,a)
        if BACK.has_point(e.position): a.panel=false
    if not e is InputEventKey or not e.pressed or e.echo: return
    w.notice_time=0
    match e.keycode:
        KEY_G,KEY_ESCAPE: a.panel=false
        KEY_DOWN,KEY_UP:
            a.cursor=ORDER[posmod(ORDER.find(a.cursor)+(1 if e.keycode==KEY_DOWN else -1),14)]
            node=0
        KEY_LEFT,KEY_RIGHT: node=posmod(node+(1 if e.keycode==KEY_RIGHT else -1),6)
        KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: request_buy(w,a)

func icon(w,a,i,x,y):
    if i<13:
        w.draw_texture_rect(a.icons[i],Rect2(x,y,24,24),false)
    else:
        var c=Color(["ffb553","fe718c","79f9e5"][i-13])
        w.draw_arc(Vector2(x+12,y+12),9,0,TAU,i-9,c,2)
        w.draw_circle(Vector2(x+12,y+12),3,c)

func draw(w,a):
    var u=w.ui
    var i=a.id(a.cursor)
    var mouse=w.get_local_mouse_position()
    var group=a.category(i)
    var other=a.conflict(i)
    var pick=i if other<0 else other
    var hint=a.TYPES[group]+" · "+choice(a,group)
    hint+=("    已选 "+a.NAMES[pick]+"，本局锁定 " if a.lv[pick] else "    安装后本局锁定 ")+a.options(group,pick)
    w.rect(0,0,640,360,"080f1e")
    u.panel(w,8,8,624,42,"15243b","374b66")
    w.rect(17,18,3,22,u.GOLD)
    u.label(w,30,36,"配件工坊",19)
    u.label(w,131,34,"核心 × %d"%a.cores,14,u.BLUE)
    u.button(w,215,15,150,28,"X   核心兑换")
    u.resources(w,386,18)
    for g in 6:
        var at=slot(ORDER[FIRST[g]]).position
        w.rect(at.x,at.y-14,3,10,TINT[g])
        u.label(w,at.x+8,at.y-5,a.TYPES[g],12,TINT[g])
        u.label(w,at.x+64,at.y-5,choice(a,g),11,TINT[g],48)
    for j in 14:
        var b=slot(j)
        var x=b.position.x
        var y=b.position.y
        var k=a.id(j)
        var active=j==a.cursor
        var excluded=a.conflict(k)>=0
        var color=u.GOLD if active else (u.BLUE if a.lv[k] else "455671")
        u.panel(w,x,y,113,26,"473528" if active else ("223750" if b.has_point(mouse) else "142039"),color if active or b.has_point(mouse) else "273a54")
        w.rect(x+1,y+4,2,18,color)
        icon(w,a,k,x+5,y+1)
        u.label(w,x+33,y+16,a.NAMES[k],13,u.GOLD if active else ("ecf8ff" if a.lv[k] else u.DIM))
        if excluded:
            w.rect(x+5,y+1,24,24,"101827ba")
            w.rect(x+12,y+12,10,8,u.RED)
            w.draw_arc(Vector2(x+17,y+12),3.5,PI,TAU,10,Color(u.RED),1.5)
            w.rect(x+16,y+14,2,3,"421f30")
            w.rect(x+34,y+20,66,2,"80404c")
            continue
        for l in limit(k):
            w.rect(x+34+l*8,y+20,6,3,color if l<a.lv[k] else "354563")
        for n in range(1,6):
            w.rect(x+73+n*6,y+20,4,3,u.BLUE if has(k,n) else "304159")
    u.panel(w,254,58,371,248,"101c30","354965")
    for x in range(262,620,10):
        for y in range(96,205,10): w.rect(x,y,1,1,"283953")
    icon(w,a,i,265,64)
    u.label(w,295,83,a.NAMES[i],16)
    u.label(w,394,82,"Lv. %d / %d"%[a.lv[i],limit(i)],13,u.BLUE)
    u.label(w,482,82,a.TYPES[group]+"  ·  %d / 5"%count_nodes(i),13,u.GOLD,130)
    w.rect(266,92,347,1,"304159")
    for pair in [[0,1],[0,2],[1,3],[2,4],[3,5],[4,5]]:
        var start=POS[pair[0]]+Vector2(76,17)
        var end=POS[pair[1]]+Vector2(0,17)
        var color=u.BLUE if has(i,pair[1]) else ("967746" if gate(a,i,pair[1])=="" else "43526b")
        w.rect(start.x,start.y,8,2,color)
        w.rect(start.x+6,minf(start.y,end.y),2,absf(start.y-end.y)+2,color)
        w.rect(start.x+6,end.y,8,2,color)
    for n in 6:
        var x=POS[n].x
        var y=POS[n].y
        var owned=has(i,n) if n else a.lv[i]>0
        var blocked=gate(a,i,n)!="" and not owned
        var selected=n==node
        var hot=Rect2(POS[n],Vector2(76,34)).has_point(mouse)
        var color=u.GOLD if selected or hot else (u.BLUE if owned else ("455470" if blocked else "92b1dd"))
        u.panel(w,x,y,76,34,"493526" if selected else ("174044" if owned else ("142035" if blocked else "243755")),color)
        u.label(w,x,y+21,PATHS[i][2*n-2] if n else ("基础改良" if owned else "安装"),13,color if not blocked or selected else "8998b2",76)
        if owned: w.rect(x+29,y+29,18,2,u.BLUE)
        if selected: w.rect(x+18,y,40,2,u.GOLD)
    w.rect(256,205,367,99,"192940")
    var reason=gate(a,i,node)
    var done=has(i,node) if node else a.lv[i]==limit(i)
    var action="安装" if node==0 and not a.lv[i] else "升级"
    u.label(w,268,228,PATHS[i][2*node-2] if node else a.KEYS[i]+"  ·  用法",14,u.GOLD)
    if node==0 and other<0:
        var spec=BASE[i]
        var sz=12
        while sz>9 and w.font.get_string_size(w.mineral_names(spec),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>240: sz-=1
        u.label(w,374,227,spec,sz,u.BLUE,240)
    else:
        u.label(w,405,227,reason if reason else ["基础","路线 A · I","路线 B · I","路线 A · II","路线 B · II","终阶"][node],12,u.RED if reason and not done else u.BLUE,208)
    var desc=PATHS[i][2*node-1] if node else a.HOW[i]
    var text_size=13
    while text_size>10 and w.font.get_string_size(w.mineral_names(desc),HORIZONTAL_ALIGNMENT_LEFT,-1,text_size).x>345: text_size-=1
    u.label(w,268,252,desc,text_size,"e3edf9")
    w.rect(267,260,346,1,"354862")
    if other>=0:
        u.label(w,268,289,"本局无法更换",13,u.RED)
    elif not done:
        u.label(w,268,289,"消耗",12,u.DIM)
        if node==0 and not a.lv[i]:
            u.label(w,311,290,"核心 × 1",14,u.RED if a.cores<1 else u.BLUE)
            if a.cores<1: reason="核心不足"
        else:
            var amounts=cost(a,i,node)
            for k in 2:
                if not amounts[k]: continue
                var x=310+k*94
                var shortfall=amounts[k]>[w.charge,w.water][k]
                if shortfall and not reason: reason="材料不足"
                w.draw_texture_rect(w.ore.icons[[1,4][k]],Rect2(x,277,14,13),false)
                u.label(w,x+18,290,["{gold}","水"][k]+" ×"+str(amounts[k]),13,u.RED if shortfall else u.BLUE)
    else: u.label(w,268,290,"效果已启用",13,u.BLUE)
    if other>=0: u.button(w,490,269,123,31,"同类互斥")
    elif reason: u.button(w,490,269,123,31,"已完成" if done else (reason if reason.ends_with("不足") else "未解锁"))
    else:
        u.panel(w,490,269,123,31,"ffe2a6" if BUY.has_point(mouse) else "efb863","ffdd94")
        u.label(w,490,290,action+"    Enter",14,"241c26",123)
    u.label(w,16,324,hint,13,TINT[group])
    u.label(w,16,345,w.notice if w.notice_time>0 else guide(w,a,i),13,u.GOLD if w.notice_time>0 else "dce9f2")
    u.button(w,526,317,99,26,"G   返回")
    if trading: trade_panel(w,a)
    if pending>=0: confirm_panel(w,a)

func count_nodes(i):
    var count=0
    for n in range(1,6): count+=int(has(i,n))
    return count


