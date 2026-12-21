extends RefCounted
const GAMES=["泰拉瑞亚","以撒的结合","传说之下","雨世界","蔚蓝","死亡细胞"]
const BIOME=["夜光菌林","泪水地窖","遗迹花圃","积雨排水沟","雪峰营地","囚者牢房"]
const COLORS=["79edc0","ff927d","ffe457","bcf6ca","8aeaff","ffae60"]
const NAMES=["生命水晶","回声魔镜","赫尔墨斯矿靴","硫磺血印","圣心吊坠","嗡鸣猫首","决心之魂","存档星芒","金色花种","翼珠图腾","幽影涂印","暴雨日轮","飞翼草莓","冲刺水晶","云巅羽毛","暴虐卷轴","生存卷轴","战术卷轴"]
const INFO=["立即增加 240 最大耐久并修复等量","采集时按 M 带货回塔，每波一次","空载时飞行速度提高 50%","右键贯穿炮伤害翻倍","每守住一波，修复 55 耐久","击杀后飞蝇追击另一敌人，造成 12 伤害","每局一次，致命伤时恢复 35% 耐久","每轮采集额外获得 6 秒","震荡波缠绕敌人 2 秒","货物牵引距离增加 48，负重减速减半","每波第一次受击完全免伤","每次运回至少 3 {gold}，凝出 1 水","每次运回至少 3 件货物，加送 1 {gold}","右键蓄力时间减半，冷却缩短至 1.5 秒","向上飞行速度翻倍","激光对半血以下敌人增伤 60%","每收集 1 {metal}，额外修复 85 耐久","激光积累眩晕的速度翻倍"]
var habitats=preload("res://habitats.gd").new()
var caves=[]
var sprites=[]
var owned={}
var book=false
var mirror=false
var dodge=false
var saved=false
var flies=[]

func setup(rooms):
    habitats.setup()
    caves=rooms
    for i in 19:
        var path="res://art/vault/%d.png"%i
        var tex=load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))
        if i in [9,10,11,13]:
            var img=tex.get_image()
            if i==13:
                # Dead Cells uses the alpha channel to encode palette metadata.
                for area in [Rect2i(119,461,90,86),Rect2i(335,415,83,87),Rect2i(712,344,84,86)]:
                    for y in range(area.position.y,area.end.y):
                        for x in range(area.position.x,area.end.x):
                            var pixel=img.get_pixel(x,y)
                            if pixel.a>0:
                                pixel.a=1
                                img.set_pixel(x,y,pixel)
            else:
                img.resize(32,12 if i==9 else 32,Image.INTERPOLATE_LANCZOS)
            tex=ImageTexture.create_from_image(img)
        sprites.append(tex)

func has(i):
    return owned.has(i)

func pos(c):
    return Vector2(c.center)*24+Vector2(12,12)

func cross(w,from,to):
    if from.x==to.x: return
    for c in caves:
        if c.found: continue
        var p=pos(c)
        var side=signf(from.x-p.x)
        if absf(from.y-p.y)>29 or absf(from.x-p.x)<108 or absf(to.x-p.x)>=108: continue
        c.found=true
        c.entry=side
        c.open_time=w.elapsed
        for y in range(-2,3):
            var extent=2 if abs(y)==2 else 4
            for x in range(-extent,extent+1):
                w.seen[c.center+Vector2i(x,y)]=true
        w.tell("「"+BIOME[int(c.item/3)]+"……这里也有？靠近按 E，试试装上它。」")

func visit(w):
    for c in caves:
        if c.found and not c.taken and w.pilot.distance_to(pos(c))<36 and Input.is_key_pressed(KEY_E):
            collect(w,c)

func collect(w,c):
    if c.taken or not c.found or w.pilot.distance_to(pos(c))>=36 or (w.mode!="mine" and not w.returning()):
        return
    c.taken=true
    var i=c.item
    owned[i]=true
    if i==0:
        w.max_hp+=240
        w.hp+=240
    if i==1: mirror=true
    if i==7 and w.mode=="mine": w.clock+=6
    w.burst(pos(c),COLORS[int(i/3)])
    w.sound.fx("discovery",-14)
    w.tell(NAMES[i]+"   "+INFO[i])

func recall(w):
    if mirror and (w.mode=="mine" or w.returning()) and not w.docked():
        mirror=false
        w.pilot=w.BASE
        w.velocity=Vector2.ZERO
        w.camera_x=0
        w.camera_y=0
        w.deliver()

func victory(w):
    mirror=has(1)
    flies.clear()
    if has(4): w.hp=mini(w.max_hp,w.hp+55)

func delivery(w,totals):
    if has(11) and totals[0]>=3: totals[1]+=1
    if has(12) and totals[0]+totals[1]+totals[2]>=3: totals[0]+=1
    if has(16): w.hp=mini(w.max_hp,w.hp+85*totals[2])

func hurt(w,dmg):
    if dodge:
        dodge=false
        w.burst(w.BEACON,"bcf6ca")
        return
    var absorbed=mini(w.gear.shield,dmg)
    w.gear.shield-=absorbed
    if absorbed and not w.gear.shield: w.gear.broken(w)
    w.hp=maxi(0,w.hp-dmg+absorbed)
    if not w.hp and has(6) and not saved:
        w.hp=ceili(w.max_hp*.35)
        saved=true
        w.burst(w.BEACON,"ff4747")

func swarm_tick(w,dt):
    for f in flies.duplicate():
        var m=w.gear.target(w)
        if m==null:
            flies.erase(f)
            continue
        f.p=f.p.move_toward(m.pos,dt*420)
        if f.p==m.pos:
            m.health-=12
            m.glow=.1
            flies.erase(f)

func icon(w,i,p,size):
    var r=Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size)
    if i<12:
        if i==9:
            r.position.y+=size*.29
            r.size.y*=.42
        w.draw_texture_rect(sprites[i],r,false)
    elif i>=15:
        var src=[Rect2(119,461,90,86),Rect2(335,415,83,87),Rect2(712,344,84,86)][i-15]
        w.draw_texture_rect_region(sprites[13],r,src)
    else:
        var rows=[
            ["...g.g...","....g....","w..ggg..w","wwrrrrrww",".wrhrrrw.",".wrrrrrw.","..rhrhr..","...rrr...","....r...."],
            ["....w....","...wgw...","..wghgw..",".wghgggw.","wghgggggw",".wggggbw.","..wggbw..","...wbw...","....w...."],
            [".....yyy.","....ywhy.","...ywhy..","..yyhy...","..yhyhy..",".yyhy....","..hy.....",".y.......","y........"]
        ][i-12]
        var colors={"g":"49eda1","w":"eefaff","r":"fd345b","h":"ffffac","b":"268da4","y":"ffbb39"}
        var step=size/9.0
        for y in 9:
            for x in 9:
                if rows[y][x]!=".":
                    w.rect(round(r.position.x+x*step),round(r.position.y+y*step),ceil(step),ceil(step),colors[rows[y][x]])

func seal(w,x,y):
    w.rect(x,y,24,24,"0b0b19")
    w.rect(x+1,y+1,22,22,"36334c")
    w.rect(x+2,y+3,20,17,"222237")
    w.rect(x+3,y+4,18,2,"514966")
    w.rect(x+3,y+17,18,3,"171529")
    var p=Vector2(x+12,y+12)
    w.draw_arc(p,6,0,TAU,5,Color("807697"),1.5)
    w.rect(x+11,y+10,2,4,"ddc9a0")
    for j in [2,19]:
        w.rect(x+j,y+11,3,2,"897795")

func veil(w,c):
    var t=w.elapsed
    var p=pos(c)
    var elapsed=t-c.get("open_time",t)
    for dy in range(-2,3):
        var extent=2 if abs(dy)==2 else 4
        for dx in range(-extent,extent+1):
            var cell=c.center+Vector2i(dx,dy)
            if not w.seen.has(cell): continue
            var alpha=1.0
            if c.found:
                alpha=clampf(1.0-(elapsed-.055*(4-dx*c.entry))/.28,0,1)
                if alpha<=0: continue
            var x=cell.x*24
            var y=cell.y*24
            w.rect(x,y,24,24,Color("090a1c",alpha))
            for k in 3:
                var phase=dx*15+dy*39+k*7+t*.9
                var offset=roundi(4*sin(phase))
                w.rect(x+4+offset,y+k*7+3,15,3,Color("443d74",alpha*(.18+.1*sin(phase))))
            var wave=sin(dx*12+dy*5+t*2)
            w.rect(x+12+roundi(wave*7),y+12+roundi(6*cos(t+dx)),2,2,Color("cbb9ff",alpha*(.35+.28*wave)))
    if c.found: return
    for side in [-1,1]:
        var gate=c.center+Vector2i(4*side,0)
        if not w.seen.has(gate): continue
        var origin=p+Vector2(side*99,0)
        var pulse=.6+.35*sin(t*3)
        for j in range(-2,3):
            w.rect(origin.x-2,origin.y+12*j-5,4,9,Color("aa97ef",pulse))
        w.draw_circle(origin,14,Color("8876ff30"))
        w.draw_circle(origin,10,Color("0b1029"))
        w.draw_arc(origin,9,0,TAU,5,Color("ffdb9d"),2)
        var d=Vector2(-side,0)
        w.draw_polyline(PackedVector2Array([origin-d*2+Vector2.UP*4,origin+d*3,origin-d*2+Vector2.DOWN*4]),Color("ffedc4"),2)

func paint(w):
    for f in flies:
        w.draw_circle(f.p,4,Color("181421"))
        w.draw_circle(f.p+Vector2(2,-3),2,Color("a6f6ff"))
    for c in caves:
        var p=pos(c)
        if absf(p.y-w.camera_y-180)>250:
            continue
        if not c.found:
            veil(w,c)
            continue
        var g=int(c.item/3)
        var tint=Color(COLORS[g])
        var t=w.elapsed
        w.draw_set_transform(p-Vector2(round(w.camera_x),round(w.camera_y)))
        w.rect(-108,-36,216,72,["122433","502530","291f44","132732","2c3158","152131"][g])
        w.rect(-60,-60,120,120,["122433","502530","291f44","132732","2c3158","152131"][g])
        var player=w.pilot-p
        match g:
            0: habitats.grove(w,c,player)
            1: habitats.cellar(w,self,c,player)
            2: habitats.ruins(w,self,c,player)
            3: habitats.drain(w,self,c,player)
            4: habitats.summit(w,self,c,player)
            5: habitats.prison(w,c,player)
        if not c.taken:
            var loc=Vector2(0,-4+sin(t*3)*3)
            w.draw_circle(loc,23,Color(tint,.19))
            w.draw_circle(loc,19,Color("101126"))
            w.draw_arc(loc,20,t,t+5.4,20,tint,1.5)
            icon(w,c.item,loc,29)
        w.draw_set_transform(Vector2(-round(w.camera_x),-round(w.camera_y)))
        if t-c.get("open_time",-1.0)<.8: veil(w,c)

func hud(w):
    if w.mode=="mine":
        var c=caves[w.layer_index]
        w.rect(462,38,157,23,"101322ed")
        w.words(472,54,"V 洞穴 %d/4%s"%[owned.size(),"    M 回塔" if mirror else ""],13)
        if c.found and not c.taken and w.pilot.distance_to(pos(c))<100:
            w.rect(84,260,472,29,"101225ed")
            w.words(96,280,"E  "+NAMES[c.item]+"    "+INFO[c.item],13)
    if not book: return
    var u=w.ui
    w.rect(0,0,640,360,"080d1eed")
    u.panel(w,33,16,574,326,"111b2f","516581")
    u.label(w,54,48,"洞穴图鉴",19,u.GOLD)
    u.label(w,153,47,"异界配件  %d / 4"%owned.size(),13,u.BLUE)
    u.label(w,346,47,"从两侧进入洞穴，靠近后按 E 拾取",12,u.DIM)
    for j in 4:
        var c=caves[j]
        var g=int(c.item/3)
        var y=62+j*56
        var tint=COLORS[g] if c.found else u.DIM
        w.rect(51,y,536,52,"202e46" if j==w.layer_index else "19253c")
        w.rect(51,y,3,52,w.strata.accent[j])
        u.label(w,64,y+21,w.Mine.NAMES[j],13)
        u.label(w,64,y+40,"已装备" if c.taken else ("待拾取" if c.found else "未发现"),11,tint)
        if c.found:
            w.draw_circle(Vector2(144,y+26),19,Color(tint,.14))
            icon(w,c.item,Vector2(144,y+26),30)
            u.label(w,176,y+16,GAMES[g]+"  ·  "+BIOME[g]+"     "+NAMES[c.item],13,tint)
            u.label(w,176,y+32,INFO[c.item],12,"f2e6df")
            u.label(w,176,y+47,w.story.MEMO[g],11,u.DIM)
        else:
            w.draw_arc(Vector2(144,y+26),15,0,TAU,5,Color("606886"),1.5)
            u.label(w,129,y+31,"?",13,u.DIM,30)
            u.label(w,176,y+31,"主井%s侧    ·    深度 %d 附近"%["左" if c.center.x<13 else "右",c.center.y-5],13,u.DIM)
    u.label(w,55,312,"每层只有一处特殊洞穴",13,u.DIM)
    u.button(w,335,292,122,31,"N   矿井地图")
    u.button(w,467,292,117,31,"V   返回")
