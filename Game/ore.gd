extends RefCounted
const R=4.0
const BOUNCE=.25
const FRICTION=.6
var tones={}
var icons={}
var rng=RandomNumberGenerator.new()
const SHAPES={
    1:["......000.....",".....05420....","...00554320...","..0535433220..",".05423542110..","0543213020040.","04322105435420","03211054324320","02100544213210",".004532210110.","..0432211000..","..0211000.....","...000........"],
    4:["......00......",".....0550.....",".....0530.....","....054330....","...05443320...","..0544333220..",".054433322210.",".054333322210.",".053333222110.",".042222212410.","..0321112430..","...02334420...","....000000...."],
    5:[".......00.....","......0540....",".....055320...","..00.054320...","..05405432000.",".0543054320540",".0542043210430",".0432043214320",".0321032143210","..02103213210.","..0123211210..","...01121100...","....00000....."]
}
func setup(seed_value,red):
    rng.seed=seed_value
    tones={
        1:["2d1023","7d1b29","cc3525","f26c2c","ffc054","fff5bd"] if red else ["100e39","282577","444ddd","777aff","aaaaff","ffefad"],
        4:["061c41","124080","1488d6","19bffd","7aeafa","e5ffff"],
        5:["330f30","751648","b62759","fa4874","ff97a5","fff4e9"] if red else ["121c39","38446e","67769b","98aac3","c2e4f9","ffffff"]
    }
    for k in SHAPES:
        var img=Image.create(14,13,false,Image.FORMAT_RGBA8)
        for y in 13:
            var row=SHAPES[k][y]
            for x in row.length():
                if row[x]!=".": img.set_pixel(x,y,Color(tones[k][int(row[x])]))
        icons[k]=ImageTexture.create_from_image(img)

func drop(w,p,k):
    var kick=Vector2.DOWN.rotated(rng.randf_range(0,TAU))*40
    var offset=Vector2(rng.randf_range(-7.2,7.2),rng.randf_range(-7.2,7.2))
    w.shards.append({"pos":p+offset,"kind":k,"v":kick,"angle":0.0,"spin":kick.x*.06,"unlock":0.0})

func init_body(s):
    if not s.has("v"):
        s.v=Vector2.ZERO
        s.angle=0.0
        s.spin=0.0
        s.unlock=0.0

func release(w):
    if w.train.is_empty(): return
    w.sound.fx("Drop")
    var s=w.train.pop_back()
    init_body(s)
    s.unlock=.55
    s.erase("path")
    s.v=(s.v*.75+w.velocity*.25+Vector2.DOWN*28).limit_length(330)
    w.shards.append(s)

func solid(w,p):
    if p.y<6: return p.y<0 or p.x< -6 or p.x>33
    return not w.borders.has(p.y) or p.x<w.borders[p.y].x or p.x>w.borders[p.y].y or w.rock.has(p)

func clear_line(w,a,b):
    var steps=maxi(1,ceili(a.distance_to(b)/5.0))
    for i in range(1,steps):
        var p=a.lerp(b,float(i)/steps)
        for offset in [Vector2(-4,-4),Vector2(4,-4),Vector2(-4,4),Vector2(4,4)]:
            if solid(w,Vector2i(((p+offset)/24).floor())): return false
    return true

func attach(w):
    var reach=38+10*(w.tug-1)+(48 if w.vault.has(9) else 0)
    for s in w.shards.duplicate():
        init_body(s)
        if s.unlock<=0 and w.pilot.distance_to(s.pos)<reach and clear_line(w,s.pos,w.pilot):
            s.path=[w.pilot]
            w.sound.fx("ResourceAttach",-10,.06,.05)
            w.train.append(s)
            w.shards.erase(s)

# Record bends in the miner's path so the tether can turn a corner.
func tow(w,s,index,dt):
    if not s.has("path"): s.path=[w.pilot]
    var path=s.path
    if path.back().distance_to(w.pilot)>7: path.append(w.pilot)
    while path.size()>1 and (s.pos.distance_to(path[0])<6 or clear_line(w,s.pos,path[1])):
        path.pop_front()
    var bent=path.size()>1
    var target=path[0] if bent else w.pilot
    var d=target-s.pos
    var length=d.length()
    var slack=0 if bent else 12
    var stretch=d.normalized()*maxf(0,length-slack)
    if stretch.y<0: stretch.y-=2*pow(1+stretch.length()/150,4)
    var fill=clampf((stretch.length()-22.5)/120,0,1)
    var factor=10*fill if rng.randf()<fill else 1.0
    var impulse=(stretch*maxf(.005,.27*pow(.9,index))*factor).limit_length(100)
    s.v=(s.v+impulse*60*dt+Vector2.DOWN*98*dt)*(1-2*dt)
    s.v=s.v.limit_length(650)

func walls(w,s):
    var p=Vector2i((s.pos/24).floor())
    var local=s.pos-Vector2(p)*24
    for y in range(-1 if local.y<R else 0,2 if local.y>24-R else 1):
        for x in range(-1 if local.x<R else 0,2 if local.x>24-R else 1):
            var tile=p+Vector2i(x,y)
            if not solid(w,tile): continue
            var a=Vector2(tile)*24
            var delta=s.pos-s.pos.clamp(a,a+Vector2(24,24))
            var dist=delta.length()
            if dist>=R or dist<.0001: continue
            var n=delta/dist
            s.pos+=n*(R-dist)
            var vn=s.v.dot(n)
            if vn>=0: continue
            var tangent=s.v-n*vn
            var bounce=BOUNCE if vn< -36 else 0.0
            s.v=tangent.move_toward(Vector2.ZERO,-vn*FRICTION)-n*vn*bounce
            s.spin=lerpf(s.spin,s.v.x/R,.52)
            if vn< -155: w.sound.fx("Bump2",-17,.15,.1)
            if vn< -155: w.burst(s.pos,tones[s.kind][4])

func collide(a,b):
    var d=b.pos-a.pos
    if d.length_squared()>=4*R*R: return
    var dist=d.length()
    var n=d/dist if dist>.001 else Vector2.RIGHT
    var push=n*(R-dist*.5)
    a.pos-=push
    b.pos+=push
    var speed=(b.v-a.v).dot(n)
    if speed<0:
        var impulse=n*(-speed*.5*(1+BOUNCE))
        a.v-=impulse
        b.v+=impulse
        a.spin-=impulse.x*.04
        b.spin+=impulse.x*.04

func tick(w,dt):
    if w.shards.is_empty() and w.train.is_empty(): return
    for s in w.train.duplicate():
        if s.pos.distance_to(w.pilot)>150:
            init_body(s)
            s.unlock=.6
            s.erase("path")
            w.train.erase(s)
            w.shards.append(s)
            w.tell("牵引绳断开，靠近矿物按 E 重新牵引")
    var bodies=w.train+w.shards
    for s in bodies: init_body(s)
    var steps=clampi(ceili(dt*120),1,12)
    var h=minf(dt/steps,1.0/120)
    for step in steps:
        for i in bodies.size():
            var s=bodies[i]
            if i<w.train.size():
                tow(w,s,i,h)
            else:
                s.unlock=maxf(0,s.unlock-h)
                s.v.y=minf(345,s.v.y+98*h)
                s.v*=1-.1*h
            s.pos+=s.v*h
            s.angle=wrapf(s.angle+s.spin*h,-PI,PI)
            s.spin*=1-h*2
            walls(w,s)
        for i in bodies.size():
            for j in range(i):
                collide(bodies[i],bodies[j])
        for s in bodies: walls(w,s)

func paint(w):
    var camera=Vector2(round(w.camera_x),round(w.camera_y))
    for s in w.train:
        var last=s.pos
        for point in s.get("path",[])+[w.pilot]:
            w.draw_line(last,point,Color("ff584b" if s.pos.distance_to(w.pilot)>105 else "fed99eaa"),1)
            last=point
    for s in w.shards+w.train:
        var p=s.pos.round()
        w.draw_circle(p,8,Color(tones[s.kind][4],.15))
        w.draw_set_transform(p-camera,s.get("angle",0.0))
        w.draw_texture_rect(icons[s.kind],Rect2(-6,-6,12,11),false)
        w.draw_set_transform(-camera)
