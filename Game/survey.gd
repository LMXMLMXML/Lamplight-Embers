extends RefCounted

const HOME=Vector2i(13,5)
const NONE=Vector2i(-99,-99)
const ORIGIN=Vector2(62,52)
const COLORS={1:"ffca68",2:"ff6d85",3:"d882ff",4:"66dfff",5:"d9edff",6:"ee8bff",7:"fff79e",8:"78fbb6",9:"514966"}
const NAMES={0:"岩层",1:"{gold}",2:"猩红心脏",3:"腐化晶核",4:"水",5:"{metal}",6:"遗物开关",7:"地核遗物",8:"补给箱",9:"封岩"}
var tiles={}
var rooms={}
var route=[]
var pin=NONE
var key=[]
var player=HOME
var depth=0
var scanned=0
var fog_map

func box(w):
    var x=18 if w.pilot.x-w.camera_x>502 else 528
    return Rect2(x,119 if w.mode=="mine" else 115,92,104)

func refresh(w):
    var cell=Vector2i((w.pilot/24).floor())
    player=cell if cell.y>5 else HOME
    depth=maxi(0,player.y-5)
    var state=[w.balance.seed_value,w.crimson,w.seen.size(),w.rock.size()]
    for c in w.vault.caves: state.append(c.found)
    if state!=key:
        key=state
        tiles.clear()
        rooms.clear()
        var sealed={}
        for c in w.vault.caves:
            for y in range(-2,3):
                var half=2 if abs(y)==2 else 4
                for x in range(-half,half+1):
                    var tile=c.center+Vector2i(x,y)
                    if c.found: rooms[tile]=c
                    else: sealed[tile]=true
        for p in w.seen:
            if p.y<6 or p.y>45 or sealed.has(p): continue
            if p.x<w.borders[p.y].x or p.x>w.borders[p.y].y: continue
            tiles[p]=w.rock[p][1] if w.rock.has(p) else -1
        scanned=tiles.size()
        tiles[HOME]=-1
        raster(w)
        route.clear()
    if route.is_empty() or route[0]!=player: trace()

func trace():
    # Trace a walkable path, never across a diagonal wall or an unrevealed vault.
    route.clear()
    if tiles.get(player,0)!=-1: return
    var queue=[player]
    var prev={player:player}
    var at=0
    while at<queue.size() and not prev.has(HOME):
        var p=queue[at]
        at+=1
        for dir in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
            var q=p+dir
            if prev.has(q) or tiles.get(q,0)!=-1: continue
            prev[q]=p
            queue.append(q)
    if not prev.has(HOME): return
    var x=HOME
    while x!=player:
        route.push_front(x)
        x=prev[x]
    route.push_front(player)

func raster(w):
    var img=Image.create(40,41,false,Image.FORMAT_RGBA8)
    img.fill(Color("0a1020"))
    for p in tiles:
        var kind=tiles[p]
        var color="56778e" if kind==-1 else "343952"
        if rooms.has(p): color="436e66"
        if kind==0: color=w.strata.palette[w.Mine.band(p.y)]
        if kind>0: color=COLORS[kind]
        img.set_pixel(p.x+6,p.y-5,Color(color))
    fog_map=ImageTexture.create_from_image(img)

func coord(p,origin,step):
    return origin+(Vector2(p)+Vector2(6.5,-4.5))*step

func graph(w,origin,step):
    var big=step==6
    w.draw_texture_rect(fog_map,Rect2(origin,Vector2(40,41)*step),false)
    for y in [6,16,27,37]:
        var dy=origin.y+(y-5)*step
        w.rect(origin.x,dy,40*step,1,"869dc334")
    if big:
        for p in tiles:
            var kind=tiles[p]
            if kind in [0,-1,9]: continue
            var center=coord(p,origin,step)
            w.rect(center.x-3,center.y-3,6,6,"101824")
            w.rect(center.x-2,center.y-2,4,4,COLORS[kind])
            w.rect(center.x-2,center.y-2,2,1,"fffffd")
        for s in w.shards:
            var tile=Vector2i((s.pos/24).floor())
            if tiles.has(tile): w.draw_circle(coord(tile,origin,step),1.5,Color(COLORS[s.kind]))
    for c in w.vault.caves:
        if not c.found: continue
        var center=coord(c.center,origin,step)
        w.draw_arc(center,step*1.25,0,TAU,5,Color("83f0d9" if c.taken else "ffbc83"),1.5)
    if route.size()>1:
        var path=PackedVector2Array()
        for p in route: path.append(coord(p,origin,step))
        w.draw_polyline(path,Color("a5f7e9"),2 if big else 1)
    var home=coord(HOME,origin,step)
    w.rect(home.x-5,home.y-2,10,3,"ffd18d")
    w.rect(home.x-1,home.y-5,2,4,"fff8de")
    if tiles.has(pin):
        var where=coord(pin,origin,step)
        w.draw_arc(where,step+1,0,TAU,5,Color("ff86ab"),1.5)
    var me=coord(player,origin,step)
    w.draw_circle(me,step*.62+1.6,Color("191327"))
    w.draw_circle(me,step*.62+.5,Color("fff5c6"))
    if big: w.draw_circle(me,2,Color("ef8743"))

func pointer(w,center):
    if not w.ui.prefs[10]: return
    refresh(w)
    if route.size()<2: return
    var dir=Vector2(route[1]-player)
    var side=dir.orthogonal()
    var urgent=w.returning() or w.clock<=w.ui.prefs[3]
    var color=Color("ffbe78" if urgent else "95ebd9")
    for i in (2 if urgent else 1):
        var a=center+dir*(19+i*5+sin(w.elapsed*4)*1.5)
        var shape=PackedVector2Array([a-side*4,a+dir*4,a+side*4])
        w.draw_polyline(shape,Color("101629"),4)
        w.draw_polyline(shape,color,1.7)

func mini(w):
    if not w.ui.prefs[10] or w.docked() or w.pilot.y<145: return
    refresh(w)
    var r=box(w)
    var pos=r.position
    w.ui.panel(w,pos.x,pos.y,r.size.x,r.size.y,"10182bf6","7de1d1" if r.has_point(w.get_local_mouse_position()) else "384863")
    graph(w,pos+Vector2(6,6),2)
    w.ui.label(w,pos.x,pos.y+99,"N   矿井地图",11,w.ui.DIM,r.size.x)

func hover(p):
    return Vector2i(((p-ORIGIN)/6).floor())+Vector2i(-6,5)

func mark(w,p):
    refresh(w)
    var cell=hover(p)
    if tiles.has(cell): pin=cell if pin!=cell else NONE

func describe(w,p):
    var kind=tiles[p]
    var what=NAMES.get(kind,"通道")
    if p==HOME: what="塔底"
    elif rooms.has(p): what=w.vault.BIOME[int(rooms[p].item/3)]
    return "%s   ·   深度 %d"%[what,p.y-5]

func draw(w):
    refresh(w)
    var u=w.ui
    var p=hover(w.get_local_mouse_position())
    w.rect(0,0,640,360,"050916de")
    u.panel(w,21,12,598,336,"111b2f","4e617b")
    u.label(w,40,40,"矿井地图",17,u.GOLD)
    u.label(w,163,39,"%s   /   第 %d 天"%[w.world_name,w.day],12,u.DIM)
    w.rect(60,50,244,250,"40506a")
    graph(w,ORIGIN,6)
    for y in [0,10,21,31,40]:
        u.label(w,32,62+y*6,"%02d"%y,11,"a8b9cd",26)
    if tiles.has(p):
        var at=coord(p,ORIGIN,6)
        w.draw_rect(Rect2(at-Vector2(4,4),Vector2(8,8)),Color.WHITE,false,1)
    u.label(w,40,320,describe(w,p) if tiles.has(p) else "点击已探索的格子标记，再点一次清除",12,u.BLUE)
    var side=327
    u.label(w,side,44,w.Mine.NAMES[w.layer_index] if depth else "哨站",18)
    u.label(w,471,42,"深度  %02d / 40"%depth,13,u.BLUE)
    u.label(w,side,70,"回塔路线  %s"%("已到塔底" if w.docked() else ("%d 格"%maxi(0,route.size()-1) if route else "未连通")),13,"ffdaad")
    u.label(w,489,70,"已探 %d 格"%scanned,12,u.DIM)
    w.rect(side,84,265,1,"39465e")
    for j in 4:
        var c=w.vault.caves[j]
        var y=105+j*24
        w.rect(side,y-10,4,12,w.strata.accent[j])
        u.label(w,side+12,y,w.Mine.NAMES[j],12,"fff2cd" if j==w.layer_index else u.DIM)
        u.label(w,side+84,y,w.vault.BIOME[int(c.item/3)] if c.found else "未探索",12,u.BLUE if c.found else u.DIM)
        u.label(w,525,y,("已取得" if c.taken else "待拾取") if c.found else "—",12,u.GOLD if c.found else u.DIM,62)
    w.rect(side,191,265,1,"39465e")
    for i in 6:
        var id=[1,4,5,8,6,9][i]
        var x=side+int(i%3)*90
        var y=214+int(i/3)*23
        w.rect(x,y-8,7,7,COLORS[id])
        u.label(w,x+13,y,NAMES[id],12,"deebf4")
    u.label(w,side,266,"标记   "+describe(w,pin) if tiles.has(pin) else "浅绿色线条沿已打通的矿道指向塔底",12,"ffaabd" if tiles.has(pin) else u.BLUE)
    u.label(w,side,285,"金色圆点是你，菱形标出已进入的洞穴",12,u.DIM)
    if w.mode=="mine": u.button(w,327,297,127,32,"V   洞穴图鉴")
    u.button(w,466,297,132,32,"N  /  Esc   返回")
