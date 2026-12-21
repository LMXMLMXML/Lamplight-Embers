extends RefCounted
const DPS=[15,30,55,110,210]
const TRACK=[.6,.38,.24,.15,.05]
const WARM=[0,.1,.25,.4,.55]
const STUN=[.5,.6,.7,.9,1.2]
const DRILL=[2,7,18,46,102]
const SPEED=[56,74,94,116,140]
const DRAG=[5.7,2.15,.9,.42,.17]
const NAMES=["激光强度","{metal}修复","钻头强度","牵引能力","炮台转速","辅助瞄准","光束偏转","弹幕拦截","喷气背包","塔体加固","近战装甲","弹道装甲","耐久监测","装甲基座"]
const PRICES=[[6,12,20,32],[0],[4,8,14,22],[4,8,12,20],[6,10,20],[4],[16],[24],[4,8,12,18],[5,10],[2,6],[2,6],[1],[2]]
const TABS=["激光炮","采矿装备","穹顶防护"]
const TIPS=[
    "按住左键连射。高级炮需预热，松开左键能更快转向。",
    "需先解锁耐久监测。消耗 1 {metal}修补受损穹顶，可重复。",
    "钻头强度越高，硬岩需要的钻击次数越少。",
    "牵引升级减轻每件货物的减速，按 E 抓取，Q 逐件卸货。",
    "炮口转向更快。先瞄准再开火，左右切换更轻松。",
    "停火时自动显示瞄准线，用鼠标让线穿过目标。",
    "需辅助瞄准。瞄准略偏时，光束自动向目标修正。",
    "激光强度升级两次后可解锁。用左键击碎来袭弹丸。",
    "背包提高基础飞行速度。重载返程慢时配合牵引升级。",
    "先完成一次修复，再加固穹顶。提高耐久上限并补足增量。",
    "装甲基座解锁后可升级，自动减轻近身攻击伤害。",
    "装甲基座解锁后可升级，自动减轻弹丸伤害。",
    "解锁耐久条及修复功能。受损后选下一行，用{metal}修补。",
    "安装基座增加耐久，解锁近战装甲和弹道装甲。"]
const ROWS=[[0,4,5,6,7],[2,8,3],[12,1,9,13,10,11]]
const REQ={1:[12,1],6:[4,1],7:[0,2],9:[1,1],10:[13,1],11:[13,1]}
var lv=[0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var tab=0
var row=0

func turn_rate():
    return [.2,.3,.45,.65][lv[4]]-[0,0,0,.02,.06][lv[0]]

func cost(i):
    return [PRICES[i][mini(lv[i],PRICES[i].size()-1)],(2+lv[i] if i in [10,11] else 0),int(i==1)]

func locked(i):
    return REQ.has(i) and lv[REQ[i][0]]<REQ[i][1]

func buy(w,i):
    if locked(i):
        w.tell("需要先解锁 "+NAMES[REQ[i][0]]+" "+str(REQ[i][1]))
        return
    if i!=1 and lv[i]>=PRICES[i].size():
        w.tell("已满级")
        return
    if i==1 and w.hp>=w.max_hp:
        w.tell("穹顶耐久已满")
        return
    var price=cost(i)
    if w.charge<price[0] or w.water<price[1] or w.cobalt<price[2]:
        w.tell("资源不足，返回矿区采集")
        return
    w.charge-=price[0]
    w.water-=price[1]
    w.cobalt-=price[2]
    lv[i]+=1
    match i:
        0: w.power+=1
        1: w.hp=mini(w.max_hp,w.hp+120+int(w.max_hp*.1))
        2: w.drill+=1
        3: w.tug+=1
        9,13:
            var bonus=300 if i==9 else 100
            w.max_hp+=bonus
            w.hp+=bonus
    w.sound.fx("TechUpgrade")
    w.radio.bought=true
    w.tell(NAMES[i]+" 已生效")

func description(i):
    var n=mini(lv[i]+1,PRICES[i].size())
    match i:
        0:return "伤害 %d/秒   开火转速 %d%%   预热 %.2f秒"%[DPS[n],roundi(TRACK[n]*100),WARM[n]]
        1:return "恢复 120 + 最大耐久的 10%"
        2:return "单次破岩强度 %d"%DRILL[n]
        3:return "每件货物减速 %.2f"%DRAG[n]
        4:return "每秒沿轨道移动 +%d%%"%[10,15,20][n-1]
        5:return "停火时显示瞄准线"
        6:return "启用辅助射线，修正小角度偏差"
        7:return "激光可击毁来袭弹丸"
        8:return "飞行速度 %d"%SPEED[n]
        9:return "最大耐久 +300，同时修复 300"
        10,11:return "对应伤害降低至原来的 %d%%"%(100-15*n)
        12:return "显示耐久条，解锁{metal}修复"
        _:return "最大耐久 +100，开放装甲分支"

func input(w,e):
    if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
        var p=e.position
        if Rect2(32,57,576,30).has_point(p):
            tab=int((p.x-32)/192)
            row=0
        elif Rect2(32,96,265,ROWS[tab].size()*34).has_point(p):
            row=int((p.y-96)/34)
        elif Rect2(324,258,272,35).has_point(p): buy(w,ROWS[tab][row])
        elif Rect2(519,307,88,28).has_point(p): w.shop=false
        return
    if not e is InputEventKey or not e.pressed or e.echo: return
    match e.keycode:
        KEY_LEFT,KEY_RIGHT:
            tab=posmod(tab+(1 if e.keycode==KEY_RIGHT else -1),3)
            row=0
        KEY_UP,KEY_DOWN:row=posmod(row+(1 if e.keycode==KEY_DOWN else -1),ROWS[tab].size())
        KEY_ENTER,KEY_SPACE:buy(w,ROWS[tab][row])
        KEY_ESCAPE,KEY_TAB:w.shop=false
        _:
            var index=e.keycode-KEY_1
            if index>=0 and index<ROWS[tab].size(): row=index

func state(w,i):
    if locked(i): return "需 "+NAMES[REQ[i][0]]+" "+str(REQ[i][1])+" 级"
    if i==1 and w.hp>=w.max_hp: return "耐久已满"
    if i!=1 and lv[i]>=PRICES[i].size(): return "已满级"
    var missing=PackedStringArray()
    for j in 3:
        var gap=cost(i)[j]-[w.charge,w.water,w.cobalt][j]
        if gap>0: missing.append(["{gold}","水","{metal}"][j]+" "+str(gap))
    return "还缺 "+"  ".join(missing) if missing.size() else ""

func compare(w,i):
    var a=lv[i]
    var b=mini(a+1,PRICES[i].size())
    match i:
        0:return "每秒伤害    %d  →  %d"%[DPS[a],DPS[b]]
        1:return "耐久    %d  →  %d"%[w.hp,mini(w.max_hp,w.hp+120+int(w.max_hp*.1))]
        2:return "破岩强度    %d  →  %d"%[DRILL[a],DRILL[b]]
        3:return "减速系数    %.2f  →  %.2f"%[DRAG[a],DRAG[b]]
        4:return "轨道转速    %d%%  →  %d%%"%[roundi(turn_rate()*100),roundi(turn_rate()*100)+[10,15,20][a]]
        8:return "飞行速度    %d  →  %d"%[SPEED[a],SPEED[b]]
        9,13:return "耐久上限    %d  →  %d"%[w.max_hp,w.max_hp+(300 if i==9 else 100)]
        10,11:return "伤害减免    %d%%  →  %d%%"%[15*a,15*b]
    return "未安装  →  已安装"

func draw(w):
    var u=w.ui
    w.rect(0,0,640,360,"080d1ef0")
    u.panel(w,19,12,602,336,"10192b","42516a")
    w.rect(31,12,99,3,u.GOLD)
    u.label(w,32,44,"哨站工坊",20)
    u.label(w,165,42,"耐久   %d / %d"%[w.hp,w.max_hp],14,u.BLUE)
    u.resources(w,373,24)
    for j in 3: u.button(w,32+j*192,57,189,30,TABS[j],tab==j)
    for j in ROWS[tab].size():
        var id=ROWS[tab][j]
        var y=96+j*34
        var st=state(w,id)
        var hover=Rect2(32,y,265,31).has_point(w.get_local_mouse_position())
        u.panel(w,32,y,265,31,"423427" if row==j else ("273852" if hover else "1c283f"),u.GOLD if row==j or hover else "31435b")
        w.rect(33,y+4,2,23,u.GOLD if row==j else "445875")
        u.label(w,44,y+21,str(j+1),13,u.DIM)
        u.label(w,66,y+21,NAMES[id],14,u.GOLD if row==j else "e3edf9")
        if id==1: u.label(w,157,y+20,"复用",12,u.DIM)
        else:
            for k in PRICES[id].size(): w.rect(149+k*14,y+13,11,6,u.BLUE if lv[id]>k else ("b88948" if k==lv[id] and row==j and not st else "0b1326"))
        var tag="可购买" if st=="" else ("未解锁" if locked(id) else ("不足" if st.begins_with("还缺") else "已满"))
        u.label(w,218,y+20,tag,12,u.BLUE if st=="" else (u.RED if tag=="不足" else u.DIM),69)
    var i=ROWS[tab][row]
    var status=state(w,i)
    var full=status in ["已满级","耐久已满"]
    u.panel(w,309,96,298,203,"172239","35475e")
    u.label(w,325,122,NAMES[i],17,u.GOLD)
    u.label(w,503,121,"可重复" if i==1 else "Lv. %d / %d"%[lv[i],PRICES[i].size()],13,u.DIM)
    if full:
        u.label(w,325,162,status,18,u.BLUE)
    else:
        var parts=compare(w,i).split("  →  ")
        var pair=parts[0].split("    ")
        w.rect(324,134,272,39,"0e192c")
        if pair.size()==2: u.label(w,332,158,pair[0],13,u.DIM)
        u.label(w,400,160,pair[-1],16,"eee7d7",74)
        u.label(w,475,159,"→",17,u.GOLD)
        u.label(w,500,161,parts[1],20,u.BLUE,90)
    u.label(w,325,193,description(i),12,u.DIM)
    w.rect(325,203,268,1,"42516a")
    if not full:
        u.label(w,325,224,"消耗",13,u.DIM)
        var dx=372
        for j in 3:
            var n=cost(i)[j]
            if n:
                w.draw_texture_rect(w.ore.icons[[1,4,5][j]],Rect2(dx,212,14,13),false)
                u.label(w,dx+20,224,["{gold}","水","{metal}"][j]+" ×"+str(n),13)
                dx+=96
        u.label(w,325,246,status if status else "材料齐全",12,u.RED if status else u.BLUE)
    if status:
        u.button(w,324,258,272,35,"已完成" if full else "暂不可用")
    else:
        var hot=Rect2(324,258,272,35).has_point(w.get_local_mouse_position())
        u.panel(w,324,258,272,35,"ffe6ac" if hot else "efb863","ffe09b")
        u.label(w,324,281,("确认修复" if i==1 else "确认升级")+"     Enter",14,"20182a",272)
    var tip=w.radio.shop_tip(w)
    if w.radio.first(w) and tab!=2 and not w.radio.bought and w.charge>=4:
        var box=Rect2(224,57,189,30) if tab!=1 else (Rect2(32,96,265,31) if row else Rect2(324,258,272,35))
        w.draw_rect(box.grow(2),Color(u.BLUE),false,2)
    if tip and w.notice_time<=0:
        u.label(w,33,327,tip,13,u.BLUE)
    else:
        u.label(w,33,327,w.notice if w.notice_time>0 else "← → 分类     ↑ ↓ 或数字键选择     回车或点击确认购买",13)
    u.button(w,519,307,88,28,"Tab  返回")
