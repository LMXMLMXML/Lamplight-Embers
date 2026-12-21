extends RefCounted
const SAVE="user://interface.cfg"
const GOLD="ffd38a"
const BLUE="7de1d1"
const DIM="a5b6cf"
const RED="ff887c"
var arena=preload("res://arena.gd").new()
var page=""
var row=0
var from_pause=false
const DEFAULTS=[false,true,true,15,false,70,65,75,6,false,true,true,false]
const TABS=[[0,1,2,3,10,4,11],[6,5,7],[8,12,9]]
const HEADINGS=["画面与操作","声音","漫画阅读"]
const OPTIONS=["全屏显示","底部按键提示","详细敌情","返程预警","减少粒子","洞穴音乐","背景音乐","游戏音效","自动翻页","减弱漫画闪光","井下导航","切出时暂停","放大对白"]
const EXPLAIN=["使用整个屏幕显示，保留画面比例。","在底部显示当前可用的快捷键。","显示敌群组成和下一批敌人的方向。","在敌袭倒计时结束前提醒你回到塔底。","减少碎屑、流萤和矿井浮尘。","单独调整进入特殊洞穴时的音乐。","主菜单、采矿、战斗和剧情的配乐音量。","包括钻探、武器、环境和按键声。","关闭后，由你决定翻页和重新启程的时机。","降低雷光和苏醒时的亮度变化。","显示小地图和通往塔底的路线。","离开游戏窗口时暂停本局。","加大主句和旁白字号，保留完整画面。"]
var prefs=DEFAULTS.duplicate()
var tab=0
var dragging=-1
var settings_error=false
var survey=preload("res://survey.gd").new()
var persistent=false

func setup(active):
    persistent=active
    var config=ConfigFile.new()
    if active and config.load(SAVE)==OK:
        for i in prefs.size():
            var value=config.get_value("display",str(i),prefs[i])
            if typeof(value)!=typeof(prefs[i]): continue
            if i==3 and value not in [5,10,15,20]: continue
            if i==8 and value not in [0,4,6,9]: continue
            prefs[i]=clampi(value,0,100) if i in [5,6,7] else value
        if prefs[0]: fullscreen()

func fullscreen():
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if prefs[0] else DisplayServer.WINDOW_MODE_WINDOWED)

func persist():
    if not persistent: return
    var config=ConfigFile.new()
    for j in prefs.size(): config.set_value("display",str(j),prefs[j])
    settings_error=config.save(SAVE)!=OK

func change(i,step):
    if i in [5,6,7]:
        prefs[i]=clampi(prefs[i]+5*step,0,100)
    elif i in [3,8]:
        var steps=[5,10,15,20] if i==3 else [0,4,6,9]
        prefs[i]=steps[posmod(steps.find(prefs[i])+step,steps.size())]
    else:
        prefs[i]=not prefs[i]
    if i==0: fullscreen()
    persist()

func label(w,x,y,t,size=13,c="ffedca",width=0):
    t=w.mineral_names(t)
    if width:
        x+=round((width-w.font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)*.5)
    w.draw_string(w.font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))

func button(w,x,y,b,h,t,selected=false):
    var hover=Rect2(x,y,b,h).has_point(w.get_local_mouse_position())
    panel(w,x,y,b,h,"24454e" if selected else ("273851" if hover else "19243b"),BLUE if selected else (GOLD if hover else "303e57"))
    if selected: w.rect(x+5,y+int(h/2)-3,3,6,GOLD)
    label(w,x,y+int(h/2)+5,t,13,"ffffff" if selected or hover else DIM,b)

func resources(w,x,y):
    for i in 3:
        var dx=x+79*i
        var c=["ff9686" if w.crimson else "b7afff","73ceff","c4d8f8"][i]
        w.rect(dx,y,76,22,"1a263c")
        w.rect(dx,y+4,1,14,c)
        w.draw_texture_rect(w.ore.icons[[1,4,5][i]],Rect2(dx+3,y+3,16,15),false)
        label(w,dx+20,y+15,["{gold}","水","{metal}"][i],11,c)
        label(w,dx+42,y+16,str([w.charge,w.water,w.cobalt][i]),14,"fffafb",34)

func open(w,p):
    if dragging>=0: persist()
    dragging=-1
    tab=0
    from_pause=page=="pause"
    page=p
    row=0
    w.frozen=p!=""
    w.queue_redraw()

func back(w):
    open(w,"pause" if from_pause else "")

func spacing():
    return 25 if page=="settings" else 35

func choices():
    match page:
        "pause":return ["继续游戏","游戏设置","操作说明","重新开始"]
        "settings":return TABS[tab]
        "restart":return ["取消","重新开始"]
    return []

func activate(w,step=1):
    match page:
        "pause":open(w,["","settings","help","restart"][row])
        "settings":
            var id=TABS[tab][row]
            change(id,step)
            w.sound.fx("Slider" if tab==1 else "Toggle",-14)
        "restart":
            if row==1: w.get_tree().reload_current_scene()
            else: back(w)

func input(w,e):
    var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    var p=e.position if click else Vector2(-1,-1)
    if w.radio.available and page in ["","help"] and (key==KEY_F3 or (page=="" and w.mode=="intro" and w.radio.SWITCH.has_point(p))):
        w.radio.set_enabled(not w.radio.enabled)
        w.sound.fx("Toggle",-14)
        if w.mode!="intro": w.tell("实战引导已开启" if w.radio.enabled else "实战引导已关闭    F3 重新开启")
        return true
    if page=="help" and w.radio.available:
        if key in [KEY_ESCAPE,KEY_F1,KEY_F2] or Rect2(451,285,136,32).has_point(p): back(w)
        elif key in [KEY_LEFT,KEY_RIGHT]: tab=posmod(tab+(-1 if key==KEY_LEFT else 1),w.radio.BOOK.size())
        elif Rect2(51,78,540,31).has_point(p): tab=int((p.x-51)/90)
        elif Rect2(51,285,185,32).has_point(p): w.radio.set_enabled(not w.radio.enabled)
        return true
    if page=="arena":
        arena.handle(w,key,p)
        return true
    if page=="album":
        if key in [KEY_R,KEY_ESCAPE] or Rect2(461,280,134,32).has_point(p):
            back(w)
            return true
        if key in [KEY_LEFT,KEY_RIGHT]:
            row=posmod(row+(-1 if key==KEY_LEFT else 1),3)
        var choose=key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
        for i in 3:
            if Rect2(48+185*i,91,174,166).has_point(p) or key==KEY_1+i:
                row=i
                choose=true
        if choose and (w.story.chapters & (1<<row)):
            var first=row*w.story.LENGTH
            open(w,"")
            w.story.replay=true
            w.story.book_art.autoplay=0
            w.story.begin(w,first)
        return true
    if page=="map":
        if key in [KEY_ESCAPE,KEY_N] or (click and Rect2(466,294,132,36).has_point(p)):
            back(w)
        elif w.mode=="mine" and (key==KEY_V or Rect2(327,297,127,32).has_point(p)):
            back(w)
            w.vault.book=true
        elif click: survey.mark(w,p)
        return true
    if page=="settings": return settings_input(w,e,key,p,click)
    if page!="":
        var count=choices().size()
        if key in [KEY_ESCAPE,KEY_F1,KEY_F2] or Rect2(174,284,292,30).has_point(p):
            back(w)
        elif count:
            if key in [KEY_UP,KEY_DOWN]:
                row=posmod(row+(1 if key==KEY_DOWN else -1),count)
            elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
                activate(w)
            elif Rect2(174,94,292,spacing()*count).has_point(p) and int(p.y-94)%spacing()<spacing()-1:
                row=int((p.y-94)/spacing())
                activate(w,-1 if p.x<320 else 1)
        return true
    if (w.mode=="mine" or w.returning()) and (key==KEY_N or (prefs[10] and survey.box(w).has_point(p) and not w.docked())):
        open(w,"map")
        return true
    if w.mode=="mine" and Rect2(462,38,95,23).has_point(p):
        w.vault.book=true
        return true
    if w.mode in ["intro","mine","siege"]:
        if key in [KEY_F1,KEY_F2]:
            open(w,"help" if key==KEY_F1 else "settings")
            return true
        if key==KEY_ESCAPE:
            open(w,"settings" if w.mode=="intro" else "pause")
            return true
    if w.mode=="intro":
        if key==KEY_F4 or arena.OPEN.has_point(p):
            open(w,"arena")
            return true
        if key==KEY_R or Rect2(516,14,106,29).has_point(p):
            open(w,"album")
            return true
        if key in [KEY_LEFT,KEY_RIGHT]:
            w.gear.primary=posmod(w.gear.primary+(1 if key==KEY_RIGHT else -1),3)
            return true
        if Rect2(30,141,306,55).has_point(p):
            w.gear.primary=int((p.x-30)/102)
            return true
        var action=KEY_SPACE if key==KEY_ENTER else 0
        if Rect2(30,250,302,40).has_point(p): action=KEY_SPACE
        if Rect2(30,304,306,30).has_point(p): action=[KEY_C,KEY_F1,KEY_F2][mini(2,int((p.x-30)/102))]
        if action:
            var event=InputEventKey.new()
            event.keycode=action
            event.pressed=true
            w._input(event)
            return true
    return false

func drag(x):
    prefs[dragging]=roundi(clampf((x-369)/133.0,0,1)*100)

func settings_input(w,e,key,p,click):
    if dragging>=0:
        if e is InputEventMouseMotion:
            drag(e.position.x)
            return true
        if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
            drag(e.position.x)
            persist()
            dragging=-1
            w.sound.fx("Slider",-14)
            return true
    if key in [KEY_ESCAPE,KEY_F1,KEY_F2] or Rect2(57,291,118,33).has_point(p):
        back(w)
    elif key in [KEY_TAB,KEY_PAGEUP,KEY_PAGEDOWN]:
        tab=posmod(tab+(-1 if key==KEY_PAGEUP or e.shift_pressed else 1),3)
        row=0
    elif key in [KEY_UP,KEY_DOWN]:
        row=posmod(row+(1 if key==KEY_DOWN else -1),TABS[tab].size())
    elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_LEFT,KEY_RIGHT]:
        activate(w,-1 if key==KEY_LEFT else 1)
    elif click:
        for i in 3:
            if Rect2(57,94+i*38,118,32).has_point(p):
                tab=i
                row=0
                return true
        if Rect2(57,237,118,30).has_point(p):
            var was_full=prefs[0]
            for id in TABS[tab]: prefs[id]=DEFAULTS[id]
            if was_full!=prefs[0]: fullscreen()
            persist()
        elif Rect2(193,94,387,spacing()*TABS[tab].size()).has_point(p):
            row=floori((p.y-94)/spacing())
            if tab==1 and p.x>=360 and p.x<=512:
                dragging=TABS[tab][row]
                drag(p.x)
            else:
                activate(w,-1 if p.x<355 or (p.x>=410 and p.x<494) else 1)
    return true

func settings(w):
    var mouse=w.get_local_mouse_position()
    panel(w,40,24,560,313,"101a2c","52627b")
    w.rect(58,24,55,3,GOLD)
    label(w,58,61,"游戏设置",22)
    label(w,204,59,"Tab  切换分组      ↑ ↓  选择      ← →  调节",13,DIM)
    label(w,497,59,"本局生效" if settings_error or not persistent else "自动保存",12,RED if settings_error else BLUE,80)
    w.rect(58,76,524,1,"37445b")
    for i in 3: button(w,57,94+i*38,118,32,HEADINGS[i],tab==i)
    button(w,57,237,118,30,"恢复本组默认")
    button(w,57,291,118,33,"Esc   返回")
    var ids=TABS[tab]
    for j in ids.size():
        var y=94+j*spacing()
        var i=ids[j]
        var active=row==j
        var hot=Rect2(193,y,387,25).has_point(mouse)
        var c=GOLD if active else ("f7ebdb" if hot else "ced9e8")
        w.rect(193,y,387,24,"29384d" if active else ("213147" if hot else "162338"))
        if active: w.rect(193,y+4,3,16,GOLD)
        label(w,207,y+17,OPTIONS[i],13,c)
        if tab==1:
            w.rect(369,y+11,133,3,"48556d")
            var width=roundi(133*prefs[i]*.01)
            w.rect(369,y+11,width,3,BLUE)
            w.rect(367+width,y+6,5,13,"fff0cd")
            label(w,514,y+17,"%d%%"%prefs[i],13,c,57)
        elif i in [3,8]:
            label(w,408,y+17,"‹",16,BLUE,26)
            label(w,433,y+17,"%d 秒"%prefs[i] if prefs[i] else "手动",13,c,112)
            label(w,544,y+17,"›",16,BLUE,26)
        else:
            label(w,482,y+17,"开启" if prefs[i] else "关闭",12,BLUE if prefs[i] else DIM)
            w.rect(522,y+6,37,13,"448681" if prefs[i] else "44516a")
            w.rect(542 if prefs[i] else 524,y+8,15,9,"b2ffed" if prefs[i] else "afbac9")
    if tab==1:
        for i in 51:
            var high=roundi((6+13*abs(sin(i*.54)+cos(i*.113)))*prefs[ids[row]]*.01)
            w.rect(208+i*7,221-high,3,1+high*2,"40787f")
        label(w,193,265,"拖动滑块调节音量，方向键每次调节 5%",12,DIM,387)
    elif tab==2:
        w.rect(193,183,387,85,"261f30")
        w.rect(205,198,2,50,"f1abbe")
        label(w,218,217,"「听得见吗？听见就敲两下。」",18 if prefs[12] else 16,"ffe9db")
        label(w,218,242,"沙沙声里，有人长长地松了一口气。",16 if prefs[12] else 13,"e7b5c5")
    w.rect(193,283,387,1,"37445b")
    label(w,196,309,EXPLAIN[ids[row]],13,"c7d6de")

func album(w):
    var f=w.story.book_art
    w.rect(0,0,640,360,"050916d8")
    panel(w,28,30,584,300,"111422","5a5268")
    label(w,49,69,"漫画回顾",21,"ffeddc")
    label(w,203,68,"←  →   选章       回车   阅读",13,DIM)
    for i in 3:
        var x=48+185*i
        var access=w.story.chapters & (1<<i)
        var active=row==i
        var c=f.ACCENT[i] if access else "8691a8"
        var hot=Rect2(x,91,174,166).has_point(w.get_local_mouse_position())
        panel(w,x,91,174,166,"272331" if active else "191e30",c if hot or active else "38384d")
        if access:
            var art=[19,22,27][i]
            w.draw_texture_rect_region(f.texture(art),Rect2(x+6,97,162,91),f.region(art))
        else:
            w.rect(x+6,97,162,91,"0b1120")
            for j in 42:
                w.rect(x+11+posmod(j*43,150),104+posmod(j*j+11*j,77),1,1,"605677")
            w.draw_arc(Vector2(x+87,141),19,0,TAU,5,Color("62536b"),1.4)
            label(w,x,147,"？",16,c,174)
        label(w,x+13,211,"0%d   /   %s"%[i+1,f.SECTION[i] if access else "未解锁"],12,c)
        label(w,x+13,242,f.CHAPTER[i] if access else "尚未抵达",19,"fff0dc" if access else DIM)
        if access: label(w,x+114,241,"10 页",12,c)
    label(w,50,301,"随剧情解锁。回顾不会开始新的一局。",13,DIM)
    button(w,461,280,134,32,"Esc   返回")

func menu(w):
    if page=="arena":
        arena.draw(w)
        return
    if page=="help" and w.radio.available:
        w.radio.manual(w)
        return
    if page=="album":
        album(w)
        return
    if page=="map":
        survey.draw(w)
        return
    if page=="settings":
        w.rect(0,0,640,360,"060b19c9")
        settings(w)
        return
    w.rect(0,0,640,360,"060b19c9")
    panel(w,152,35,336,290,"111b30","485971")
    w.rect(173,35,85,3,GOLD)
    label(w,174,69,{"help":"操作说明","pause":"已暂停","restart":"放弃本局？"}[page],21)
    label(w,355,68,w.world_name+"  /  第 %d 天"%w.day,13,GOLD)
    if page=="help":
        var tips=[["WASD","飞行，顶住岩层持续钻探"],["按住 E  /  Q","牵引矿物  /  卸货"],["Tab  /  G  /  V","塔底工坊  /  配件  /  洞穴图鉴"],["空格","塔底迎战，交战时释放震荡波"],["左键  /  右键","持续射击  /  蓄力后松开发射"],["J  /  F1  /  F2","怪物图鉴  /  操作  /  设置"],["N  /  Esc","矿井地图  /  暂停或返回"]]
        if w.practice_index>=0: tips[0]=["← →  /  Tab  /  R","换怪  /  轮换模式  /  重试"]
        for i in tips.size():
            label(w,175,105+i*26,tips[i][0],13,BLUE)
            label(w,278,105+i*26,tips[i][1],12)
    for i in choices().size():
        button(w,174,94+i*spacing(),292,spacing()-1,choices()[i],row==i)
    if page=="restart": label(w,174,201,"当前进度将丢失，重新随机生成世界。",14,RED,292)
    if page=="pause": label(w,174,262,"守灯人   "+w.hero.title,14,GOLD,292)
    button(w,174,284,292,30,"Esc   返回      ↑ ↓   选择      回车   确认" if page!="help" else "Esc   返回")

var horizon=preload("res://horizon.gd").new()

func panel(w,x,y,b,h,fill,edge):
    w.rect(x+3,y,b-6,h,edge)
    w.rect(x,y+3,b,h-6,edge)
    w.rect(x+2,y+2,b-4,h-4,fill)
    w.rect(x+1,y+4,b-2,h-8,fill)

func intro(w):
    var t=Time.get_ticks_msec()*.001
    horizon.draw(w,t)
    button(w,382,14,125,29,"F4   哨站演练")
    button(w,516,14,106,29,"R   漫画回顾")
    if w.radio.available:
        button(w,381,246,241,32,"F3    首日实战引导     "+("开启" if w.radio.enabled else "关闭"),w.radio.enabled)
    var accent="ff9483" if w.crimson else "d2acff"
    var mouse=w.get_local_mouse_position()
    w.rect(31,25,23,1,GOLD)
    label(w,61,29,"L A M P L I G H T    /    余 烬",11,GOLD)
    w.rect(227,25,42,1,"815d52")
    label(w,279,29,"v1.0.0",11,GOLD)
    for i in 4:
        var x=27+i*59
        label(w,x+1.5,88,"灯火哨站"[i],48,"813c3c")
        label(w,x,85,"灯火哨站"[i],48,"ffecc5")
    w.rect(31,101,299,1,"5c4951")
    label(w,31,126,"起始配件   ·   本局三选一",14)
    label(w,241,126,"←   →   切换",12,DIM,90)
    for i in 3:
        var x=30+i*102
        var active=w.gear.primary==i
        var hover=Rect2(x,141,98,55).has_point(mouse)
        panel(w,x,141,98,55,"3e2f3b" if active else "14192c",GOLD if active else (BLUE if hover else "3c3d5b"))
        if active:
            w.rect(x+5,193,88,2,GOLD)
            w.draw_circle(Vector2(x+20,168),15,Color("f2b36215"))
        w.draw_texture_rect(w.gear.icons[i],Rect2(x+5,153,30,30),false)
        label(w,x+37,162,"已选" if active else "0"+str(i+1),11,GOLD if active else DIM)
        label(w,x+37,182,w.gear.NAMES[i],14,"fff2cc" if active else DIM)
    label(w,31,217,["每波补满护盾，优先吸收伤害","延缓敌人抵达，延长采集时间","采集初期提升飞行速度和钻力"][w.gear.primary],13)
    label(w,31,236,["护盾容量    40  /  70  /  100  /  140","采集延长    25%  /  32%  /  40%  /  50%","持续比例    30%  →  95%"][w.gear.primary],12,BLUE)
    var hot=Rect2(30,250,302,40).has_point(mouse)
    panel(w,30,250,302,40,"ffe5a2" if hot else "f6be6b","fff1bc")
    label(w,48,276,"启   程",17,"201c30")
    label(w,225,275,"空格    ›  ›",14,"443040")
    for i in 3:
        var x=30+i*102
        var hover=Rect2(x,304,102,30).has_point(mouse)
        label(w,x,324,["C   角色","F1   操作","F2   设置"][i],14,GOLD if hover else DIM)
    panel(w,381,287,241,57,"151629","604558")
    w.hero.avatar(w,Vector2(406,315),.92,1)
    label(w,430,309,w.hero.title,14,GOLD)
    label(w,546,309,w.world_name+"世界",12,accent)
    label(w,430,331,"猩红心脏  ·  修复塔身" if w.crimson else "腐化晶核  ·  加快震荡波充能",12,accent)

func incoming(w,entry):
    var kind=entry[1]
    if w.wave_index==5 and entry[6]=="sin": return w.story.SINS[w.day-1]+" · "+w.story.TITLES[w.day-1]
    if kind=="wing": kind="crimera" if w.crimson else "devourer"
    var side="左侧" if entry[2]<0 else "右侧"
    if entry.size()>4 and entry[4]>1:
        return side+(" 重型群" if entry[6]=="bigtick" else " 虫群")+" ×%d"%(entry[4]-entry[5])
    return side+"  "+w.combat.Roster.TYPES[kind][0].split(" · ")[-1]

func banner(w,t,urgent=false):
    var color=RED if urgent else BLUE
    var fill="361d2af7" if urgent else "0c1428f5"
    var text=w.mineral_names(t)
    var size=13
    while size>10 and w.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>522: size-=1
    var width=clampi(ceili(w.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)+54,258,580)
    var left=floori((640-width)*.5)
    panel(w,left,295,width,28,fill,"9f5258" if urgent else "3d5266")
    for side in [-1,1]:
        var edge=320+side*(width*.5-12)
        if urgent:
            for j in 2:
                var x=edge-side*(j*5+sin(w.elapsed*6)*1.6)
                w.draw_polyline(PackedVector2Array([Vector2(x,304),Vector2(x-4*side,309),Vector2(x,314)]),Color(color),1.4)
        else:
            w.draw_arc(Vector2(edge,309),3,0,TAU,5,Color(color),1)
    label(w,0,314,t,size,"fff0cf",640)

func trip(w):
    survey.refresh(w)
    if survey.route.size()>=2: return "矿道 %d 格"%(survey.route.size()-1)
    return "直线 %d 格"%ceili(w.pilot.distance_to(w.BASE)/w.CELL)

func forecast(w):
    w.rect(9,38,210,61,"0e1428f0")
    w.rect(9,38,2,61,GOLD)
    var night=w.wave_index==5
    label(w,18,54,"夜袭预报" if night else "敌情预报",13,GOLD)
    label(w,91,54,"强度  %d"%roundi(w.balance.target),12,"ebddc4",122)
    for i in 3:
        var x=18+i*67
        var c=[BLUE,"ffd399",RED][i]
        label(w,x,74,["小小怪","小怪","精英"][i],11,DIM)
        label(w,x+38,74,"×%d"%w.balance.predicted[i],12,c)
    label(w,18,92,"先锋    "+incoming(w,w.balance.preview[0]),12,"d9e0ed")

func danger_icon(w,x,y,low):
    var color=Color(RED if low else BLUE)
    w.draw_arc(Vector2(x,y),7,PI,TAU,18,color,1.7)
    w.rect(x-8,y,16,2,color)
    w.rect(x-1,y-4,2,5,color)

func status(w):
    var lesson=w.radio.course(w)
    var mine=w.mode=="mine"
    var practice=w.practice_index>=0
    var waiting=mine and w.waiting_for_miner()
    var warn=mine and not waiting and w.clock<=prefs[3]
    var color=RED if warn or w.returning() else (BLUE if mine else GOLD)
    w.rect(0,0,640,32,"0b1223")
    w.rect(0,30,640,2,"293343")
    if practice:
        label(w,10,21,"演练 %02d / %02d    %s    %s    %d 秒"%[w.practice_index+1,w.practice_keys().size(),w.practice_name(),"自动轮换" if w.practice_auto else "单只练习",maxi(0,ceili(w.clock))])
    else:
        var tone="ff9b93" if w.crimson else "d6beff"
        w.rect(0,0,3,30,tone)
        label(w,10,18,w.world_name,12,tone)
        label(w,43,18,"第%d天   %d/5波"%[w.day,w.wave_index],12,"eff1fd")
        for x0 in [126,206,540]: w.rect(x0,6,1,18,"2f3d51")
        for i in 5:
            w.rect(9+i*23,24,20,2,(GOLD if i==4 else BLUE) if i<w.wave_index else "394560")
        var phase="采集" if mine else ("夜战" if w.is_night() else "守塔")
        if w.returning(): phase="返程"
        var timer="待启" if waiting else ("%02ds"%ceili(w.clock) if w.clock>0 else "清场")
        if not mine and not w.returning() and w.swarm.any(func(m):return m.has("sin")): timer="决战"
        if warn or w.returning(): w.rect(127,0,79,30,"481f31")
        label(w,127,20,phase+" "+timer,13,color,79)
        resources(w,303,4)
        if mine or w.returning():
            label(w,540,20,"牵引 %d   钻 Lv.%d"%[w.train.size(),w.drill],11,DIM,100)
        else:
            label(w,540,20,"激光炮  Lv.%d"%w.power,12,DIM,100)
    if practice and w.swarm.size() and w.swarm[0].get("role","")=="brain":
        label(w,350,20,w.combat.Roster.Brain.hint(w.swarm[0]),12,GOLD,182)
    elif practice and w.swarm.size() and w.swarm[0].has("role"):
        var actor=w.swarm[0]
        var skill=w.combat.Roster.Moves.BOOK[actor.kind][0]
        if actor.has("move"): skill=actor.move[0]
        if actor.role=="tide" and actor.cycle%2: skill="三重气泡"
        if actor.role=="bite" and not actor.spit: skill="伏击撕咬"
        var stage={"approach":"接近","warn":"预警","attack":"攻击","recover":"回撤"}.get(actor.phase,"")
        label(w,350,20,skill+"   ·   "+stage,12,RED if actor.phase=="warn" else GOLD,182)
    var x=535 if practice else 208
    danger_icon(w,x+12,18,w.hp<w.max_hp*.3)
    label(w,x+22,20,"耐久 %d"%maxi(0,w.hp),12,RED if w.hp<w.max_hp*.3 else "fff0cf",70)
    if w.tech.lv[12]:
        w.rect(x+5,24,80,3,"493043")
        w.rect(x+5,24,80*clampf(float(w.hp)/w.max_hp,0,1),3,BLUE)
    var span=w.practice_span() if practice else (w.prep_span() if mine else w.battle_span())
    w.rect(0,30,640*clampf(w.clock/span,0,1),2,color)
    if mine:
        if w.docked():
            w.balance.prepare(w)
            if prefs[2]: forecast(w)
        if warn and not w.docked() and prefs[2]:
            w.balance.prepare(w)
            w.rect(158,65,171,23,"111b30ef")
            label(w,166,81,"先锋  "+incoming(w,w.balance.preview[0]),12,GOLD)
        if warn:
            banner(w,"%d 秒后敌袭     "%ceili(w.clock)+("已到塔底   ·   空格提前迎战" if w.docked() else "手动返回塔底   ·   "+trip(w)),true)
        elif not lesson.is_empty(): w.radio.paint(w,lesson)
        elif w.notice_time>0: banner(w,w.notice)
        elif waiting: banner(w,"她敲了两下话筒。向下钻探，送回{gold}或挖开 8 格后开始倒计时")
    elif not practice:
        if not lesson.is_empty(): w.radio.paint(w,lesson)
        elif w.waves_cleared==0 and not w.returning() and w.battle_span()-w.clock<4.8:
            banner(w,"「鼠标瞄准，按住左键。它们贴上来时，按空格震开。」")
        if w.returning():
            var remaining=ceili(w.combat.lead-(w.battle_span()-w.clock))
            var alarm="%d 秒后接敌"%remaining if remaining>0 else "穹顶交战中"
            banner(w,alarm+"   ·   手动返回塔底   "+trip(w),true)
        if prefs[2] and w.combat.plan.size():
            var next=w.combat.plan[0]
            if w.wave_index==5 and next[6]=="sin" and w.combat.plan.size()>1:
                next=w.combat.plan[1]
            var delay=ceili(w.clock-next[0])
            var left=next[2]<0
            var start=9 if left else 454
            var tint=RED if delay<=3 else GOLD
            panel(w,start,38,177,24,"161d31","473442")
            label(w,start,55,("%ds"%delay if delay>0 else "待命")+"   "+incoming(w,next),12,tint,177)
            for i in 5:
                var dx=start+(5+i if left else 171-i)
                w.rect(dx,49-i,2,2,tint)
                w.rect(dx,49+i,2,2,tint)
        if w.balance.debt>0: label(w,12,108,"迎战延迟   下轮采集 −%ds"%ceili(w.balance.debt),12,RED)
    if mine or w.returning():
        survey.mini(w)
    if prefs[1]: footer(w)

func footer(w):
    var tips=[]
    if w.mode=="mine":
        tips=["WASD 钻探","E 牵引","Q 卸货"]
        if w.docked(): tips.append_array(["Tab 工坊","G 配件","空格迎战"])
        else: tips.append_array(["V 图鉴","N 地图","F1 操作"])
    elif w.returning():
        tips=["WASD 回塔","Q 卸货","N 地图"]
        if w.vault.mirror: tips.append("M 魔镜")
        if w.gear.lv[4]: tips.append("T 传送")
    else:
        var c=w.combat
        var hint="右键蓄力"
        if c.recharge>0: hint="穿透 %.1fs"%c.recharge
        elif c.focus>=.99: hint="松开右键发射"
        elif c.focus>0: hint="蓄力 %d%%"%int(100*c.focus)
        tips=["左键扫射",hint,"空格震荡" if w.pulse<=0 else "震荡 %ds"%ceili(w.pulse)]
        if w.practice_index>=0:
            tips.append_array(["← → 换怪","Tab 模式","R 重试"])
            if w.get_tree().has_meta("arena_mode"): tips.append("F4 返回")
        else: tips.append("J 图鉴")
    tips.append("Esc 暂停")
    w.rect(0,330,640,30,"0a1223ef")
    w.rect(0,330,640,1,"344358")
    var step=630.0/tips.size()
    for i in tips.size():
        var x=5+round(step*i)
        var tip=tips[i]
        if tip.begins_with("空格"): tip=tip.replace("空格","空格 ")
        if tip=="松开右键发射": tip="松右键 发射"
        if tip.begins_with("左键扫射"): tip="左键 扫射"
        if tip.begins_with("右键蓄力"): tip="右键 蓄力"
        var pair=tip.rsplit(" ",true,1)
        if pair.size()<2 or pair[0] in ["震荡","穿透","蓄力"]:
            label(w,x,350,tip,12,GOLD,step)
            continue
        var kw=w.font.get_string_size(pair[0],HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+10
        var tw=w.font.get_string_size(pair[1],HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
        var sx=x+round((step-kw-tw-6)*.5)
        panel(w,sx,336,kw,18,"223149","43526a")
        label(w,sx,350,pair[0],12,BLUE,kw)
        label(w,sx+kw+6,350,pair[1],12,"e3e3e6")
