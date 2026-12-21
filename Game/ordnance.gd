extends RefCounted
const HUB=Vector2(324,142)
const COOL=["ice","cap","tear","foam","cloud","spark","pulse","ray","phase","shade","slam","seek","bubble","shield","star"]
const PINK=["ring","halo","spiral","scythe","crescent","moth","web","silk","ink","note","iris","violet","petal","void"]
const GREEN=["seed","leaf","spore","needle","hive","vine","acid","wriggle","burrow","buzz"]
const BLOOD=["heart","spit","boil","cross","suck","leech","maw","claw","jaw","fang","fuse","anger","revenge","axe"]
static func tint(k):
    if k in COOL: return "7beaff"
    if k in PINK: return "e79aff"
    if k in GREEN: return "b3ed5b"
    if k in BLOOD: return "ff627e"
    return "ffbf66"

# Telegraph and flight sample the same immutable trajectory.
static func plan(m,i):
    var k=m.pattern
    var n=m.move[4]
    var x=0.0 if n==1 else 2.0*i/(n-1)-1
    var side=m.side
    var a=m.strike_start
    var t=.12+i*m.move[5]
    var flight=clampf((a.distance_to(HUB)-95)/121,.71,1.25)
    var dir=-1 if i%2 else 1
    var angle=(a-HUB).angle()
    var spread=x*.31
    match k:
        "rain","tear","cloud","halo":
            a=Vector2(HUB.x+x*side*69,-75+absf(x)*15)
            angle=(a-HUB).angle()
            spread=0
            flight=1.04 if k!="cloud" else 1.33
        "needle": flight=1.03-i*.12
        "scythe","crescent": flight=1.46
        "ice","bomb","cap": flight=1.36
        "moth","iris": flight=1.22-i*m.move[5]
        "cross": flight=1.12
        "web","silk": flight=1.24
        "ring":
            x=[-1,1,-.5,.5,0][i]
            spread=x*.48
        "note":
            if i>=2: t+=.24
            spread=.32*dir
        "quake","spore":
            spread=-.045-i*.13
            flight=.85+i*.18
        "seed": spread=x*.49
        "ray": spread=x*.12
        "boil","spit","leaf","foam","skull","pause": spread=-.16+x*.18
    var end=HUB+Vector2.from_angle(clampf(angle+spread*side,-PI+.03,-.03))*96
    var total=m.move[6]
    if m.has("pack_index"): total=mini(total,m.impact*2)
    var hit=int(total/n)+int(i<total%n)
    return {"start":a,"end":end,"pattern":k,"at":t,"i":i,"x":x,"side":side,"sign":dir,"flight":flight,"impact":hit}

static func path(b,u):
    var h=sin(PI*u)
    var z=sin(TAU*u)
    var a=b.start
    var d=b.end
    var p=a.lerp(d,u)
    var x=b.x
    var s=b.side
    var v=Vector2.from_angle(u*TAU)
    var q=HUB.direction_to(a).orthogonal()
    match b.pattern:
        "moth": p+=q*x*z*29
        "feather": p+=q*x*h*17
        "rain": p=a.lerp(d,u*u)
        "ice": p.y-=88*h
        "spit": p=a.lerp(d,u*u)
        "skull": p.y-=h*(32-21*absf(x))
        "note": p.y-=h*(24+11*sin(TAU*u*2))
        "ring": p+=q*x*35*h
        "needle": p=a.lerp(d,u*(.75+.25*u))
        "spark": p+=q*x*asin(sin(TAU*u*3))*9*h
        "scythe","crescent":
            p=a.lerp(d,u*u*u)+q*x*37*h*(1 if b.pattern=="scythe" else -1)
        "seed": p+=q*h*(x*48+sin(TAU*u*2)*6)
        "heart": p=a.lerp(d,smoothstep(.22,1,u))
        "cross": p+=Vector2.from_angle(b.i*PI*.5)*minf(h*60,23)
        "boil": p.y-=(33+31*b.i)*h
        "cap":
            p=a.lerp(d,smoothstep(0,.8,u))
            p.y=lerpf(a.y,d.y,u)-74*sin(PI*sqrt(u))
        "pause": p.y-=17*absf(sin(TAU*u))
        "iris": p+=Vector2(v.y,v.x)*h*x*29
        "bone": p.y-=h*(45+x*28)
        "web": p+=q*x*28*sin(PI*u*3)
        "silk": p+=q*x*28*(1-absf(2*u-1))
        "tear": p.x+=h*21*s
        "foam": p+=Vector2(s*6*z,-55*h-13*h*z)
        "leaf": p+=Vector2(13*sin(4*PI*u)*h,-h*(46+22*x))
        "pulse": p+=q*x*h*26
        "ink": p+=q*h*sin(u*TAU*1.6+x*2)*22
        "halo": p+=Vector2(29*x*h,-18*z)
        "spiral": p+=Vector2.from_angle(u*TAU+b.i*PI/3)*33*h
        "cloud": p=a.lerp(d,smoothstep(.35,1,u))+Vector2(s*8*asin(sin(PI*u*7))*h,0)
        "quake": p.y-=absf(sin(3*PI*u))*8
        "bomb": p.y-=59*minf(1,2*h)
        "spore": p.y-=12*h+24*smoothstep(.68,.88,u)*(1-smoothstep(.88,1,u))
    p.y=minf(p.y,139)
    # Do not let a curling path dip inside the glass before its last segment.
    var min_radius=96+minf(1,1-u)*14
    if p.distance_to(HUB)<min_radius: p=HUB+HUB.direction_to(p)*min_radius
    return p

static func launch(c,w,m,spec):
    c.add(w,"bolt",spec.start,1)
    var b=w.swarm.back()
    b.track=spec
    b.impact=spec.impact
    b.style="stone" if spec.pattern=="ice" else spec.pattern
    b.dir=spec.start.direction_to(spec.end)
    b.radius=6
    if spec.pattern in ["bomb","heart","quake","ice","cap","scythe","crescent","bone"]:
        b.shape="rock"
        b.radius=9
    if spec.pattern in ["rain","halo","tear","cloud"]: w.burst(spec.start,tint(spec.pattern))

static func fly(c,w,b):
    var u=clampf(b.time/b.track.flight,0,1)
    var old=b.pos
    b.pos=path(b.track,u)
    if b.pos.distance_squared_to(old)>.00001: b.dir=old.direction_to(b.pos)
    if u>=1:
        c.damage(w,b)
        b.health=0
        w.burst(b.pos,tint(b.track.pattern))

static func guide(w,b,u):
    var col=Color(tint(b.pattern),.23+.43*u)
    var steps=12 if w.ui.prefs[4] else 20
    for i in range(0,steps,2):
        w.draw_line(path(b,i/float(steps)),path(b,(i+1.0)/steps),col,1)
    w.draw_arc(b.end,5,0,TAU,12,col,1.15)
    if b.pattern in ["rain","halo","tear","cloud"]:
        w.draw_arc(b.start,9-4*u,0,TAU,20,col,1.6)

static func draw(w,b):
    var spec=b.track
    var k=spec.pattern
    var u=clampf(b.time/spec.flight,0,1)
    var tone=tint(k)
    if k in ["web","silk"]: w.draw_line(spec.start,b.pos,Color(tone,.48),1.2)
    if not w.ui.prefs[4]:
        for j in 4:
            var prev=path(spec,maxf(0,u-.035*j))
            var tail=path(spec,maxf(0,u-.035*(j+1)))
            w.draw_line(prev,tail,Color(tone,.52-.1*j),5-j)
    var scale=1.0
    if k in ["heart","spore","bomb","scythe","crescent"]: scale=.68+.54*u
    glyph(w,k,b.pos,b.dir,b.time,scale)


static func glyph(w,k,p,d,t,size):
    var c=Color(tint(k))
    var white=Color("fff6d9")
    var dark=Color("1d102d")
    var n=d.orthogonal()
    var a=Vector2.from_angle(t*10)
    var r=6*size
    var spin=TAU*t*2.1
    w.draw_circle(p,r*1.5,Color(c,.16))
    match k:
        "ring","spiral","halo","pulse":
            w.draw_arc(p,r+sin(t*8)*1.2,0,TAU,20,c,2)
            if k=="pulse":
                w.draw_arc(p-d*6,r*.76,0,TAU,16,white,1)
            elif k!="ring":
                for i in 4:
                    var v=Vector2.from_angle(spin+i*PI/2)
                    w.draw_line(p+v*r,p+v*(r+3),white,1.6)
            if k=="halo": w.draw_circle(p,2,white)
        "scythe","crescent","bone":
            var angle=spin*(-1 if k=="crescent" else 1)
            w.draw_arc(p,r+1,angle,angle+PI*1.22,16,dark,5)
            w.draw_arc(p,r+1,angle,angle+PI*1.22,16,c,3)
            w.draw_arc(p,r+2,angle,angle+2.4,13,white,1)
            if k=="bone":
                w.draw_line(p-a*9,p+a*7,white,3)
                w.draw_circle(p-a*9,2,c)
            else: w.draw_circle(p,2.5,white)
        "feather","rain","needle","ray":
            w.draw_line(p-d*10,p+d*6,dark,5)
            w.draw_line(p-d*10,p+d*6,c,3)
            if k in ["feather","rain"]:
                for j in 3:
                    for s in [-1,1]:
                        w.draw_line(p-d*(j*3),p-d*(5+j*3)+n*s*3,white,1.6)
            elif k=="needle":
                w.draw_line(p-d*4,p+d*9,white,1.2)
            else: w.draw_circle(p+d*5,2,white)
        "spark","cloud":
            var points=PackedVector2Array([p-11*d,p-3*d+4*n,p-2*n,p+8*d])
            w.draw_polyline(points,c,4)
            w.draw_polyline(points,white,1.6)
            if k=="cloud":
                for j in [-1,0,1]: w.draw_circle(p-d*10+n*j*4,4-absf(j),c)
        "web","silk":
            for s in [-1,1]:
                for i in [-1,0,1]:
                    var v=p+n*s*6+d*i*4
                    w.draw_line(p,v,c,1)
                    w.draw_line(v,v+d*3+2*n*s,c,1)
            w.draw_circle(p,4,dark)
            w.draw_circle(p,2,c)
        "cap","ice","quake","spore":
            for i in 5:
                var v=Vector2.from_angle(i*TAU/5+spin*.4)
                if k in ["spore","quake"]: v=Vector2.UP.rotated((i-2)*.33)
                w.draw_colored_polygon(PackedVector2Array([p+v.orthogonal()*4,p+v*(r+4+i%2*4),p-v.orthogonal()*4]),c)
            w.draw_circle(p,3,white)
            if k=="cap": w.draw_line(p-a*10,p+a*10,white,3)
        "iris","skull","hive":
            w.draw_circle(p,r+1,dark)
            w.draw_circle(p,r,white)
            if k=="skull":
                for s in [-1,1]:
                    w.draw_circle(p+Vector2(s*2.6,-1),1.9,dark)
                    w.draw_line(p+Vector2(s*2,2),p+Vector2(s*2,7),white,2)
            elif k=="hive":
                for s in [-1,1]: w.draw_circle(p+n*s*6,3,c)
                w.draw_line(p-n*r,p+n*r,dark,4)
            else:
                w.draw_circle(p+d*2,3,c)
                w.draw_circle(p+d*3,2,dark)
        "foam","tear","ink":
            w.draw_circle(p,r,Color(c,.55) if k=="foam" else (dark if k=="ink" else c))
            w.draw_arc(p,r,0,TAU,16,c,1.5)
            w.draw_circle(p-Vector2(2,2),1.7,white)
            if k=="tear": w.draw_line(p,p-d*10,c,3)
            else: w.draw_circle(p-d*8+n*3,2,c)
        "leaf","seed","moth":
            for s in [-1,1]:
                var v=a*s if k=="leaf" else n*s
                w.draw_colored_polygon(PackedVector2Array([p,p+v*8-d*5,p+v*(5+2*sin(21*t))+d*4]),c)
            w.draw_line(p-d*4,p+d*4,white,2)
            if k=="seed": w.draw_circle(p,3,Color("ff855c"))
        "note","pause":
            for j in (2 if k=="pause" else 1):
                var pos=p+Vector2(j*6,-j*2)
                w.draw_circle(pos,3.6,c)
                w.draw_line(pos+Vector2(3,0),pos+Vector2(3,-10),white,2)
                w.draw_line(pos+Vector2(3,-10),pos+Vector2(8,-8),white,2)
        "bomb":
            w.draw_circle(p,r+2,c)
            w.draw_circle(p,r,dark)
            w.draw_line(p,p-Vector2(0,10),c,2)
            w.draw_circle(p-Vector2(0,10),2+sin(t*28),white)
        "heart","cross","boil","spit":
            w.draw_circle(p,r+1,dark)
            w.draw_circle(p,r,c)
            w.draw_circle(p-Vector2(1,2),1.7,white)
            if k=="heart":
                for s in [-1,1]: w.draw_circle(p+Vector2(s*4,-3),4,c)
            elif k=="cross":
                w.draw_line(p-a*5,p+a*5,white,1.5)
                w.draw_line(p-a.orthogonal()*5,p+a.orthogonal()*5,white,1.5)
            elif k=="boil": w.draw_circle(p+n*5,3,c)
            else: w.draw_line(p,p-d*9,c,2)


static func impact(w,e):
    var k=e[0]
    var p=e[1]
    var u=clampf(e[2]/.32,0,1)
    var normal=HUB.direction_to(p)
    var across=normal.orthogonal()
    var ink=Color(tint(k),1-u)
    var r=5+19*sqrt(u)
    var white=Color("fff8dd",1-u)
    match k:
        "claw","talon","hook","maw","fang","jaw","cleave","axe","saw","shamble","bite","rat":
            for j in [-1,0,1]:
                var mid=p+across*j*6
                var slash=(across+normal*1.7).normalized()
                w.draw_line(mid-slash*r*.65,mid+slash*r*.65,ink,3)
                w.draw_line(mid-slash*r*.45,mid+slash*r*.55,white,1)
        "spark","cloud","pulse","ray","seek","shade","violet":
            for j in [-1,1]:
                var line=PackedVector2Array([p])
                for i in range(1,6):
                    line.append(p+across*j*i*r*.31+normal*(3*sin(i*4+u*30)-i))
                w.draw_polyline(line,ink,3)
                w.draw_polyline(line,white,1)
        "web","silk","swing","spring","vault":
            for i in 6:
                var dir=Vector2.from_angle(i*PI/3)
                w.draw_line(p,p+dir*r,ink,1)
            for f in [.38,.79]: w.draw_arc(p,r*f,0,TAU,6,ink,1)
        "gel","frog","spit","acid","ink","heart","cross","boil","bubble","foam","tear","tide","leech","spore","suck":
            for i in 8:
                var dir=Vector2.from_angle(PI*i/4+u*.6)
                var drop=p+dir*r*(.6+i%3*.28)+Vector2.DOWN*13*u*u
                w.draw_circle(drop,(4-i%3)*(1-u),ink)
        "ice","cap","hammer","slam","crush","shield","quake","burrow","wriggle":
            for i in 7:
                var d=normal.rotated((i-3)*.4)
                w.draw_colored_polygon(PackedVector2Array([p+d*r*(1+i%2*.45),p+d*4+across*3,p+d*4-across*3]),ink)
            w.draw_line(p-across*r,p+across*r,white,2)
        "fuse","bomb","revenge","anger","void":
            for i in 3:
                w.draw_arc(p,r*(1+i*.28),0,TAU,24,ink,2.5)
            w.draw_circle(p,11*(1-u),white)
        _:
            w.draw_arc(p,r,0,TAU,20,ink,1.3)
            for i in 6:
                var dir=Vector2.from_angle(PI*i/3+u)
                w.draw_line(p+dir*r*.4,p+dir*r,white,1.3)

