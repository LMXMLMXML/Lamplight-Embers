extends RefCounted
const HUB=Vector2(324,142)
static var cache={}
var forms_rig=preload("res://echo_forms.gd").new()
const THOUGHTS=[
["我以为，把空的地方填满就好。","可我连最后一口气也想省下来。","这一口，留给明天的早餐。"],
["再给我一分钟。就一分钟。","我怕一松手，连她的声音也会丢。","我可以放手。她还握着另一边。"],
["闭上眼，好像就不疼了。","连抬一根手指，都这么难。","动一下。让她知道我听见了。"],
["它连握钻头的姿势都和我一样。","我羡慕的，是那个不怕醒来的我。","我也会怕。可这双手还归我。"],
["为什么偏偏是我？","我把所有的火都撒在了自己身上。","够了。别再伤害自己了。"],
["是你吗？你说，留在这里也很好？","她不会这样说。她会把手柄塞给我。","我想见的那个人，在光的另一边。"],
["我一直以为，求救就算输。","如果你还听得见……再敲两下。","我想活下去。等我睁开眼。"]]

const POSES={
8005:[1,2,0,3,5,6,7,2],8160:[0,1,2,3,7,0,1,3],8016:[0,1,2,3,4,5,6,7],
8152:[0,1,2,3,4,5,6,7],1081:[0,1,2,3,4,5,6,7],
8006:[0,1,2,3,4,6,7,5],8159:[0,1,2,3,7,4,1,0],1080:[1,2,3,2,3,0,2,3],
8007:[0,1,0,4,2,5,6,7],8151:[0,1,2,3,4,5,6,7],8161:[0,1,2,3,4,5,6,7],
8017:[0,1,2,3,4,5,6,7],8373:[0,1,2,3,4,5,6,7],8018:[0,1,2,3,4,5,6,7],8374:[0,1,2,3,4,5,6,7]}

func prepare(forms,sigil):
    for name_id in [sigil]+forms:
        if not name_id or cache.has(name_id): continue
        var path="res://art/sins/"+(name_id if name_id is String else "form"+str(name_id))+".png"
        cache[name_id]=load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))

func glow(w,p,c,size,strength=1.0):
    for j in 4:
        w.draw_circle(p,size*(1.0-.21*j),Color(c,.055*strength))

func lightning(w,a,b,c,t,n=9):
    var prev=a
    var axis=(b-a).orthogonal().normalized()
    for i in range(1,n+1):
        var pt=a.lerp(b,float(i)/n)+axis*(sin(i*41.5+floor(t*24)*11.1)*6 if i<n else 0.0)
        w.draw_line(prev,pt,Color(c,.35),4)
        w.draw_line(prev,pt,c.lightened(.45),1.4)
        prev=pt

func seal(w,p,r,c,t,count):
    for j in count:
        var a=TAU*j/count+t
        var v=Vector2.from_angle(a)
        var q=p+v*r
        w.draw_arc(p,r,a+.06,a+TAU/count-.06,12,Color(c,.66),1.3,true)
        w.draw_colored_polygon(PackedVector2Array([q-v*3,q+v.orthogonal()*3,q+v*8,q-v.orthogonal()*3]),c)
        w.draw_line(p+v*(r-3),p+v*(r-9),c,1)

func reset(w):
    w.draw_set_transform(Vector2(-round(w.camera_x),-round(w.camera_y)))

func body(w,m,form,p,size,fade):
    var t=m.age
    var combat=m.phase=="attack"
    var u=clampf(m.time/m.duration[1],0,1) if combat else 0.0
    var index=[0,1,2,1][int(t*7)%4]
    if m.phase=="warn": index=3 if m.time>.32 else 2
    if combat:
        var keyframes=[[3,4,5,6,7,6,5,3],[3,5,6,7,6,4,5,2],[2,3,4,5,6,7,6,7,5,3]][m.step]
        index=keyframes[mini(keyframes.size()-1,int(u*keyframes.size()))]
    var facing=1 if p.x>324 else -1
    if m.sin==6:
        forms_rig.love(w,m,p-Vector2(round(w.camera_x),round(w.camera_y)),size)
        reset(w)
        return
    if m.sin==4:
        forms_rig.envy(w,m,p-Vector2(round(w.camera_x),round(w.camera_y)))
        reset(w)
        for j in 4:
            var a=TAU*j/4+t*2
            lightning(w,p+Vector2.from_angle(a)*18,p+Vector2.from_angle(a+.9)*(37+sin(12*t+j)*6),m.color,t+j,6)
        return
    var f=POSES[form][index]
    var tilt=.05*sin(t*3)
    if combat:
        var sweep=sin(u*PI)
        if m.attack[1]=="rush": tilt=-facing*.52*sweep
        elif m.attack[1]=="jump": tilt=facing*.33*sin(u*TAU)
        elif m.attack[1]=="zig": tilt=facing*.38*sin(u*TAU*2)
        elif m.attack[1]=="orbit": tilt=facing*.24*sweep
        else: tilt+=facing*.16*sin(TAU*u*m.beats.size())
    elif m.phase=="warn":
        tilt+=facing*.15*smoothstep(0,m.duration[0],m.time)
    if m.sin==7: tilt=t*(.8+m.tier*.4)+(TAU*u if combat else 0)
    if m.sin==3 and m.attack[1]=="roll" and combat: tilt=-facing*TAU*u
    if m.sin==3 and form==1080:
        for j in 4:
            var pos=p+Vector2.from_angle(PI+j*PI/3+t*.5)*55
            w.draw_texture_rect_region(cache[form],Rect2(pos-Vector2.ONE*12,Vector2.ONE*24),Rect2((4+j)*192,0,192,192))
    if form in [8016,8017,8005]: facing*=-1
    if form==8152 and f>=4: tilt+=PI
    if form==8373 and f<3: tilt+=PI
    if form==8017 and f in [0,1,2,3,4]: tilt+=PI
    w.draw_set_transform(p-Vector2(round(w.camera_x),round(w.camera_y)),tilt,Vector2(facing,1))
    var src=Rect2(192*f,0,192,192)
    var dest=Rect2(-size*.5,-size*.5,size,size)
    for off in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
        w.draw_texture_rect_region(cache[form],Rect2(dest.position+off*1.6,dest.size),src,Color(m.color*2,.55*fade))
    var brightness=1.15+m.glow*8
    w.draw_texture_rect_region(cache[form],dest,src,Color(brightness,brightness,brightness,fade))
    reset(w)

func projectile(w,b):
    var p=b.pos
    var color=b.color
    var t=b.time
    if t<0:
        w.draw_arc(p,8+t*6,0,TAU,16,color,1)
        return
    var v=b.dir
    glow(w,p,color,13)
    if b.get("source_sin",0)==6:
        forms_rig.contained.projectile(w,b)
        return
    w.draw_line(p-v*17,p,Color(color,.48),3)
    match b.shape:
        "blade","missile","crown","meteor":
            w.draw_colored_polygon(PackedVector2Array([p+v*10,p-v*7+v.orthogonal()*5,p-v*3,p-v*7-v.orthogonal()*5]),color)
            w.draw_line(p-v*4,p+v*8,Color.WHITE,1.5)
        "mine","flower","heart","spore","petal","spiral":
            for j in 5:
                var q=p+Vector2.from_angle(t*5+TAU*j/5)*4
                w.draw_circle(q,3,color)
            w.draw_circle(p,2.5,Color.WHITE)
        "rock","rubble":
            w.draw_circle(p,8,color)
            w.draw_circle(p,6,Color("563732"))
            w.draw_line(p-Vector2(4,3),p+Vector2(2,0),color,2)
        _:
            w.draw_circle(p,5,color)
            w.draw_circle(p,2.5,Color.WHITE)

func draw_fx(w,m,f):
    var u=1-f.life/f.span
    var p=f.a
    var q=f.b
    var c=Color(m.color,1-u*u)
    var d=p.direction_to(q)
    if m.sin==6 and f.type in ["chain","dream","kiss"]:
        forms_rig.contained.thread(w,m,p,q,u)
        if f.type=="dream": w.draw_arc(HUB,93+u*46,PI,TAU,40,c,3)
        if f.type=="kiss": w.draw_arc(q,5+u*26,0,TAU,28,c,1.8)
        return
    match f.type:
        "clone":
            if m.sin==6:
                forms_rig.contained.apparition(w,m,p-Vector2(round(w.camera_x),round(w.camera_y)),u)
                reset(w)
            if m.sin==4:
                forms_rig.envy(w,m,p-Vector2(round(w.camera_x),round(w.camera_y)),true)
                reset(w)
                lightning(w,p-Vector2(16,22),p+Vector2(19,15),c,m.age)
            seal(w,p,27+u*16,c,u*2,6)
        "guard","break":
            seal(w,p,32+u*40,c,u,9)
        "chain","drain","vine","bramble","fault","quake","pulse","dream":
            for j in 22:
                var x=j/22.0
                var v=p.lerp(q,x)+d.orthogonal()*sin(x*14+m.age*8)*8
                w.draw_circle(v,2 if j%3 else 4,c)
            glow(w,p.lerp(q,u),c,16)
            if f.type in ["fault","quake","pulse","dream"]: w.draw_arc(HUB,93+u*46,PI,TAU,40,c,3)
        "ray","lance","slash","bite","ram","kiss","saw","drill","slam":
            w.draw_line(p,q,Color(c,.28*(1-u)),17)
            w.draw_line(p,q,c,7*(1-u)+1)
            w.draw_line(p,q,Color.WHITE,2)
            if m.sin==4: lightning(w,p,q,c,m.age,16)
            for j in 3:
                var a=d.angle()+j*.45
                w.draw_arc(q,7+u*38,a-2,a+.9,24,c,3-j)
        _:
            seal(w,HUB,96+u*72,c,m.age,16)
            for j in 12:
                var v=Vector2.from_angle(PI+j*PI/11)
                w.draw_line(HUB+v*94,HUB+v*(94+u*155),c,2)

func draw(w,m,boss):
    var p=m.pos
    var c=m.color
    var t=m.age
    var appear=m.phase in ["intro","change"]
    var scale=1.0
    if m.health<=0:
        var u=m.time/.78
        for j in 32:
            var v=Vector2.from_angle(j*TAU/32)
            var q=p+v*u*(74+42*sin(j*4.0))
            w.draw_line(q,q+v*14,Color(c,maxf(0,1-u)),2)
        w.draw_arc(p,1+u*120,0,TAU,64,Color(c,1-u),3)
        return
    if appear:
        var f=clampf(m.time/1.18,0,1)
        var wave=sin(PI*f)
        w.draw_rect(Rect2(-32,-150,720,380),Color("09061c",.56*wave))
        signature(w,m,p,c,wave)
        seal(w,p,44+64*wave,c,t*2,12)
        seal(w,p,39+47*wave,c,-t,7)
        for j in 32:
            var v=Vector2.from_angle(j*TAU/32)
            var q=p+v*(35+(1-f)*(140+50*sin(j*12.0)))
            w.draw_line(q,q+v*(8+28*wave),Color(c,wave),1.6)
        scale=.55+.45*smoothstep(0,.62,f)
        glow(w,p,c,118,2*wave)
    if m.phase=="attack":
        if m.step==2 and m.tier==2: signature(w,m,p,c,sin(PI*clampf(m.time/m.duration[1],0,1)))
        for j in range(1,m.trail.size()):
            w.draw_line(m.trail[j-1],m.trail[j],Color(c,.035*j),2+j*1.4)
    var size=(88+12*m.tier)*scale
    glow(w,p,c,size*.76,1.4)
    if m.tier>0: seal(w,p,size*.51,Color(c,.55),t*.55,6+m.tier)
    if m.phase=="warn":
        var u=clampf(m.time/m.duration[0],0,1)
        w.draw_dashed_line(p,m.mark,Color(c,.68),1.5,6)
        w.draw_arc(m.mark,6+13*(1-u),0,TAU,24,c,1.5,true)
        w.draw_arc(p,size*.52,-PI/2,-PI/2+TAU*u,64,c,2,true)
        for j in 10:
            var dir=Vector2.from_angle(j*TAU/10+t)
            var q=p+dir*(size*.46+25*(1-u))
            w.draw_line(q,q+dir*8,c,1.7)
    if m.armor: w.draw_arc(p,size*.54,0,TAU,48,Color.WHITE,2)
    body(w,m,boss.FORMS[m.sin-1][m.tier],p+Vector2(0,3*sin(t*3)),size,1)
    for f in m.fx: draw_fx(w,m,f)
    if m.flash>0: glow(w,p,c,62,m.flash*10)

func hud(w,m,boss):
    var color=boss.PALETTE[m.sin-1]
    var u=w.ui
    var changing=m.phase in ["intro","change"]
    var title=w.story.SINS[m.sin-1]+" · "+w.story.TITLES[m.sin-1]
    w.draw_set_transform(Vector2(0,251))
    u.panel(w,185,32,270,45,"100f20ef",color)
    w.draw_texture_rect(cache[boss.SIGILS[m.sin-1]],Rect2(193,38,23,30),false)
    u.label(w,223,49,title,13,color)
    u.label(w,374,49,"%d / %d"%[ceili(m.health),m.max_hp],11,"fff6dc",74)
    w.rect(223,54,220,4,"423850")
    w.rect(223,54,220*clampf(m.health/m.max_hp,0,1),4,color)
    for x in [296,369]: w.rect(x,54,2,4,"101322")
    var name_id=boss.PHASES[m.sin-1][m.tier]
    u.label(w,223,72,["I","II","III"][m.tier]+"   "+name_id,11,u.DIM)
    var caption=m.attack[0]
    if changing: caption="形态转换"
    elif m.interrupted: caption="已打断"
    elif m.phase=="warn": caption+="  ·  蓄力"
    u.label(w,305,72,caption,12,u.BLUE if m.interrupted else color,138)
    if m.phase=="warn":
        w.rect(312,74,122*minf(1,m.charged/(.12*m.max_hp)),1,u.BLUE)
    w.draw_set_transform(Vector2.ZERO)
    var time=m.age-m.thought_start
    if time>1.25 and time<5.75 and not w.returning():
        var alpha=smoothstep(1.25,1.88,time)*(1-smoothstep(4.92,5.75,time))
        var words=THOUGHTS[m.sin-1][m.tier]
        var width=w.font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
        var x=roundf((640-width)*.5+(time-3.5)*6*m.thought_side)
        var y=roundf(53-(time-1.25)*.9)
        w.draw_rect(Rect2(x-12,y-18,width+24,25),Color("0b091c",alpha*.74))
        w.draw_rect(Rect2(x-12,y-18,2,25),Color(Color(color),alpha))
        w.draw_string(w.font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("fff2dd",alpha))
    if changing:
        var side=18 if m.pos.x>324 else 434
        var dx=roundi(44*(1-smoothstep(0,.25,m.time)))*(1 if side>300 else -1)
        u.panel(w,side+dx,122,188,63,"100e20f0",color)
        w.draw_texture_rect(cache[boss.SIGILS[m.sin-1]],Rect2(side+dx+10,131,34,44),false)
        u.label(w,side+dx+52,147,title,16,color)
        u.label(w,side+dx+52,171,"第 %d 阶段    %s"%[m.tier+1,name_id],13)


func signature(w,m,p,color,u):
    var t=m.age
    var c=Color(color,.75*u)
    var r=45+95*u
    match m.sin:
        1:
            for i in 11:
                var v=Vector2.from_angle(t*.4+TAU*i/11)
                var last=p+v*26
                for k in range(1,12):
                    var next=p+v*(26+r*k/13.0)+v.orthogonal()*sin(k*.55+t*6)*k*1.6
                    w.draw_line(last,next,c,7-k*.5)
                    last=next
                w.draw_circle(last,6,c)
                w.draw_circle(last,3,Color("321731"))
        2:
            for i in 5:
                var a=TAU*i/5+t*1.4
                for k in 12:
                    var b=a+k*.12
                    w.draw_arc(p,r*(.7+k*.03),b,b+.15,5,c,1+k*.5,true)
            for i in 30:
                var x=fmod(i*79.0,640)
                var y=140-fposmod(t*145+i*31,245)
                w.draw_arc(Vector2(x,y),2+i%6,0,TAU,12,c,1)
        3:
            for i in 13:
                var x=i*53.0
                var h=(54+80*absf(sin(i*13.7)))*u
                var base=Vector2(x,145)
                var tip=base+Vector2(17,-h)
                w.draw_colored_polygon(PackedVector2Array([base-Vector2(28,0),tip,base+Vector2(22,0)]),Color("402826",u*.78))
                w.draw_line(base-Vector2(28,0),tip,c,2.5)
                w.draw_line(tip,base+Vector2(22,0),c,1)
        4:
            for i in 6:
                var v=Vector2.from_angle(i*TAU/6+t)
                lightning(w,p+v*28,p+v*r*1.38,c,t+i,15)
            for i in 18:
                var pos=Vector2(fposmod(i*133+floor(t*18)*38,640),-100+i*13)
                w.draw_line(pos,pos+Vector2(17+i*4,0),Color(c,.42*u),2)
        5:
            for j in 21:
                var v=Vector2.from_angle(j*TAU/21+t*.6)
                var point=p+v*r*.48
                var tip=p+v*r*(.95+.34*sin(t*9+j))+v.orthogonal()*31
                w.draw_colored_polygon(PackedVector2Array([point-v.orthogonal()*15,tip,point+v.orthogonal()*14]),c)
                w.draw_line(point,tip,Color("ffb749",.7*u),2)
        6:
            for j in 10:
                var axis=Vector2.from_angle(j*TAU/10+t*.54)
                var last=p+axis*22
                for k in range(1,31):
                    var a=k*TAU/30
                    var next=p+axis*(22+r*.46*(1-cos(a)))+axis.orthogonal()*sin(a)*r*.21
                    w.draw_line(last,next,c,2,true)
                    last=next
        7:
            for i in 12:
                var v=Vector2.from_angle(i*TAU/12+t*.5)
                var h=v.orthogonal()
                var base=p+v*(r+16)
                w.draw_line(base-h*11,base+h*11,c,4)
                w.draw_line(base,base+v*13,c,3)
                w.draw_colored_polygon(PackedVector2Array([base-h*5,base-v*52,base+h*5]),c)
                w.draw_line(base,base-v*52,Color("cceaff",u),1.5)
