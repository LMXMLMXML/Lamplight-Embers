extends RefCounted
const HAIR=[1,2,4,5,7,10,13,14,17,20,22,25,28,30,35,40,44,51,55,60,75,84,90,100,112,123,139,150]
const LABEL=["发型","肤色","眼睛","上衣","衣袖","裤装","鞋子","头饰"]
const OPTIONS=[[],["自然","雀斑","脸颊彩绘"],["明亮","专注","眯眼"],["工装","背带裤","短斗篷"],["长袖","短袖","无袖"],["长裤","短裤"],["短靴","高帮靴"],["无","矿灯","护目镜","猫耳","花冠"]]
const SWATCH=["fff4dd","ffd1a4","df9568","a46248","6c3c35","412639","151729","455271","7c8eaa","c4d3ed","ff6661","ffad48","ffe871","94d967","4ed2b1","59c3f6","5f73f7","a77af1","ec81d3","ff9b9b"]
const SUGGEST=["星火","青禾","小满","余烬","阿灯","澄夜","绒雪","灯芯"]
var colors=[Color("c16b3f"),Color("ffc48a"),Color("53cee7"),Color("29b3b9"),Color("ffa954"),Color("566391"),Color("7c493a"),Color("ffd251")]
var styles=[0,0,0,0,1,0,0,1]
var body=[]
var hair=[]
var heart
var stage=""
var title="余烬"
var field=0
var chosen=0
var uppercase=true
var edit
var rng=RandomNumberGenerator.new()
var timer=0.0
var message=""
var facing=1
var dragging=-1
var has_save=false
var persist=false
const FILE="user://keeper_appearance.cfg"

func texture(path):
    return load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))

func setup(w,open):
    for i in 13: body.append(texture("res://art/keeper/Player_0_%d.png"%i))
    for i in HAIR: hair.append(texture("res://art/keeper/Player_Hair_%d.png"%i))
    heart=texture("res://art/vault/6.png")
    persist=open
    rng.randomize()
    edit=LineEdit.new()
    edit.position=Vector2(196,68)
    edit.size=Vector2(248,37)
    edit.max_length=10
    edit.alignment=HORIZONTAL_ALIGNMENT_CENTER
    edit.placeholder_text="输入名字"
    edit.add_theme_font_override("font",w.font)
    edit.add_theme_font_size_override("font_size",21)
    edit.add_theme_color_override("font_color",Color("fff5cb"))
    for k in ["normal","focus","read_only"]:
        edit.add_theme_stylebox_override(k,StyleBoxEmpty.new())
    w.add_child(edit)
    edit.hide()
    if not open: return
    load_design()
    if not has_save: name_screen("")

func load_design():
    var file=ConfigFile.new()
    if file.load(FILE)==OK:
        var saved=file.get_value("hero","title","")
        var parts=file.get_value("hero","styles",[])
        var dyes=file.get_value("hero","colors",[])
        if saved is String and saved.length() in range(1,11) and parts is Array and dyes is Array and parts.size()==8 and dyes.size()==8:
            title=saved
            has_save=true
            for i in 8:
                if parts[i] is int: styles[i]=posmod(parts[i],count(i))
                if dyes[i] is Color: colors[i]=dyes[i]

func name_screen(value):
    stage="name"
    chosen=0
    edit.text=value
    edit.show()
    edit.grab_focus()
    edit.caret_column=edit.text.length()
    message=""

func count(i):
    return HAIR.size() if i==0 else OPTIONS[i].size()

func finish(w):
    if persist:
        var file=ConfigFile.new()
        file.set_value("hero","title",title)
        file.set_value("hero","colors",colors)
        file.set_value("hero","styles",styles)
        if file.save(FILE)!=OK: w.tell("角色仅在本局生效，未能写入本地文件")
    has_save=true
    stage=""
    edit.hide()
    dragging=-1

func accept():
    var value=edit.text.strip_edges()
    if value.is_empty():
        message="请先输入名字，或选择随机。"
        return
    title=value
    edit.hide()
    stage="confirm"
    chosen=0

func letters():
    var abc="ABCDEFGHIJKLMNOPQRSTUVWXYZ" if uppercase else "abcdefghijklmnopqrstuvwxyz"
    return abc.split("")+PackedStringArray(["切换","删除","随机","确定"])

func choose(i):
    chosen=i
    message=""
    match i:
        26: uppercase=not uppercase
        27: edit.text=edit.text.left(maxi(0,edit.text.length()-1))
        28: edit.text=SUGGEST[rng.randi_range(0,SUGGEST.size()-1)]
        29: accept()
        _: edit.text=(edit.text+letters()[i]).left(10)
    edit.caret_column=edit.text.length()

func randomize_look():
    for i in 8:
        styles[i]=rng.randi_range(0,count(i)-1)
        colors[i]=Color(SWATCH[rng.randi_range(0,5) if i==1 else rng.randi_range(0,19)])

func slider(i,x):
    var value=clampf((x-314)/272.0,0,1)
    var c=colors[field]
    var hsv=[c.h,c.s,c.v]
    hsv[i]=value
    if i==0 and hsv[1]<.01: hsv[1]=.65
    colors[field]=Color.from_hsv(hsv[0],hsv[1],hsv[2])

func mouse(w,p):
    var x=p.x
    var y=p.y
    if stage=="name":
        if y>=126 and y<222 and x>=90 and x<550:
            var i=floori((x-90)/46)+10*floori((y-126)/32)
            if i<26: choose(i)
        elif y>=239 and y<276 and x>=88 and x<552:
            choose(26+floori((x-88)/116))
    elif stage=="confirm":
        if y>=218 and y<=260 and x>=181 and x<459:
            chosen=int(x>=320)
            confirm()
    elif stage=="look":
        if x>=242 and x<610 and y>=54 and y<118:
            field=floori((x-242)/92)+floori((y-54)/32)*4
        elif y>=124 and y<162 and x>=242 and x<610:
            styles[field]=posmod(styles[field]+(-1 if x<426 else 1),count(field))
        elif y>=166 and y<206 and x>=246 and x<606:
            colors[field]=Color(SWATCH[floori((x-246)/18)])
        elif y>=210 and y<282 and x>=300 and x<=600:
            dragging=floori((y-210)/24)
            slider(dragging,x)
        elif y>=294 and y<332:
            if x>=454 and x<610: finish(w)
            elif x>=242 and x<440: randomize_look()
            elif x>=32 and x<=218: name_screen(title)
        elif x<229: facing*=-1

func confirm():
    if chosen: name_screen(title)
    else:
        stage="look"
        field=0
        facing=1

func input(w,e):
    if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
        dragging=-1
        if e.pressed: mouse(w,e.position)
        return
    if e is InputEventMouseMotion and dragging>=0:
        slider(dragging,e.position.x)
        return
    if not e is InputEventKey or not e.pressed: return
    var k=e.keycode
    var ok=k in [KEY_ENTER,KEY_KP_ENTER]
    var arrow=k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]
    if e.echo and not arrow: return
    if stage=="name":
        if arrow:
            edit.release_focus()
            chosen=posmod(chosen+{KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-10,KEY_DOWN:10}[k],30)
        elif ok or (k==KEY_SPACE and not edit.has_focus()):
            if edit.has_focus(): accept()
            else: choose(chosen)
        elif k==KEY_TAB:
            if edit.has_focus(): edit.release_focus()
            else: edit.grab_focus()
        elif k==KEY_ESCAPE and not edit.has_focus(): edit.grab_focus()
        elif not edit.has_focus() and k==KEY_BACKSPACE: choose(27)
        else:
            message=""
            if not edit.has_focus(): edit.grab_focus()
            return
    elif stage=="confirm":
        if arrow: chosen=1-chosen
        if k==KEY_ESCAPE: name_screen(title)
        elif ok or k==KEY_SPACE: confirm()
    elif stage=="look":
        match k:
            KEY_UP,KEY_DOWN: field=posmod(field+(1 if k==KEY_DOWN else -1),8)
            KEY_LEFT,KEY_RIGHT: styles[field]=posmod(styles[field]+(1 if k==KEY_RIGHT else -1),count(field))
            KEY_R: randomize_look()
            KEY_C: colors[field]=Color(SWATCH[rng.randi_range(0,19)])
            KEY_TAB: facing*=-1
            KEY_ESCAPE: name_screen(title)
            KEY_ENTER,KEY_KP_ENTER: finish(w)
    w.get_viewport().set_input_as_handled()

func layer(w,i,k,col=0):
    w.draw_texture_rect_region(body[i],Rect2(-20,-32,40,56),Rect2(col*40,0,40,56),colors[k] if k>=0 else Color.WHITE)

func avatar(w,p,scale,dir):
    w.draw_set_transform(p,0,Vector2(scale*dir,scale))
    layer(w,10,1)
    if styles[5]==0: layer(w,11,5)
    else: w.rect(-8,9,16,7,colors[5])
    layer(w,12,6)
    if styles[6]: w.rect(-6,14,14,6,colors[6])
    layer(w,3,1)
    layer(w,6,3)
    if styles[3]==1:
        w.rect(-6,-5,2,11,colors[5])
        w.rect(4,-5,2,11,colors[5])
        w.rect(-6,2,12,7,colors[5])
    elif styles[3]==2:
        w.rect(-10,-5,20,5,colors[7])
        w.rect(-13,-1,5,12,colors[7])
    layer(w,4,1,2)
    layer(w,5,1,2)
    if not styles[4]: layer(w,7,4,2)
    elif styles[4]==1: layer(w,8,4,2)
    layer(w,0,1)
    layer(w,1,-1)
    layer(w,2,2)
    if styles[2]: w.rect(0,-12,6,2,"392035")
    if styles[2]==2: w.rect(0,-10,6,2,colors[1])
    if styles[1]: w.rect(-4,-8,4 if styles[1]==2 else 2,2,"ed7165" if styles[1]==2 else "9a563f")
    w.draw_texture_rect_region(hair[styles[0]],Rect2(-20,-32,40,56),Rect2(0,0,40,56),colors[0])
    var dye=colors[7]
    match styles[7]:
        1:
            w.rect(-10,-18,20,4,dye)
            w.rect(2,-20,8,8,"342539")
            w.rect(4,-18,5,4,"ffefae")
        2:
            w.rect(-10,-12,20,4,dye)
            w.rect(-2,-14,12,7,"28384d")
            w.rect(0,-13,8,4,"85eeed")
        3:
            for x in [-8,4]:
                w.rect(x,-26,5,8,dye)
                w.rect(x+1,-29,3,5,dye)
                w.rect(x+1,-25,3,4,"ffa0ad")
        4:
            for j in 4:
                w.rect(j*5-10,-20+j%2*2,5,5,dye)
                w.rect(j*5-9,-19+j%2*2,2,2,"fff4a9")
    w.draw_set_transform(Vector2.ZERO)

func label(w,x,y,txt,size=14,color="fff2d5",width=-1):
    w.draw_string(w.font,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,Color(color))

func pointer(w,x,y):
    w.draw_texture_rect(heart,Rect2(x+round(sin(timer*4)*2),y,13,13),false)

func name_draw(w):
    w.ui.horizon.draw(w,timer,true)
    w.ui.panel(w,63,12,514,338,"0c1125ec","56506a")
    w.rect(264,12,112,2,"ffce8a")
    for d in [-1,1]:
        w.rect(273+d*160,39,94,1,"6b4954")
        w.draw_arc(Vector2(320+d*99,39),5,0,TAU,5,Color("f4b57d"),1.3)
    if stage=="confirm":
        label(w,0,44,"守灯人档案",17,w.ui.GOLD,640)
        label(w,0,94,"要用这个名字守护灯塔吗？",19,"ffffff",640)
        label(w,0,160,title,34,"ffe797",640)
        for i in 2:
            w.ui.panel(w,184+139*i,218,132,42,"302c40" if chosen==i else "182336",w.ui.GOLD if chosen==i else "334057")
            label(w,181+139*i,247,["确定","重取"][i],19,"ffe058" if chosen==i else "ffffff",139)
        pointer(w,203+chosen*139,234)
        label(w,0,315,"← →  选择      回车  确认",13,"a7afc1",640)
        return
    label(w,0,47,"为守灯人取名",22,"ffffff",640)
    w.rect(193,65,254,42,"1c2239")
    w.rect(193,107,254,2,"ffe086" if edit.has_focus() else "908693")
    var list=letters()
    for i in 30:
        var x=90+i%10*46 if i<26 else 88+(i-26)*116
        var y=148+int(i/10)*32 if i<26 else 263
        var active=chosen==i and not edit.has_focus()
        var width=46 if i<26 else 116
        var hover=Rect2(x,y-22,width,29).has_point(w.get_local_mouse_position())
        w.ui.panel(w,x+3,y-22,width-6,29,"443045" if active else ("27364a" if hover or i>=26 else "161d31"),w.ui.GOLD if active else ("435269" if i>=26 or hover else "29344d"))
        label(w,x,y,list[i],18 if i<26 else 16,"ffdf62" if active else "ffffff",46 if i<26 else 116)
        if active: pointer(w,x-1 if i<26 else x+18,y-13)
    if edit.has_focus(): pointer(w,168,82)
    label(w,0,308,message if message else "支持中文输入    最多 10 个字    点击「确定」或按回车",14,"fddc88",640)
    label(w,0,334,"方向键选字    空格选取    Tab 切换输入方式",12,"99a1b5",640)

func draw(w):
    if stage!="look":
        name_draw(w)
        return
    w.ui.horizon.draw(w,timer,true)
    w.ui.panel(w,22,17,205,325,"151c31","525574")
    w.ui.panel(w,235,17,383,325,"151c31","414a64")
    label(w,22,46,title,19,"ffe4aa",205)
    label(w,249,43,"守灯人外观",17)
    label(w,436,41,"↑ ↓ 部位    ← → 款式",12,"93a9c5")
    for j in 165:
        w.rect(32,60+j,185,1,Color("172341").lerp(Color("ae5264" if w.crimson else "545192"),j/165.0))
    for i in 40:
        w.rect(39+i*41%173,64+i*i*47%134,2,2,Color("fffdda",.58+.3*sin(i+timer*2)))
    w.draw_circle(Vector2(175,93),16,Color("fff2bf"))
    for j in 2:
        for i in 37:
            var h=round(29-j*13+10*sin(i*.29+j)+5*cos(i*.65))
            w.rect(32+i*5,225-h,5,h,"3b3255" if j==0 else "191d36")
    w.rect(32,225,185,6,"ffbb6a")
    w.rect(32,231,185,11,"32334c")
    avatar(w,Vector2(125,151+round(sin(timer*3)*1.5)),3.25,facing)
    label(w,31,269,"点击预览或按 Tab 转身",12,"b5c9e0",186)
    for i in 8:
        var x=242+i%4*92
        var y=54+int(i/4)*32
        w.rect(x,y,88,28,"38646f" if i==field else "222e46")
        if field==i: w.rect(x,y,3,28,"ffcf76")
        w.rect(x+10,y+8,12,12,colors[i])
        label(w,x+31,y+19,LABEL[i],13)
    w.rect(243,124,365,36,"0e172b")
    label(w,255,148,"◀",16)
    label(w,580,148,"▶",16)
    var choice="发型  %02d"%[styles[0]+1] if field==0 else OPTIONS[field][styles[field]]
    label(w,268,148,"%s      %d / %d"%[choice,styles[field]+1,count(field)],15,"ffe6ae",310)
    for j in SWATCH.size():
        var x=246+j*18
        if colors[field].to_html(false)==SWATCH[j]: w.rect(x-1,170,18,32,"ffffff")
        w.rect(x,172,16,28,SWATCH[j])
    var c=colors[field]
    for j in 3:
        var y=218+j*24
        label(w,248,y+9,["色相","饱和度","明度"][j],13,"ccdef4")
        for n in 68:
            var v=n/67.0
            var col=[Color.from_hsv(v,.8,.95),Color.from_hsv(c.h,v,.95),Color.from_hsv(c.h,c.s,v)][j]
            w.rect(314+n*4,y,4,9,col)
        var handle=round(314+[c.h,c.s,c.v][j]*272)
        w.rect(handle-3,y-4,6,17,"ffffff")
        w.rect(handle-1,y-2,2,13,"182237")
    for b in [[32,185,"Esc   重新取名"],[242,197,"R   随机外观"],[454,155,"回车   确认角色"]]:
        w.rect(b[0],294,b[1],36,"276a69" if b[0]==454 else "293650")
        label(w,b[0],318,b[2],14,"ffefca",b[1])

func drill(w,screen,d,t,recoil,level):
    # A rotating helical bit, animated at the physics refresh rate.
    var phase=fposmod(t*7,1)
    var reach=round(2*sin(phase*TAU))-round(recoil)
    w.draw_set_transform(screen+d*reach,d.angle())
    w.rect(2,-4,8,8,"161323")
    w.rect(3,-3,6,6,colors[7])
    w.rect(5,-3,2,6,"986338")
    w.rect(8,-4,2,8,"ccd4cf")
    for i in 9:
        var h=3-int(i/3)
        w.rect(10+i,-h,1,h*2,"33405b")
        var ridge=fposmod(i*.25-phase,1)
        w.rect(10+i,-h+floori(ridge*(2*h-1)),1,2,"fff5ce" if i%3 else "9ccfd4")
    for j in 4+level:
        var u=fposmod(t*5+j*.317,1)
        var side=1 if j%2 else -1
        w.rect(15-u*(6+j%5),side*(1+u*(5+j%6)),2,1,"ffdb68" if j%3 else "ff8538")
    w.draw_set_transform(Vector2.ZERO)
