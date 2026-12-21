extends RefCounted

const RED=["84404a","794139","703f64","762631"]
const VIOLET=["4e3d79","334976","305d69","52296c"]
const ACCENT=[["ffc398","f29e74","ff92cf","ff753c"],["bd9cfe","86c9f9","58efcf","e78cff"]]
var atlas=[]
var fog=[]
var palette=[]
var accent=[]

func setup(crimson):
    palette=RED if crimson else VIOLET
    accent=ACCENT[0 if crimson else 1]
    var rng=RandomNumberGenerator.new()
    rng.seed=971
    for layer in 4:
        var img=Image.create(96,96,false,Image.FORMAT_RGBA8)
        var tone=Color(palette[layer])
        # A repeating field of chipped stone facets. Compress the shale vertically.
        var sx=[8,12,6,8][layer]
        var sy=[8,3,12,6][layer]
        var cols=int(48/sx)
        var rows=int(48/sy)
        var centers=[]
        var shades=[]
        for i in rows*cols:
            centers.append(Vector2(rng.randf_range(.12,.88),rng.randf_range(.12,.88)))
            shades.append(rng.randf_range(.69,1.09))
        for y in 48:
            for x in 48:
                var p=Vector2(float(x)/sx,float(y)/sy)
                if layer==1: p.y+=sin(x*TAU/48)*.42
                if layer==2: p.x+=sin(y*TAU/48)*.78
                var near=99.0
                var second=99.0
                var winner=0
                var rel=Vector2.ZERO
                for j in range(floori(p.y)-1,floori(p.y)+2):
                    for i in range(floori(p.x)-1,floori(p.x)+2):
                        var idx=posmod(j,rows)*cols+posmod(i,cols)
                        var d=p-Vector2(i,j)-centers[idx]
                        var dist=absf(d.x)+absf(d.y)*.68 if layer==2 else d.length_squared()
                        if dist<near:
                            second=near
                            near=dist
                            winner=idx
                            rel=d
                        elif dist<second:
                            second=dist
                var shade=shades[winner]
                var gap=second-near
                if gap<.08: shade*=.62
                elif gap<.23 and rel.y<-.05: shade+=.23
                elif rel.y>.28: shade*=.78
                elif rel.x<-.2: shade+=.09
                var ink=Color(tone*shade,1)
                if layer==3 and gap<.035 and winner%4==1: ink=Color(accent[layer]).darkened(.28)
                if layer==2 and gap<.2 and rel.y<-.24: ink=ink.lerp(Color(accent[layer]),.3)
                if rng.randf()<.04: ink=ink.lightened(.09)
                img.fill_rect(Rect2i(x*2,y*2,2,2),ink)
        atlas.append(ImageTexture.create_from_image(img))
        # Fog is sampled from the stratum alone, independent of hidden contents.
        var veil=Image.create(192,192,false,Image.FORMAT_RGBA8)
        var dark=Color("190e1d" if crimson else "0c0f23")
        for y in 96:
            for x in 96:
                var base=img.get_pixel((x*2)%96,(y*2)%96)
                var line=sin(y*TAU/24+1.8*sin(x*TAU/96)+.6*cos(x*TAU/24))
                var band=.32+.16*cos(x*TAU/48+y*TAU/96)
                var depth=band*.38+(.19 if line>.95 else .045 if line>.4 else 0)
                var ink=dark.lerp(tone,depth).lerp(base,.076)
                veil.fill_rect(Rect2i(x*2,y*2,2,2),ink)
        fog.append(ImageTexture.create_from_image(veil))

func unknown(w,p):
    var layer=w.Mine.band(p.y)
    var x=p.x*24
    var y=p.y*24
    var src=Rect2(posmod(p.x,8)*24,p.y%8*24,24,24)
    w.draw_texture_rect_region(fog[layer],Rect2(x,y,24,24),src)
    if w.seen.has(p+Vector2i.UP): w.rect(x,y,24,4,"09091e7b")
    if w.seen.has(p+Vector2i.DOWN): w.rect(x,y+21,24,3,"09091e72")
    if w.seen.has(p+Vector2i.LEFT): w.rect(x,y,3,24,"080a1a63")
    if w.seen.has(p+Vector2i.RIGHT): w.rect(x+21,y,3,24,"080a1a63")

func tunnel(w,p):
    var layer=w.Mine.band(p.y)
    var x=p.x*24
    var y=p.y*24
    var seed_num=absi(53*p.x+p.y*79)
    var glow=Color(accent[layer])
    w.rect(x,y,24,24,Color("0c0d1a").lerp(Color(palette[layer]),.13))
    var above=w.rock.has(p+Vector2i.UP)
    var left=w.rock.has(p+Vector2i.LEFT)
    var right=w.rock.has(p+Vector2i.RIGHT)
    if above:
        w.rect(x,y,24,5,"0507188a")
        var dx=x+3+seed_num%13
        match layer:
            0:
                for i in 4:
                    var u=dx+i*2
                    var reach=3+(seed_num+i*7)%10
                    w.rect(u,y,1,reach,"573d44")
                    w.rect(u-1,y+reach,2,3,"9c8960")
            1:
                for i in 3: w.rect(dx+i*2,y,3,4+(seed_num+i*13)%5,"332945")
                w.rect(dx+5,y+6,2,3,Color(glow,.57))
            2:
                for j in 6: w.rect(dx+int(j*.5),y+j,6-j,1,Color(glow,.28+.07*j))
            3:
                w.rect(dx,y,7,2,Color(glow,.38))
                w.rect(dx+2,y,2,3+seed_num%7,Color(glow,.72))
    if left: w.rect(x,y,4,24,"04071880")
    if right: w.rect(x+20,y,4,24,"04071880")
    if p.x==13 and p.y>=10 and p.y%4==2 and (left or right):
        var dx=x+1 if left else x+18
        w.rect(dx,y+3,5,9,"34405b")
        w.rect(dx+1,y+4,3,4,"ffc77c")
        w.draw_circle(Vector2(dx+2,y+5),9,Color("ffab5c23"))
    if not w.ui.prefs[4] and seed_num%3==1:
        var t=fposmod(w.elapsed*.29+seed_num*.17,1)
        w.rect(x+8+sin(t*3+seed_num)*5,y+21-t*19,1.5,1.5,Color(glow,.55*sin(t*PI)))

func artifact(w,p,kind):
    var x=p.x
    var y=p.y
    var color=Color({6:"dfacff",7:"ffda85",8:"84f9d9"}[kind])
    var center=p+Vector2(12,12)
    w.rect(x+2,y+2,20,20,"15172e")
    w.draw_circle(center,14+sin(w.elapsed*3),Color(color,.14))
    match kind:
        8:
            w.rect(x+3,y+6,18,13,"264158")
            w.rect(x+4,y+5,16,3,"77afa8")
            w.rect(x+3,y+11,18,2,"0d1830")
            for dx in [5,16]: w.rect(x+dx,y+6,2,13,"526d75")
            w.rect(x+10,y+9,4,6,color)
            w.rect(x+9,y+11,6,2,color)
        6:
            w.draw_arc(center,8,0,TAU,9,color,1.4)
            w.draw_line(center+Vector2(-2,4),center+Vector2(3,-4),color,3)
            w.draw_circle(center+Vector2(3,-4),3,Color("ffefd7"))
        7:
            w.draw_arc(center,10,w.elapsed,w.elapsed+TAU,7,color,1.5)
            for j in range(-6,7): w.rect(x+6+abs(j),y+12+j,13-abs(j)*2,1,color)
            w.rect(x+10,y+10,5,5,"fffbdf")


func draw_tile(w,p,b):
    var x=p.x*24
    var y=p.y*24
    var seed_num=absi(p.x*137+p.y*31+p.x*p.y)
    var layer=b[4]
    var glow=Color(accent[layer])
    var dest=Rect2(x,y,24,24)
    var tint=Color.WHITE.darkened(b[5]*.086)
    w.draw_texture_rect_region(atlas[layer],dest,Rect2(posmod(p.x,4)*24,p.y%4*24,24,24),tint)
    var edge=Color(palette[layer]).lightened(.23)
    match b[5]:
        0:
            for i in 8:
                var px=x+2+(seed_num+13*i)%19
                var py=y+3+(seed_num+7*i)%17
                w.rect(px,py,2+i%2,2,"150d223a")
                w.rect(px,py+2,2,1,Color(edge,.54))
        1:
            for j in 3:
                var dy=y+5+j*7+seed_num%3
                w.rect(x,dy,24,2,"17122885")
                w.rect(x+seed_num%6,dy-1,12+j*3,1,Color(edge,.7))
        2:
            for j in 6:
                var px=x+1+(seed_num*7+j*11)%16
                var py=y+1+(seed_num*13+j*7)%16
                var span=3+(seed_num+j*3)%4
                w.rect(px,py+1,span+1,5,"12112799")
                w.rect(px+1,py,span-1,4,Color(edge,.44))
                w.rect(px+1,py,span-2,1,Color(edge,.85))
        3:
            # Three interlocking dark facets, with exposed mineral edges.
            for j in 3:
                var cx=x+5+j*7
                var cy=y+7+(seed_num*11+j*7)%10
                var h=4+(seed_num+j*13)%4
                var skew=1 if (seed_num+j)%3 else -1
                for k in range(-h,h):
                    var span=1+int((h-abs(k))*.53)
                    var px=cx+roundi(k*.37*skew)
                    w.rect(px-span,cy+k,span*2,1,"0f122597")
                    w.rect(px-span,cy+k,span,1,Color(glow,.39 if k<0 else .16))
                    if k<0: w.rect(px-span,cy+k,1,1,Color(glow,.69))
        4:
            w.rect(x+1,y+1,22,22,"0c0a1b9a")
            var mid=x+7+seed_num%9
            var line=PackedVector2Array([Vector2(x+1,y+20),Vector2(mid,y+15),Vector2(mid-3,y+9),Vector2(x+22,y+3)])
            w.draw_polyline(line,Color(glow,.31),5)
            w.draw_polyline(line,glow,1)
            w.draw_line(line[1],Vector2(x+22,y+18),Color(glow,.62),1)
            w.rect(mid-4,y+8,3,3,"ffe6af")
    w.rect(x,y+23,24,1,"0e0a202f")
    w.rect(x+23,y,1,24,"0e0a202f")
    if not w.rock.has(p+Vector2i.UP):
        w.rect(x,y,24,3,glow.darkened(.21))
        w.rect(x+seed_num%14,y-2,7,4,glow)
        w.rect(x+seed_num%18,y+3,5,3,Color(glow,.39))
    if not w.rock.has(p+Vector2i.DOWN):
        w.rect(x,y+20,24,4,"100e20ab")
        w.rect(x+seed_num%16,y+18,8,4,"19182a83")
        if layer==2 and seed_num%3==0:
            w.rect(x+7,y+20,4,7,glow.darkened(.25))
            w.rect(x+8,y+24,2,6,glow)
    if not w.rock.has(p+Vector2i.RIGHT):
        w.rect(x+21,y,3,24,"160d2390")
    if not w.rock.has(p+Vector2i.LEFT):
        w.rect(x,y,3,24,Color(glow,.47))
    if b[0]<b[3]:
        var damage=1-float(b[0])/b[3]
        var points=PackedVector2Array([Vector2(x+4,y),Vector2(x+13,y+6),Vector2(x+9,y+14),Vector2(x+17,y+24)])
        w.draw_polyline(points,Color("100b1c"),2)
        if damage>.35: w.draw_line(points[2],Vector2(x,y+18),Color("130c23"),2)
        if damage>.65: w.draw_line(points[1],Vector2(x+24,y+3),Color("130c23"),2)
    if b[1] not in [1,4,5]: return
    var kind=b[1]
    var c=Color(w.ore.tones[kind][3])
    var center=Vector2(x+12,y+12)
    for d in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT]:
        if w.rock.has(p+d) and w.rock[p+d][1]==kind and w.seen.has(p+d):
            w.draw_line(center,center+Vector2(d)*12,c.darkened(.42),4)
    w.draw_circle(center,11,Color("0f092675"))
    w.draw_circle(center,10,Color(c,.22))
    w.draw_texture_rect(w.ore.icons[kind],Rect2(x+2,y+2,20,19),false)
    for j in 3:
        var dx=[2,19,16][j]
        var dy=[6,11,19][j]+seed_num%3
        w.rect(x+dx,y+dy,2,2,w.ore.tones[kind][3+j%2])
    var flash=fposmod(w.elapsed+seed_num*.087,3.8)
    if flash<.38:
        var r=roundi(4*sin(flash/.38*PI))
        w.rect(x+15-r,y+6,2*r+1,1,"fffbd7")
        w.rect(x+15,y+6-r,1,2*r+1,"fffbd7")
